"""Separate the two host intervals around the AI CPU launch marker.
No subtraction across clock origins. Durations of the second interval and
the device are compared as an accounting identity, with signed residuals.
"""
from common import *
from source_delta import restore
from fractions import Fraction as F
from grain import extract_calls
import tarfile
LOG='chip.run.runner_run'
MARK=LOG+'.aicpu_launch'
DEVICE=LOG+'.device_wall'
PATHS=['src/common/worker/native_run_execution.h',
       'src/common/platform/onboard/host/c_api_shared.cpp',
       'src/a2a3/platform/onboard/host/device_runner.cpp']

def sources():
    trees=restore()
    for name,file in [('O','code/versions/base.tar.xz'),('R','code/native/R.tar.xz')]:
        proof=matrix(read(name,ROOT/'code/native'),['path'])
        trees[name]={}
        with tarfile.open(ROOT/file) as t:
            for path in PATHS:
                u=ROOT/'code/native/official'/path
                raw=u.read_bytes() if name=='O' and u.is_file() else t.extractfile(path).read()
                assert sha(raw)==proof[path,]['sha256']
                trees[name][path]=raw
    base={};lines=[]
    for tag in ['F','V','C','D2','O','R']:
        a,b,c=[trees[tag][k] for k in PATHS]
        assert a.index(b'result.rc = std::forward<AicoreSubmit>(submit_aicore)(sink);') < a.index(
            b'result.rc = std::forward<AicpuSubmit>(submit_aicpu)(sink);')
        s=b.index(b'state->runner_trace_start_ns = STRACE_NOW_NS();')
        e=b.index(b'state->runner->launch_execution(',s)
        assert s<b.index(b'state->runner->enter_run_thread()',s)<e
        stop=b.index(b'static void emit_native_run_runner_wall(')
        end=b.index(b'state->runner_trace_start_ns = 0;',stop)
        assert b'STRACE_HOST_SPAN_AT("chip.run.runner_run", state->runner_trace_start_ns, end_ns - state->runner_trace_start_ns, 1);' in b[stop:end]
        start=c.index(b'LaunchTransactionResult result = exact_launch_transaction(')
        point=b'STRACE_HOST_SPAN_AT("chip.run.runner_run.aicpu_launch", STRACE_NOW_NS(), 0, 2);'
        assert c.count(point)==1
        mark=c.index(point)
        core=c.index(b'int launch_rc = launch_aicore_kernel(',start)
        submit=c.index(b'int launch_rc = launch_aicpu_payload(',mark)
        assert start<core<mark<submit
        assert c[mark+len(point):submit].strip()==b''
        for stage,k,raw,i,j in [('dispatch',0,a,0,len(a)),('begin',1,b,s,e),('end',1,b,stop,end),('callbacks',2,c,start,submit)]:
            block=raw[i:j]
            same=base.setdefault(stage,block)==block
            assert same or (tag=='R' and stage=='callbacks')
            lines.append(dict(label=tag,step=stage,path=PATHS[k],sha=sha(block),n=len(block),
                first=1+raw[:i].count(b'\n'),same_as_F=int(same),**(dict(core=1+c[:core].count(b'\n'),
                marker=1+c[:mark].count(b'\n'),submit=1+c[:submit].count(b'\n')) if stage=='callbacks' else {})))
    # The two diagnostic header families are separately proved by timer_scope.
    for f in sorted((ROOT/'code/v3/arms').glob('Z*.json')):
        meta=json.loads(f.read_bytes())
        if meta['flags']['DIAG'] or meta.get('observer'):continue
        assert set(PATHS).isdisjoint(meta['overlays']),f.name
    write('runner_positions',lines)

