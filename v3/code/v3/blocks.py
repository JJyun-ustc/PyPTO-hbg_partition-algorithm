"""One-hop, lossless compression of dormant .so copies inside this study.
Index and payload SHA-256 always refer to the original raw library.
No dependency on a live build. Pure standard library.
"""
import gzip,hashlib,struct,zlib,os,re
from pathlib import Path
from functools import lru_cache

STEP=24*1024
WINDOW=32768
SIGNATURE=b'HBG3-z1\0'
def sha(raw):return hashlib.sha256(raw).hexdigest()

def encode(base,raw):
    chunks=[SIGNATURE+sha(base).encode()+struct.pack('<Q',len(raw))]
    shift=0
    for i in range(0,len(raw),STEP):
        b=raw[i:i+STEP]
        off=max(0,min(i+shift,len(base)))
        # Keep exact aligned runs cheap. Never require a match to reconstruct data.
        if base[off:off+len(b)]==b:
            chunks.append(struct.pack('<II',off,0))
            continue
        if len(b)>=128:
            for pos in (len(b)//2,0):
                sample=b[pos:pos+32]
                if len(set(sample))<6:continue
                mid=off+pos
                where=base.find(sample,max(0,mid-65536),min(len(base),mid+65536))
                if where>=pos:
                    off=where-pos;shift=off-i
                    break
        region=min(max(0,off-4096),max(0,len(base)-WINDOW))
        c=zlib.compressobj(2,zlib.DEFLATED,zlib.MAX_WBITS,zdict=base[region:region+WINDOW])
        v=c.compress(b)+c.flush()
        chunks.extend([struct.pack('<II',region,len(v)),v])
    return b''.join(chunks)

def reference(data):
    assert data.startswith(SIGNATURE)
    name=data[len(SIGNATURE):len(SIGNATURE)+64].decode()
    assert re.fullmatch('[a-f0-9]{64}',name)
    return name

def decode(base,data):
    assert reference(data)==sha(base)
    at=len(SIGNATURE)+64
    size,=struct.unpack_from('<Q',data,at);at+=8
    assert 0<size<1<<32
    out=bytearray()
    while len(out)<size:
        off,n=struct.unpack_from('<II',data,at);at+=8
        todo=min(size-len(out),STEP)
        assert off<len(base) and at+n<=len(data)
        if n==0:b=base[off:off+todo]
        else:
            d=zlib.decompressobj(zlib.MAX_WBITS,zdict=base[off:off+WINDOW])
            b=d.decompress(data[at:at+n],todo+1)
            assert d.eof and not d.unconsumed_tail and not d.unused_data
            at+=n
        assert len(b)==todo
        out.extend(b)
    assert len(out)==size and at==len(data)
    return bytes(out)

def location(root,key,suffix):
    assert re.fullmatch('[0-9a-f]{64}',key) and suffix in ('.gz','.pack','.basis')
    p=root/(key+suffix)
    assert root.resolve()==root and not p.is_symlink() and p.resolve()==p
    return p

def read_raw(root,key):
    q=location(root,key,'.gz')
    if q.is_file():
        raw=gzip.decompress(q.read_bytes())
    else:
        target=location(root,key,'.pack')
        assert target.is_file()
        packed=target.read_bytes()
        other=reference(packed)
        assert other!=key
        raw=decode(read_base(root,other),packed)
    assert sha(raw)==key
    return raw

@lru_cache(maxsize=2)
def read_base(root,other):
    q=location(root,other,'.gz')
    assert q.is_file()
    result=gzip.decompress(q.read_bytes())
    assert sha(result)==other
    return result

def commit(root,key,basekey,field):
    # A permanent .basis marker prevents an anchor from ever being repacked.
    basis=location(root,basekey,'.basis')
    q=location(root,key,'.gz')
    target=location(root,key,'.pack')
    if not q.is_file() or key==basekey or location(root,key,'.basis').exists():return None
    basis_data=(field+'\n').encode()
    if not basis.exists():
        with basis.open('xb') as f:f.write(basis_data)
    assert basis.is_file()
    if target.exists():
        assert target.is_file()
        block=target.read_bytes()
        assert sha(decode(read_base(root,reference(block)),block))==key
    else:
        base=read_base(root,basekey)
        source=read_raw(root,key)
        block=encode(base,source)
        if len(block)*10>=q.stat().st_size*9:return None
        assert not target.exists()
        temp=target.with_suffix('.writing')
        assert temp.resolve()==temp and not temp.exists()
        with temp.open('xb') as f:
            f.write(block)
            f.flush()
            os.fsync(f.fileno())
        assert temp.is_file() and not temp.is_symlink()
        assert decode(base,temp.read_bytes())==source
        temp.rename(target)
    assert target.resolve()==target and q.resolve()==q
    actual=target.read_bytes()
    assert not location(root,key,'.basis').exists()
    assert sha(decode(read_base(root,reference(actual)),actual))==key
    before=q.stat().st_size
    q.unlink()
    return before,len(actual)

def test(parent=None):
    import random,tempfile
    r=random.Random(193)
    raw=r.randbytes(409600)
    for b in (raw,raw[:1],raw[:128],b'x'*120+raw,raw[13000:]+r.randbytes(121),r.randbytes(815123),b'x'*500000):
        v=encode(raw,b);assert decode(raw,v)==b
        for w in (v[:-1],v+b'!',bytes([v[0]^2])+v[1:]):
            try:decode(raw,w)
            except (AssertionError,zlib.error,struct.error):pass
            else:raise AssertionError('accepted bad payload')
    with tempfile.TemporaryDirectory(dir=parent) as f:
        root=Path(f).resolve()
        b=raw[:65535]+b'1'+raw[65536:]
        for x in (raw,b):
            location(root,sha(x),'.gz').write_bytes(gzip.compress(x))
        assert commit(root,sha(b),sha(raw),'test') is not None
        assert read_raw(root,sha(b))==b and read_raw(root,sha(raw))==raw
        assert commit(root,sha(raw),sha(b),'test') is None
    print('Lossless block codec valid')

if __name__=='__main__':test()
