"""Frozen post sequence and per-worker FIFO times. No unobserved M streams.
A window is a timing constraint in this calculation, never the safety gate.
All comparisons are between AI CPU clock readings on one invocation.
"""
from common import *
import probe,stages,definition,materializer
from typing import NamedTuple
class Slice(NamedTuple):
    g:int
    left:int
    right:int
    b:int
    e:int
    d:int              # earliest actual post in [left,right), -1 for no command
    new:bool

def schedules(a,q,graphs):
    conf=probe.flags(a)
    assert conf['DIAG']==7 and conf['PREP'] in (3,5)
    units=defaultdict(list)
    for w in stages.decode(q,conf).values():units[w.g,w.t].append(w)
    seen=set();sessions={};fin={};weight={}
    for s in q['scheduler_records']['streams']:
        if s['scheduler_id'] not in (3,4):continue
        pos=Counter()
        workers=[]
        for r in s['records']:
            assert r['kind']=='graph_prepare'
            g,b,e,n=[r[k] for k in ('task_id','start_cycles','end_cycles','tasks_processed')]
            l=pos[g];h=l+n
            assert h>l and b<e
            plan=graphs['ZW2',0 if g==6 else (1 if g<46 else 2)]
            candidates=[]
            for i in range(l,h):
                jobs=units[g,i]
                assert len(jobs)==plan['tasks'][i]['need']
                for v in jobs:
                    assert b<=v.posted<=v.finished
                    candidates.append(v.posted)
                    fin[g]=max(fin.get(g,0),v.finished)
                    assert (v.c,v.j) not in seen
                    seen.add((v.c,v.j))
            pos[g]=h;weight[g]=plan['space']
            if workers:assert workers[-1].e<=b and workers[-1].g<=g
            workers.append(Slice(g,l,h,b,e,min(candidates,default=-1),not l))
        if workers:
            assert s['scheduler_id'] not in sessions
            sessions[s['scheduler_id']]=workers
    assert len(seen)==19200 and len(sessions)==(1 if conf['PREP']==3 else 2)
    assert sum(map(len,sessions.values()))==440
    assert sorted(fin)==list(range(6,47))
    assert sorted(i.g for line in sessions.values() for i in line if i.new)==sorted(fin)
    assert sum(i.right-i.left for line in sessions.values() for i in line)==12348
    return sessions,fin,weight

def pressure(slots,end,weight):
    assert slots.keys()==end.keys()==weight.keys()
    events=[]
    for g in slots:
        assert slots[g]<=end[g]
        if slots[g]<end[g]:
            events.extend([(slots[g],1,weight[g]),(end[g],-1,-weight[g])])
    n=v=peak=bytes_=area=0
    time=min(slots.values())
    for t,i,z in sorted(events):
        area+=v*(t-time)
        n+=i;v+=z
        assert min(n,v)>=0
        peak=max(peak,n);bytes_=max(bytes_,v)
        time=t
    assert n==v==0 and area==sum(weight[g]*(end[g]-slots[g]) for g in slots)
    return peak,bytes_,area

def schedule(sessions,fin,weight,k,h=0):
    assert k>=1 and h>=0
    ticks=lambda a:a/50
    start=min(fin)
    prefix={g:max(v for j,v in fin.items() if j<=g) for g in fin}
    begin={}
    rows=[];guaranteed=[];necessary=[]
    for tid,items in sorted(sessions.items()):
        previous=None;shift=0;credit=None
        for s in items:
            # Per-graph gate, retaining every inter-slice interval.
            before=s.b+shift
            if previous is not None:assert before==previous[0]+s.b-previous[1]
            j=s.g-k
            if s.new and j>=start:
                x=prefix[j]-s.b
                credit=x if credit is None else max(credit,x)
                shift=max(shift,x+h)
                assert s.b+shift==max(before,prefix[j]+h)
            if s.new:begin[s.g]=s.b+shift
            assert shift==max(0,(credit+h) if credit is not None else 0)
            previous=s.e+shift,s.e
            if s.d<0 or s.g<start+2:continue
            # Bound slack h in the release path. A negative value indicates
            # the corresponding deadline test already fails at h=0.
            if credit is not None:
                necessary.append(s.d-s.b-credit)
                guaranteed.append(s.d-s.e-credit)
            rows.append((tid,s,shift))
    assert rows
    def slack(row,close):
        tid,s,shift=row
        return s.d-(s.e if close else s.b)-shift
    active={};entry=dict(window=k)
    complete=True
    for close,label in ((False,'start'),(True,'end')):
        d=min(rows,key=lambda r:slack(r,close))
        active[label]=min(slack(r,close) for r in rows)
        if active[label]<0:complete=False
        bad=[r for r in rows if slack(r,close)<0]
        entry.update({label+'_bad':len(bad),label+'_graphs':len(set(s.g for _,s,_ in bad)),
             label+'_margin':ticks(active[label]),label+'_at':d[1].g,label+'_task':d[1].left})
    assert active['start']>=active['end']
    entry.update(checks=len(rows),begin_allow=ticks(min(necessary)) if necessary else '',
                 end_allow=ticks(min(guaranteed)) if guaranteed else '')
    if necessary:
        assert min(necessary)>=min(guaranteed)
        assert (min(necessary)>=h)==(active['start']>=0)
        if all(s.d>=s.e for _,s,_ in rows):assert (min(guaranteed)>=h)==complete
    if all(begin[g]<=fin[g] for g in begin):
        peak,size,area=pressure(begin,fin,weight)
        assert peak<=k
        entry.update(peak=peak,peak_bytes=size,byte_us=area/50)
    else:entry.update(peak='',peak_bytes='',byte_us='')
    return entry
