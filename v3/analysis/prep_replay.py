"""Which late slices could matter on the recorded AI Core critical path?
Use AI CPU times only for classification. Do not subtract any times across domains.
"""
from common import *
import probe,physical,stages,frontier,definition

def deps(tt):
    p=[];items=[]
    for i,t in enumerate(tt):
        assert i==t['i'] and all(j<i for j in t['fanin'])
        # A dummy has no measured command. Forward its direct active parents.
        via=set(u for j in t['fanin'] for u in items[j])
        p.append(sorted(via))
        items.append([i] if t['need'] else sorted(via))
    return p

def colors(q,units,tasks):
    board=physical.scheduler(q,None)
    periods=defaultdict(list)
    for s in q['scheduler_records']['streams']:
        for r in s['records']:
            if r['kind']=='graph_prepare':
                periods[r['task_id']].append((r['start_cycles'],r['end_cycles'],r['tasks_processed']))
    if not periods:return
    assert sorted(periods)==sorted(tasks)
    anchor=min([r[0] for r in board.values()]+[r[0] for seq in periods.values() for r in seq])
    flags={}
    for g,tt in tasks.items():
        seq=sorted(periods[g])
        assert all(a[0]<b[0] for a,b in zip(seq,seq[1:]))
        active=[(b,e) for b,e,k in seq for j in range(k)]
        assert len(active)==len(tt)
        completion=[]
        by=groups([dict(t=v.t,v=v) for v in units[g]],['t'])
        for i,x in enumerate(tt):
            b,e=active[i]
            gate=max([anchor]+[completion[j] for j in x['fanin']])
            jobs=[r['v'] for r in by.get((i,),[])]
            assert len(jobs)==x['need']
            completion.append(max([gate]+[v.finished for v in jobs]))
            for v in jobs:
                j=board[v.c,v.j-1][1] if v.j>1 else anchor
                ready=max(j,gate)
                assert b<=v.posted and b<=e
                # A strictly positive start exposure can be certain, a positive
                # end exposure can only be possible. Both require an actual post after the anchor.
                sure=b>ready
                maybe=min(e,v.posted)>ready
                assert not sure or maybe
                flags[v.c,v.j]=1 if sure else 2 if maybe else 3
        anchor=max(completion)
    return flags

def shell(when,order,parents,flags):
    assert order==sorted(order,key=lambda v:v.start)
    n=len(parents)
    # One zero-cost source at the prior barrier. Columns restore all gaps,
    # erase two nested sets of gaps, then erase every removable gap.
    finish=[[when]*4 for _ in range(n)]
    last=[[when]*4 for _ in range(72)]
    earlier=[when]*72
    occupied=Counter()
    gang=[v for v in order if v.kind=='Mix']
    if gang:
        assert len(gang)==72 and {v.c for v in gang}==set(range(72))
        assert sorted(v.kind for v in order[:72])==['Mix']*72
        assert all(v.t==0 and not parents[0] for v in gang)
        labels=[flags[v.c,v.j] for v in gang]
        # Never compress the observed within-cohort skew. A "sure" cohort
        # requires all its lanes to be late. The wider set needs at least one.
        cat=1 if max(labels)==1 else 2 if min(labels)<3 else 3
        origin=gang[0].start
        cost=origin-when
        assert cost>=0
        occupied['open'+str(cat)]+=cost
    for u in order:
        dep=parents[u.t]
        assert u.start>=earlier[u.c] and all(finish[k][0]<=u.start for k in dep)
        earlier[u.c]=u.end
        gates=[max([last[u.c][m]]+[finish[k][m] for k in dep]) for m in range(4)]
        lag=u.start-gates[0]
        assert lag>=0
        if u.kind=='Mix':
            assert gates[0]==when and lag==cost+u.start-origin
            level=cat;free=cost
        else:
            level=flags[u.c,u.j];free=lag
            occupied['idle'+str(level)]+=lag
        occupied['cells'+str(level)]+=1
        for m in range(4):
            end=gates[m]+lag-(free if level<=m else 0)+(u.end-u.start)
            last[u.c][m]=end
            finish[u.t][m]=max(finish[u.t][m],end)
            if m==0:assert end==u.end
            else:assert end<=last[u.c][m-1]
    times=[max(p[k] for p in last) for k in range(4)]
    actual=max(v.end for v in order)
    assert times[0]==actual and times==sorted(times,reverse=True)
    for k in (1,2,3):
        assert actual-times[k]<=sum(occupied[t+str(i)] for t in ['open','idle'] for i in range(1,k+1))
    return times,occupied

