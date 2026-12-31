"""Which single-resolver queues can actually hold up a consumer?

Keep P batches anonymous. Physical commands give release intervals, and
not-yet-eligible successors give deadlines. Match a layer into its own
superset of service slots. Bounds are tight for this interval relaxation
only, not for program time, nor for a change of scheduler.
"""
from common import *
from bisect import bisect_left,bisect_right
import heapq
import physical,probe,definition

def edf(ranges,order,frozens=frozenset(),cut=0):
    n=len(ranges)
    pending=[];assigned=[-1]*n;p=0
    for k in range(n):
        while p<n and ranges[order[p]][0]<=k:
            i=order[p];p+=1
            last=ranges[i][1]
            heapq.heappush(pending,(min(last,cut) if i in frozens else last,i))
        if not pending:return
        r,i=heapq.heappop(pending)
        if r<k:return
        assigned[i]=k
    return assigned

class Relax:
    def __init__(self,intervals,n):
        self.real=len(intervals)
        assert self.real<=n<=500
        self.r=list(intervals)+[(0,n-1)]*(n-self.real)
        assert all(0<=l<=r<n for l,r in self.r)
        self.order=sorted(range(n),key=lambda i:self.r[i][0])
        self.pos=edf(self.r,self.order)
        assert self.pos is not None
        arc=[None]*n
        for i,(l,r) in enumerate(self.r):arc[self.pos[i]]=range(l,r+1)
        # Contract each matched edge and find all alternating cycles.
        stack=[];tic=[-1]*n;low=[-1]*n;node=[-1]*n
        count=0
        def visit(v):
            nonlocal count
            low[v]=tic[v]=count;count+=1
            stack.append(v)
            for w in arc[v]:
                if tic[w]<0:
                    visit(w)
                    if low[v]>low[w]:low[v]=low[w]
                elif node[w]==-1 and low[v]>tic[w]:low[v]=tic[w]
            if low[v]==tic[v]:
                while True:
                    w=stack.pop();node[w]=v
                    if w==v:break
        for v in range(n):
            if tic[v]<0:visit(v)
        assert not stack
        self.legal=[[w for w in arc[p] if node[w]==node[p]]for p in self.pos[:self.real]]
        assert all(self.legal)
    def bounds(self,subset):
        js=frozenset(subset)
        assert js and 0<=min(js)<=max(js)<self.real
        lo=-1
        for t in sorted(self.legal[i][0]for i in js):lo=max(lo+1,t)
        hi=max(self.pos[i] for i in js)
        outer=max(self.legal[i][-1] for i in js)
        assert lo<=hi<=outer
        while lo<hi:
            mid=(lo+hi)//2
            if edf(self.r,self.order,js,mid) is None:lo=mid+1
            else:hi=mid
        return lo,outer

def test():
    import itertools,random
    rng=random.Random(63)
    nsets=0;nprob=0
    for n in range(1,8):
        trials=itertools.product([(i,j) for i in range(n) for j in range(i,n)],repeat=n) if n<=3 else (
            [(rng.randint(0,k),rng.randrange(k,n)) for k in rng.sample(range(n),rng.randint(1,n))]for _ in range(40))
        perms=list(itertools.permutations(range(n)))
        for r in trials:
            m=len(r)
            legal=[z for z in perms if all(l<=z[i]<=b for i,(l,b) in enumerate(r))]
            if not legal:
                assert edf(r,sorted(range(n),key=r.__getitem__)) is None
                continue
            solver=Relax(r,n)
            assert all(set(x)=={z[i]for z in legal}for i,x in enumerate(solver.legal))
            for cut in range(1,1<<m):
                sub=[i for i in range(m) if (cut>>i)&1]
                peak=[max(z[i]for i in sub)for z in legal]
                assert (min(peak),max(peak))==solver.bounds(sub)
                nsets+=1
            nprob+=1
    print('Interval match test',nprob,'feasible instances,',nsets,'subsets')

def dag(tasks):
    ids=[x['i'] for x in tasks if x['need']]
    assert len(ids)==265 and ids[-1]==276
    succ=defaultdict(list);pred={};anc={};desc={}
    for i,t in enumerate(tasks):
        assert i==t['i']
        pred[i]=set()
        for j in t['fanin']:
            assert 0<=j<i
            pred[i].update([j] if tasks[j]['need'] else pred[j])
        if t['need']:
            for j in pred[i]:succ[j].append(i)
            anc[i]=pred[i].union(*(anc[j]for j in pred[i]))
    for i in ids[::-1]:
        desc[i]=set(succ[i]).union(*(desc[j]for j in succ[i]))
        assert i==ids[-1] or desc[i]
    assert len(anc[276])==264
    return ids,pred,succ,anc,desc