def analyze(key,sessions,fin,weight,out):
    spans=len(fin)
    a=[schedule(sessions,fin,weight,k) for k in range(1,spans+1)]
    assert a[-1]['start_bad']==0
    for v in a:
        out['windows'].append(dict(**key,**v))
        if v['begin_allow']!='' and v['window']>=2:
            for l,c in (('start_bad','begin_allow'),('end_bad','end_allow')):
                if v[l]:continue
                h=round(v[c]*50)
                assert h>=0 and schedule(sessions,fin,weight,v['window'],h)[l]==0
                assert schedule(sessions,fin,weight,v['window'],h+1)[l]>0
    for field in ('start_margin','end_margin'):
        assert [v[field] for v in a]==sorted(v[field] for v in a)
    def first(field):return next((v['window'] for v in a if v[field]==0),'')
    item=dict(**key,needed=first('start_bad'),sufficient=first('end_bad'),unthrottled=a[-1]['peak'],
          bytes=a[-1]['peak_bytes'],remaining=a[-1]['end_margin'])
    for k in (1,2,3):
        for f in ('start_margin','end_margin','start_bad','end_bad','peak','peak_bytes','begin_allow','end_allow'):
            item[f+'_k'+str(k)]=a[k-1][f]
    out['summary'].append(item)

def selftest():
    # Six observed slots. With a duration of 2 ticks, a gate at the last
    # FIN of g-1 misses the release deadline even with instant publication.
    fin={i:100*(i+1) for i in range(6)}
    w={i:20+i for i in fin}
    for nt in [1,2]:
        streams={t:[Slice(i,0,1,2*i,2*i+2,100*i-2 if i else 0,True)
                    for i in range(t,6,nt)] for t in range(nt)}
        out=defaultdict(list)
        analyze(dict(),streams,fin,w,out)
        z=out['summary'][0]
        assert z['needed']==z['sufficient']==2 and z['unthrottled']==6
        assert (z['start_bad_k1'],z['end_bad_k1'])==(4,4)
        assert z['peak_k2']==2 and z['peak_bytes_k2']==49
        assert z['begin_allow_k2']==98/50 and z['end_allow_k2']==96/50
        # The next piece starts early enough but signals sometime in its interior.
        streams[0][2//nt]=streams[0][2//nt]._replace(d=5)
        out=defaultdict(list)
        analyze(dict(),streams,fin,w,out)
        assert out['summary'][0]['sufficient']==''
    print('Handoff windows, single and dual helper, 24 schedules and deadline neighbors')

def run():
    selftest()
    if '--selftest' in sys.argv:return
    out=defaultdict(list);graphs=definition.load()
    for tag in ['mgAp3','mgB2p3']:
        for _,a,p in ct.records(RAW,tag):
            assert a in materializer.ARMS
            analyze(dict(tag=tag,arm=a),*schedules(a,tracefile(p),graphs),out)
    assert len(out['summary'])==16
    for k,v in out.items():write('prefetch_'+k,v)
    print('Demand replay',len(out['windows']),'windows')
if __name__=='__main__':run()
