"""Create a fresh variant in work/, applying a sparse tree over pristine C."""
from pathlib import Path
from hashlib import sha256
import shutil, sys, re
import materialize as base

def digest(path):
    return sha256(path.read_bytes()).hexdigest()

def variant(label):
    assert re.fullmatch(r'D[012]',label)
    overlay=base.ROOT/'variants'/label
    assert overlay.is_dir()
    src,dst=base.WORK/'C',base.WORK/label
    base.restore(['C'],True)
    original=(base.WORK/'C.sha256').read_text().splitlines()
    manifest={line[66:]:line[:64] for line in original}
    assert len(manifest)==763
    changed=[]
    if not dst.exists():
        dst.mkdir()
        for name,h in manifest.items():
            target=dst/name
            assert not (src/name).is_symlink() and digest(src/name)==h
            target.parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(src/name,target)
    else:
        assert dst.is_dir() and not dst.is_symlink()
        old=base.WORK/(label+'.sha256')
        if old.exists():
            for line in old.read_text().splitlines():
                p=dst/line[66:]
                assert not p.is_symlink() and digest(p)==line[:64], p
    for entry in sorted(overlay.rglob('*')):
        if entry.is_dir():continue
        name=entry.relative_to(overlay).as_posix()
        assert name.startswith(('src/','tests/elastic/','examples/a2a3/host_build_graph/'))
        assert not entry.is_symlink()
        p=dst/name
        assert not p.is_symlink() and p.resolve().is_relative_to(dst.resolve())
        p.parent.mkdir(parents=True,exist_ok=True)
        if not p.exists() or digest(entry)!=digest(p):
            shutil.copyfile(entry,p)
        manifest[name]=digest(entry)
        changed.append(name)
    for name,h in manifest.items():
        assert digest(dst/name)==h, name
    data=''.join(manifest[n]+'  '+n+'\n' for n in sorted(manifest))
    (base.WORK/(label+'.sha256')).write_text(data)
    print('OVERLAY',label,len(changed),'files over C',sha256(data.encode()).hexdigest())
    print(*changed,sep='\n')
if __name__=='__main__':
    variant(sys.argv[1])
