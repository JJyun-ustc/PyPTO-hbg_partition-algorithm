"""Tight per-objective relaxations of M phase concurrency at 20 ns.
No assumption that probes observe a thread whose worker stream was not flushed.
"""
from common import *
from materializer import ARMS,PARENTS
from functools import lru_cache

def roofs(p,q,a,b):
    # p: exactly three other positive intervals. q: four.
    x=min(q,a+b)
    y=min(p,a,b,(a+b-x)//2)
    return min(q,a,b),x+y,min(q,a)+min(q,b)+min(p,max(0,a-q),max(0,b-q))

@lru_cache(None)
def enumerate_ticks(p,q,a,b):
    if not (p or q):return (0,0,0)
    opt=(0,0,0)
    for i in range(min(1,a)+1):
        for j in range(min(1,b)+1):
            k=(4 if q else 3)+i+j
            step=(int(k==6),int(k>=5),max(0,k-4))
            down=enumerate_ticks(p-int(q==0),max(0,q-1),a-i,b-j)
            opt=tuple(max(x,y+z)for x,y,z in zip(opt,step,down))
    return opt

def test():
    from itertools import product
    for cfg in product(range(7),repeat=4):
        assert roofs(*cfg)==enumerate_ticks(*cfg),cfg

def solve(tag,arm,states,prep):
    visible=arm in ARMS
    root=PARENTS[ARMS.index(arm)]+'6' if visible else arm
    assert root[:-1] in PARENTS and root.endswith('6')
    dual=PARENTS.index(root[:-1])>=4
    assert sorted(int(r['tid'])for r in prep)==([3,4]if dual else [3])
    work=[0,0]
    for r in prep:
        i=int(r['tid'])-3
        assert int(r['level'])==int(r['owners'])==3
        assert int(r['tasks'])==([6168,6180][i]if dual else 12348)
        assert int(r['slices'])==(220 if dual else 440)
        assert int(r['work'])>0 and all(int(r[c])==0 for c in ('expires','reads','wait'))
        work[i]=int(r['work'])
    base=Counter()
    actual=[0,0,0]
    total=0
    for r in states:
        assert int(r['owners'])==3 and int(r['dedicated'])==1+int(dual)
        assert int(r['observed'])==int(visible)*(1+int(dual))
        k=sum(int(r[h])for h in ('S','owner_prepares','P'))
        m,t=int(r['M']),int(r['ticks'])
        assert k<=4 and m<=int(r['observed']) and t>0
        base[k]+=t
        total+=t*m
        actual[0]+=t*(k+m==6)
        actual[1]+=t*(k+m>=5)
        actual[2]+=t*max(0,k+m-4)
    assert total==sum(work)*int(visible)
    assert actual[0]+actual[1]==actual[2]
    ub=roofs(base[3],base[4],*work)
    assert all(0<=x<=y for x,y in zip(actual,ub))
    assert sum(work)<=sum(v for k,v in base.items() if k<3) # even disjoint
    row=dict(tag=tag,arm=arm,parent=root,workers=1+dual,visible=int(visible),
        a=work[0]/50,b=work[1]/50,d3=base[3]/50,d4=base[4]/50)
    for h,x,y in zip(('six','five_plus','extra'),actual,ub):
        row[h+'_cap']=y/50
        row[h]=x/50 if visible else ''
    return row

def run():
    test()
    if '--selftest' in sys.argv:return
    states=groups(read('parallel_states'),['tag','arm'])
    prep=groups(read('probe_helper_prep'),['tag','arm'])
    data=[]
    for t in ('i2mp3','i2dp3','mgAp3','mgB2p3'):
        for a in (ARMS if t.startswith('mg') else [p+'6'for p in PARENTS]):
            if (t,a) in states:data.append(solve(t,a,states[t,a],prep[t,a]))
    assert len(data)==24
    assert Counter((x['parent'],x['visible'])for x in data)==Counter({(a+'6',v):1+v for a in PARENTS for v in (0,1)})
    write('helper_limits',data)
    print('M phase bounds',len(data),'runs, 2401 exact small instances')

if __name__=='__main__':run()