def calculate(tag,a,q,f,graphs,out):
    units=defaultdict(list)
    for t in stages.decode(q,f).values():units[t.g].append(t)
    tasks={g:graphs[frontier.schema(a,f,graphs,g)]['tasks'] for g in range(6,47)}
    flags=colors(q,units,tasks)
    if flags is None:
        assert f['PREP']>=3 and f['DIAG']!=7
        return
    assert len(flags)==19200
    path={n:deps(tasks[n]) for n in (6,7,46)}
    for i in range(8,46):assert tasks[i] is tasks[7]
    begin=before=min(v.start for v in units[6])
    amount=Counter()
    for g in tasks:
        ts,raw=shell(before,sorted(units[g],key=lambda r:r.start),path.get(g,path[7]),flags)
        item=dict(span=ts[0]-before,definite_model=ts[0]-ts[1],possible_model=ts[0]-ts[2],
                  all_model=ts[0]-ts[3])
        for k in (1,2,3):
            item['idle'+str(k)]=raw['idle'+str(k)]
            item['open'+str(k)]=raw['open'+str(k)]
        amount.update(item)
        if g<=7:amount['first2']+=item['possible_model']
        out['graph'].append(dict(tag=tag,arm=a,g=g,**{k:v/50 for k,v in item.items()}))
        before=ts[0]
    assert amount['span']==before-begin and amount['possible_model']>=amount['first2']
    amount['more']=amount['possible_model']-amount['first2']
    out['total'].append(dict(tag=tag,arm=a,**{k:v/50 for k,v in amount.items()}))

def test():
    def check(items,edges,levels):
        jobs=[stages.Work(6,i,c,j,b,e,0,0,'Q',6,0,0,0) for i,c,j,b,e in items]
        return shell(0,jobs,edges,dict(zip(((v.c,v.j) for v in jobs),levels)))[0]
    # A parallel mandatory branch absorbs the improvement completely.
    assert check([(0,0,1,0,10),(1,1,1,6,7),(2,0,2,13,15)],[[],[],[0,1]],[3,1,3])==[15,15,15,12]
    assert check([(0,0,1,1,5),(1,0,2,7,10),(2,1,1,14,20)],[[],[],[1]],[1,2,3])==[20,19,17,13]
    # Group spread is conserved under all scenarios.
    group=[stages.Work(7,0,i,1,21+i,110+i,0,0,'Mix',11,0,0,0) for i in range(72)]
    assert shell(8,group,[[]],{(i,1):1 if i<24 else 3 for i in range(72)})[0]==[181,181,168,168]

def run(tags=None):
    test()
    if '--selftest' in sys.argv:return
    out=defaultdict(list)
    graphs=definition.load(bool(tags))
    if not tags:
        tags=[j['tag'] for j in json.loads((ROOT/'logs/queue.json').read_bytes())
              if j.get('status')=='completed (exit=0)' and ' V3 trace3 ' in j['lex']]
    for tag in tags:
        for _,a,p in ct.records(RAW,tag):
            f=probe.flags(a)
            if f.get('CUT')!=5:continue
            calculate(tag,a,tracefile(p),f,graphs,out)
    for k,v in out.items():write('prep_replay_'+k,v)
    print('Fixed order envelopes',len(out['total']))
if __name__=='__main__':run(sys.argv[1:] or None)
