"""Replay task classes from graph-local ids. Device and scheduler clock algebra is local.
A single AI Core command is keyed by (physical worker, command ordinal).
Repeated blocks under one task id have no unambiguous logical block identity.
"""
from common import *
import physical,probe,bisect
from typing import NamedTuple
from design_costs import slots
class Work(NamedTuple):
    g:int
    t:int
    c:int
    j:int
    start:int
    end:int
    posted:int
    finished:int
    kind:str
    kernel:int
    layer:int
    row:int
    col:int
    def duration(self):return (self.end-self.start)/50

def name(f,g,t,c):
    u=f.get('SPLIT',0)
    cut=f.get('CUT',0)
    shifted=cut>=2
    l=g-6-int(shifted)
    if not u:
        if t in (4,7,8):return ('Q','K','V')[(4,7,8).index(t)],t+2,l,-1,-1
        if 11<=t<=37:return 'O',13+(t==37),l,-1,-1
        if 44<=t<64:
            r=(t-44)//4
            assert t%4 in (2,3)
            return 'GU',21+2*r+t%2,l,r,-1
        if 64<=t<174:
            r=(t-64)%10//2
            return 'GU',31+t%2,l,r,2*(6+(t-64)//10)+t%2
        if 191<=t<276:return 'Down',34,l,5+(t-191)%17,(t-191)//17
        mix=9;cast=38;silu=174;dcr=276
    else:
        begin=shifted and g==6
        steady=shifted and 7<=g<=45
        mix=0 if shifted else 8 if cut==0 else 20
        out=mix+1+2*steady
        cast=out+5;gu=cast+6;silu=gu+170;down=silu+17;dcr=down+85
        start=294 if steady else 5
        bands=5 if (not begin and cut) else 1
        if (not shifted or g<=45) and start<=t<start+3*bands:
            idx=(t-start)//bands
            return 'QKV'[idx],(6,9,10)[idx],l+int(shifted),-1,(t-start)%bands
        if begin:return 'control',-1,0,-1,-1
        if out<=t<cast:return 'O',14,l,-1,t-out
        if gu<=t<silu:return 'GU',31+(t-gu)%2,l,(t-gu)//34,(t-gu)%34
        if down<=t<dcr:return 'Down',34,l,5+(t-down)//5,(t-down)%5
    if t==mix:return 'Mix',11+(c>=24),l,-1,-1
    if cast<=t<cast+5:return 'Cast',15+t-cast,l,-1,t-cast
    if t==cast+5:return 'join',20,l,-1,0
    if silu<=t<silu+17:return 'SiLU',33,l,-1,t-silu
    if dcr<=t<dcr+(5 if cut else 1):return 'Exit',35,l,-1,t-dcr if cut else -1
    return 'control',-1,l,-1,-1

def decode(q,f):
    posts=physical.scheduler(q,None) if q['chip_swimlane_level']>=2 else {}
    allslots={}
    for c,g,t,j,b,e in slots(q):
        tag=name(f,g,t,c)
        w=Work(g,t,c,j,b,e,*posts.get((c,j),(0,0)),*tag)
        assert (c,j) not in allslots and 0<=w.layer<40
        allslots[c,j]=w
    expected={'Q':50,'K':10,'V':10,'O':50,'GU':170,'Down':85,'Cast':5,'SiLU':17,'Exit':5,'join':1,'Mix':72}
    count=Counter((x.layer,x.kind) for x in allslots.values())
    for l in range(40):
        assert all(count[l,k]==n for k,n in expected.items()),(f,l,{k:count[l,k] for k in expected})
    assert len(q['aicore_tasks'])==19208
    for w in allslots.values():
        if w.c<24:assert w.kind in {'Q','K','V','O','GU','Down','Mix'},w
        else:assert w.kind not in {'Q','K','V','O','GU','Down'},w
    return allslots

def intervals(q,index,key,out):
    # Matched logical layer statistics, including layers 0 and 39.
    group=defaultdict(list)
    units=defaultdict(list)
    for x in index.values():
        group[x.layer,x.kind].append(x)
        if x.kernel>=0:units[x.kernel].append(x)
    for k,values in sorted(units.items()):
        spans=[x.duration() for x in values]
        out['units'].append(dict(**key,kernel=k,kind=values[0].kind,n=len(values),mean=mean(spans),mid=median(spans),
                            maximum=max(spans),p95=quantile(spans),service=sum(spans),equiv=sum(spans)/(24 if values[0].c<24 else 48)))
    for l in range(40):
        row=dict(**key,layer=l)
        wave=group[l,'Mix']
        origin=min(x.start for x in wave)
        start=min(x.posted for x in wave)
        k0=min(x.start for k in 'QKV' for x in group[l,k])
        qfin=max(x.end for k in 'QKV' for x in group[l,k])
        assert origin>=qfin
        # For sliced Q/K/V the logical consumer layer is one after the shell containing the weights.
        row.update(before=(origin-qfin)/50,projections=(qfin-k0)/50)
        if key['level']>=2:
            prev=max(x.finished for k in 'QKV' for x in group[l,k])
            row.update(headstart=(prev-start)/50,last_ahead=(prev-max(x.posted for x in wave))/50,
                       staged_early=sum(x.posted<prev for x in wave))
        for k in ('Q','K','V','O','GU','Down','Cast','SiLU','Exit','Mix'):
            xs=group[l,k]
            durations=[x.duration() for x in xs]
            order=sorted(x.end for x in xs)
            ordered=sorted(x.start for x in xs)
            for field,val in [('start',(ordered[0]-origin)/50),('postspan',(ordered[-1]-ordered[0])/50),
                         ('finish',(order[-1]-origin)/50),('first',(order[0]-origin)/50),
                         ('gap',(order[-1]-order[-2])/50),('avg',mean(durations)),('p95',quantile(durations)),
                         ('max',max(durations)),('sd',stddev(durations)),('load',sum(durations))]:
                row[k+'_'+field]=val
        if l<39:
            next_q=[x for k in 'QKV' for x in group[l+1,k]]
            last_exit=max(x.end for x in group[l,'Exit'])
            row['advance']=(last_exit-min(x.start for x in next_q))/50
            row['cross_slots']=sum(x.start<last_exit for x in next_q)
            row['next_period']=(min(x.start for x in group[l+1,'Mix'])-origin)/50
            row['from_exit_to_next']=(min(x.start for x in group[l+1,'Mix'])-last_exit)/50
        for k in ('Cast','SiLU','Down'):
            prof=group[l,k]
            m=5 if k!='SiLU' else 17
            last=[max(x.end for x in prof if x.col==j) for j in range(m)]
            winners=[j for j,v in enumerate(last) if v==max(last)]
            delta=(max(last)-sorted(last)[-2])/50
            width=(max(last)-min(last))/50
            out['columns'].append(dict(**key,layer=l,kind=k,finish=(max(last)-origin)/50,
                 argmax=' '.join(map(str,winners)),ties=len(winners),last_gap=delta,width=width,
                 head6=int(any(j<6 for j in winners)) if k=='SiLU' else '',
                 **{'slack_'+str(j):(max(last)-v)/50 for j,v in enumerate(last)}))
        out['layers'].append(row)
    # H(f). Preserve actual adjacency and separate previously posted work on the scheduler clock.
    a=defaultdict(list)
    for x in index.values():
        if x.kind in ('GU','Down') and x.layer<39:
            a[x.layer,x.c].append(x)
    assert len(a)==39*24
    flags=defaultdict(list)
    for (l,c),seq in a.items():
        seq.sort(key=lambda x:x.j)
        for x,y in zip(seq,seq[1:]):
            gap=(y.start-x.end)/50
            assert gap>=0 and x.c==y.c
            if x.j+1!=y.j:continue
            witness=int(y.posted<x.finished) if key['level']>=2 else -1
            flags[witness].append(gap)
    for witness,gaps in sorted(flags.items()):
        out['gaps'].append(dict(**key,witness=witness,n=len(gaps),min=min(gaps),p01=quantile(gaps,.01),
           p05=quantile(gaps,.05),p50=median(gaps),p95=quantile(gaps),max=max(gaps),
           **{'h_%02d'%int(f*100):sum(max(0,x-f) for x in gaps)/24 for f in (0,.5,.55,.6,.65,.7,.75,1)}))
def gate(q,index,key,out):
    if key['level']!=3:return
    # Commands outside inner shells (setup and output) are still charged.
    tids=q['metadata']['core_to_thread']
    by=defaultdict(list)
    posts=physical.scheduler(q,None)
    for c,k,j,b,e,*_ in q['aicore_tasks']:
        by[tids[c]].append((posts[c,j][0],c,j,k))
    matches=set()
    mx={w for w,v in index.items() if v.kind=='Mix'}
    for kind in ('early_dispatch','drain_publish'):
        selected=set()
        for stream in q['scheduler_records']['streams']:
            tid=stream['scheduler_id']
            seq=sorted(by[tid])
            if not seq:continue
            instants=[x[0] for x in seq]
            batches=set();words=set();tasks=set();n=win=0
            for rec in stream['records']:
                if rec['kind']!=kind:continue
                win+=1
                i=bisect.bisect_left(instants,rec['start_cycles'])
                j=bisect.bisect_right(instants,rec['end_cycles'])
                assert j-i==rec['tasks_processed'],(key,kind,tid,i,j,rec)
                for ts,c,ordinal,k in seq[i:j]:
                    n+=1
                    batches.add((ts,k));tasks.add(k);words.add((ts,k,c//64))
                    assert (c,ordinal) not in matches and (c,ordinal) not in selected
                    selected.add((c,ordinal))
            out['issue_threads'].append(dict(**key,thread=tid,kind=kind,windows=win,commands=n,
               tasks=len(tasks),batches=len(batches),words=len(words)))
        counts=Counter(index[m].kind if m in index else 'outer' for m in selected)
        if kind=='drain_publish':assert selected==mx
        else:assert not selected&mx
        matches|=selected
        out['issue'].append(dict(**key,kind=kind,n=len(selected),tasks=len(set((index[m].g,index[m].t)
              for m in selected if m in index)),**dict(counts)))
    return matches

def outer(q,flags,key,out):
    # Header-only tasks 0,2,5 are not core commands. Task one runs the
    # paged attention tiler once; its outputs feed all forty MIX cohorts.
    final=47 if flags.get('CUT',0)>=2 else 46
    mapping={1:0,3:1,4:2,final:36}
    extra=defaultdict(list)
    for c,k,j,b,e,*_ in q['aicore_tasks']:
        if k>>62==1:continue
        assert c>=24 and k in mapping and b<e,(key,c,k)
        extra[k].append((b,e))
    assert {k:len(v) for k,v in extra.items()}=={1:1,3:1,4:5,final:1},key
    for k in sorted(extra):
        pairs=extra[k]
        out['outer'].append(dict(**key,index=k,kernel=mapping[k],commands=len(pairs),
            service=sum(e-b for b,e in pairs)/50,span=(max(e for b,e in pairs)-min(b for b,e in pairs))/50))

def process(tags=None,save=True):
    if not tags:
        jobs=json.loads((ROOT/'logs/queue.json').read_bytes())
        tags=[j['tag'] for j in jobs if j['dev'] and ' V3 trace' in j['lex'] and j.get('status')=='completed (exit=0)']
    out=defaultdict(list)
    for tag in tags:
        for info,a,p in ct.records(RAW,tag):
            if a[0] in 'ODCR':continue
            f=probe.flags(a)
            q=tracefile(p)
            key=dict(tag=tag,arm=a,level=q['chip_swimlane_level'])
            index=decode(q,f)
            outer(q,f,key,out)
            intervals(q,index,key,out)
            gate(q,index,key,out)
    if save:
        for k,v in out.items():
            if v:write('stages_'+k,v)
        if out['layers']:
            summary=[]
            for group,ts in groups([r for r in out['layers'] if r['layer']<39],['tag','arm','level']).items():
                fields=[k for k in ts[0] if k not in ('tag','arm','level','layer')]
                summary+=summarize(ts,['tag','arm','level'],fields,mean)
            write('stages_steady',summary)
    return out
if __name__=='__main__':print({k:len(v) for k,v in process(sys.argv[1:]).items()})
