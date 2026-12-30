"""Secondary audit. Works solely from archived original calls, bands and lanes."""
from diagnose_v1 import rows, ROOT
import csv, lzma, json
from collections import defaultdict
from statistics import mean,median

def agree(x,y,tol=0.000011):
    assert abs(float(x)-float(y))<=tol,(x,y)
def calls():
    index=defaultdict(dict)
    summaries=defaultdict(list)
    for r in rows('invocations'):
        idx=r['tag'],r['arm']
        index[idx][int(r['inv'])]=r
    for r in rows('trials'):
        trace=index[r['tag'],r['arm']]
        for label,name in [('run','host_ns'),('bind','bind_ns'),('wall','observed_ns')]:
            hot=median(int(v[name])/1000 for i,v in trace.items() if i>int(r['warm']))
            agree(hot,r[label],.000501)
            for phase,val in [('first',int(trace[1][name])/1000),('p50',hot)]:
                summaries[r['group'],r['arm'],label+'_'+phase+'_ms'].append(val/1000)
    for r in rows('summary'):
        for label in ['bind','wall','run']:
            for mode in ('first','p50'):
                col=label+'_'+mode+'_ms'
                val=median(summaries[r['group'],r['arm'],col])
                agree(val,r[col])
        if r['group'] in ('strict','final'):
            print('bind',r['group'],r['arm'],r['bind_first_ms'],r['bind_p50_ms'])
    print(len(index),'processes, all cold and hot run, device and bind medians verified')

def check_period(arm):
    data=json.load(lzma.open(ROOT/f'{arm}-lanes.json.xz'))
    assert len(data)==19208
    by_core=defaultdict(list)
    shells=defaultdict(lambda:defaultdict(list))
    for c,key,seq,b,e in data:
        assert 0<=c<72 and e>b
        by_core[c].append((seq,b,e))
        if key>>62==1:
            shells[(key>>32)&0x3fffffff][key&0xffffffff].append((c,b,e))
    for v in by_core.values():
        w=sorted(v)
        assert all(k+1==n and e<=a for (k,b,e),(n,a,t) in zip(w,w[1:]))
    band={(int(z['layer']),int(z['band'])):z for z in rows('bands') if z['arm']==arm}
    period={int(z['layer']):z for z in rows('period') if z['arm']==arm}
    assert len(band)==195 and len(period)==39
    for layer in range(39):
        h=shells[7+layer]
        first=min(b for _,b,e in h[0])
        after=max(e for _,b,e in h[0])
        stop=max(e for s in h.values() for c,b,e in s)
        nxt=min(b for _,b,e in shells[8+layer][0])
        assert len(h[0])==72 and len(set(c for c,b,e in h[0]))==72
        cube=[(c,b,e) for i in h if i for c,b,e in h[i] if c<24]
        assert len(cube)==375
        lo=min(b for c,b,e in cube)
        hi=max(e for c,b,e in cube)
        work=sum(e-b for c,b,e in cube)/24
        head=mean(min(b for c,b,e in cube if c==i)-lo for i in range(24))
        tail=mean(hi-max(e for c,b,e in cube if c==i) for i in range(24))
        span=hi-lo
        internal=span-head-tail-work
        parts=dict(mix=after-first,wait_first_cube=lo-after,mean_work=work,head_idle=head,
                   internal_idle=internal,tail_idle=tail,gap_after_cube=stop-hi,gap_to_next_mix=nxt-stop)
        agree(sum(parts.values()),nxt-first)
        for k,v in dict(**parts,period=nxt-first,idle=span-work,span=span).items():
            agree(period[layer][k],v/50)
        agree(period[layer]['busy_pct'],100*work/span)
        for j in range(5):
            v=h[176+j]
            assert len(v)==1
            q=[(b,e) for i in (184+j,189+j,194+j) for c,b,e in h[i]]
            assert len(q)==14
            down_fin=max(t for i in range(91+17*j,108+17*j) for c,b,t in h[i])
            for key,val in [('mixfin_to_downfin_us',down_fin-after),('downfin_to_dcr_us',v[0][1]-down_fin),
                            ('qkv_span_us',max(e for b,e in q)-min(b for b,e in q)),('dcr_us',v[0][2]-v[0][1]),('dcrfin_to_qkv_us',min(b for b,e in q)-v[0][2])]:
                agree(band[layer,j][key],val/50)
    print(arm,len(data),'records, 39 periods and 195 DCR -> first Q/K/V gaps reconciled')
    print(arm,'gaps p50 us',*(median(float(r[s]) for r in band.values()) for s in ('downfin_to_dcr_us','dcrfin_to_qkv_us')))
    for label in ['mixfin_to_downfin_us','downfin_to_dcr_us','dcrfin_to_qkv_us','qkv_span_us']:
        d=[[float(band[i,j][label]) for j in range(5)] for i in range(39)]
        print(arm,label,'mean min / max / spread',*(round(mean(f(x) for x in d),4) for f in (min,max,lambda x:max(x)-min(x))))
    return period

if __name__=='__main__':
    assert __debug__
    calls()
    a,b=map(check_period,['C4','C6'])
    for key in list(a[0])[2:]:
        x,y=([float(z[i][key]) for i in range(39)] for z in (a,b))
        print(key,*(round(v,6) for v in (mean(x),mean(y),mean(y)-mean(x))),sum(s<t for s,t in zip(x,y)))
