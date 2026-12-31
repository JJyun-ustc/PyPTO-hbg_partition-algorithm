"""Local counterfactual for 60 optional edges between exit and next-QKV.
Per-command physical order, measured service and intra-command synchronizations are fixed.
If an edge insertion would create a cycle, the same-order comparison is impossible.
No AI CPU ticks, new queue order, cascaded layer feedback or retimed service are assumed.
"""
from common import *
import stages,probe,definition,frontier
from collections import deque
def same_graph(a,b):
    return len(a)==len(b) and all(dict(i,flags=j['flags'])==j for i,j in zip(a,b))
def schemas(graphs):
    band,whole=graphs['ZW2',1]['tasks'],graphs['ZWL',1]['tasks']
    assert same_graph(whole,graphs['ZWB',1]['tasks']) and band==graphs['ZWC',1]['tasks']
    assert len(band)==len(whole)==309 and band[:294]==whole[:294]
    rows=[]
    for i in range(294,309):
        t=(i-294)%5
        k,b,c=band[i]['ks'][0],band[i]['fanin'],whole[i]['fanin']
        assert k==[6,9,10][(i-294)//5] and b==[1 if k==6 else 2,286+t]
        assert c==[b[0],*range(286,291)]
        assert dict(whole[i],fanin=b)==band[i]
        for j in sorted(set(c)-set(b)):
            rows.append(dict(task=i,kernel=k,band=t,required=b[1],additional=j))
    assert len(rows)==60
    write('barrier_edges',rows)
    return band,whole

def graph(template,nodes,labels,previous,delays,absolute):
    # 309 abstract joins followed by one event per command, including MIX.
    # All 72 MIX commands are fixed anchors, since only the Q inputs
    # for the NEXT layer are being changed. Dummy nodes are joins too.
    n=309+len(nodes)
    edges=[set() for _ in range(n)]
    for i,t in enumerate(template):
        drivers=set(t['fanin'])
        for j in labels[i]:
            edges[j].update(drivers)
            if j in previous:edges[j].add(previous[j])
        if labels[i]:edges[i].update(labels[i])
        else:edges[i].update(drivers)
    succ=[[] for _ in range(n)]
    count=[len(s) for s in edges]
    for i,s in enumerate(edges):
        for j in s:succ[j].append(i)
    todo=deque(i for i,k in enumerate(count) if not k)
    z=0;out=[0]*n
    while todo:
        i=todo.popleft()
        v=max((out[j] for j in edges[i]),default=0)
        if i>=309:
            e=nodes[i]
            if e.kind=='Mix':
                assert v==0
                v=e.end
            elif delays is None:
                assert v<=e.start
                absolute[i]=e.start-v
                v=e.end
            else:
                v=(max(v,e.start) if absolute else v+delays[i])+(e.end-e.start)
        out[i]=v
        z+=1
        for j in succ[i]:
            count[j]-=1
            if not count[j]:todo.append(j)
    if z<n:return None
    return max(out),max(out[i] for i in range(294,309)),max(out[i] for i in range(286,291))

def local(current,alt,cells,next_m,band):
    assert len(cells)==480
    nodes=dict(enumerate(cells,309));labels=defaultdict(list)
    previous={};latest={}
    for i,w in sorted(nodes.items(),key=lambda v:(v[1].c,v[1].j)):
        labels[w.t].append(i)
        if w.c in latest:
            prior=latest[w.c]
            assert nodes[prior].j+1==w.j and nodes[prior].end<=w.start
            previous[i]=prior
        else:assert w.kind=='Mix'
        latest[w.c]=i
    assert len(latest)==72 and all(len(labels[i])==t['need'] for i,t in enumerate(current))
    lags={}
    observed=graph(current,nodes,labels,previous,None,lags)
    assert observed and observed[0]==max(w.end for w in cells)
    assert observed==graph(current,nodes,labels,previous,lags,False)
    assert observed==graph(current,nodes,labels,previous,lags,True)
    baseline=observed[0]
    q=[x for x in cells if x.t>=294]
    assert baseline<=next_m and len(q)==70
    record=dict(band=int(band),exit_to_Q=(min(w.start for w in q)-observed[2])/50,
         early=sum(w.start<observed[2] for w in q),gap=(next_m-baseline)/50)
    rigid=graph(alt,nodes,labels,previous,lags,False)
    held=graph(alt,nodes,labels,previous,lags,True)
    if rigid is None:
        assert band and held is None
        return dict(**record,cycle=1,fixed='',absolute='',exposed='',q_fixed='',new_exit='')
    assert held and (rigid[0]>=held[0]>=baseline if band else rigid[0]<=held[0]==baseline)
    d=1 if band else -1
    return dict(**record,cycle=0,fixed=d*(rigid[0]-baseline)/50,absolute=d*(held[0]-baseline)/50,
             exposed=max(0,held[0]-next_m)/50,q_fixed=d*(rigid[1]-observed[1])/50,
             new_exit=(rigid[2]-observed[2])/50)
def run(tags=None):
    graphs=definition.load();b,w=schemas(graphs)
    if not tags:tags=[j['tag'] for j in json.loads((ROOT/'logs/queue.json').read_bytes()) if j['dev'] and
                j.get('status')=='completed (exit=0)' and ' V3 trace' in j['lex']]
    rows=[];total=[]
    for tag in tags:
        for info,a,p in ct.records(RAW,tag):
            f=probe.flags(a)
            if f.get('CUT',0)<2:continue
            q=tracefile(p);key=dict(tag=tag,arm=a,level=q['chip_swimlane_level'])
            xs=stages.decode(q,f)
            cells=defaultdict(list)
            for x in xs.values():cells[x.g].append(x)
            g=graphs[frontier.schema(a,f,graphs,7)]['tasks']
            band=same_graph(g,b)
            assert band or same_graph(g,w)
            current=[]
            for i in range(7,46):
                result=local(g,w if band else b,cells[i],min(t.start for t in cells[i+1] if t.kind=='Mix'),band)
                current.append(dict(**key,layer=i-7,**result))
            rows+=current
            live=[x for x in current if not x['cycle']]
            total.append(dict(**key,band=int(band),cycles=39-len(live),valid=len(live),
                early=sum(x['early'] for x in current),
                **{k:sum(x[k] for x in live) if live else '' for k in ('fixed','absolute','exposed','q_fixed','new_exit')},
                hit=sum(x['fixed']>0 for x in live)))
    write('barrier_local',rows);write('barrier_effect',total)
    print(len(rows),'single-wave edge interventions',len(total),'traces')
if __name__=='__main__':run(sys.argv[1:])
