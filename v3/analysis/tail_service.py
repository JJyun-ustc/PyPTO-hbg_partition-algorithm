"""Close the Tail service, backoff and publication records against the queue observer."""
from common import *
def integer(item,key):
    return {name:int(x) for name,x in item.items() if name not in key}
def run():
    keys=['tag','arm','level','owners']
    inside=matrix(read('probe_helper_inner'),keys)
    tails=matrix(read('probe_helper_tail'),keys)
    assert set(tails)==set(inside)
    workers=matrix((x for x in read('meter_worker') if x['role']=='T'),['tag','arm'])
    spans=matrix(read('meter_delay'),['tag','arm','tid'])
    receipts=matrix(read('meter_count'),['tag','arm'])
    items=[]
    for k,t in tails.items():
        a=integer(t,keys)
        b=integer(inside[k],keys)
        assert a['loops']>=a['empty'] and a['tid']==4 and a['offer']<=560
        assert a['nodes']+b['accepted']>=a['offer']+a['stale']+a['rehang']
        assert b['accepted']<=b['seen'] and b['seen']<=11080
        assert b['preds']<=8*b['scans'] and b['scans']<=8*a['loops']
        missing=a['nodes']+b['accepted']-a['offer']-a['stale']-a['rehang']
        assert missing==b['drop']+b['residual']
        mode='T2' if b['seen'] else 'T1' if a['nodes'] else 'idle'
        if mode=='idle':assert a['loops']==a['empty'] and a['miss']==0
        assert a['pop']+a['miss']<=a['loops']
        info=dict(zip(keys,k),mode=mode,iterations=a['loops'],empty=a['empty'],fraction=a['empty']/a['loops'],
            visits=a['nodes'],accepted=b['accepted'],offered=a['offer'],rehang=a['rehang'],expired=a['stale'],
            dropped=b['drop'],residual=b['residual'],scans=b['scans'],reads=b['preds'],
            visits_per_accept=b['scans']/b['accepted'] if b['accepted'] else '',backoff_us=b['wait']/50,
            backoff_max_us=b['max']/50,mean_backoff_us=b['wait']/50/a['empty'] if a['empty'] else '')
        if k[:2] in workers:
            w=workers[k[:2]];d=spans[k[:2]+('4',)];u=receipts[k[:2]]
            assert (int(w['sample']),int(w['pauseSum']),int(w['pmax']))==(a['empty'],b['wait'],b['max'])
            if mode!='idle':
                assert int(u['qDone'])==int(d['got'])==a['pop']
                assert int(u['revisit'])==a['nodes']
                if mode=='T1':assert int(u['sent'])==a['offer']
            occupied=float(w['active_us'])
            pause=b['wait']/50
            assert 0<pause<occupied
            info.update(active_us=occupied,outside_backoff_us=occupied-pause,backoff_fraction=pause/occupied,
                    p50_us=int(w['p50'])/50,p95_us=int(w['p95'])/50,clock_reads=int(d['readsClock']),
                    read_estimate_us=d['total_read_us'],delayed=int(u['byLate']),qLost=int(u['qLost']))
        items.append(info)
    write('tail_service',items)
    print('Closed',len(items),'Tail streams')
if __name__=='__main__':run()
