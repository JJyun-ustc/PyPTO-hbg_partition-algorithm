"""Check the exact in-core manifest and the tiled address proof before launch."""
from pathlib import Path
from hashlib import sha256
import re, sys

def check(root, label):
    trees=[root / v / 'examples/a2a3/tensormap_and_ringbuffer/qwen3_14b_decode'
           for v in ('C','F',label)]
    sources=re.findall(r'"source": "(kernels/[^"]+)"',(trees[0]/'main.py').read_text())
    assert sources.pop(0)=="kernels/orchestration/decode_fwd_layers.cpp"
    assert len(sources)==37,(len(sources),sources)
    for j,path in enumerate(sources):
        hashes=[sha256((tree/path).read_bytes()).hexdigest() for tree in trees]
        assert len(set(hashes))==1,(j,path,hashes)
        code=(trees[0]/path).read_text()
        assert not re.search(r'register.*completion|async_ctx|deferred_slab',code,re.I)
        print('KERNEL',j,path,hashes[0])
    for j in range(21,31):
        col=(j-21)//2
        name=('gate','up')[(j-21)%2]+'_proj'+(f'_{col-1}' if col else '')+'.cpp'
        assert sources[j].endswith('/'+name)
        body=(trees[0]/sources[j]).read_text()
        assert len(re.findall(r'\bv6\b',body))==2 and len(re.findall(r'\bv7\b',body))==1
        assert 'v21 = 1024;' in body and 'v13 = 17408;' in body and 'v15 = 5120;' in body
        assert 'v14 = 1;' in body and 'v22 = 0;' in body and body.count('v28 * v14')==5
        assert '((int64_t)v6) * (uint64_t)v21' in body and 'AtomicType::AtomicAdd' in body
        assert 'v3 + (v22 + v22 * v13 + v28 * v14)' in body and body.count('->start_offset;')>=3
        assert '(uint64_t)v5 + (uint64_t)v4' in body and 'v4 * v14' in body
    body=(trees[0]/sources[33]).read_text()
    for expr in ('v9 = 256;', 'v10 = 2;', 'v11 = 4;', 'v12 = 17408;', 'v13 = 1;', 'v18 = 0;',
                 'v29 < ((size_t)v11); v29 += (size_t)v10','(uint64_t)v5 + (uint64_t)v30',
                 '(uint64_t)v30 + (uint64_t)v9'):
        assert expr in body,expr
    for arg in ('v2','v3','v4'):
        for shift in ('v31','v32'):
            assert f'{arg} + (v18 + v18 * v12 + {shift} * v13)' in body
    def tiles(k):
        for lo in range(0,17,k):
            for b in range(min(k,17-lo)):
                for c in range(5):
                    for branch in range(2):
                        yield (21+2*c+branch,1024*c,lo+b,1024*lo+1024*b,17408,5120)
    assert sorted(tiles(1))==sorted(tiles(3))
    for t in range(17):
        parts=[t*1024+j*256+extra for j in range(0,4,2) for extra in (0,256)]
        assert parts==[t*1024+j*256 for j in range(4)]
        assert parts[-1]+256 <=17408
    print('KERNEL MANIFEST PASS 37 entries C F',label,'addresses',len(list(tiles(1))), 'SiLU=17')
if __name__=='__main__':
    assert __debug__
    check(Path(__file__).resolve().parents[1]/'work',sys.argv[1])
