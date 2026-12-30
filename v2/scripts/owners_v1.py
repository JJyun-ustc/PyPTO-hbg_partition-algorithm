"""Trace alignment audit. Separate instrumented invocation for each V1 T count."""
from collections import Counter,defaultdict
from statistics import mean
import json,lzma
from diagnose_v1 import ROOT,rows,emit
def metrics(arm):
    ns=int(arm[-1])-1
    h=defaultdict(lambda:defaultdict(list))
    with lzma.open(ROOT/(arm+'-lanes.json.xz')) as f:
        for c,key,seq,b,e in json.load(f):
            if key>>62==1:
                h[(key>>32)&0x3fffffff][key&0xffffffff].append((c,b,e))
    # scheduler_cold_path.cpp:844-913,1003-1025. First graph's 50-wide
    # projection and 40 MIX barriers do not execute on the local program.
    assert len(h[6][5])==50 and all(len(h[g][0])==72 for g in range(7,47))
    sent=Counter((c if c<24 else (c-24)//2)%ns for g in h for i in h[g]
                 if i!=(5 if g==6 else 0) for c,b,e in h[g][i])
    counts={int(r['id']):int(r['accept']) for r in rows('owner_counts')
            if r['tag']=='traceC' and r['arm']==arm}
    assert sent==counts and sum(counts.values())==16270
    role={int(x['dst']):x['consumer'] for x in rows('steady_edges')}
    rec=[]
    for g in range(7,46):
        mix=h[g][0]
        t0=min(b for c,b,e in mix)
        t1=max(e for c,b,e in mix)
        stop=max(e for items in h[g].values() for c,b,e in items)
        for c in range(24):
            items=[(i,b,e) for i in h[g] if i for core,b,e in h[g][i] if core==c]
            lo=min(b for i,b,e in items)
            hi=max(e for i,b,e in items)
            work=sum(e-b for i,b,e in items)
            mb,= [b for core,b,e in mix if core==c]
            rec.append(dict(arm=arm,layer=g-7,core=c,owner=c%ns,mix_start_us=(mb-t0)/50,
                       post_mix_us=(lo-t1)/50,work_us=work/50,inter_us=(hi-lo-work)/50,tail_us=(stop-hi)/50,
                       cubes=len(items),qkv=sum(role[i]=='QKV' for i,b,e in items),down=sum(role[i]=='Down' for i,b,e in items)))
    print(arm,'S counts verified',dict(sorted(sent.items())))
    return rec

if __name__=='__main__':
    assert __debug__
    items=metrics('C4')+metrics('C6')
    out=[]
    for arm,j in sorted({(v['arm'],v['owner']) for v in items}):
        sub=[v for v in items if v['arm']==arm and v['owner']==j]
        out.append(dict(arm=arm,owner=j,cores=len(sub)//39,**{k:round(mean(v[k] for v in sub),5)
                        for k in list(items[0])[4:]}))
    emit('owner_cubes',items)
    emit('owner_mean',out)
