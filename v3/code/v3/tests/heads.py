"""Proof obligations for the single-query Qwen decode specialization.
Read the *actual* generated arithmetic and event sequences. No timing inference.
"""
import re,sys,math
from collections import Counter
from pathlib import Path

PATH='examples/a2a3/tensormap_and_ringbuffer/qwen3_14b_decode/kernels/vendor/paged_attention_cce/'
EDGE=re.compile(r'(set|wait)_flag\(PIPE_(\w+), PIPE_(\w+), EVENT_ID(\d+)\);')
def events(lines):
    return [(x,a,b,int(k)) for s in lines for x,a,b,k in EDGE.findall(s)]
def run(seq):
    active=set()
    seen=Counter()
    for op,x,y,t in seq:
        k=(x,y,t)
        if op=='set':
            assert k not in active
            active.add(k)
        else:
            assert k in active
            active.remove(k)
        seen[op]+=1
    assert not active and seen['set']==seen['wait']
    return seen['set']
def reject(fn):
    try:fn()
    except AssertionError:return
    raise AssertionError('negative witness unexpectedly accepted')

def proof(generated,body,width):
    assert width in (32,48)
    p=generated.splitlines()
    matches=[int(k) for k in re.findall(r'const int64_t v27 = (\d+);',generated)]
    assert matches==[width] and f'kQwenRopeCores = {width};' in body
    assert 'rope_lane = block_idx * 2 + sub_block_idx' in body
    assert 'if (rope_lane < kQwenRopeCores)' in body
    assert body.index('qwen_fai_syncall_mix();')>body.index('qwen_rope_gen::rope_qkv(')
    assert all(v in generated for v in ('v35 = 16;','v26 = 8;','v24 = 40;','v25 = 5;','v38 = 128;',
        'v45 = 0;','v28 = 2;','v29 = 4;','for (int64_t i80 = v45; i80 < v29; i80 += v28)',
        'v75 = (int64_t) v16;','(uint64_t) i80 * (uint64_t) v27','(uint64_t) v75 + (uint64_t) v81',
        '(uint64_t) v81 + (uint64_t) v27','v84 = v82 / v35','v89 = v6[v85]'))
    assert p[154].strip()=='if (v82 < v38) {' and p[689].strip()=='if (v83 < v38) {'
    # Canonicalize the two bodies, preserving every non-comment operation, offset
    # expression, mask and cast. The sole storage renaming applies only to the
    # source of a local TASSIGN, never to v45 when it is an arithmetic zero.
    a,b=p[155:688],p[690:1223]
    rename={('V','MTE2'):4,('MTE3','MTE2'):1,('MTE3','V'):1,('MTE2','V'):3,('V','MTE3'):3}
    labels={};count=0
    for i,(u,v) in enumerate(zip(a,b)):
        if u.strip().startswith('//'):
            assert v.strip().startswith('//');continue
        def alpha(m):
            n=int(m[1])
            return 'v'+str(82 if n==83 else n-174 if n>=258 else n)
        y=re.sub(r'\bv(\d+)\b',alpha,v)
        tmp=re.fullmatch(r'\s*uint64_t v(\d+) = \(uint64_t\) v(\d+);',y)
        if tmp:
            r=int(tmp[2])
            assert 39<=r<=49
            y=y.replace(' v%d;'%r,' v%d;'%(r+11))
            assert 'TASSIGN(' in a[i+1] and ', v'+tmp[1]+');' in a[i+1]
            assert 'TASSIGN(' in b[i+1] and ', v'+str(int(tmp[1])+174)+');' in b[i+1]
            labels[r]=r+11
        def shift(m):
            delta=rename[m[2],m[3]]
            return m[0].replace('EVENT_ID'+m[4],'EVENT_ID'+str(int(m[4])-delta))
        assert u==EDGE.sub(shift,y),(i+156,u,y)
        count+=int(bool(u.strip()))
    assert len(labels)==11
    markers=events(p[43:155]),events(a),events(b),events(p[1223:])
    start,left,right,end=markers
    assert not ({e[1:] for e in left}&{e[1:] for e in right})
    assert len(start)==len(end)==12 and len(left)==len(right)
    assert sum(map(len,markers))==len(events(p[43:]))
    seen=Counter();keys=set();rows=[]
    for lane in range(width):
        seq=start.copy();steps=[]
        for i in (0,2):
            for t,block in enumerate((left,right)):
                k=lane+width*(i+t)
                if k<128:
                    h,batch=divmod(k,16)
                    seen[h,batch]+=1
                    for j in range(5):
                        q=batch*40+h*5+j
                        assert q not in keys
                        keys.add(q)
                    steps.append(k);seq.extend(block)
        seq.extend(end)
        score=run(seq)
        # The last partial wave may execute only the left branch, or neither.
        reject(lambda:run(seq[:-1]))
        reject(lambda:run(seq[:1]+seq))
        rows.append(dict(width=width,lane=lane,pairs=len(steps),q_heads=5*len(steps),
                    keys=' '.join(map(str,steps)),events=score,renamed_stmts=count))
    assert len(seen)==128 and all(z==1 for z in seen.values()) and keys==set(range(640))
    def slots(positions):
        assert len({x*8+h for h,b in seen for x in [positions[b]]})==128
    slots(list(range(16)))
    slots(list(reversed(range(16))))
    reject(lambda:slots([0,0]+list(range(2,16))))
    return rows

def prefixes(tiler):
    assert 'cumulative_q_lengths[batch_idx] = batch_idx + 1;' in tiler
    assert 'constexpr uint32_t tasks_per_batch = kNumKvHeads;' in tiler
    assert 'kNumKvHeads = 8' in tiler and 'kNumHeads = 40' in tiler
    out=[]
    for batch in range(1,17):
        q=list(range(1,batch+1))
        for kind,lens in [('single',[1]*batch),('uniform',[3500]*batch),
                          ('mixed',[(337*i)%4096+1 for i in range(batch)]),
                          ('edges',([1,127,128,129,511,512,513,4096]*2)[:batch])]:
            covered=[];freq=Counter()
            for block in range(24):
                for task in range(block,8*batch,24):
                    b=0;pre=0;end=8
                    while task>=end and b<batch-1:
                        b+=1;pre=end
                        L=q[b]-q[b-1]
                        per=min(5,max(1,(128//L)//2*2))
                        end+=8*math.ceil(5/per)*math.ceil(L/128)
                    cur=q[b]-(q[b-1] if b else 0)
                    assert (b,task-pre,cur,q[b]-cur)==(task//8,task%8,1,task//8)
                    assert lens[b]==lens[task//8]
                    freq[block]+=b
                    covered.append(task)
            assert sorted(covered)==list(range(batch*8))
            out.append(dict(batch=batch,pattern=kind,steps=sum(freq.values()),tasks=len(covered),
                            peak=max(freq.values()),iterations=math.ceil(batch*8/24)))
    return out
if __name__=='__main__':
    assert __debug__
    root=Path(sys.argv[1])/PATH
    width=int(sys.argv[2])
    def source(p):return (root/p).read_text()
    a=proof(source('kernel/rope_qkv_generated.hpp'),source('kernel/fai_body.hpp'),width)
    b=prefixes(source('tiling/qwen_fai_runtime_tiler.hpp'))
    print('HEAD PASS',len(a),len(b),sum(x['events'] for x in a),b[-1]['steps'])
