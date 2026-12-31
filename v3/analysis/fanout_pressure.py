"""Quantify the intersections relevant to publishing one 34-way group on W2.
Only AI CPU timestamps. Neither a count of waiting commands on the AI Core
nor samples of the actual enqueues are available here.
"""
from common import *
import physical,probe,stages,definition
from bisect import bisect_right
from itertools import chain
HIST=['i1wp3','mgAp3','mgB2p3']
MORE=['i2jp3','i2cp3','i2ep3','i2mp3','i2dp3']

def groups_of(graph):
    tasks=graph['tasks'];gates={}
    for i,x in enumerate(tasks):
        sub=[v for v in tasks if i in v['fanin']]
        if len(sub)!=34:continue
        assert x['need']==1 and x['mask']==2 and x['ks'][1] in range(15,20)
        assert all(t['mask']==t['need']==1 and t['attrs']==t['flags']==0 and
                 t['fanin']==[i] and t['ks'][0] in (31,32) for t in sub)
        gates[i]=[t['i']for t in sub]
    assert len(gates)==5 and len(set(chain.from_iterable(gates.values())))==170
    return gates

def intersect(begin,end,events,limit):
    # capacity = no outstanding command or no second command already posted
    assert begin<=end
    c=[0]*24;pending=busy=initial=0
    area=Counter()
    seen=begin
    for stamp,actions in sorted(events.items()):
        t=min(end,max(stamp,begin));dt=t-seen
        if dt:
            empty=sum(r==0 for r in c)
            room=sum(r<limit for r in c)
            assert max(c)<=2 and min(c)>=0 and 0<=pending<=170 and busy in (0,1)
            assert 0<=initial<=5
            m=min(pending,empty);r=min(pending,room)
            assert m<=r
            area['empty']+=m*dt
            area['free']+=r*dt
            area['covered']+=m*busy*dt
            area['exposure']+=dt*int(m>0)
            area['no_command']+=dt*int(empty==24 and m>0)
            area['first']+=dt*int(initial>0)
            area['firstP']+=dt*busy*int(initial>0)
            area['two']+=dt*int(initial>=2)
            area['coincide']+=m*dt*int(initial>0)
            area['P']+=m*dt*int(initial>0)*busy
            area['waiting']+=dt*int(pending>0)
            area['work']+=dt*int(pending>0)*busy
        for i,delta in actions:
            if i<24:c[i]+=delta
            elif i==24:pending+=delta
            elif i==25:busy+=delta
            else:initial+=delta
        seen=t
    assert not any(c) and not pending and not initial and not busy
    for k in ('empty','free','covered','coincide','P'):
        area[k]/=24
    return {k:v/50 for k,v in area.items()}

def calc(tag,a,q,gates,out):
    f=probe.flags(a)
    assert f['CUT']==5 and q['chip_swimlane_level']==3
    streams=q['scheduler_records']['streams']
    p=int(a[-1])-1
    assert all(not any(s['capture'][k]for k in ('truncated','dropped'))for s in streams)
    res=[(r['start_cycles'],r['end_cycles']) for s in streams if s['scheduler_id']==p
         for r in s['records'] if r['kind']=='resolve_standalone']
    assert res and physical.union(res)==physical.counts(res)
    work=list(stages.decode(q,f).values())
    task=defaultdict(list);slots=defaultdict(list);marks=defaultdict(set)
    for x in work:
        task[x.g,x.t].append(x)
    for (c,_),(u,v) in physical.scheduler(q,None).items():
        if c<24:slots[c].append((u,v))
        marks[q['metadata']['core_to_thread'][c]].add(v)
    phases={};prep=defaultdict(list)
    for s in streams:
        t=s['scheduler_id']
        phases[t]=[(r['start_cycles'],r['end_cycles']) for r in s['records'] if r['kind']=='complete']
        for r in s['records']:
            if r['kind']=='graph_prepare' and r['tasks_processed']:
                prep[r['task_id']].append((r['end_cycles'],r['tasks_processed']))
    assert sum(n for w in prep.values()for z,n in w)in (0,12348)
    sequence={i:sorted(ticks) for i,ticks in marks.items()}
    if not prep:assert f['PREP'] in (3,5)
    for g in range(7,47):
        sets=gates[2 if g==46 else 1]
        verified=bool(prep)
        if verified:
            assert sum(n for z,n in prep[g])==(289 if g==46 else 309)
        tail=max((z for z,n in prep.get(g,())),default=-1)
        key=dict(tag=tag,arm=a,layer=g-7)
        d=defaultdict(list);l=[];known=0;workload=0
        def interval(i,x,y):
            assert x<=y
            if x==y:return
            d[x].append((i,1));d[y].append((i,-1))
        for row,(i,indices) in enumerate(sets.items()):
            w=one(task[g,i]);deliver=w.finished
            assert w.kind=='Cast'
            owner=q['metadata']['core_to_thread'][w.c]
            events=sequence[owner]
            end=phases[owner][bisect_right(phases[owner],(deliver,10**30))-1]
            assert end[0]<=deliver<=end[1]
            nxt=bisect_right(events,deliver)
            hand=min(end[1],events[nxt] if nxt<len(events) else end[1])
            commands=[one(task[g,t])for t in indices]
            assert all(x.kind=='GU' and x.row==row and x.posted>=deliver for x in commands)
            issued=sorted(x.posted for x in commands)
            early=int(verified and tail<deliver)
            known+=early
            out['groups'].append(dict(**key,row=row,proof=int(verified),early=early,
                  lead=(deliver-tail)/50 if verified else '',begin=(issued[0]-deliver)/50,
                  first24=(issued[23]-deliver)/50,last=(issued[-1]-deliver)/50,
                  origin=(hand-deliver)/50))
            if early:
                l.append((hand,issued[-1]))
                for u in issued:
                    if u>hand:
                        interval(24,hand,u)
                        workload+=1
                if issued[0]>hand:interval(26,hand,issued[0])
        if known==0:continue
        begin=min(t[0]for t in l);end=max(t[1]for t in l)
        for c,spans in slots.items():
            for x,y in spans:
                if x<end and y>begin:interval(c,x,y)
        for x,y in res:
            if x<end and y>begin:interval(25,x,y)
        row=intersect(begin,end,d,2)
        out['span'].append(dict(**key,known=known,workload=workload,**row))
    assert not prep or set(prep)==set(range(6,47))
    out['sets'].append(dict(tag=tag,arm=a,tracked=int(bool(prep))))

def run():
    tags=HIST if '--history' in sys.argv else HIST+MORE
    graph=definition.load()
    gates={k:groups_of(graph['ZW2',k]) for k in (1,2)}
    out=defaultdict(list)
    for tag in tags:
        for _,a,d in ct.records(RAW,tag):
            if probe.flags(a).get('CUT')!=5:continue
            try:calc(tag,a,tracefile(d),gates,out)
            except Exception as e:raise ValueError(tag,a) from e
    out['totals']=summarize(out['span'],['tag','arm'],fields=[k for k in out['span'][0]if k not in ('layer','arm','tag')],fn=sum)
    out['latency']=summarize(out['groups'],['tag','arm'],fields=['begin','first24','last','origin'],fn=median)
    for rec in out['totals']:
        assert rec['known']<=200 and rec['workload']<=34*rec['known']
    for k,v in out.items():write('fanout_'+k,v)
    print('Fanout audit',len(out['sets']),'sessions,',len(out['groups']),'groups,',
          sum(r['known'] for r in out['totals']),'certified ready before FIN')

if __name__=='__main__':run()
