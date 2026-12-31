"""Retain BF16 samples in original lossless exports for dormant builds.
No timing input, executable or source is changed. Unpack with 'open' before reusing an arm.
The exported files and per-process approvals are independently rechecked here.
No code in this file is needed to rerun a fresh benchmark.
"""
from storage import *
from save_space import pathlog
import numpy as np
import tarfile
def digest(f):
    h=hashlib.sha256()
    with f.open('rb') as stream:
        for block in iter(lambda:stream.read(1<<20),b''):h.update(block)
    return h.hexdigest()
def valid(path,expected):
    return safe(path) and digest(path)==expected
def entries(name,arms,opening):
    assert re.fullmatch(r'[A-Za-z0-9]+sam',name)
    assert all(re.fullmatch(r'Z[A-Z0-9]+|O|R',a) for a in arms)
    for a in arms:
        check_arm(a)
        if not opening:assert safe(cache/(a+'.json')),'only dormant builds'
    path=work/'exports'/(name+'.tar.gz')
    manifest=path.with_name(name+'.json')
    assert safe(manifest) and safe(path)
    info=json.loads(manifest.read_bytes())
    assert digest(path)==info['sha256']
    out={};required=set()
    for member,(n,h) in info['files'].items():
        m=re.fullmatch(r'([A-Za-z0-9_]+)/[0-9]+_([A-Z0-9]+)([456])/round_[1-3]/(k_cache|v_cache|out)([.]torch)?[.]i16',member)
        assert m,member
        assert 0<n<=2_000_000 and re.fullmatch('[0-9a-f]{64}',h)
        if m[2] not in arms:continue
        p=logs/member
        assert private(p,logs)
        if p.exists():assert valid(p,h)
        required.add(p.parent.parent)
        out[member]=(p,h)
    assert {d.name.split('_')[-1][:-1] for d in required}==set(arms)
    for d in required:
        pathlog(d.parent.name)
        assert safe(d/'accepted.sha256')
        checks={s[66:]:s[:64] for s in (d/'accepted.sha256').read_text().splitlines()}
        assert {q for q in checks if q.endswith('.i16')}=={p.relative_to(d).as_posix() for p,h in out.values() if p.parent.parent==d}
        for filename,h in checks.items():
            q=d/filename
            assert private(q,d)
            if filename.endswith('.i16'):
                assert out[q.relative_to(logs).as_posix()][1]==h
            else:assert valid(q,h)
    sources={};pending=set(out)
    with tarfile.open(path,'r:gz') as archive:
        for t in archive:
            k=t.name
            n,h=info['files'][k]
            ref=info['delta_from'][k]
            assert t.isfile() and 0<=t.size<=n
            if ref is not None and k not in pending:continue
            b=archive.extractfile(t).read()
            if ref is None:
                assert len(b)==n
                sources[k]=b
            elif not b:b=sources[ref]
            else:
                assert len(b)==n==len(sources[ref])
                delta=np.frombuffer(b,dtype='u1').reshape(2,-1).T.copy().reshape(-1).view('<u2')
                b=np.add(np.frombuffer(sources[ref],dtype='<u2'),delta,dtype=np.uint16).astype('<u2').tobytes()
            assert len(b)==n and hashlib.sha256(b).hexdigest()==h
            if k not in pending:continue
            q,_=out[k]
            if opening and not q.exists():
                with q.open('xb') as f:f.write(b)
            if q.exists():assert valid(q,h) and q.read_bytes()==b
            pending.remove(k)
    assert not pending and safe(manifest) and digest(path)==info['sha256']
    size=0
    if not opening:
        for q,h in out.values():
            if q.exists():
                assert valid(q,h)
                if q.stat().st_nlink==1:size+=q.stat().st_size
                q.unlink()
    else:
        for d in required:subprocess.run(['sha256sum','--quiet','-c','accepted.sha256'],cwd=d,check=True)
    return dict(collection=name,opening=opening,labels=arms,tensors=len(out),compressed_to_original_export=size,sha=info['sha256'])
if __name__=='__main__':
    tag,op,*pairs=sys.argv[1:]
    assert re.fullmatch('[a-zA-Z0-9]+',tag) and op in ('close','open') and pairs
    output=logs/tag
    assert private(output,logs)
    output.mkdir(exist_ok=False)
    with (output/'gates.jsonl').open('x') as f:
        for pair in pairs:
            name,*labels=pair.split('_')
            assert labels
            status=entries(name,labels,op=='open')
            print(json.dumps(status),file=f,flush=True)
            print(name,len(labels),status['tensors'],status['compressed_to_original_export'],flush=True)
    print('GATES PASS',tag,shutil.disk_usage(work).free)
