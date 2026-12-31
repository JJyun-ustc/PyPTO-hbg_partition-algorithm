"""Integral classification of 24 physical Cube lanes between full MIX cohorts.
Use the graph's real edges and measured AI Core intervals. Ignore queue ownership,
dispatch windows and MMIO for the candidate-count upper envelope. No CPU clock
is projected on a core. Inequalities describe this realized timeline only.
"""
from common import *
import stages,probe,frontier,definition,cadence

def model(samples,flags,a,graphs):
    ends={}
    ready={}
    buckets=defaultdict(lambda:defaultdict(list))
    for x in samples.values():
        buckets[x.g][x.t].append(x)
    for g,group in sorted(buckets.items()):
        graph=graphs[frontier.schema(a,flags,graphs,g)]
        previous=ends.get(g-1,0)
        last=[]
        for t in graph['tasks']:
            tid=t['i']
            r=max((last[p] for p in t['fanin']),default=previous)
            r=max(previous,r)
            xs=group.get(tid,[])
            assert len(xs)==t['need']
            for w in xs:
                if w.kernel>=0:assert w.kernel==t['ks'][int(w.c>=24)],(a,g,tid,w.kernel,t['ks'])
                assert w.start>=r,(a,g,tid,w.c,w.start-r)
            ready[g,tid]=r
            last.append(max((w.end for w in xs),default=r))
        ends[g]=max(last)
    return ready

def one_wave(h,lanes,ready,start,end,exit_begin,exit_end,obs):
    # Changes of capacity, ready count, and same-lane ready count.
    events=defaultdict(lambda:[0,0,0])
    enter=[];leave=[]
    load=0
    inside=[];tail=[]
    n_holes=0
    for c in range(24):
        jobs=sorted(lanes[c],key=lambda w:w.j)
        prior=start
        for i,w in enumerate(jobs):
            assert w.c==c and prior<=w.start and w.end<=end
            if i:assert jobs[i-1].j+1==w.j
            r=ready[w.g,w.t]
            assert start<=r<=w.start,(h,w,r-start)
            events[r][1]+=1
            events[max(r,prior)][2]+=1
            events[w.start][0]-=1
            events[w.start][1]-=1
            events[w.start][2]-=1
            events[w.end][0]+=1
            prior=w.end
            load+=w.end-w.start
            if w.kind=='Down':inside.append(w)
            if w.kind in ('Q','K','V'):tail.append(w)
        d=[w.end for w in jobs if w.kind=='Down']
        q=[w.start for w in jobs if w.kind in ('Q','K','V')]
        if not d or not q:n_holes+=1
        if d:leave.append(max(d))
        if q:enter.append(min(q))
    assert len(inside)==85 and len(tail)==70
    d0=min(w.start for w in inside)
    d1=max(leave)
    q0=min(enter)
    q1=max(w.end for w in tail)
    assert start<d0<d1<=exit_end<=q1<end and d0<q0
    assert max(w.end for jobs in lanes.values() for w in jobs)==q1
    marks=[start,d0,d1,q1,end]
    assert all(x<y for x,y in zip(marks,marks[1:]))
    for t in marks:events[t]
    qready=min(ready[w.g,w.t] for w in tail)
    stage=['head','down','cross','launch']
    idle=24
    live=local=0
    windows=[Counter() for _ in stage]
    past=start;phase=0
    for t,(di,dr,dl) in sorted(events.items()):
        dt=t-past
        assert start<=past<=t<=end and 0<=local<=min(idle,live)<=idle<=24
        v=windows[phase]
        v['empty']+=idle*dt if not live else 0
        v['scarce']+=max(0,idle-live)*dt if live else 0
        v['other']+=(min(idle,live)-local)*dt
        v['next']+=local*dt
        v['idle']+=idle*dt
        idle+=di;live+=dr;local+=dl
        past=t
        if t==marks[phase+1]:phase+=1
    assert (idle,live,local)==(24,0,0) and phase==4
    assert sum(v['idle'] for v in windows)+load==24*(end-start)
    full=Counter()
    for i,s in enumerate(stage):
        v=windows[i]
        assert v['idle']==v['empty']+v['scarce']+v['other']+v['next']
        full.update(v)
        obs['ranges'].append(dict(**h,phase=s,span=(marks[i+1]-marks[i])/50,
                                  **{k:z/1200 for k,z in v.items()}))
    obs['layers'].append(dict(**h,post_mix=(end-start)/50,busy=load/1200,
        **{k:z/1200 for k,z in full.items()},down_span=(d1-d0)/50,exit_lo=(exit_begin-d1)/50,
        exit_hi=(exit_end-d1)/50,exit_skew=(exit_end-exit_begin)/50,
        qa=(qready-exit_end)/50,qready_wait=(q0-qready)/50,
        qoffset=(q0-exit_end)/50,qspan=(q1-q0)/50,after=(end-q1)/50,
        started=sum(w.start<exit_end for w in tail),
        early=sum(ready[w.g,w.t]<exit_end for w in tail),
        before_down=sum(w.start<d1 for w in tail),holes=n_holes,
        # Subtract before division, so removing an epoch cannot alter sub-tick averages.
        last_down=sum(d1-v for v in leave)/(50*len(leave)),
        first_q=sum(v-exit_end for v in enter)/(50*len(enter))))

def run(tags=None,preview=False):
    graphs=definition.load(preview)
    obs=defaultdict(list)
    if not tags:
        tags=[x['tag'] for x in json.loads((ROOT/'logs/queue.json').read_bytes())
              if x.get('status')=='completed (exit=0)' and ' V3 trace' in x['lex']]
    for tag in tags:
        for info,a,p in ct.records(RAW,tag):
            if a[0] not in 'FZ':continue
            q=tracefile(p)
            f=probe.flags(a)
            xs=stages.decode(q,f)
            readies=model(xs,f,a,graphs)
            lanes=defaultdict(lambda:defaultdict(list))
            mix=defaultdict(list);exits=defaultdict(list)
            for w in xs.values():
                if w.kind=='Mix':mix[w.layer].append(w)
                elif w.kind=='Exit':exits[w.layer].append(w)
                elif w.c<24:lanes[w.layer-int(cadence.bucket(w)=='QKV')][w.c].append(w)
            for i in range(39):
                h=dict(tag=tag,arm=a,level=q['chip_swimlane_level'],layer=i)
                one_wave(h,lanes[i],readies,max(w.end for w in mix[i]),min(w.start for w in mix[i+1]),
                    min(w.end for w in exits[i]),max(w.end for w in exits[i]),obs)
    for tbl,other,extra in [('layers','steady',[]),('ranges','windows',['phase'])]:
        rows=obs[tbl]
        keys=['tag','arm','level']+extra
        obs[other]=summarize(rows,keys,[k for k in rows[0] if k not in keys+['layer']])
        assert all(x['n_rows']==39 for x in obs[other])
    for k,v in obs.items():write('availability_'+k,v)
    return obs
if __name__=='__main__':print({k:len(v) for k,v in run(sys.argv[1:]).items()})
