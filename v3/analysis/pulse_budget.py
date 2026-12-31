"""Max-plus price of removing a fraction of the first-wave start skew.
Each shell is replayed using the observed per-slot order and fixed service times.
No estimator of changed service or of MMIO latency.
"""
from common import *
import stages,probe,definition
IDS={4:1,37:2,9:4}
GROUP={1:'Q',2:'O',4:'M',3:'QO',7:'QOM'}
def ancestry(graph):
    reach=[set()for x in graph]
    for i,r in enumerate(graph):
        assert r['i']==i
        for u in r['fanin']:
            assert u<i
            if graph[u]['need']:reach[i].add(u)
            else:reach[i].update(reach[u])
    assert reach[4]=={3} and reach[9]=={1,2,4,6,7,8} and reach[37]=={9}
    return reach

def model(graph,reach,work,key,out):
    grouped=defaultdict(list)
    for x in work:grouped[x.t].append(x)
    heads={};times={};cap={};vis={}
    for i,t in enumerate(graph):
        assert len(grouped[i])==t['need']
        if t['need']:times[i]=max(x.end for x in grouped[i])
    for t in IDS:
        items=grouped[t]
        ready=[z for i in reach[t]for z in grouped[i]]
        pred=max(z.end for z in ready)
        stamp=max(z.finished for z in ready)
        first={}
        for x in items:
            if x.c not in first or x.start<first[x.c].start:first[x.c]=x
        n=72 if t==9 else 24
        allslots=len(first)==n
        b=min(x.start for x in items)
        assert b>=pred and set(first)<=set(range(n))
        early=sum(x.posted<stamp for x in first.values())
        cap[t]=allslots
        vis[t]=early==n
        for c,x in first.items():
            heads[c,x.j]=(t,x.start-b)
        if out is not None:
            out.append(dict(**key,step=GROUP[IDS[t]],first=len(first),expected=n,prior=early,complete=int(allslots),
                post_margin=(stamp-max(x.posted for x in first.values()))/50,ready=(b-pred)/50,
                skew=(max(x.start for x in first.values())-b)/50,tail=(times[t]-pred)/50))
    # Each node references its previous command on that slot and a set of
    # task joins. Task joins are max over all observed blocks of a producer.
    # The optional elapsed fee occurs at most once per selected task per path.
    origin=min(x.start for x in work)
    plan=[];seen=Counter();previous={};last={}
    for x in sorted(work,key=lambda x:x.start):
        node=x.c,x.j
        prior=previous.get(x.c)
        js=reach[x.t]
        assert all(seen[y]==graph[y]['need']for y in js)
        effective=max([times[y]for y in js]+[origin if prior is None else last[x.c]])
        lag=x.start-effective
        assert lag>=0
        t,skew=heads.get(node,(0,0))
        bit=IDS[t] if t and cap[t] else 0
        plan.append((x.t,prior,js,x.end-effective,lag,skew,bit,vis.get(t,False)))
        previous[x.c]=len(plan)-1;last[x.c]=x.end;seen[x.t]+=1
    return max(times.values())-origin,plan

def affine(plan,bits,ways,strict):
    # Dict {slope: largest intercept}. Keep integer ticks and floor the saving.
    frontier=defaultdict(dict);done=[];finish={}
    for t,prev,js,base,gap,skew,k,ok in plan:
        toggle=int(bool(k&bits) and (not strict or ok))
        save=(skew*(ways-1)//ways if ways else skew)
        price=base-toggle*min(gap,save)
        anchors=({0:0} if prev is None else done[prev]).copy()
        for y in js:
            for h,d in frontier[y].items():
                if d>anchors.get(h,-1):anchors[h]=d
        v={h+toggle:d+price for h,d in anchors.items()}
        done.append(v)
        z=frontier[t]
        for h,d in v.items():
            if d>z.get(h,-1):z[h]=d
            if d>finish.get(h,-1):finish[h]=d
    assert max(finish)<=3 and min(finish)>=0
    return finish

def value(cost,t):return max(n*t+b for n,b in cost.items())
def last_fee(baseline,cost,target):
    def feasible(t):return baseline-sum(value(c,t)for c in cost)>=target
    if not feasible(0):return None
    if not any(max(c)>0 for c in cost):return 'all'
    lo=0;hi=baseline+1
    assert not feasible(hi)
    while hi-lo>1:
        m=(lo+hi)//2
        if feasible(m):lo=m
        else:hi=m
    assert feasible(lo) and not feasible(lo+1)
    return lo/50

def test():
    # Branch with constant time 19 and an alternative containing two fees.
    seq=[(4,None,[],7,6,6,1,True),(9,0,[],14,4,5,4,True),(3,None,[],19,0,0,0,False)]
    a=affine(seq,5,0,False)
    assert a=={1:1,2:11,0:19}
    assert last_fee(21,[a],0)==.1 and last_fee(21,[a],2)==.08
    assert last_fee(21,[a],3) is None
    assert last_fee(21,[{0:19}],2)=='all'
    assert value(affine(seq,5,1,True),0)==21

def run():
    test()
    if '--selftest' in sys.argv:return
    graph=definition.load()['ZP0',0]['tasks'];assert len(graph)==277
    reach=ancestry(graph)
    data=[];buckets=[];regions=[]
    for tag in ('i2fp2','i2fp3'):
        for _,a,p in ct.records(RAW,tag):
            if a[:-1]!='ZFD3':continue
            by=defaultdict(list);key=dict(tag=tag,arm=a)
            for x in stages.decode(tracefile(p),probe.flags(a)).values():by[x.g].append(x)
            assert sorted(by)==list(range(6,46))
            layers=[];observed=0;last=0
            for g,w in sorted(by.items()):
                assert min(v.start for v in w)>=last
                last=max(v.end for v in w)
                d,plan=model(graph,reach,w,dict(**key,g=g),data)
                assert value(affine(plan,0,0,False),0)==d
                observed+=d;layers.append(plan)
            for mask,label in GROUP.items():
                for ways,strict in [(3,True),(3,False),(0,False)]:
                    fees=[]
                    for i,pl in enumerate(layers):
                        cost=affine(pl,mask,ways,strict);fees.append(cost)
                        regions.append(dict(**key,g=i+6,step=label,ways=ways,strict=int(strict),
                            **{'c'+str(k):cost.get(k,'')for k in range(4)}))
                    gain=[(observed-sum(value(cost,t)for cost in fees))/50 for t in (0,25,50,75)]
                    assert 0<=gain[0] and gain==sorted(gain,reverse=True)
                    buckets.append(dict(**key,step=label,ways=ways,strict=int(strict),
                        zero=gain[0],half=gain[1],one=gain[2],onehalf=gain[3],
                        break_even=last_fee(observed,fees,0),screen=last_fee(observed,fees,1750)))
    assert len(data)==480 and len(buckets)==60 and len(regions)==2400
    write('pulse_heads',data)
    write('pulse_price',buckets)
    write('pulse_intercepts',regions)
    write('pulse_window',summarize(data,['tag','arm','step'],['first','prior','complete','post_margin','ready','skew','tail']))
    print('Conditional doorbell price',len(data),'first waves,',len(regions),'layer envelopes')

if __name__=='__main__':run()