def record(tag,arm,q,tasks,graph,out,weak=False):
    flags=probe.flags(arm)
    assert flags['SPLIT']==0 and flags['CUT']==0
    assert q['chip_swimlane_level']==3 and q['metadata']['clock_freq_hz']==50000000
    by=q['metadata']['core_to_thread']
    phases={};times=defaultdict(set);service=[];resolvers=set()
    for s in q['scheduler_records']['streams']:
        t=s['scheduler_id']
        assert not s['capture']['truncated'] and not s['capture']['dropped']
        phases[t]=[(e['start_cycles'],e['end_cycles'])for e in s['records']if e['kind']=='complete']
        for e in s['records']:
            if e['kind']=='resolve_standalone':
                service.append((e['start_cycles'],e['end_cycles'],e['tasks_processed']))
                resolvers.add(t)
    dummy=[(r['start_cycles'],r['end_cycles']) for s in q['scheduler_records']['streams'] if s['scheduler_id'] in resolvers
        for r in s['records'] if r['kind']=='dummy']
    chunks={(r['start_cycles'],r['end_cycles']):r['tasks_processed']for s in q['scheduler_records']['streams']
         if s['scheduler_id'] in resolvers for r in s['records'] if r['kind']=='dummy'}
    assert len(chunks)==len(dummy) and sum(chunks.values())==481
    assert physical.union(dummy+[(a,b) for a,b,n in service])==physical.counts(dummy+[(a,b) for a,b,n in service])
    assert len(resolvers)==1 and all(x[1]<=y[0]for x,y in zip(service,service[1:]))
    b=[u for u,v,n in service for _ in range(n)]
    e=[v for u,v,n in service for _ in range(n)]
    posts=physical.scheduler(q,None)
    allslots=defaultdict(lambda:defaultdict(list))
    total=set()
    for c,k,j,_,_,*_ in q['aicore_tasks']:
        thread=by[c];d,u=posts[c,j]
        times[thread].add(u);total.add(k)
        if k>>62==1:
            g=((k>>32)&0x3fffffff)-6
            allslots[g][k&0xffffffff].append((thread,d,u))
    assert len(total)==len(b)==10604 and sorted(allslots)==list(range(40))
    latest={}
    for t,events in times.items():
        stamps=sorted(events)
        for u,v in zip(stamps,stamps[1:]+[e[-1]+10**12]):
            i=bisect_right(phases[t],(u,10**30))-1
            assert i>=0 and u<=phases[t][i][1]
            latest[t,u]=min(phases[t][i][1],v)
    ids,pred,succ,anc,desc=graph
    cut=-10**30
    for g,items in sorted(allslots.items()):
        assert sorted(items)==ids and all(len(w)==tasks[i]['need'] for i,w in items.items())
        a={i:max(u for t,d,u in w) for i,w in items.items()}
        resident=[(u,v) for u,v in dummy if cut<u and v<a[276]]
        assert sum(chunks[q]for q in resident)==12+(g==0)
        assert all(not(u<=a[276]<=v) and not(u<=cut<=v)for u,v in dummy)
        cut=a[276]
        tail=max(min(u for i in (2,5,6) for _,_,u in items[i]),min(u for i in range(11,37)for _,_,u in items[i]))
        asserted=[(u,v) for u,v in resident if g and u>tail]
        assert sum(chunks[q]for q in asserted)<=10
        z={i:max(latest[t,u]for t,d,u in w)for i,w in items.items()}
        # Only non-candidates use the dispatch timestamp as a deadline.
        # Others may stage early, so rely on their first observed FIN instead.
        signal={i:min((u if weak or tasks[i]['flags']&1 else d)for t,d,u in w) for i,w in items.items()}
        next_fin=min(u for w in allslots[g+1].values()for t,d,u in w) if g<39 else e[-1]
        start=bisect_left(e,min(a.values()))
        end=bisect_right(b,next_fin)
        n=end-start
        assert n>=len(ids)
        left={};right={};cutoff={}
        for i in ids:
            left[i]=max(bisect_left(e,a[i])-start,len(anc[i]),max((left[j]+1 for j in pred[i]),default=0))
        for i in ids[::-1]:
            cutoff[i]=min((signal[j]for j in succ[i]),default=next_fin)
            right[i]=min(bisect_right(b,cutoff[i])-1-start,n-1-len(desc[i]),
                min((right[j]-1 for j in succ[i]),default=n-1))
        bounds=[(left[i],right[i])for i in ids]
        match=Relax(bounds,n)
        idx={i:p for p,i in enumerate(ids)}
        key=dict(tag=tag,arm=arm,layer=g)
        out['slots'].append(dict(**key,tasks=len(ids),slots=n,slack=n-len(ids),
            edges=sum(v-u+1 for u,v in bounds),allowed=sum(map(len,match.legal)),
            unique=sum(len(q)==1 for q in match.legal)))
        cuts=[('Mix',9),('O0',38),('O1',39),('O2',40),('Oall',43),('Down',276)]
        cuts.extend(('GU'+str(i),174+i)for i in range(17))
        intervals=[]
        floor=min(a.values())
        for family,consumer in cuts:
            group=pred[consumer]
            latest_sample=max(a[i] for i in group)
            hand=max(z[i] for i in group)
            lo,hi=match.bounds(idx[i]for i in group)
            lb=max(latest_sample,b[start+lo])
            ub=min(signal[consumer],max(min(e[start+match.legal[idx[i]][-1]],cutoff[i]) for i in group))
            assert lb<=ub<=signal[consumer] and ub<=e[start+hi]
            pos=max(0,lb-hand)
            entries=sorted(a[i]for i in group)
            rank=-1
            for stamp in entries:rank=max(rank+1,bisect_left(e,stamp))
            assert rank<=start+lo
            simple=max(0,b[rank]-hand)
            assert simple<=pos
            busy=0
            if pos:
                for t in range(start,lo+start+1):
                    if t>start and (b[t-1],e[t-1])==(b[t],e[t]):continue
                    busy+=max(0,min(e[t],lb)-max(b[t],hand))
            dwork=sum(max(0,min(v,lb)-max(u,hand))for u,v in dummy) if pos else 0
            assert busy+dwork<=pos
            if pos and family in ('O0','O1','O2','Oall'):intervals.append((hand,lb))
            out['gates'].append(dict(**key,j=consumer,kind=family,fanin=len(group),
                rank_width=hi-lo,naive=simple/50,pending=pos/50,occupied=busy/50,dummy=dwork/50,gap=(pos-busy-dwork)/50,
                late_low=(lb-latest_sample)/50,late_high=(ub-latest_sample)/50,
                horizon=(signal[consumer]-latest_sample)/50,
                last_single=int(any(a[i]==latest_sample and tasks[i]['need']==1 for i in group)),
                hand_lag=(hand-latest_sample)/50,positive=int(pos>0),
                hand_tick=hand-floor,earliest_tick=lb-floor))
        width=physical.union(intervals)
        def span(work):
            return physical.union([(max(u,x),min(v,y)) for x,y in intervals for u,v in work if max(u,x)<min(v,y)])
        ds=span(dummy);ps=span([(u,v) for u,v,m in service if u<next_fin and v>=floor])
        assert ds+ps<=width
        cert=span(asserted)
        assert cert<=ds
        out['cover'].append(dict(**key,gu_only=cert/50,gu_known=sum(chunks[q]for q in asserted),pending=width/50,occupied=ps/50,dummy=ds/50,gap=(width-ds-ps)/50))

