"""One-owner stream census and mixed-graph handoff. Level 3, AI CPU domain only."""
from common import *
import probe
sys.path.insert(0,str(ROOT/'code/v3'))
from make import read_arm
ARMS='ZMG16 ZMV16 ZMD16 ZMX16 ZMG26 ZMV26 ZMD26 ZMX26'.split()
PARENTS='ZWM1 ZWEM1 ZWDM ZWED ZWM2 ZWEM2 ZWD2 ZWED2'.split()

def diff():
    assert len(ARMS)==len(PARENTS)==8
    for a,b in zip(ARMS,PARENTS):
        x=read_arm(a[:-1]);y=read_arm(b)
        assert x['parent']==b and x['flags']==dict(y['flags'],DIAG=7)
        changes=[k.rsplit('/',1)[1] for k in x['overlays'] if x['overlays'][k]!=y['overlays'].get(k)]
        assert not set(y['overlays'])-set(x['overlays'])
        assert sorted(changes)==['scheduler_dispatch.cpp','v3_flush.h']

def decode(key,conf,streams,lines,start,out):
    dual=conf['PREP']==5
    expect=[3,4] if dual else [3]
    workers=matrix(lines,['tid'])
    assert sorted(i for i, in workers)==expect
    seen={}
    for s in streams:
        t=s['scheduler_id']
        phase=[r for r in s['records'] if r['kind']=='graph_prepare']
        if not phase:continue
        assert t not in seen and t in expect
        assert s['capture']['committed']==len(phase)==len(s['records'])
        assert not s['capture']['dropped'] and not s['capture']['truncated']
        seen[t]=phase
    assert sorted(seen)==expect,(key,sorted(seen),expect)
    spans={};cells=0
    for tid in expect:
        first=None;work=total=seq=0
        last=None
        trial=seen[tid]
        owner=workers[tid,]
        for g in range(tid-3,41,2 if dual else 1):
            n=(8 if g==0 else 289 if g==40 else 309)
            expected=min(n,12)
            num_slices=1+math.ceil((n-expected)/32)
            u=0;elapsed=0
            for j in range(num_slices):
                p=trial[seq];seq+=1
                b=p['start_cycles'];e=p['end_cycles'];w=p['tasks_processed']
                assert (last is None or last<=b) and b<e and w==min(12 if not j else 32,n-u)
                assert p['task_id']==g+6
                if first is None:first=b
                if not j:begin=b;initial=e-b
                elapsed+=e-b
                out['slices'].append(dict(**key,owner=tid,g=g+6,number=j,before=u,after=u+w,
                    start=(b-start)/50,end=(e-start)/50,elapsed=(e-b)/50))
                u+=w;last=e
            assert u==n and g not in spans
            total+=u;cells+=u;work+=elapsed
            spans[g]=(begin,last)
            out['graph'].append(dict(**key,owner=tid,g=g+6,n=n,slices=num_slices,
                start=(begin-start)/50,end=(last-start)/50,first=initial/50,thread=elapsed/50,span=(last-begin)/50))
        assert total==owner['tasks']==([6168,6180][tid-3] if dual else 12348)
        assert work==owner['work'] and seq==len(trial)==owner['slices']==(220 if dual else 440)
        assert owner['reads']==owner['wait']==owner['expires']==0
        out['worker'].append(dict(**key,tid=tid,elapsed=work/50,tasks=total,slices=seq,span=(last-first)/50,
                    first=(first-start)/50,last=(last-start)/50,unmarked=(last-first-work)/50))
    assert cells==12348 and len(spans)==41
    begin=min(b for b,e in spans.values())
    end=max(e for b,e in spans.values())
    def overlap(begin,end,other):
        lo,hi=other
        return max(0,min(end,hi)-max(begin,lo))
    workload=sum(r['work'] for r in lines)
    apart=sum(overlap(*spans[i],spans[j]) for i in range(41) for j in range(i))
    assert sum(e-b for b,e in spans.values())-apart<=end-begin
    assert 0<=apart<=end-begin
    out['span'].append(dict(**key,workers=len(workers),busy=workload/50,first=(begin-start)/50,last=(end-start)/50,
            span=(end-begin)/50,concurrency=workload/(end-begin),overlap=apart/50,
            first_pair_overlap=overlap(*spans[0],spans[1])/50,first_two_end=(max(spans[i][1] for i in (0,1))-start)/50))

def test():
    diff()
    for pp in (3,5):
        data=[];markers=[]
        for tid in ([3] if pp==3 else [3,4]):
            stream=[]
            for g in range(tid-3,41,2 if pp==5 else 1):
                n=8 if not g else 289 if g==40 else 309
                i=0
                while n:
                    k=min(12 if i==0 else 32,n);i+=1
                    t=2*len(stream)+tid
                    stream.append(dict(kind='graph_prepare',start_cycles=t,end_cycles=t+1,task_id=6+g,tasks_processed=k))
                    n-=k
            markers.append(dict(tid=tid,slices=len(stream),tasks=sum(r['tasks_processed'] for r in stream),
                                work=len(stream),reads=0,wait=0,expires=0))
            data.append(dict(scheduler_id=tid,records=stream,capture=dict(committed=len(stream),dropped=0,truncated=False)))
        def check():decode({},dict(PREP=pp),data,markers,3,defaultdict(list))
        check()
        for ex,k in [(markers[0],'work'),(data[0]['records'][0],'tasks_processed'),(data[0]['records'][-1],'task_id'),
                     (data[0]['records'][-1],'start_cycles'),(data[0]['capture'],'dropped')]:
            ex[k]+=1
            try:check()
            except AssertionError:pass
            else:raise AssertionError('bad '+k)
            ex[k]-=1
def run():
    test()
    if '--selftest' in sys.argv:return
    out=defaultdict(list)
    for tag,order in [('mgAp3',ARMS),('mgB2p3',ARMS[::-1])]:
        records=list(ct.records(RAW,tag))
        assert [a for _,a,_ in records]==order
        for _,a,p in records:
            q=tracefile(p)
            assert q['chip_swimlane_level']==3
            lines=probe.parse_lines((p/'events.log').read_text(errors='replace'),'V3-prep')
            streams=q['scheduler_records']['streams']
            assert {s['scheduler_id'] for s in streams}>={0,1,2,5}
            marker=min(r[2] for r in q['scheduler_tasks']['records'])
            decode(dict(tag=tag,arm=a,parent=PARENTS[ARMS.index(a)]+'6'),probe.flags(a),streams,lines,marker,out)
    assert len(out['slices'])==440*16
    for k,v in out.items():write('materializer_'+k,v)
    print('Checked M streams',len(out['worker']),'slices',len(out['slices']))
if __name__=='__main__':run()
