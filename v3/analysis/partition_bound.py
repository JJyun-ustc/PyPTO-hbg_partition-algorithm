"""Offline arithmetic bounds, independent of the performance experiments.

A unit means one contiguous 512-position KV stack for five grouped queries.
The bound applies to a pure load model, without any cache, precision, order
or barrier saving. The weighted model changes only the final stack.
"""
from common import *
from itertools import combinations
from source_delta import restore

def lower():
    src=restore()['F']['simpler_setup/goldens/qwen3_14b_decode.py'].decode()
    assert 'seq_lens = torch.full([BATCH], seq_len, dtype=torch.int32)' in src
    out=[]
    for n in range(1,12):
        cap=math.ceil(128*n/24)
        r=cap-5*n
        assert r==math.ceil(n/3)
        k=math.ceil(n/r)
        assert 1<=k<=3
        p=[(i+1)*n//k-i*n//k for i in range(k)]
        assert all(p) and max(p)==r and sum(p)==n
        loads=[5*n+(p[i//8] if i<8*k else 0) for i in range(24)]
        assert sum(loads)==128*n and max(loads)==cap
        # Under this cap no processor can carry six whole heads when n>1.
        # A deficit d in its five whole jobs grants it at most 2*d fragments
        # of size at least ceil(n/2) if k=3.
        if n>1:assert cap<6*n and k>=2
        else:assert k==1
        if k==3:
            h=(n+1)//2
            assert n>2*r and r<h and n<=2*h
            for d in range(6):assert (r+d*n)//h<=2*d
            for D in range(121):
                # D = 120 - number of whole heads. Each two-way split
                # generates at least one heavy fragment.
                assert 3*(8+D)-2*D>=24+D
        f=8*k if k>1 else 0
        out.append(dict(stacks=n,jobs=128,cores=24,cap=cap,normal_peak=6*n,
           slots_after_five=r,ways=k,allocation=' '.join(map(str,p)),fragments=f,
           head_visits=120+8*k,whole=128 if k==1 else 120,max_visits=6,
           capacity_slack=24*cap-128*n))
    write('mix_partition_bound',out)

def weighted():
    # Optimize ONLY the residue in the fixed five-full-head layout. Costs
    # are measured in multiples of 1/512 of an ordinary stack. Also test all
    # possible last-block lengths to expose any off-by-one in the formulas.
    out=[];tests=0
    for n in range(2,12):
        for k in range(2,min(n,3)+1):
            opts=list(combinations(range(1,n),k-1))
            best={}
            for last in range(1,513):
                def peak(cut):
                    pts=(0,)+cut
                    return max([512*(v-u) for u,v in zip(pts,cut)]+[512*(n-1-cut[-1])+last])
                choice=tuple((i*n)//k for i in range(1,k))
                best[last]=min(peak(v) for v in opts)
                assert peak(choice)==best[last],(n,k,last)
                tests+=1
            for shape,q in [('m',3500),('s',2049),('d',2113),('w',2057),('e',3167)]:
                if math.ceil(q/512)!=n:continue
                tail=(q-1)%512+1
                for model,last in [('linear',tail),('padded',512)]:
                    H=(n-1)*512+last
                    parts=best[last]
                    out.append(dict(shape=shape,seq=q,n=n,splits=k,model=model,last=tail,
                        cuts=' '.join(str((n*i)//k) for i in range(1,k)),enumerated=len(opts),
                        H=H,part=parts,old_peak=6*H,new_peak=5*H+parts,
                        free_units=(H-parts)/512,free_fraction=1-parts/H,
                        upper_compute_improvement=1-(5*H+parts)/(6*H)))
    write('mix_partition_weighted',out)
    # Nonuniform counterexample. Assign full heads as the original rotation
    # does, then split the final eight heads. Try a single batch exchange.
    def peak_case(lengths):
        b=[sum(lengths[i] for i in range(c,15,3)) for c in range(3)]
        return max(u+((i+1)*lengths[15]//3-i*lengths[15]//3) for i,u in enumerate(b))
    assert peak_case([11]+[3]*15)==24 and peak_case([3]*15+[11])==19
    print('Verified',tests,'stack-count, split-count and short-tail scenarios')

if __name__=='__main__':
    lower()
    weighted()
