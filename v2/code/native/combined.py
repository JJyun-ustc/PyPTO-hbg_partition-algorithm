"""One immutable arm per process. Reuse only CPU prebuilt callables."""
import importlib.util
import os
from pathlib import Path
import sys

import torch
scene = importlib.import_module('simpler_setup.scene_test')
from simpler_setup import scene_test_cache as cache

ROOT = Path(__file__).resolve().parents[1] / 'work'
arm, mode, dev, rounds, seed, seq, data_dir = sys.argv[1:]
assert __debug__ and dev == os.environ['TASK_DEVICE'] and dev.isdecimal()
build = Path.cwd().name
assert build in ('L','U','R','O','S','V','F','C','D2') and arm[-1] in '456'
assert mode in ('verify','gold') and int(rounds)>0
assert Path.cwd().samefile(ROOT / build)
outdir=Path(data_dir).resolve()
assert outdir.is_relative_to(ROOT/'logs') and outdir.is_dir()
is_gold=mode=='gold'
probe=mode in ('gold','audit')
assert os.environ.get('HBG_V2_MODE',arm[0])==arm[0]
if build.startswith('D'):
    assert bool(os.getenv('HBG_V2_PROBE'))==probe
assert arm in 'O4 S4 U4 R4 R5 L5 V4 C4 C6 D4 D6 F4 F6'.split() and arm[0]==build[0]
sys.path.insert(0, str(ROOT.parent/'bench'))
print('CASE',build,arm,mode,dev,rounds,seed,seq,'probe',probe,flush=True)
torch.set_num_threads(4)
source = Path.cwd() / 'examples/a2a3/host_build_graph/qwen3_14b_decode/main.py'
spec = importlib.util.spec_from_file_location('bench_entry', source)
entry = importlib.util.module_from_spec(spec)
spec.loader.exec_module(entry)
driver = entry._load_tmr_driver()
fixture = torch.load(ROOT / 'tmp' / f'fixture_{seed}_{seq}.pt', mmap=True, weights_only=True)
assert (fixture['seed'],fixture['seq']) == (int(seed),int(seq))
orig_config = driver._build_config

def load_existing(key, _compile):
    loaded = cache.load_cached_callable(key) if build=='L' else cache._load(key)
    if loaded is None:
        raise RuntimeError('Missing exact CPU prebuild. No compilation allowed on device job.')
    print('verified prebuilt callable',key[:10],flush=True)
    return loaded

def set_threads(*args, **kwargs):
    cfg = orig_config(*args, **kwargs)
    if build=='L':
        # December upstream no longer exposes the per-call selector.
        assert not hasattr(cfg, 'aicpu_thread_num')
        print('SELECTOR default absent',flush=True)
    elif arm in ('O4', 'S4', 'U4', 'R5'):
        # Observe the upstream default. Do not write the thread selector.
        assert cfg.aicpu_thread_num in (0, int(arm[-1]))
        print('SELECTOR default',cfg.aicpu_thread_num,flush=True)
    else:
        cfg.aicpu_thread_num = int(arm[-1])
        print('SELECTOR explicit',cfg.aicpu_thread_num,flush=True)
    return cfg

def upload_inputs(*, seed, seq_len, n_layers):
    assert n_layers == 40
    for desc in driver.param_specs(n_layers):
        src = fixture['base'][desc.name]
        copies = desc.shape[0] // src.shape[0]
        assert copies in (1,n_layers)
        tensor = torch.cat([src]*copies,dim=0) if copies > 1 else src
        if fixture.get("distinct"):
            from layered import vary
            vary(desc.name, tensor, fixture["style"])
        assert tuple(tensor.shape) == desc.shape
        yield desc.name, tensor
        del tensor


assert driver.TestQwen314BDecode.RTOL==0.05 and driver.TestQwen314BDecode.ATOL==0.1
names=('out','k_cache','v_cache')
reference=ROOT/'refs'/f'native_{seed}_{seq}_O4'
def storage(x):
    assert x.dtype==torch.bfloat16 and x.device.type=='cpu'
    return x.contiguous().view(torch.int16)

def fresh(worker, buffers, current):
    # OUT is never read. A NaN sentinel makes a missed store observable.
    worker.copy_to(buffers['out'], torch.full_like(fixture['expected']['out'],float('nan')))
    if current>1:
        for name in names[1:]:
            one=fixture['base'][name]
            worker.copy_to(buffers[name],torch.cat([one]*40,dim=0))
    print('RESET',current,'KV=uploaded' if current==1 else 'KV=restored','OUT=poison',flush=True)

