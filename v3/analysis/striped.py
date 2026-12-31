"""Sensitivity to parallel ringing of already-staged commands. No cross-clock alignment.
The fitted ORDER is never a logical block assignment.
"""
from common import *
import gap_response as gap
import definition, stages, probe
from bisect import bisect_right
HISTORY=['kgp3','kwp3','i1gp3','i1hp3','kopxp3']
MORE=['i2fp2','i2fp3','i2kp3']
N={'Q':24,'O':24,'M':72}
ORIG={'Q':4,'O':37,'M':9}

def edge(rank,n,p,style):
    # rank is the scheduler worker index in a complete mask. Parameterized deltas
    # are costs measured in half of a 20ns tick (10ns).
    if style=='runs':
        actor,step=divmod(rank,n//p)
    else:
        step,actor=divmod(rank,p)
    return actor,step

def fronts(idx,tt,out,extra):
    groups=defaultdict(list)
    for w in idx:groups[w.t].append(w)
    targets={}
    for name,t in ORIG.items():
        n=N[name];v=groups[t]
        heads=sorted(v,key=lambda w:w.start)[:n]
        prior=[w for pred in tt[t]['fanin'] for w in groups[pred]]
        cpu=max(w.finished for w in prior)
        core=max(w.end for w in prior)
        first=min(w.start for w in heads)
        count=sum(w.posted<=cpu for w in heads)
        assert core<=first and all(0<=w.c<n for w in heads)
        nslot=len(set(w.c for w in heads))
        eligible=count==n and nslot==n
        assert len(heads)==n
        spans=[w.start-first for w in sorted(heads,key=lambda w:w.c)]
        if eligible:
            for w in heads:targets[w.c,w.j]=(name,w.c,w.start-first)
        xx=sum((i-(n-1)/2)**2 for i in range(n))
        slope=sum((i-(n-1)/2)*s for i,s in enumerate(spans))/xx
        out.append(dict(**extra,wave=name,n=n,pre=count,unique=nslot,admitted=int(eligible),
            slope_ns=20*slope,begin=(first-core)/50,spread=max(spans)/50,
            late=(max(w.start for w in heads)-core)/50,median_post=(median(w.posted for w in heads)-cpu)/50))
    return targets

def layout(items,tt,delta,out,extra):
    items.sort(key=lambda w:(w.start,w.c))
    policy=fronts(items,tt,out,extra)
    it=iter(items);nodes=[]
    for e,d,h,k in gap.encode(items,tt):
        a=None
        if k!='mix_open':
            w=next(it)
            g=w.c,w.j
            if g in policy:
                key,c,p=policy[g]
                assert w.t==ORIG[key]
                # Do not grant a command more than its own lag before reception
                # or more than the original spread between it and its first peer.
                a=key,c,2*min(p,max(0,h-delta[g]))
        nodes.append((e,2*(d+h),a))
    assert next(it,None) is None
    length=2*(max(v.end for v in items)-items[0].start)
    return length,nodes

def profile(nodes,on,p,style,step):
    # For each path class (announcements, helper writes) keep the largest
    # residual length. The dictionary width is bounded by 10 with 3 waves.
    paths=[{(0,0):0}];summary={(0,0):0}
    for edges,cost,t in nodes:
        local=helped=0
        if t and t[0] in on:
            name,c,lim=t
            u,j=edge(c,N[name],p,style)
            local=1;helped=int(u!=0)
            cost-=min(lim,step*(c-j))
        dest={}
        for a in edges:
            for (i,k),h in paths[a].items():
                key=i+local,k+helped
                assert key[0]<=len(on)
                val=h+cost
                if val>dest.get(key,-1):dest[key]=val
        paths.append(dest)
        for key,x in dest.items():
            if x>summary.get(key,-1):summary[key]=x
    return summary

def eval_at(terms,x,y):
    assert x>=0 and y>=0
    return max(v+i*x+j*y for (i,j),v in terms.items())

def run_model(pack,on,p,style,step):
    fits=[(t,profile(v,on,p,style,step)) for t,v in pack]
    gain=lambda x,y:sum(t-eval_at(d,x,y) for t,d in fits)
    assert all(gain(a,b)>=gain(a+1,b+1) for a,b in [(0,0),(5,25)])
    def budget(y,target):
        # Largest common local extra delay under the selected remote surcharge.
        if gain(0,y)<target:return -1
        lo=0;hi=5001
        assert gain(hi,y)<target
        while lo+1<hi:
            mid=(lo+hi)//2
            if gain(mid,y)>=target:lo=mid
            else:hi=mid
        assert gain(lo,y)>=target>gain(lo+1,y)
        return 10*lo
    x,y=gain(0,0),gain(10,20)
    return dict(targets=on,participants=p,division=style,assumed_ns=step*10,free=x/100,
        mild=y/100,medium=gain(20,40)/100,heavy=gain(40,80)/100,
        flat0=budget(0,0),flat35=budget(0,3500),
        remote0=budget(40,0),remote35=budget(40,3500))

def test():
    from random import Random
    for p in (1,2,3):
        for shape in ('runs','round'):
            for n in [24,72]:
                assert sorted(edge(i,n,p,shape)for i in range(n))==[(i,k)for i in range(p)for k in range(n//p)]
    rng=Random(101);checks=0
    for _ in range(64):
        pack=[]
        for i in range(15):
            pred=tuple(rng.sample(range(i+1),rng.randint(1,min(i+1,4))))
            z=('QMO'[i//5],rng.randrange(24),rng.randrange(76))if i%5==0 else None
            d=rng.randrange(80,200)
            pack.append((pred,d,z))
        for p in [2,3]:
            for style in ['runs','round']:
                for on in ['Q','M','QO','QMO']:
                    d=profile(pack,on,p,style,17)
                    for x,y in ((0,0),(21,0),(0,22),(63,25)):
                        span=[0]
                        for e,h,t in pack:
                            value=max(span[j]for j in e)+h
                            if t and t[0] in on:
                                a,c,m=t
                                k,j=edge(c,N[a],p,style)
                                value+=x+(k!=0)*y-min(m,(c-j)*17)
                            span.append(value)
                        assert max(span)==eval_at(d,x,y)
                        checks+=1
    print('Parallel handoff envelope checks',checks)

def run():
    test()
    if '--selftest' in sys.argv:return
    tt=definition.load()['ZTP',0]['tasks']
    per=[];a_rows=[]
    for tag in (HISTORY if '--history'in sys.argv else HISTORY+MORE):
        for _,arm,d in ct.records(RAW,tag):
            if arm[:-1] not in ('ZKA2','ZKO','ZFD3'):continue
            f=probe.flags(arm)
            assert not f['SPLIT'] and not f['CUT']
            q=tracefile(d)
            assert q['metadata']['clock_freq_hz']==50000000 and q['chip_swimlane_level']>=2
            idx=stages.decode(q,f);extra=dict(tag=tag,arm=arm,level=q['chip_swimlane_level'])
            delta={(c,j):s for c,_,j,b,e,s,_ in q['aicore_tasks']}
            group=defaultdict(list)
            for w in idx.values():group[w.layer].append(w)
            pack=[layout(group[g],tt,delta,per,dict(**extra,layer=g))for g in range(40)]
            assert all(eval_at(profile(v,'QMO',1,'runs',17),0,0)==t for t,v in pack)
            for p in (2,3):
                for style in ('runs','round'):
                    for on in ('Q','O','M','QO','QMO'):
                        for step in ([12,17,22] if on in ['QO','QMO'] else [17]):
                            a_rows.append(dict(**extra,**run_model(pack,on,p,style,step)))
    write('striped_fronts',per)
    write('striped_summary',summarize(per,['tag','arm','level','wave'],
           'pre unique admitted slope_ns begin spread late median_post'.split()))
    write('striped_budget',a_rows)
    print('Conditional uptake',len(per),'observations,',len(a_rows),'models')
if __name__=='__main__':run()
