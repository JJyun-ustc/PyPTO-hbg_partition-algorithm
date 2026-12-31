"""Verified, non-symlink extraction of measurement packs. Refuse differing existing files."""
from pathlib import Path
import os,sys, hashlib, json, tarfile, zlib
root=Path(__file__).resolve().parents[1]/'evidence'
destroot=Path(os.environ.get('V3_RAW',root/'raw'))
def decode(data,source,n):
    if not data:return source
    import numpy as np
    assert len(source)==len(data)==n
    delta=np.frombuffer(data,dtype='u1').reshape(2,-1).T.copy().reshape(-1).view('<u2')
    return np.add(np.frombuffer(source,dtype='<u2'),delta,dtype=np.uint16).astype('<u2').tobytes()

def stored(path):
    """Private, losslessly encoded samples. Verify the expanded bytes on read."""
    if path.is_file():return path.read_bytes()
    assert path.suffix=='.i16' and not path.with_suffix('.i16.z').is_symlink()
    ident,ref,blob=path.with_suffix('.i16.z').read_bytes().split(b'\0',2)
    source=destroot/ref.decode()
    assert source.resolve().is_relative_to(destroot.resolve()) and source.is_file()
    src=source.read_bytes()
    data=decode(zlib.decompress(blob),src,len(src))
    assert hashlib.sha256(data).hexdigest().encode()==ident
    return data

def available(path):
    return path.is_file() or (path.suffix=='.i16' and
                              path.with_suffix('.i16.z').is_file())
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
            dest=destroot/member.name
            assert not dest.is_symlink() and dest.resolve().is_relative_to(destroot.resolve())
            size,digest=files.pop(member.name)
            assert 0<=member.size<=size
            data=t.extractfile(member).read()
            ref=index.get('delta_from',{}).get(member.name)
            delta=data
            if ref is not None:
                origin=destroot/ref
                assert origin.resolve().is_relative_to(destroot.resolve())
                assert ref in index['files'] and not index['delta_from'][ref] and origin.is_file()
                buf=origin.read_bytes()
                assert len(buf)==size
                data=decode(delta,buf,size)
            assert len(data)==size and hashlib.sha256(data).hexdigest()==digest
            if (os.environ.get('V3_COMPACT')=='1' and dest.name=='chip_swimlane_records.json'
                    and not dest.is_file() and dest.with_suffix('.json.z').is_file()):
                existing=dest.with_suffix('.json.z')
                assert not existing.is_symlink() and existing.resolve().is_relative_to(destroot.resolve())
                assert zlib.decompress(existing.read_bytes())==data
                continue
            if available(dest):
                assert stored(dest)==data
                continue
            dest.parent.mkdir(exist_ok=True,parents=True)
            if ref and not delta:
                # Equal, already verified reference copies within the same archive.
                try:os.link(origin,dest)
                except OSError:
                    with dest.open('xb') as output:output.write(data)
            elif (os.environ.get('V3_COMPACT')=='1' or label.endswith('sam')) and ref:
                assert dest.suffix=='.i16'
                with dest.with_suffix('.i16.z').open('xb') as output:
                    output.write(digest.encode()+b'\0'+ref.encode()+b'\0'+zlib.compress(delta,2))
                assert stored(dest)==data
            elif os.environ.get('V3_COMPACT')=='1' and dest.name=='chip_swimlane_records.json':
                with dest.with_suffix('.json.z').open('xb') as output:output.write(zlib.compress(data,2))
                assert zlib.decompress(dest.with_suffix('.json.z').read_bytes())==data
            else:
                with dest.open('xb') as output:output.write(data)
    assert not files
    print(label,len(index['files']),src.stat().st_size,'verified')
if __name__=='__main__':
    assert __debug__
    for s in sys.argv[1:] or [p.stem for p in sorted((root/'packs').glob('*.json'))]:unpack(s)
