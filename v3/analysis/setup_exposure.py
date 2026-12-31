"""Sensitivity to setup before the measured chip.run interval.
The three non-overlapping brackets are neither a process stopwatch nor JIT.
Never pool setup or these composite measures into the device comparisons.
"""
from common import *
from series import ORDER
from trial_stats import stats
from decimal import Decimal
from itertools import accumulate
from source_delta import restore
from setup_source import audited
import tarfile
from session_horizon import ledger

PAT=('fixture_ms','cache_only_ms','materialize_upload_ms')
def check_source():
    filename='examples/a2a3/tensormap_and_ringbuffer/qwen3_14b_decode/main.py'
    src=restore()
    driver=src['F'][filename]
    for k in ('C','V','D2'):assert src[k][filename]==driver
    for p in (ROOT/'code/v3/arms').glob('Z*.json'):
        assert filename not in json.loads(p.read_bytes())['overlays']
    for label,source in [('R',ROOT/'code/native/R.tar.xz'),('O',ROOT/'code/versions/base.tar.xz')]:
        with tarfile.open(source,'r:xz') as pkg:assert pkg.extractfile(filename).read()==driver
    assert not (ROOT/'code/native/official'/filename).exists()
    assert sha(driver)=='400551dbaa617a14298b8602e821c2c9273509ebaf3ccd35f686ac0c8b552589'
    start=driver.rindex(b'chip = compile_chip_callable_spec(')
    first=driver.index(b'worker.init()',start)
    batch=driver.index(b'_upload_fixture(',first)
    last=driver.rindex(b'_upload_fixture(')
    step=driver.index(b'worker.run(chip_handle, task_args, config)')
    assert start<first<batch<last<step
    launcher=(ROOT/'code/bench/paired_setup.py').read_bytes()
    assert launcher.index(b'fixture = torch.load(')<launcher.index(b'rc = entry.main(opt)')
    assert audited()
def ns(x):
    z=Decimal(x)*1000000
    assert z==int(z)
    return int(z)

def metrics(t,rows,obs):
    s=[int(r['wall']) for r in rows]
    assert len(s)==int(rows[-1]['i']) and all(v>0 for v in s)
    assert list(accumulate(s))==[int(r['cum']) for r in rows]
    f,c,u=(ns(t[k]) for k in PAT)
    assert min(f,c,u)>0 and int(t['jit_count'])==0
    assert [f,c,u]==obs
    return dict(fixture=f,cache=c,upload=u,setup=f+c+u,first=s[0],total=sum(s),
                with_cache=sum(s)+c,with_fixture=sum(s)+f+c,
                with_setup=sum(s)+f+c+u,first_setup=s[0]+f+c+u)

def measure(specs,source,events):
    setups=matrix(source,['tag','arm'])
    calls=groups(events,['tag','arm'])
    process={};raw=[];pairs=[];out=[]
    fields=['fixture','cache','upload','setup','first','total','with_cache','with_fixture','with_setup','first_setup']
    for spec in specs:
        name=spec['id'];arms=spec['arms']
        tags=[t['tag'] for t in spec['rows']]
        for tag in tags:
            for info,a,path in ct.records(RAW,tag):
                k=tag,a
                assert k not in process and info['n']==spec['n']==len(calls[k])
                source=one(r for r in (path/'stdout.log').read_text(errors='replace').splitlines() if r.startswith('SETUP '))
                process[k]=metrics(setups[k],calls[k],list(map(int,source.split()[1:])))
                assert set(process[k])==set(fields)
                raw.append(dict(group=name,tag=tag,arm=a,**process[k]))
        for a,b in spec['pairs']:
            recap=defaultdict(list)
            head=dict(group=name,base=a,candidate=b,n=spec['n'])
            for tag in tags:
                left=process[tag,a];right=process[tag,b]
                d={f:left[f]-right[f] for f in fields}
                assert d['with_setup']==d['total']+d['setup']==d['with_fixture']+d['upload']==(
                    d['with_cache']+d['fixture']+d['upload'])
                assert d['first_setup']==d['setup']+d['first']
                gaps=[int(x['cum'])-int(y['cum']) for x,y in zip(calls[tag,a],calls[tag,b])]
                adjusted=[z+d['setup'] for z in gaps]
                assert len(adjusted)==spec['n'] and adjusted[-1]==d['with_setup'] and adjusted[0]==d['first_setup']
                h,_=ledger(adjusted)
                flip=int((d['total']>0)!=(d['with_setup']>0))
                pairs.append(dict(**head,tag=tag,**d,flip=flip,setup_held_from=h['settle']))
                for f in fields:recap[f].append(d[f])
                recap['flip'].append(flip)
            for f in fields:
                v=recap[f]
                r=stats(v)
                out.append(dict(**head,coverage=f,rows=r['rows'],wins=r['wins'],ties=r['ties'],
                    median_ms=r['delta']/1e6,mean_ms=r['mean_delta']/1e6,lo_ms=r['ci_lo']/1e6,hi_ms=r['ci_hi']/1e6,
                    worst_ms=r['worst']/1e6,best_ms=r['best']/1e6,flips=sum(recap['flip']) if f=='with_setup' else ''))
    assert set(process)==set(setups)==set(calls)
    return raw,pairs,out

def run(scope=None):
    check_source()
    specs=[q for q in json.loads(ORDER.read_bytes()) if q['n']>=65 and (not scope or q['id'] in scope)]
    wanted={s['id'] for s in specs}
    if scope:assert wanted==set(scope)
    src=[t for t in read('setup_samples') if t['group'] in wanted]
    calls=[q for q in read('trial_calls_ns') if q['batch'] in wanted]
    raw,pairs,out=measure(specs,src,calls)
    if not scope:assert len(raw)==380 and len(calls)==35900
    for label,items in [('process_ns',raw),('pair_ns',pairs),('summary',out)]:
        write('setup_exposure_'+label,items)
    print('Nonoverlapping setup brackets',len(raw),'processes',len(pairs),'paired comparisons')
if __name__=='__main__':run()
