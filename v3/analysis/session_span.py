"""Audit successful Williams clocks and measure host intervals between calls.
The published ts coordinates have a per-process origin. Durations, ordering
and inter-call gaps are invariant to that shift. Device cycles use a separate origin.
"""
from common import *
from series import ORDER
from trial_stats import stats
from session_horizon import ledger
CPU={'chip.run':'wall','chip.run.bind':'bind','chip.run.publish_image':'image',
    'chip.run.prepare_execution':'prepare','chip.run.runner_run':'runner'}
DEVICE='chip.run.runner_run.device_wall'
START='chip.run.runner_run.aicpu_launch'
public=(ROOT/'evidence/PUBLIC.json').is_file()

def extract(path,xs):
    data=(path/'full.log').read_bytes()
    if not public:
        assert data==(path/'stdout.log').read_bytes()+(path/'stderr.log').read_bytes(),path
        assert not any(tok in data for tok in (b'[HOSTLOG_DROPS]',b'Traceback',b'RUNNER FAILED',
                            b'READY_QUEUE_OVERFLOW',b'aclrtSynchronizeStream failed',b'[FATAL]')),path
    calls=defaultdict(dict)
    for line in data.decode('utf8',errors='replace').splitlines():
        if '[STRACE] ' not in line:continue
        d=ct.kvs(line.split('[STRACE] ')[1])
        t=d['name']
        if t not in CPU and t not in (DEVICE,START):continue
        assert t not in calls[d['inv']] and d['dur']>=0
        assert d['depth']==(0 if t=='chip.run' else 2 if t in (DEVICE,START) else 1)
        calls[d['inv']][t]=d
    assert set(calls)==set(range(1,len(xs)+1))
    begin=prev=prev_device=None
    total=0;gaps=[];seq=[];launches=[];delays=[];dgaps=[]
    for i,q in enumerate(xs,1):
        a=calls[i]
        assert int(q['i'])==i and len(a)==7,(path,i,tuple(a))
        assert all(a[t]['dur']==int(q[k]) for t,k in CPU.items())
        d=a[DEVICE]
        assert d['dur']==int(q['device']) and d['dev_cnt_hz']==50_000_000 and d['clk']=='dev'
        assert d['dev_end_cycle']-d['dev_start_cycle']==int(q['cycles'])
        entry=a['chip.run']['ts']
        end=entry+int(q['wall'])
        if begin is None:begin=entry
        if prev is not None:
            gaps.append(entry-prev)
            dgaps.append(d['dev_start_cycle']-prev_device)
            assert min(gaps[-1],dgaps[-1])>=0,(path,i,gaps[-1],dgaps[-1])
        prev=end;prev_device=d['dev_end_cycle']
        current=entry
        for name in list(CPU)[1:]:
            m=a[name]
            assert current<=m['ts']<=m['ts']+m['dur']<=end,(path,i,name)
            current=m['ts']+m['dur']
        launch=a[START]['ts']
        runner=a['chip.run.runner_run']
        assert runner['ts']<=launch<=current
        launches.append(launch-runner['ts'])
        delays.append(end-current)
        total+=int(q['wall'])
        seq.append(end-begin)
        assert int(q['cum'])==total and seq[-1]==total+sum(gaps)
    return dict(total=total,span=seq[-1],gaps=sum(gaps),max_gap=max(gaps),min_gap=min(gaps),
        gap_p50=median(gaps),min_device_gap_cycles=min(dgaps),prelaunch_sum=sum(launches),return_sum=sum(delays)),seq

def run(scope=None):
    specs=[s for s in json.loads(ORDER.read_bytes()) if s['n']>=65 and (not scope or s['id'] in scope)]
    all_rows=[];contrasts=[];summaries=[];prefix=[]
    wanted={s['id'] for s in specs}
    data=groups([q for q in read('trial_calls_ns') if q['batch'] in wanted],['tag','arm'])
    count=0
    for sp in specs:
        g=sp['id'];n=sp['n']
        by={};seq={}
        for row in sp['rows']:
            tag=row['tag']
            for i,a in enumerate(row['order'],1):
                key=tag,a
                samples=data[key]
                assert len(samples)==n
                by[key],seq[key]=extract(RAW/tag/(str(i)+'_'+a),samples)
                all_rows.append(dict(batch=g,tag=tag,arm=a,n=n,**by[key]))
                for i,(span,r) in enumerate(zip(seq[key],samples),1):
                    prefix.append(dict(batch=g,tag=tag,arm=a,i=i,span=span,cumulative_gap=span-int(r['cum'])))
                count+=n
        for a,b in sp['pairs']:
            info=dict(batch=g,base=a,candidate=b,n=n)
            rows=[]
            for row in sp['rows']:
                t=row['tag'];p=by[t,a];q=by[t,b]
                ds={x:p[x]-q[x] for x in ('total','span','gaps','prelaunch_sum','return_sum')}
                assert ds['total']+ds['gaps']==ds['span']
                h,_=ledger([u-v for u,v in zip(seq[t,a],seq[t,b])])
                assert ds['span']==h['net_ns']
                rows.append(dict(**info,tag=t,**ds,sustained=h['settle'],flipped=int((ds['total']>0)!=(ds['span']>0))))
            contrasts.extend(rows)
            v=stats([r['span'] for r in rows])
            summaries.append(dict(**info,rows=len(rows),wins=v['wins'],ties=v['ties'],median_ms=v['delta']/1e6,
                lo_ms=v['ci_lo']/1e6,hi_ms=v['ci_hi']/1e6,flips=sum(t['flipped'] for t in rows),
                median_gap_ms=median(t['gaps'] for t in rows)/1e6,mean_gap_ms=mean(t['gaps'] for t in rows)/1e6))
    assert len(data)==len(all_rows)
    if not scope:assert len(all_rows)==380 and count==35900
    assert len(prefix)==count
    write('span_prefix_ns',prefix)
    write('span_workers_ns',all_rows)
    write('span_contrasts_ns',contrasts)
    write('span_summary',summaries)
    print('Launch and clock order checks',len(all_rows),'processes',count,'calls',len(contrasts),'row comparisons')
if __name__=='__main__':run()
