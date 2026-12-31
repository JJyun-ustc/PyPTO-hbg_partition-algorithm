"""Stress the synthetic handoff window with a finite polling period, expiry,
a lag from last FIN and the original per-thread service times. AI CPU domain.
No inference about cache traffic, energy or real-time timer guarantees.
"""
from common import *
import definition,probe,prefetch,stages
from prep_overlap import Intersections
from bisect import bisect_right

def replay(inputs,h,p,t):
    sessions,fin,weight,mix,other,issue=inputs
    keys=sorted(fin)
    start=keys[0]
    assert t%p==0 and p>0 and h>=0 and t>=0
    prefix=[max(fin[g]for g in keys[:k+1])+h for k in range(len(keys))]
    later=reads=expired=work=wait=covered=overlap=service=initial=0
    admit={};slack=[];durations=[];max_need=0
    times=[]
    for tid,items in sessions.items():
        shift=cursor=0
        due=start+2
        for s in items:
            if s.new and s.g>=due:
                i=s.g-due
                assert cursor<=i
                # Read only the next not-yet-proved element of this prefix.
                # Model zero duration per successful advance within a poll.
                a=s.b+shift
                distance=max(0,prefix[i]-a)
                step=min(t,(distance+p-1)//p*p)
                max_need=max(max_need,distance)
                wait+=step
                pos=bisect_right(prefix,a+step,cursor,i+1)
                if pos<=i:
                    expired+=1
                    assert step==t
                # Every unsuccessful poll checks one blocked entry. Each
                # crossed index has exactly one successful load per reader.
                reads+=step//p+(pos-cursor)+int(pos<=i)
                cursor=pos
                shift+=step
                durations.append(step)
            b=s.b+shift;e=s.e+shift
            if s.new:admit[s.g]=b
            if s.g<due:
                initial+=e-b
                continue
            if s.d>=0:slack.append(s.d-e)
            later+=1;work+=e-b
            covered+=mix.size(b,e)
            overlap+=other.size(b,e)
            service+=issue.size(b,e)
            times.append((b,e))
    assert len(admit)==len(keys)==41 and len(durations)==39
    assert later>0 and min(slack)<10**10
    peak,size,area=prefetch.pressure(admit,fin,weight) if all(admit[g]<=fin[g]for g in keys) else ('','','')
    if not expired:assert peak in ('',1,2)
    from prep_overlap import merge
    dual=work-sum(e-b for b,e in merge(times))
    assert 0<=2*dual<=work and (dual==0 or len(sessions)==2)
    return dict(lag=h/50,period=p/50,limit=t/50,expiry=expired,reads=reads,peak=peak,bytes=size,
        wait=wait/50,required=max_need/50,maxwait=max(durations)/50,slack=min(slack)/50,
        late=sum(x<0 for x in slack),initial=initial/50,work=work/50,dual=dual/50,
        mix_overlap=covered/50,other_overlap=overlap/50,with_s=service/50,mix_frac=covered/work)

def unpack(a,q,graphs):
    work=list(stages.decode(q,probe.flags(a)).values())
    def span(parts):
        return Intersections([(min(w.posted for w in group),max(w.finished for w in group))
                             for group in parts])
    mix=span([[w for w in work if w.kind=='Mix' and w.layer==g]for g in range(40)])
    other=Intersections([(w.posted,w.finished) for w in work if w.kind!='Mix'])
    issue=Intersections([(r['start_cycles'],r['end_cycles'])for s in q['scheduler_records']['streams']
            if s['scheduler_id']<3 for r in s['records']
            if r['kind'] in ('dispatch','early_dispatch','complete') and r['tasks_processed']>0])
    return (*prefetch.schedules(a,q,graphs),mix,other,issue)

def run():
    rows=[];graphs=definition.load()
    for tag in ('mgAp3','mgB2p3'):
        for _,a,d in ct.records(RAW,tag):
            q=tracefile(d)
            data=unpack(a,q,graphs)
            no=replay(data,0,1,0)
            assert no['wait']==0
            schedule=prefetch.schedule(*data[:3],41)
            assert no['peak']==schedule['peak'] and no['slack']==schedule['end_margin']
            exact=replay(data,0,1,5000000)
            close=prefetch.schedule(*data[:3],2)
            assert exact['slack']==close['end_margin'] and exact['peak']==close['peak']
            for h in (0,32,128,384):
                for p in (2,4,8,16,32,64,128):
                    for t in (0,192,512,1024,2048,3072,4096):
                        if t%p:continue
                        r=replay(data,h*50,p*50,t*50)
                        if t==0:assert r['peak']==no['peak'] and r['work']==no['work']
                        if r['expiry']==0:
                            assert r['slack']>=prefetch.schedule(*data[:3],2,(h+p)*50)['end_margin']
                        rows.append(dict(tag=tag,arm=a,owners=len(data[0]),**r))
    write('paced_replay',rows)
    stats=[]
    for key,rs in groups(rows,'owners lag period limit'.split()).items():
        assert len(rs)==8
        h=dict(zip('owners lag period limit'.split(),key))
        for k in ('expiry','peak','reads','slack','required','maxwait','dual','mix_frac','with_s'):
            series=[r[k]for r in rs]
            h[k+'_min']=min(series);h[k+'_max']=max(series);h[k+'_avg']=mean(series)
        stats.append(h)
    write('paced_envelopes',stats)
    print('Paced release replay',len(rows),'schedules,',len(stats),'envelopes')

if __name__=='__main__':run()
