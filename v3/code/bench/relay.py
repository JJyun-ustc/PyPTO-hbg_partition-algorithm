"""Optional lossless chunking of private exports for intermittent SSH sessions only."""
import sys,hashlib,json,re,subprocess
from pathlib import Path
assert __debug__
root=Path(__file__).resolve().parents[1]/'work'
out=root/'exports'
store=out/'relay'
assert out.is_dir() and out.resolve()==out
assert store.resolve()==store
store.mkdir(exist_ok=True)
def emit(name,clean=False):
    assert re.fullmatch('[a-zA-Z0-9_]+',name)
    idx=out/(name+'.json')
    data=out/(name+'.tar.gz')
    assert idx.resolve()==idx and data.resolve()==data
    goal=json.loads(idx.read_bytes())['sha256']
    records=[];paths=[];check=hashlib.sha256()
    with data.open('rb') as file:
        for i,b in enumerate(iter(lambda:file.read(2<<20),b'')):
            check.update(b);kx=hashlib.sha256(b).hexdigest()
            k=name+'.'+str(i).zfill(4)
            p=store/k
            assert p.resolve()==p
            if not clean and not p.exists():
                with p.open('xb') as w:w.write(b)
            if p.exists():
                assert p.is_file() and p.read_bytes()==b
                paths.append(p)
            records.append([k,len(b),kx])
    assert goal==check.hexdigest() and records
    index=store/(name+'.parts')
    assert index.resolve()==index
    if not index.exists():
        with index.open('x') as f:json.dump(records,f)
    assert json.loads(index.read_bytes())==records
    if clean:
        for p in paths:p.unlink()
    print('RELAY',name,len(records),goal[:12],'release' if clean else 'ready',flush=True)
if __name__=='__main__':
    action,*args=sys.argv[1:]
    assert args
    if action in ('create','release'):
        for name in args:emit(name,action=='release')
    else:
        assert action in ('samples','data','driver')
        cmd=['pack_samples.py',*args] if action=='samples' else ['export.py',args[0],action,*args[1:]]
        cmd[0]=str(Path(__file__).parent/cmd[0])
        subprocess.run([sys.executable,'-B',*cmd],check=True)
        emit(args[0])
