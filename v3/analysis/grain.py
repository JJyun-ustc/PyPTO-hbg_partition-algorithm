"""Host/device timing from raw STRACE calls; L1/B4 K4 T4 D4 and L3 cross-checks."""
from common import *
import physical
from micro import get_shells
def extract_calls(data,info):
    nn={'':'wall','.bind':'bind','.prepare_execution':'prepare','.runner_run.device_wall':'device',
        '.runner_run':'runner','.publish_image':'image'}
    inv=defaultdict(dict)
    for l in data.splitlines():
        if '[STRACE] ' not in l:continue
        d=ct.kvs(l.split('[STRACE] ')[1])
        if d['name'].removeprefix('chip.run') not in nn:continue
        k=nn[d['name'].removeprefix('chip.run')]
        rec=inv[d['inv']]
        assert k not in rec
        rec[k]=d['dur']
        if k=='device':
            assert d['dev_cnt_hz']==50000000
            rec['cycles']=d['dev_end_cycle']-d['dev_start_cycle']
            assert abs(rec['cycles']*20-rec[k])<=1
    assert set(inv)==set(range(1,info['n']+1))
    assert all(len(v)==7 for v in inv.values())
    return [dict(i=i,**{k:a/1e3 if k!='cycles' else a for k,a in rec.items()}) for i,rec in sorted(inv.items())]
def summary(tag,info,arm,p,func=ct.base_checks,warm=5):
    build,name,stdout,data,events=func(info,arm,p)
    assert info['mode']=='verify'
    calls=extract_calls(data,info)
    hot=calls[warm:]
    dx=[x['device'] for x in hot]
    v=dict(tag=tag,slot=int(p.name.split('_')[0]),arm=arm,version=build,shape=info['shape'],count=len(calls),
           bind1=calls[0]['bind'],wall1=calls[0]['wall'],dev1=calls[0]['device'],total=sum(x['wall'] for x in calls),
           mean=mean(dx),lo=min(dx),hi=max(dx),p05=quantile(dx,.05),p95=quantile(dx),sigma=stddev(dx))
    for k in ['device','wall','bind','prepare','image','runner']:v[k]=median(t[k] for t in hot)
    return v,[dict(tag=tag,arm=arm,**x) for x in calls]
def grain():
    calls=[];timing=[];per=[]
    for i in range(4):
        tag='bk4r'+str(i)
        for info,arm,p in ct.records(RAW,tag):
            v,c=summary(tag,info,arm,p)
            timing.append(v);calls+=c
    for tag in ('bkprof','bkprof3'):
        for info,arm,p in ct.records(RAW,tag):
            ct.base_checks(info,arm,p)
            if tag!='bkprof':continue
            parts=get_shells(p)
            model=ct.make(2,3 if arm[0] in 'BT' else 1)
            for g in range(7,46):
                h=parts[g]
                assert len(h)==len(model)
                finish={t:max(e for _,b,e in h[t]) for t in h}
                start={t:min(b for _,b,e in h[t]) for t in h}
                si=[t for t,x in enumerate(model) if x['head'][1]==11]
                dn=[t for t,x in enumerate(model) if x['head'][1]==12]
                end=max(dn,key=finish.get)
                base=finish[0]
                per.append(dict(tag=tag,arm=arm,layer=g-7,early=(min(start[t] for t in si)-base)/50,
                         late=(max(finish[t] for t in si)-base)/50,down=(start[min(dn,key=start.get)]-base)/50,
                         last=(finish[end]-base)/50,col=model[end]['head'][2],ordinary=(max(finish.values())-base)/50))
    assert len(timing)==16 and len(calls)==1040 and len(per)==156
    write('bk4_calls',calls)
    write('bk4_centers',timing)
    fields='device wall bind1 wall1 total bind prepare image runner'.split()
    write('bk4_summary',summarize(timing,['arm'],fields,median))
    write('bk4_intervals',per)
    write('bk4_rollup',summarize(per,['arm'],['early','late','down','last','ordinary']))
    by=matrix(timing,['tag','arm'])
    ds=[]
    for a,b in [('B4','K4'),('T4','D4')]:
        for i in range(4):
            tag='bk4r'+str(i)
            ds.append(dict(tag=tag,a=a,b=b,**{f:by[tag,b][f]-by[tag,a][f] for f in fields}))
    write('bk4_delta',ds)
    physical.calculate(RAW,['bkprof','bkprof3'],None,'bkprobe')
if __name__=='__main__':grain()
