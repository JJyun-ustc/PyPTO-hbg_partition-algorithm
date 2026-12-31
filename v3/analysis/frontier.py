"""Lower bounds conditioned on recorded service lengths, not latency predictions.
Keep scheduler and core timestamps separate. No fit to the device ranking is used.
"""
from common import *
import definition,probe
from design_costs import slots
from itertools import groupby
from functools import lru_cache
def cuts(tt):
    # Source, sink, MIX and selected operation boundaries. The direct arc
    # u.end -> v.start demands the work strictly between these two events.
    n=len(tt)
    incoming=[t['fanin'] for t in tt]
    pred=[];visible=[]
    for t in tt:
        i=t['i']
        pred.append(set(t['fanin']).union(*(pred[j] for j in t['fanin'])))
        direct=set()
        for j in t['fanin']:
            if tt[j]['need']:direct.add(j)
            else:direct.update(visible[j])
        visible.append(sorted(direct))
    pred.append(set(range(n)))
    marks=[-1]+[i for i,t in enumerate(tt) if max(t['ks']) in (6,12,14,15,16,17,18,19,20,33,35)]+[n]
    res=defaultdict(list)
    for i,k in enumerate(marks[:-1]):
        after={j for j in range(n) if k==-1 or k in pred[j]}
        for v in marks[i+1:]:
            mid=after & pred[v]
            if not mid:continue
            blocks=[]
            seq=sorted(mid)
            for _,xs in groupby(enumerate(seq),key=lambda x:x[1]-x[0]):
                u=list(xs)
                blocks.append((u[0][1],u[-1][1]+1))
            res[v].append((k,blocks))
    return res,visible
def window(pack,intervals,sample,detail):
    tt=pack['tasks'];n=len(tt)
    res,idx=intervals
    end=[];simple=[];limit=[];cube=[0];vector=[0];gaps=[]
    ordered=[]
    for i,t in enumerate(tt):
        pred=t['fanin']
        ready=max((end[u] for u in pred),default=0)
        longest=max((simple[u] for u in pred),default=0)
        low=max((limit[u] for u in pred),default=0)
        if i in res:low=add_cut(low,res[i],cube,vector,limit)
        items=sample.get(i,[])
        busy=[0,0];elapsed=0;finish=0;first=1<<64
        assert len(items)==t['need'],(detail,i,len(items),t['need'])
        for b,e,c in items:
            assert e>b and 0<=c<72 and (t['mask']==7 or t['mask']==1+int(c>=24)),(detail,i,c)
            busy[c>=24]+=e-b
            finish=max(finish,e);first=min(first,b);elapsed=max(elapsed,e-b)
            ordered.append((b,e,i,c))
        cube.append(cube[-1]+busy[0]);vector.append(vector[-1]+busy[1])
        if items:
            if ready:gaps.append(first-ready)
            assert first>=ready,(detail,i,first-ready,pred)
        end.append(finish or ready)
        simple.append(longest+elapsed)
        limit.append(low+48*elapsed)
    cap=add_cut(max(limit),res[n],cube,vector,limit)
    ordered.sort()
    assert sum(map(len,sample.values()))==len(ordered)
    # A longest-path replay with an additional resource predecessor per slot.
    # Retain exactly the observed local sequence; omit all MMIO and queue lag.
    done=[0]*n
    engines=[0]*72;base=ordered[0][0]
    before=[0]*72
    for b,e,i,c in ordered:
        assert before[c]<=b
        before[c]=e
        begin=max(engines[c],max((done[k] for k in idx[i]),default=0))
        engines[c]=begin+e-b
        done[i]=max(engines[c],done[i])
    observed=max(end)-base
    fixed=max(done)
    assert cap<=48*fixed and max(simple)*48<=cap and cap>=max(cube[-1]*2,vector[-1])
    assert fixed<=observed,(detail,fixed,observed)
    return dict(**detail,n=len(ordered),nodes=len(tt),edges=pack['edges'],earliest=min(gaps)/50 if gaps else '',
            checks=len(gaps),span=observed/50,critical=max(simple)/50,cube=cube[-1]/1200,vector=vector[-1]/2400,
            bound=cap/2400,order=fixed/50,order_margin=(48*fixed-cap)/2400,
            gap_margin=(observed-fixed)/50,room=(48*observed-cap)/2400)
def add_cut(value,arcs,cube,vector,limit):
    for j,blocks in arcs:
        x=y=0
        for u,v in blocks:x+=cube[v]-cube[u];y+=vector[v]-vector[u]
        value=max(value,(limit[j] if j>=0 else 0)+max(2*x,y))
    return value
def schema(arm,flags,graphs,g):
    code=arm[:-1]
    k=flags.get('CUT',0)
    phase=(0 if g==6 else 1 if g<=45 else 2) if k>=2 else 0
    if (code,phase) in graphs:return code,phase
    if flags.get('PASS',0)&16:return 'ZWB',phase
    if k:return ['','ZWS','ZWB','ZW1','ZWC','ZW2'][k],phase
    if flags.get('SPLIT',0):return 'ZU0',0
    return 'ZP0',0
def run(tags=None,preview=False):
    graphs=definition.load(preview)
    program={k:cuts(v['tasks']) for k,v in graphs.items()}
    out=[]
    if not tags:
        tags=[j['tag'] for j in json.loads((ROOT/'logs/queue.json').read_bytes())
              if j['dev'] and j.get('status')=='completed (exit=0)' and ' V3 trace' in j['lex']]
    for tag in tags:
        for info,a,d in ct.records(RAW,tag):
            if a[0] not in 'FZ':continue
            f=probe.flags(a);q=tracefile(d);per=defaultdict(lambda:defaultdict(list))
            for c,g,t,ordinal,b,e in slots(q):per[g][t].append((b,e,c))
            assert sum(sum(map(len,v.values())) for v in per.values())==19200
            assert sorted(per)==list(range(6,46+int(f.get('CUT',0)>=2)))
            for g,v in sorted(per.items()):
                key=schema(a,f,graphs,g)
                detail=dict(tag=tag,arm=a,level=q['chip_swimlane_level'],g=g,
                       project=key[0],phase=key[1],same=int(key[0]==a[:-1]))
                out.append(window(graphs[key],program[key],v,detail))
    steady=summarize([r for r in out if 7<=r['g']<=45],['tag','arm','level','project','phase','same'],
                 ['n','nodes','edges','checks','span','critical','cube','vector','bound','order','order_margin','gap_margin','room'])
    assert all(r['n_rows']==39 for r in steady)
    write('frontier_graph',out);write('frontier_steady',steady)
    print('Intersections and fixed-order replay',len(out),sum(r['checks'] for r in out),'starts')
    return steady
if __name__=='__main__':run(sys.argv[1:] or None)