def main():
    test()
    if '--selftest' in sys.argv:return
    tags='kgp3 kwp3 kopxp3 i1gp3 i1hp3'.split()
    if '--history' not in sys.argv:tags+=['i2kp3','i2fp3','i2ep3']
    out=defaultdict(list);alt=defaultdict(list)
    tasks=definition.load()['ZTP',0]['tasks']
    graph=dag(tasks)
    for tag in tags:
        for _,a,d in ct.records(RAW,tag):
            if a[:-1] not in {'ZKA2','ZKO','ZFD1','ZFD2','ZFD3','ZQE','ZKM','ZKMO'}:continue
            try:
                q=tracefile(d)
                record(tag,a,q,tasks,graph,out)
                record(tag,a,q,tasks,graph,alt,True)
            except Exception as ex:raise ValueError(tag,a) from ex
    assert all(len(out[k])==len(alt[k]) for k in ('gates','cover'))
    for u,v in zip(out['gates'],alt['gates']):
        assert (u['tag'],u['arm'],u['layer'],u['j'])==(v['tag'],v['arm'],v['layer'],v['j'])
        assert v['late_low']<=u['late_low']<=u['late_high']<=v['late_high']
        assert v['pending']<=u['pending']
    for u,v in zip(out['cover'],alt['cover']):
        for k in 'pending occupied dummy gap'.split():
            assert v[k]<=u[k]
            u['fin_'+k]=v[k]
    out['union']=summarize(out['cover'],['tag','arm'],fields='pending occupied dummy gap gu_only gu_known fin_pending fin_occupied fin_dummy fin_gap'.split(),fn=sum)
    totals=summarize(out['gates'],['tag','arm','kind'],fields='naive pending occupied dummy gap late_low late_high horizon last_single hand_lag positive'.split(),fn=sum)
    out['totals']=totals
    for k,v in out.items():write('resolution_'+k,v)
    print('Single-consumer gate intervals',len(out['slots']),'layers,',len(out['gates']),'joins')

if __name__=='__main__':main()
