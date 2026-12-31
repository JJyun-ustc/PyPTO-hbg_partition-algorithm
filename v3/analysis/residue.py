"""Peak-time certificates under an isolated-head workload model.
No instruction cost, overlap or fusion claim. Each fragment is a contiguous
sequence of stacks, and every fragment contributes its own partial to reduction.
"""
from common import *
from itertools import combinations

def cut_cost(t,n,points):
    H=(n-1)*512+t
    intervals=(0,)+tuple(k*512 for k in points)+(H,)
    parts=[b-a for a,b in zip(intervals,intervals[1:])]
    return max(parts),parts

def test():
    cases=[];costs=[]
    for item in read('mix_partition_weighted'):
        if int(item['splits'])!=3:continue
        n=int(item['n'])
        t=512 if item['model']=='padded' else int(item['last'])
        H=(n-1)*512+t
        R=int(item['part'])
        assert n in (5,7) and H==int(item['H']) and 2*R<H
        opt=5*H+R
        splits=[]
        for a,b in combinations(range(1,n),2):
            peak,size=cut_cost(t,n,(a,b))
            splits.append(peak)
            costs.append(dict(shape=item['shape'],model=item['model'],n=n,last=t,a=a,b=b,
                       p=size[0],q=size[1],r=size[2],unit_peak=peak,peak=5*H+peak,excess=peak-R))
        assert min(splits)==R
        peak,part=cut_cost(t,n,(n//3,(2*n)//3))
        assert peak==R and opt==int(item['new_peak'])
        # If there are exactly 5-d complete heads on a processor, count
        # fragments from two-way heads of weight >= H/2. Work is integral.
        for d in range(6):
            assert (d*H+R)//((H+1)//2)<=2*d
        for D in range(121):
            f=8+D
            # No more than 2D two-way splits. Remaining heads cost >=3 fragments.
            assert 3*f-min(f,2*D)>=24+D
        assert 5*H+max(part)==opt<6*H
        jobs=[5*H+part[i//8] for i in range(24)]
        assert sum(jobs)==128*H and max(jobs)==opt
        cases.append(dict(shape=item['shape'],model=item['model'],n=n,last=t,H=H,R=R,
                   strict=H-2*R,ideal=128*H/24,peak=opt,whole=120,heads=8,partials=24,
                   cheaper_lower_partials=25,optimal_cuts=splits.count(R),choices=len(splits),
                   reduction_limit=H-R,saving=(H-R)/(6*H)))
    assert len(cases)==10 and len(costs)==96
    write('residue_cuts',costs)
    write('residue_limits',cases)
    print('Checked split certificates',len(cases),'and cut pairs',len(costs))
if __name__=='__main__':test()
