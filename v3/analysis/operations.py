"""Separate event totals, service ticks and clock time. Validate issuance and lost-op accounting."""
from common import *
def collect():
    rows=[]
    for p in sorted((V2/'audit2').glob('*/events.log')):
        arm=p.parent.name
        n=int(arm[-1])-1
        data=p.read_text()
        body=ct.fields(data,'V2-body')
        waves=ct.fields(data,'V2-cohort')
        ports=ct.fields(data,'Elastic-S')
        runs=ct.fields(data,'Elastic-run')
        checks=ct.fields(data,'V2-check')
        events=ct.fields(data,'V2-ops')
        assert len(body)==9 and len(runs)==len(checks)==len(events)==3 and len(ports)==len(waves)==3*n
        for i,(r,s,e) in enumerate(zip(runs,checks,events)):
            w=waves[i*n:(i+1)*n]
            per=ports[i*n:(i+1)*n]
            assert sorted(v['id'] for v in w)==list(range(n)) and sum(v['accept'] for v in per)==16270
            assert all(v['accept']==v['return'] for v in per) and r['graphs']==41 and r['drained']==1
            b={v['phase']:v for v in body[i*3:(i+1)*3]}
            assert b[1]['mode']==b[1]['words']==0 and b[1]['local']==25
            if arm[0] not in 'BK':
                assert all(b[k]['mode']==ord(arm[0]) for k in (2,3))
                assert 39*b[2]['local']+b[3]['local']==16245
            q=39*b[2]['words']+b[3]['words']
            assert e['expected']==e['writes']==(16245 if arm[0]=='P' else q)
            assert e['requested']-e['lost']==s['blocks']==16245*int(arm[0] not in 'BK')
            assert s['hz']==50000000
            rows.append(dict(arm=arm,inv=i+1,team=n,direct=r['direct'],dynamic=r['dynamic'],issued=r['issued'],
              cohort=sum(x['launch'] for x in w),retry=sum(x['retry'] for x in w),copy_bytes=s['copied'],
              slice_count=s['slices'],reused=r['reuse'],steady_words=b[2]['words'],end_words=b[3]['words'],
              all_assist_blocks=sum(y['assist'] for y in per),all_retries=sum(y['miss'] for y in per),
              **{k:e[k] for k in ('writes','attempts','requested','lost')},
              lost_pct=100*e['lost']/max(1,e['requested']),post_all_us=e['post_ticks']/50,
              claim_all_us=e['claim_ticks']/50,
              avg_attempt_ns=20*e['claim_ticks']/max(1,e['attempts']),
              avg_post_ns=20*e['post_ticks']/max(1,e['writes'])))
    assert len(rows)==30
    g3=one(v for v in rows if v['arm']=='G6' and v['inv']==3)
    assert g3['lost']==0 and g3['all_retries']==2 and g3['all_assist_blocks']==3
    assert [v['all_assist_blocks'] for v in rows if v['arm']=='M6']==[3,2,2]
    write('v2_ops',rows)
    write('v2_ops_median',summarize(rows,['arm'],[k for k in rows[0] if k not in ['arm','inv']],median))
    scope=[]
    for k in rows[0]:
        if k in ('all_assist_blocks','all_retries'):
            origin='Elastic-S';which='all dispatch paths incl. non-release prologue'
        elif k in ('writes','attempts','requested','lost','lost_pct','post_all_us','claim_all_us','avg_attempt_ns','avg_post_ns'):
            origin='V2-ops';which='release bitmap only'
        elif k in ('steady_words','end_words'):origin='V2-body';which='one steady or epilogue graph'
        elif k in ('copy_bytes','slice_count'):origin='V2-check';which='whole invocation'
        elif k in ('cohort','retry'):origin='V2-cohort';which='sync start only'
        elif k in ('direct','dynamic','issued','reused'):origin='Elastic-run';which='whole invocation'
        else:origin='key';which='metadata'
        scope.append(dict(field=k,origin=origin,scope=which))
    assert len(scope)==len(rows[0])
    write('v2_ops_scope',scope)
    print(len(rows),'instrumented runs')
if __name__=='__main__':collect()
