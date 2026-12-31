"""Account for reversals between device and integral wall results.
Descriptive thresholds only. Keep every call and report differences using integers.
"""
from common import *
from series import ORDER

terms='device bind prepare image extra outside'.split()
def worker(r):
    sums={k:sum(int(x[k])for x in r) for k in (*terms,'wall')}
    for i,x in enumerate(r,1):
        assert int(x['i'])==i and int(x['wall'])==sum(int(x[k])for k in terms)
    assert sums['wall']==int(r[-1]['cum'])==sum(sums[k]for k in terms)
    warm=r[5:]
    sums['hot_median_x2']=round(median([int(x['device'])for x in warm])*2)
    # Exclude the intentional first bind only in the tail counters.
    v=[int(x['bind']) for x in r[1:]]
    tail=[(i,x) for i,x in enumerate(v,2) if x>10**6]
    run=peak=0
    for x in v:
        run=(run+1)if x>10**6 else 0
        peak=max(run,peak)
    b1=int(r[0]['bind'])
    assert b1+sum(v)==sums['bind']
    sums.update(bind1=b1,repeat_bind=sum(v),median_repeat_x2=round(2*median(v)),max_repeat=max(v),
        gt500us=sum(x>500000 for x in v),gt1ms=len(tail),gt2ms=sum(x>2000000 for x in v),
        consecutive_gt1ms=peak,first_gt1ms=tail[0][0]if tail else '',last_gt1ms=tail[-1][0]if tail else '',
        repeat_gt1ms_sum=sum(x for _,x in tail),repeat_le1ms_sum=sum(x for x in v if x<=10**6))
    assert sums['repeat_gt1ms_sum']+sums['repeat_le1ms_sum']==sums['repeat_bind']
    return sums

def sign(x):return int(x>0)-int(x<0)
def run(scope=None):
    designs=[s for s in json.loads(ORDER.read_bytes()) if s['n']>=65 and (not scope or s['id']in scope)]
    needed={s['id']for s in designs}
    source=groups((r for r in read('trial_calls_ns') if r['batch']in needed),['batch','tag','arm'])
    all_workers=[];contrasts=[];summary=[]
    for s in designs:
        b=s['id']
        v={}
        for row in s['rows']:
            t=row['tag']
            for slot,a in enumerate(row['order'],1):
                calls=source[b,t,a]
                assert len(calls)==s['n'] and all(int(c['slot'])==slot for c in calls)
                v[t,a]=worker(calls)
                all_workers.append(dict(batch=b,tag=t,slot=slot,arm=a,n=len(calls),**v[t,a]))
        for a,c in s['pairs']:
            data=[]
            head=dict(batch=b,base=a,candidate=c,n=s['n'])
            for row in s['rows']:
                t=row['tag']
                d={k:v[t,a][k]-v[t,c][k]for k in (*terms,'wall','hot_median_x2','bind1',
                    'repeat_bind','repeat_gt1ms_sum','repeat_le1ms_sum')}
                assert sum(d[k]for k in terms)==d['wall']
                assert d['repeat_bind']+d['bind1']==d['bind']
                assert d['repeat_gt1ms_sum']+d['repeat_le1ms_sum']==d['repeat_bind']
                flip=sign(d['device'])*sign(d['wall'])<0
                x=sign(d['device'])
                # A leave-one-component-out identity, not an intervention.
                d.update(median_to_sum=int(x*sign(d['hot_median_x2'])<0),sum_to_wall=int(flip),
                    median_to_wall=int(sign(d['hot_median_x2'])*sign(d['wall'])<0),
                    opposite_bind_alone=int(flip and x*sign(d['wall']-d['bind'])>0),
                    opposite_repeat_alone=int(flip and x*sign(d['wall']-d['repeat_bind'])>0))
                data.append(dict(**head,tag=t,**d))
            contrasts.extend(data)
            summary.append(dict(**head,rows=len(data),**{k:sum(x[k]for x in data)
                for k in ('median_to_sum','sum_to_wall','median_to_wall','opposite_bind_alone',
                'opposite_repeat_alone')},**{'sum_'+k:sum(x[k] for x in data)
                for k in (*terms,'wall','repeat_bind')}))
    assert len(all_workers)==len(source)
    if not scope:
        assert len(source)==380 and sum(r['n']for r in all_workers)==35900
    write('repeat_cost_workers_ns',all_workers)
    write('repeat_cost_pair_ns',contrasts)
    write('repeat_cost_audit',summary)
    print('Complete-call decompositions',len(all_workers),'row contrasts',len(contrasts))
if __name__=='__main__':run()
