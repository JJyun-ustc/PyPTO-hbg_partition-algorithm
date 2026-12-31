"""Keep the immutable plan, the fully observed groups and one descriptive row distinct."""
from common import *
import shlex
from trial_stats import read_rows,check_balance
from series import ORDER
from session_span import extract
from setup_source import audited
from interrupted import apply
FULL='crosss direct final separate transfers upstream'.split()
EXTRA='crossdr0'

def coverage():
    doc=json.loads((ROOT/'review/stopped/early_close.json').read_bytes())
    original=ROOT/'analysis/orders.json'
    assert doc['orders']==sha(original.read_bytes()) and doc['scored']==sha(ORDER.read_bytes())
    assert doc['balanced']==FULL and doc['partial']==[EXTRA]
    assert doc['utc']=='2026-12-31 03:23:40 UTC'
    plans=json.loads(original.read_bytes())
    checked=json.loads(ORDER.read_bytes())
    ready=[x for x in plans if x['n']==25 or x['id']in FULL]
    assert checked==ready and len(ready)==30
    jobs=json.loads((ROOT/'logs/queue.json').read_bytes())
    assert len(jobs)==1155 and all(j['done'] for j in jobs)
    device=[j for j in jobs if j['dev']]
    assert device[-1]['tag']==doc['last_device']==EXTRA
    ok={j['tag']:j for j in jobs if j['status']=='completed (exit=0)'}
    for tag,digest in doc['pins'].items():
        file=ROOT/'code/v3/plans'/(tag+'.json')
        assert sha(file.read_bytes())==digest==json.loads((RAW/tag/'binding.json').read_bytes())['plan']
        for q in json.loads(file.read_bytes())['designs']:
            assert apply(q)==one(x for x in plans if x['id']==q['id'])
    detail=[];summary=[];measured={}
    for s in plans:
        k=s['id'];n=s['n']
        if n==25:continue
        check_balance([r['order']for r in s['rows']])
        total=len(s['rows'])
        wanted=total if k in FULL else int(k=='crossd')
        category='balanced'if k in FULL else 'descriptive'if wanted else 'unrun'
        for i,r in enumerate(s['rows']):
            tag=r['tag']
            assert (tag in ok)==(i<wanted),(k,tag)
            if i<wanted:
                cmd=shlex.split(shlex.split(ok[tag]['lex'])[-1])
                assert cmd==['bash','code/bench/confirmed.sh',tag,'V3','verify',str(n),s['shape'],*r['order'],'$TASK_DEVICE']
                measured[tag]=s
            else:
                assert not any(q['tag']==tag for q in jobs) and not (RAW/tag/'run.log').exists()
            detail.append(dict(batch=k,tag=tag,position=i+1,planned=total,order=' '.join(r['order']),
                 shape=s['shape'],status=category if i<wanted else 'unrun',calls=n*total if i<wanted else 0))
        summary.append(dict(batch=k,shape=s['shape'],kind=s['kind'],status=category,planned_rows=total,
            observed_rows=wanted,unrun_rows=total-wanted,workers=wanted*total,calls=wanted*total*n,
            scored_workers=wanted*total if k in FULL else 0,scored_calls=wanted*total*n if k in FULL else 0))
    actual={t for t,j in ok.items()if 'code/bench/confirmed.sh 'in j['lex']}
    assert actual==set(measured)and len(actual)==47
    assert len(summary)==29 and len(detail)==158
    assert sum(x['scored_workers']for x in summary)==380 and sum(x['scored_calls']for x in summary)==35900
    assert sum(x['unrun_rows']for x in summary)==111
    assert sorted(x['batch']for x in summary if not x['observed_rows'])==doc['unstarted']
    assert all(not j['tag'].startswith(('mainp','dutyp','hbFinal'))for j in device)
    write('cutoff_groups',summary)
    write('cutoff_rows',detail)
    return measured[EXTRA]

def single(spec):
    t=EXTRA
    desc,samples,by=read_rows(t)
    assert spec['id']=='crossd' and spec['rows'][0]['tag']==t and list(desc)==spec['rows'][0]['order']
    assert len(desc)==8 and len(samples)==520
    snap=json.loads((RAW/'pinValidation/binding.json').read_bytes())['binaries']
    workers=list(ct.records(RAW,t))
    assert len({i['device']for i,a,p in workers})==1
    plain=matrix(read('run_receipts'),['tag','label'])
    gates=matrix([q for q in plain.values()if q['mode']=='guard'],['arm','shape'])
    ex=matrix(read('executor_per_process'),['tag','arm'])
    setups=matrix(read('setup_samples'),['tag','arm'])
    tests=groups(read('all_checks'),['tag','label'])
    rows=[]
    for info,a,p in workers:
        q=plain[t,a]
        assert q['shape']=='d' and q['n']=='65' and q['probe']=='False' and q['profile']=='0'
        assert q['binary_receipt']==snap[q['build']]['receipt']==sha((p/(q['build']+'.sha')).read_bytes())
        assert q['callable_key']==snap[q['build']]['key']
        assert (p/'launcher.sha256').read_bytes()==audited().encode() and setups[t,a]['jit_count']=='0'
        assert ex[t,a]['calls']=='65'and ex[t,a]['build']==q['build']
        assert all(q['binary_receipt']==gates[a,s]['binary_receipt']for s in 'msdwe')
        assert gates[a,'d']['fixture']==q['fixture']
        assert len(tests[t,a])==6 and all(x['step']=='65'for x in tests[t,a])
        part=[r for r in samples if r['arm']==a]
        assert len(part)==65 and all(x['shape']=='d'for x in part)
        clocks,_=extract(p,part)
        rows.append(dict(**desc[a],scope='descriptive_only',span_us=clocks['span']/1000,
                         receipt=q['binary_receipt'],fixture=q['fixture']))
    assert not any(x['tag']==t for x in read('trial_process_us'))
    write('partial_d_calls_ns',samples)
    write('partial_d_process_us',rows)
    print('Cutoff verified: 46 complete-design allocations and 1 isolated d row, 111 unrun rows')
if __name__=='__main__':single(coverage())
