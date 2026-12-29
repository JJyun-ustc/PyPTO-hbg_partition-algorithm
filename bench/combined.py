"""Run the unmodified HBG driver with precompiled code and staged inputs."""
import importlib.util
import os
from pathlib import Path
import sys

import torch
scene = importlib.import_module('simpler_setup.scene_test')
from simpler_setup import scene_test_cache as cache

ROOT = Path(__file__).resolve().parents[1] / 'work'
arm, mode, dev, rounds, seed, seq = sys.argv[1:]
assert dev == os.environ['TASK_DEVICE'] and dev.isdecimal()
build = arm[:-1] if arm[-1] in '46' else arm
assert build in ('V', 'F', 'C') and arm[-1] in '46' and len(arm)==2
assert mode in ('verify','trace','gold') and int(rounds)>0
assert Path.cwd().samefile(ROOT / build)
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
    loaded = cache._load(key)
    if loaded is None:
        raise RuntimeError('Missing exact CPU prebuild. No compilation allowed on device job.')
    print('verified prebuilt callable',key[:10],flush=True)
    return loaded

def set_threads(*args, **kwargs):
    cfg = orig_config(*args, **kwargs)
    cfg.aicpu_thread_num = 4 if arm.endswith('4') else 6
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
            vary(desc.name, tensor)
        assert tuple(tensor.shape) == desc.shape
        yield desc.name, tensor
        del tensor

def check(worker, buffers):
    indices = fixture['kv_index']
    for name in ('out','k_cache','v_cache'):
        expected = fixture['expected'][name]
        if name == 'out':
            actual = torch.empty_like(expected)
            worker.copy_from(actual,buffers[name])
            written = actual
        else:
            one = fixture['base'][name]
            actual = torch.empty((40*one.size(0),one.size(1)), dtype=one.dtype)
            worker.copy_from(actual,buffers[name])
            layers = actual.view(40,*one.shape)
            written = layers[:,indices].contiguous()
            layers[:,indices] = one[indices].unsqueeze(0)
            if not torch.equal(layers,one.expand_as(layers)):
                raise AssertionError(f'Unexpected change outside mapped rows of {name}')
            del layers
        driver._compare_tensor(name,written,expected)
        err = (written.float()-expected.float()).abs()
        print('CHECK',name,'max_abs',float(err.max()),'mean_abs',float(err.mean()),'PASS',flush=True)
        del actual, written

orig_upload = driver._upload_fixture
def checked_upload(child_args,*args,**kwargs):
    def read_memory(point):
        info = child_args.worker.device_memory_info()
        print("HBM",point,"total",info.total_bytes,"free",info.free_bytes,"used",info.total_bytes-info.free_bytes,flush=True)
    if mode in ('gold', 'trace'):
        read_memory("before_upload")
    orig_upload(child_args,*args,**kwargs)
    if mode in ('gold', 'trace'):
        read_memory("after_upload")
    if mode in ('gold', 'verify', 'trace'):
        release = child_args.release
        def check_release():
            try:
                if sys.exc_info()[0] is None:
                    if mode in ('gold', 'trace'):
                        read_memory("before_release")
                    check(child_args.worker,child_args.buffers)
            finally:
                release()
        child_args.release = check_release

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
if mode == 'trace':
    opt += ['--enable-chip-swimlane','1']
rc = entry.main(opt)
sys.exit(rc)
