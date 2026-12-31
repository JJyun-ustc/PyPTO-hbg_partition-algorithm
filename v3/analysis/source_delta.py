"""Reconstruct sparse overlays, diff every changed path, verify against original source hashes."""
import hashlib,json,tarfile,difflib,csv
from pathlib import Path
BASE=Path(__file__).resolve().parents[1]
SRC=BASE/'code'
import os
OUT=Path(os.environ.get('V3_TABLES',BASE/'tables'))
def sha(b):return hashlib.sha256(b).hexdigest()
def restore():
    versions=SRC/'versions'
    expected=json.loads((versions/'digests.json').read_text())
    with tarfile.open(versions/'base.tar.xz','r:xz') as pkg:
        data={f.name:pkg.extractfile(f).read() for f in pkg}
    col={}
    for variant in ('V','F','C','D2'):
        folder=(versions if variant!='D2' else SRC/'variants')/variant
        files=[f for f in folder.rglob('*') if f.is_file() and '__pycache__' not in f.parts]
        for f in files:
            assert not f.is_symlink()
            data[f.relative_to(folder).as_posix()]=f.read_bytes()
        code=''.join(sha(data[k])+'  '+k+'\n' for k in sorted(data))
        digest=sha(code.encode())
        if variant=='D2':assert digest=='c74e4c7225e57848fc1d1b1d81e7b025d6a79e61a390ce1b2e0e5e647043f677'
        else:assert expected[variant]==dict(files=len(data),changed=len(files),digest=digest)
        col[variant]=data.copy()
    return col
def delta(a,b):
    if a==b:return 0,0
    ls=lambda s:s.splitlines()
    old,new=ls(a),ls(b)
    added=removed=0
    for op,x,y,z,t in difflib.SequenceMatcher(None,old,new,autojunk=False).get_opcodes():
        if op!='equal':
            added+=t-z
            removed+=y-x
    return added,removed
def main():
    col=restore()
    out=[]
    for k in sorted(col['D2']):
        result={'path':k}
        for a,src in col.items():result[a]=sha(src[k]) if k in src else ''
        if len({result[a] for a in col})==1:continue
        for a,b in [('V','F'),('F','C'),('C','D2'),('F','D2')]:
            x,y=delta(col[a].get(k,b''),col[b].get(k,bytes()))
            result[a+'_'+b+'_plus']=x
            result[a+'_'+b+'_minus']=y
        out.append(result)
    OUT.mkdir(exist_ok=True)
    with (OUT/'src_delta.csv').open('w',newline='',encoding='utf8') as f:
        w=csv.DictWriter(f,fieldnames=list(out[0]),lineterminator='\n')
        w.writeheader()
        w.writerows(out)
    for a,b in [('V','F'),('F','C'),('C','D2'),('F','D2')]:
        print(a,b,'changed',sum(r[a]!=r[b] for r in out),'add/del',
              *(sum(r[a+'_'+b+'_'+m] for r in out) for m in ('plus','minus')))
    print(len(out),'distinct paths')
if __name__=='__main__':main()
