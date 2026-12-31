"""Remove disposable CMake intermediates of this experiment's completed builds only.
No source, tracked input, installed library, audit log, build recipe or sample is removed.
For identical cache copies of a library, share its immutable bytes within the same build.
"""
from pathlib import Path
import hashlib,os,sys,re,shutil,subprocess
if not __debug__:raise RuntimeError("assertions required")
root=Path(__file__).resolve().parents[1]
work=root/'work'
assert work.is_dir() and work.resolve()==work and root.name=='code'
logs=work/'logs'
def private(p,base):
    return p.resolve()==p and p.is_relative_to(base) and p!=base
def identical(p,q):
    a,b=p.stat(),q.stat()
    if (a.st_size,a.st_mode,a.st_uid,a.st_gid)!=(b.st_size,b.st_mode,b.st_uid,b.st_gid):return False
    with p.open('rb') as x,q.open('rb') as y:
        while True:
            block=x.read(1<<20)
            if block!=y.read(1<<20):return False
            if not block:break
    return True
def check(d):
    assert private(d,work) and d.parent==work
    for f in (work/(d.name+'.sha256'),logs/(d.name+'.sha')):
        assert private(f,work)
        subprocess.run(['sha256sum','--quiet','-c',str(f)],cwd=d,check=True)
def compact(name):
    assert re.fullmatch(r'Z[A-Z0-9]+|P[CFD]|C|F|D2|O|R',name)
    d=work/name
    check(d)
    cache=d/'build/cache/a2a3/onboard'
    lib=d/'build/lib/a2a3/onboard'
    assert private(cache,d) and private(lib,d)
    removed=linked=size=0
    for f in sorted(cache.rglob('*')):
        if f.is_symlink() or not f.is_file():continue
        assert private(f,cache)
        parts=f.relative_to(cache).parts
        if parts[0] not in ('host_build_graph','tensormap_and_ringbuffer'):continue
        if f.suffix=='.o' and 'CMakeFiles' in parts and any(k.endswith('.dir') for k in parts):
            size+=f.stat().st_size;removed+=1
            f.unlink()
        elif f.suffix=='.so' and re.fullmatch(r'lib[a-z0-9_]+\.so',f.name):
            ref=lib/parts[0]/f.name
            if not private(ref,lib) or not ref.is_file() or f.samefile(ref) or not identical(f,ref):continue
            new=f.with_suffix('.so.link-temp')
            assert not new.exists() and not new.is_symlink()
            os.link(ref,new)
            os.replace(new,f)
            linked+=1;size+=f.stat().st_size
    check(d)
    print('FIT',name,'objects',removed,'cache duplicates',linked,'unreferenced bytes',size,flush=True)
    return size
if __name__=='__main__':
    assert sys.argv[1:]
    planned=sum(compact(name) for name in sys.argv[1:])
    print('FIT PASS',len(sys.argv)-1,planned,'capacity',shutil.disk_usage(work).free)
