"""Verified, non-symlink extraction of measurement packs. Refuse differing existing files."""
from pathlib import Path
import sys, hashlib, json, tarfile
root=Path(__file__).resolve().parents[1]/'evidence'
def unpack(label):
    src=root/'packs'/f'{label}.tar.gz'
    index=json.loads((root/'packs'/f'{label}.json').read_text())
    with src.open('rb') as fp:
        h=hashlib.sha256()
        for block in iter(lambda:fp.read(2**20),b''):h.update(block)
        assert h.hexdigest()==index['sha256']
    files=index['files'].copy()
    with tarfile.open(src,'r:gz') as t:
        for member in t:
            assert member.isfile() and '\\' not in member.name and ':' not in member.name
            dest=root/'raw'/member.name
            assert dest.resolve().is_relative_to((root/'raw').resolve())
            size,digest=files.pop(member.name)
            assert 0<=member.size<=size
            data=t.extractfile(member).read()
            ref=index.get('delta_from',{}).get(member.name)
            if ref is not None:
                import numpy as np
                origin=root/'raw'/ref
                assert origin.resolve().is_relative_to((root/'raw').resolve())
                assert ref in index['files'] and not index['delta_from'][ref] and origin.is_file()
                buf=origin.read_bytes()
                assert len(buf)==size
                if data:
                    assert len(data)==size
                    delta=np.frombuffer(data,dtype='u1').reshape(2,-1).T.copy().reshape(-1).view('<u2')
                    data=np.add(np.frombuffer(buf,dtype='<u2'),delta,dtype=np.uint16).astype('<u2').tobytes()
                else:data=buf
            assert len(data)==size and hashlib.sha256(data).hexdigest()==digest
            if dest.exists():
                assert dest.read_bytes()==data
            else:
                dest.parent.mkdir(exist_ok=True,parents=True)
                dest.write_bytes(data)
    assert not files
    print(label,len(index['files']),src.stat().st_size,'verified')
if __name__=='__main__':
    assert __debug__
    for s in sys.argv[1:] or [p.stem for p in sorted((root/'packs').glob('*.json'))]:unpack(s)
