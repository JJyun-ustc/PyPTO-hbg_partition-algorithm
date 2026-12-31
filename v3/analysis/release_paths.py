"""Link the sampled release delays to fixed-order, measured-lag critical paths.
The join is by (graph, logical task, core and ordinal), never a clock conversion.
"""
from common import *
from collections import deque
from clocks import SHIFT,chiptime,SPEC
import physical,stages,probe,frontier,definition

def marks(flags,n):
    cut=flags.get('CUT',0)
    cast=14 if not cut else 26 if cut==1 else 8 if n==309 else 6
    gu=cast+6; down=gu+187
    ids=([0,38,42,46,173,191,275,n-1] if n==277 else
         [0]+[None]*6+[7] if n==8 else [0,cast,cast+4,gu,gu+169,down,down+84,n-1])
    assert all(i is None or 0<=i<n for i in ids)
    return {i:key for i,key in zip(ids,SPEC['indices'].split()) if i is not None}

def analyze(a,src,key,graphs,data,out):
    f=probe.flags(a)
    q=tracefile(src); assert q['chip_swimlane_level']==3
    ws=stages.decode(q,f)
    groups=defaultdict(lambda:defaultdict(list))
    for w in ws.values():groups[w.g][w.t].append(w)
    # A source epoch is subtracted from like clocks only. Publication and
    # resolution use the same epoch as scheduler records in both archives.
    zero=0 if (ROOT/'evidence/PUBLIC.json').is_file() else chiptime(src)
    first=min(w.start for w in ws.values())
    last=max(w.end for w in ws.values())
    advance={(int(r['g']),r['point']):r for r in data}
    assert len(advance)==len(data)
    # Nodes have distinct completion times, except for ties and virtual joins.
    # 'end' joins are not assumed to consume a device.
    parents=[];target=[];width=[];tag=[];delays=[];adj=defaultdict(list)
    def node(pred,stamp=None,duration=0,mark=0,mask=0):
        u=len(parents)
        parents.append(tuple(dict.fromkeys(pred)))
        target.append(stamp);width.append(duration);tag.append(mark);delays.append(mask)
        return u
    prev=node([],0)
    units={};traces=[]
    for g,task_map in sorted(groups.items()):
        graph=graphs[frontier.schema(a,f,graphs,g)]
        indices=marks(f,len(graph['tasks']))
        before=[]
        for x in graph['tasks']:
            t=x['i'];ps=task_map[t]
            assert len(ps)==x['need']
            pred=[prev]+[before[k] for k in x['fanin']]
            r=indices.get(t);row=None;mask=0;bit=0
            if r:
                sample=advance.pop((g,r))
                bit=1<<len(traces)
                assert sample['demand'] and sample['publish']
                pub,demand=(round(50*float(sample[u])) for u in ['publish','demand'])
                down=max(0,pub-demand)
                mask=4 if down else 0
                row=dict(**key,g=g,t=t,point=r,kind=ps[0].kind if ps else 'virtual',
                         need=len(ps),late=down/50,observed=0.0,basis=sample['basis'])
                traces.append((row,bit,[]))
            if ps:
                ready=node(pred)
                issuers=[]
                for w in ps:
                    seen=0
                    if r:
                        post=w.posted-zero
                        # The hook precedes release of the containing prefix.
                        assert post>=pub,(key,g,t,w.c,post,pub)
                        tail=ws.get((w.c,w.j-1))
                        if tail is not None:
                            assert tail.end<=w.start
                            seen=max(0,pub-max(demand,tail.finished-zero))
                            row['observed']=max(row['observed'],seen/50)
                    v=node([ready],w.end-first,w.end-w.start,bit,
                           1+int(bool(r))*2+mask+int(bool(seen))*8)
                    units[w.c,w.j]=v
                    issuers.append(v)
                    if r:traces[-1][2].append(v)
                done=node(issuers)
            else:
                done=node(pred,mark=bit)
            before.append(done)
        prev=node(before)
    assert not advance and len(units)==len(ws)
    # Include every adjacent resource arc even if that predecessor was not
    # critical in the observation. It may become binding on replay.
    for (c,j),v in units.items():
        if (c,j-1) in units:parents[v]+=(units[c,j-1],)
    left=list(map(len,parents))
    for i,ps in enumerate(parents):
        for p in ps:adj[p].append(i)
    avail=deque(i for i,k in enumerate(left) if k==0)
    assert len(avail)==1
    n=len(left);ticks=[0]*n;any_path=[0]*n;every_path=[0]*n;order=[]
    # Column 0 keeps all measured times. Others remove residual waits only
    # for all physical nodes, all sampled, sampled-late and observed-tail.
    what=(0,1,2,4,8)
    lengths=[[0]*n for _ in what]
    while avail:
        i=avail.popleft();order.append(i)
        ps=parents[i]
        top=max((target[j] for j in ps),default=0)
        if target[i] is None:target[i]=top
        gap=target[i]-top-width[i]
        assert gap>=0 and (delays[i] or gap==0)
        ticks[i]=gap
        tied=[j for j in ps if target[j]==top]
        every=every_path[tied[0]] if tied else 0
        some=0
        for j in tied:
            every&=every_path[j]
            some|=any_path[j]
        any_path[i]=some|tag[i]
        every_path[i]=every|tag[i]
        for bit,row in zip(what,lengths):
            row[i]=max((row[j] for j in ps),default=0)+width[i]+(0 if delays[i]&bit else gap)
        assert lengths[0][i]==target[i]
        for j in adj[i]:
            left[j]-=1
            if left[j]==0:avail.append(j)
    assert len(order)==n and target[prev]==last-first
    sums=[(last-first-row[prev])/50 for row in lengths]
    assert sums[1]>=sums[2]>=sums[3]>=sums[4]>=0 and sums[0]==0
    for mark,bit,vs in traces:
        mark.update(critical=int(bool(any_path[prev]&bit)),essential=int(bool(every_path[prev]&bit)),
                    peak_gap=max((ticks[v] for v in vs),default=0)/50)
        out['points'].append(mark)
    zs=[x[0] for x in traces if x[0]['late']]
    out['summary'].append(dict(**key,vertices=n,edges=sum(map(len,parents)),span=(last-first)/50,
               marks=len(traces),late=len(zs),late_physical=sum(bool(r['need']) for r in zs),
               late_critical=sum(r['critical'] for r in zs),late_essential=sum(r['essential'] for r in zs),
               late_physical_cp=sum(r['critical'] for r in zs if r['need']),
               late_observed_cp=sum(r['critical'] for r in zs if r['observed']),
               all_gap=sums[1],all_sampled=sums[2],late_gap=sums[3],observed_gap=sums[4]))

def run(preview=False):
    graphs=definition.load(preview)
    samples=groups(read('meter_advance'),['tag','arm','parent'])
    out=defaultdict(list)
    for (tag,a,p),events in samples.items():
        folder=one(x for _,arm,x in ct.records(RAW,tag) if arm==a)
        analyze(a,folder,dict(tag=tag,arm=a,parent=p),graphs,events,out)
    for k,r in out.items():write('release_'+k,r)
    print('Measured-lag graphs',len(out['summary']),'mapped markers',len(out['points']))
if __name__=='__main__':run('--preview' in sys.argv)
