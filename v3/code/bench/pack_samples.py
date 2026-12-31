"""Transport BF16 outputs bit-exactly. Delta encoding is only an archive transform."""
from pathlib import Path
from hashlib import sha256
import tarfile, json,sys,io,re
import numpy as np

def digest(path):
    h=sha256()
    with path.open('rb') as fp:
        for block in iter(lambda:fp.read(2**20),b''):h.update(block)
    return h.hexdigest()
def pack(logs,out,label,tags):
    assert all(re.fullmatch('[a-zA-Z0-9_]+',s) and s!='ascend' for s in tags+[label])
    out.mkdir(parents=True,exist_ok=True)
    archive=out/(label+'.tar.gz')
    assert not archive.exists()
    unique={}
    meta={}
    source={}
    files=[]
    for tag in tags:
        paths=sorted((logs/tag).glob('*_*/round_*/*.i16'))
        assert paths
        files.extend(paths)
    with tarfile.open(archive,'w:gz',compresslevel=5) as t:
        def write(p,data,ref):
            name=p.relative_to(logs).as_posix()
            assert p.resolve().is_relative_to(logs.resolve()) and name not in meta
            metadata=tarfile.TarInfo(name)
            metadata.size=len(data)
            t.addfile(metadata,io.BytesIO(data))
            meta[name]=[p.stat().st_size,digest(p)]
            source[name]=ref
        for p in [f for f in files if f.name.endswith('.torch.i16')]:
            key=digest(p)
            if key in unique:write(p,b'',unique[key])
            else:
                unique[key]=p.relative_to(logs).as_posix()
                write(p,p.read_bytes(),None)
        for p in [f for f in files if not f.name.endswith('.torch.i16')]:
            gold=p.parents[1]/'round_1'/(p.stem+'.torch.i16')
            ref=unique[digest(gold)]
            row=np.fromfile(p,dtype='<u2')
            baseline=np.fromfile(logs/ref,dtype='<u2')
            assert row.size==baseline.size
            delta=np.subtract(row,baseline,dtype=np.uint16).astype('<u2')
            data=delta.view('u1').reshape(-1,2).T.copy().tobytes()
            write(p,data,ref)
    assert len(files)==len(meta)
    sha=digest(archive)
    (out/(label+'.json')).write_text(json.dumps(dict(sha256=sha,files=meta,delta_from=source),indent=2)+'\n')
    print('EXPORTED',label,'samples',len(meta),'distinct Torch tensors',len(unique),'bytes',archive.stat().st_size,'digest',sha[:12])

if __name__=='__main__':
    root=Path(__file__).resolve().parents[1]/'work'
    pack(root/'logs',root/'exports',sys.argv[1],sys.argv[2:])
