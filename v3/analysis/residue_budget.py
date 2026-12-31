"""Frontier for indivisible 512-token KV stacks and a materialized FP32 reduction.
No rounding of the fragment capacity in the lower bound. Does not apply to
streaming reductions that can overwrite other fragments before the join.
"""
from common import *
from itertools import combinations
from residue import cut_cost

def minimum(n,t,r):
    rows=[]
    for cuts in combinations(range(1,n),r-1):
        peak,parts=cut_cost(t,n,cuts)
        assert sum(parts)==(n-1)*512+t
        rows.append((peak,cuts))
    return min(rows)

def counts(H,R2,R):
    # d is the deficit from five full heads on this group. An uncut group
    # with d=0 cannot accept any fragment >=R at a strict improvement.
    assert 2*R<H<=3*R and H<=2*R2 and R<R2<H
    for d in range(6):
        assert (d*H+R2-1)//R2<=2*d
        assert (d*H+R-1)//R2<=2*d
    # Select a largest fragment from each two- and three-way head.
    # Charge 2 credits for a two-way head, 1 for a three-way head.
    # The sum over a group with d missing full heads cannot exceed 4d.
    bounds=[]
    for d in range(6):
        capacity=d*H+R-1
        charges=[]
        for x2 in range(2*d+1):
            assert x2*H+(4*d+1-2*x2)*2*R>=2*(d*H+R)
            x3_max=(capacity-x2*R2)//R
            if x3_max<0:continue
            for x3 in range(x3_max+1):
                assert x2*R2+x3*R<=capacity
                charges.append(2*x2+x3)
        assert max(charges)<=4*d
        bounds.append(max(charges))
    for D in range(121):
        assert 4*(8+D)-4*D==32
        assert 3*(8+D)-2*D>=24
    return bounds

def run():
    per=(128+1)*5*4
    slack=66132544-66060288
    cap=slack//per
    assert (per,slack,cap)==(2580,72256,28)
    cases=[];lookup={}
    for n in (5,7):
        for t in range(1,513):
            H=512*(n-1)+t
            R2,j2=minimum(n,t,2);R,j3=minimum(n,t,3)
            assert cut_cost(t,n,(n//2,))[0]==R2
            assert cut_cost(t,n,(n//3,2*n//3))[0]==R
            ds=counts(H,R2,R)
            for k,r in [(1,H),(2,R2),(3,R)]:
                pts=tuple(n*i//k for i in range(1,k))
                q,parts=cut_cost(t,n,pts)
                job=([5*H+x for x in parts for _ in range(8)]+[5*H]*(24-8*k))
                assert len(job)==24 and sum(job)==128*H and max(job)==5*H+r and q==r
            lookup[n,t]=dict(n=n,last=t,length=H,two=R2,three=R,
                peak0=6*H,peak16=5*H+R2,peak24=5*H+R,extra=R2-R,
                min_partials_for_less=32,**{'max_credit_d'+str(i):u for i,u in enumerate(ds)})
            cases.append(lookup[n,t])
    rows=[]
    for item in read('residue_limits'):
        x=lookup[int(item['n']),int(item['last'])]
        assert int(item['peak'])==x['peak24']
        for lo,hi,k in [(0,15,0),(16,23,16),(24,28,24)]:
            peak=x['peak'+str(k)]
            rows.append(dict(shape=item['shape'],model=item['model'],n=x['n'],H=x['length'],
                lower=lo,upper=hi,partials=k,peak=peak,over_avg=peak-128*x['length']/24,
                ideal_bytes=k*per,padded_bytes=k*2816,slack_after_padding=slack-k*2816,
                saving=1-peak/x['peak0'],beyond_dual=x['peak16']-peak))
    assert len(rows)==30 and len(cases)==1024
    write('residue_all_t',cases)
    write('residue_frontier',rows)
    print('Tail lengths and stack counts',len(cases),'storage scenarios',len(rows),
          'fragment lower bound',min(q['min_partials_for_less'] for q in cases))
if __name__=='__main__':run()