def check(worker,buffers,current):
    indices = fixture['kv_index']
    assert indices.numel()==128 and len(torch.unique(indices))==indices.numel()
    samples={}
    for name in names:
        expected=fixture['expected'][name]
        if name=='out':
            written=torch.empty_like(expected)
            worker.copy_from(written,buffers[name])
        else:
            one=fixture['base'][name]
            actual=torch.empty((40*one.size(0),one.size(1)),dtype=one.dtype)
            worker.copy_from(actual,buffers[name])
            layers=actual.view(40,*one.shape)
            written=layers[:,indices].contiguous()
            layers[:,indices]=one[indices].unsqueeze(0)
            assert torch.equal(storage(layers),storage(one).expand_as(layers)), f'Unmapped {name} modified'
            print('PRESERVE',current,name,actual.numel()-written.numel(),'bits_equal=1',flush=True)
            del layers, actual
        assert torch.isfinite(written).all() and torch.isfinite(expected).all()
        driver._compare_tensor(name,written,expected)
        err=(written.float()-expected.float()).abs()
        print('CHECK',current,name,written.numel(),float(err.max()),float(err.mean()),'PASS',flush=True)
        samples[name]=written
    if is_gold:
        folder=outdir/f'round_{current}'
        folder.mkdir()
        for name,x in samples.items():
            storage(x).numpy().tofile(folder/(name+'.i16'))
            if current==1:
                storage(fixture['expected'][name]).numpy().tofile(folder/(name+'.torch.i16'))
        if build=='O' and current==1 and not reference.exists():
            reference.parent.mkdir(exist_ok=True)
            reference.write_text(str(folder.relative_to(ROOT))+'\n')
    folder=ROOT/reference.read_text().strip()
    assert folder.resolve().is_relative_to(ROOT/'logs')
    # C_REF is the name of the historical control-reference field used by contract.py.
    assert folder.parent.name.endswith('_O4') and folder.name=='round_1'
    print('C_REF',str(folder.relative_to(ROOT)),flush=True)
    print('ORACLE O4',str(folder.relative_to(ROOT)),flush=True)
    for name,x in samples.items():
        base=torch.from_file(str(folder/(name+'.i16')),shared=False,size=x.numel(),dtype=torch.int16)
        c=base.view(torch.bfloat16).reshape_as(x)
        driver._compare_tensor(name,x,c)
        err=(x.float()-c.float()).abs()
        print('DIRECT',current,name,x.numel(),int((storage(x)==storage(c)).sum()),
              float(err.max()),float(err.mean()),'PASS',flush=True)

orig_upload = driver._upload_fixture
def checked_upload(child_args,*args,**kwargs):
    def memory(point):
        info = child_args.worker.device_memory_info()
        print('HBM',point,'total',info.total_bytes,'free',info.free_bytes,'used',
              info.total_bytes-info.free_bytes,flush=True)
    if probe: memory('before_upload')
    orig_upload(child_args,*args,**kwargs)
    if probe: memory('after_upload')
    release=child_args.release
    if is_gold:
        saved=driver.Worker.run
        count=0
        def once(worker,*a,**kw):
            nonlocal count
            if worker is not child_args.worker: return saved(worker,*a,**kw)
            count+=1
            fresh(worker,child_args.buffers,count)
            ans=saved(worker,*a,**kw)
            check(worker,child_args.buffers,count)
            return ans
        driver.Worker.run=once
    def checked_release():
        try:
            if sys.exc_info()[0] is None:
                if probe: memory('before_release')
                if is_gold: assert count==int(rounds)
                else: check(child_args.worker,child_args.buffers,int(rounds))
        finally:
            release()
    child_args.release=checked_release

# CPU prebuild records the verified digest. The queue wrapper also checks
# the exact source manifest and installed runtime before this cache-only entry.
def prepared_qwen(spec, platform, runtime, _key):
    assert spec["name"] == "decode_fwd_layers" and len(spec["incores"]) == 37
    assert (platform, runtime) == ("a2a3","host_build_graph")
    key = (ROOT / 'logs' / f'{build}.artifact').read_text().strip()
    assert len(key) == 64 and all(c in '0123456789abcdef' for c in key)
    return load_existing(key, None)

driver.compile_chip_callable_spec = prepared_qwen
driver._build_config = set_threads
driver.param_tensors = upload_inputs
driver._upload_fixture = checked_upload
opt = ['-p','a2a3','-d',dev,'--skip-golden','--rounds',rounds,'--seed',seed,
       '--seq-len',seq,'--log-level','timing' if mode in ('time','verify') else 'info']
rc = entry.main(opt)
sys.exit(rc)