def decode(text,n):
    d={}
    for line in text.splitlines():
        if '[STRACE] ' not in line or 'name=chip.run' not in line:continue
        z=ct.kvs(line.split('[STRACE] ')[1]);k=z['name']
        if k not in ['chip.run',LOG,MARK,DEVICE]:continue
        key=z['inv'],k
        assert key not in d
        d[key]=z
    assert len(d)==4*n
    obs=[]
    for i in range(1,n+1):
        wall,r,m,t=[d[i,k] for k in ['chip.run',LOG,MARK,DEVICE]]
        assert m['dur']==0 and m['depth']==2 and r['depth']==1 and wall['depth']==0
        assert wall['ts']<=r['ts']<=m['ts']<=r['ts']+r['dur']<=wall['ts']+wall['dur']
        pre=m['ts']-r['ts']
        post=r['dur']-pre
        rem=post-t['dur']
        obs.append(dict(prefix=pre,suffix=post,remainder=rem,device=t['dur'],runner=r['dur'],
                        extra=r['dur']-t['dur'],wall=wall['dur']))
    return obs
def fieldmean(v,k):return F(sum(r[k] for r in v),len(v))
def summarize(scope,kind,batch,tag,arm,calls,samples,raw,out):
    assert len(calls)==len(samples)
    n=len(calls);cut=1 if scope=='audit' else 5
    key=dict(scope=scope,kind=kind,batch=batch,tag=tag,arm=arm)
    for i,(r,x) in enumerate(zip(calls,samples),1):
        assert [r[k] for k in ('runner','device','wall')]==[x[k] for k in ('runner','device','wall')]
        assert r['extra']==r['prefix']+r['remainder']
        raw.append(dict(**key,i=i,**r))
    start=calls[0]
    mean0={k:fieldmean(calls[cut:],k) for k in start}
    diff={k:start[k]-mean0[k] for k in start}
    for part,v in [('first',start),('later',mean0),('penalty',diff)]:
        assert v['runner']==v['device']+v['extra']==v['prefix']+v['suffix']
        assert v['extra']==v['prefix']+v['remainder']
        out.append(dict(**key,part=part,n=n,after=cut,
                        **{k:round(float(F(x)/1000),9) for k,x in v.items()}))

def run():
    sources()
    raw=[];out=[]
    source=groups(read('trial_calls_ns'),['tag','arm'])
    for (tag,arm),rows in sorted(source.items()):
        path=one((RAW/tag).glob('[0-9]*_'+arm))
        text=(path/'full.log').read_text(errors='replace')
        n=len(rows)
        assert [int(z['i']) for z in rows]==list(range(1,n+1))
        obs=decode(text,n)
        samp=[{k:int(r[k]) for k in ('runner','device','wall')} for r in rows]
        summarize('timed',one({r['kind'] for r in rows}),one({r['batch'] for r in rows}),tag,arm,obs,samp,raw,out)
    for tag in ['coldA','coldB','coldC','coldD']:
        workers=list(ct.records(RAW,tag))
        assert len(workers)==8
        for info,arm,path in workers:
            text=(path/'full.log').read_text(errors='replace')
            assert info['mode']=='audit' and info['n']==6
            calls=extract_calls(text,info)
            samp=[{k:round(r[k]*1000) for k in ('runner','device','wall')} for r in calls]
            summarize('audit','audit','cold',tag,arm,decode(text,6),samp,raw,out)
    write('runner_calls_ns',raw)
    write('runner_invocations',out)
    summary=[]
    for idx,panel in groups(out,['scope','kind','batch','arm','part']).items():
        for k in 'prefix suffix remainder device runner extra wall'.split():
            vals=[z[k] for z in panel]
            summary.append(dict(zip(['scope','kind','batch','arm','part'],idx),metric=k,n=len(panel),
                 lo=min(vals),hi=max(vals),mid=median(vals),avg=mean(vals),positive=sum(t>0 for t in vals)))
    write('runner_startup',summary)
    print('Runner markers in',len(raw),'calls,',len(source),'timed and 32 audit processes')
if __name__=='__main__':run()
