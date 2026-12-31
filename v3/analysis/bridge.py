"""Interleaved diagnostic, a 4x4 Williams block, 16 profiled and 80 reference calls per arm.
The residual between clock-local durations is a boundary term, not a cache measurement.
"""
from common import *
import physical
from grain import extract_calls
from ledger import mid
cols='first mix_max mix_extra to_cube cube_work head inter tail after_cube to_next_mix end'.split()
def extrema(q,key,suff,results):
    tasks=defaultdict(list)
    for c,k,j,b,e,*_ in q['aicore_tasks']:tasks[k].append((b,e,c))
    ws=sorted((min(a[0] for a in r),r) for k,r in tasks.items() if len(r)==72 and len(set(a[2] for a in r))==72)
    assert len(ws)==40
    for i,(start,wave) in enumerate(ws):
        vec=[(a,b,c) for a,b,c in wave if c>=24]
        cube=[(a,b,c) for a,b,c in wave if c<24]
        assert len(vec)==48 and len(cube)==24
        for kind,group in [('MIX',wave),('C',cube),('V',vec)]:
            w=sorted(((b-start)/50,(a-start)/50,c) for a,b,c in group)
            d=w[-1][0]-w[-2][0]
            results.append(dict(**key,layer=i,kind=kind,last=w[-1][2],last_start=w[-1][1],finish=w[-1][0],
                         gap=d,solo5=min(5,d),spread=w[-1][0]-w[0][0],mean=mean(t[0] for t in w),
                         feature=int(w[-1][2]<24)))
def run():
    out=defaultdict(list)
    items=[]; extra=[];calls=[]
    idx=(8,14,20,26)
    tags=['warmb'+str(i) for i in range(4)]
    for tag in tags:
        for info,arm,p in ct.records(RAW,tag):
            assert info['mode']=='bridge' and info['n']==29 and info['shape']=='m'
            stdout=(p/'stdout.log').read_text()
            data=(p/'full.log').read_text(errors='replace')
            assert '[qwen] PASSED' in stdout and 'verified prebuilt callable' in stdout and 'Traceback' not in data
            assert len(re.findall('^CHECK .* PASS$',stdout,re.M))==len(re.findall('^DIRECT .* PASS$',stdout,re.M))==3
            assert re.findall('PRESERVE 29 (.)_cache 3606446080 bits_equal=1',stdout)==['k','v']
            assert re.findall(r'BRIDGE (\d+) level (\d+)',stdout)==[(str(i),str(int(i in idx))) for i in range(1,30)]
            xx=extract_calls(data,info)
            for x in xx:calls.append(dict(tag=tag,arm=arm,profile=int(x['i'] in idx),**x))
            for i in idx:
                ref=[x for x in xx if i-2<=x['i']<=i+3 and x['i']!=i]
                assert len(ref)==5 and all(x['i']>5 for x in ref)
                yy=xx[i-1];assert yy['i']==i
                proot=p/('probe'+str(i))
                key=dict(tag=tag,arm=arm,i=i)
                physical.collapse(proot,key,out)
                top=out['rollup'][-1]
                assert top['n']==19208
                extrema(tracefile(proot),key,i,extra)
                plain=median(x['device'] for x in ref)
                delta=yy['device']-plain
                nonkernel=yy['device']-top['total']
                r=dict(**key,plain=plain,observed=yy['device'],profile_premium=delta,nonkernel=nonkernel,
                    core=top['total'],**{j:top[j] for j in cols})
                assert abs(sum(r[j] for j in cols)+nonkernel-delta-plain)<1e-5
                items.append(r)
    assert len(items)==64 and len(calls)==464
    write('bridge_time',calls)
    write('bridge_solo',extra)
    write('bridge_solo_mean',summarize(extra,['arm','kind'],['feature','last_start','finish','gap','solo5','spread','mean']))
    write('bridge_core',out['intervals'])
    write('bridge_calls',items)
    fields=['plain','observed','profile_premium','nonkernel','core',*cols]
    centers=[]
    for (t,a),v in groups(items,['tag','arm']).items():
        centers.append(dict(tag=t,arm=a,**mid(v,'plain',fields)))
    write('bridge_centers',centers)
    ranks={k[0]:mid(v,'plain',fields) for k,v in groups(centers,['arm']).items()}
    avgs={k[0]:{f:mean(t[f] for t in v) for f in fields} for k,v in groups(items,['arm']).items()}
    write('bridge_table',[dict(arm=k,**v) for k,v in ranks.items()])
    diffs=[]
    for stat,vals in [('mid',ranks),('mean',avgs)]:
        for a,b in [('F4','D4'),('D4','D6'),('F4','F6'),('F6','D6')]:
            ps=matrix(centers,['tag','arm'])
            d={f:vals[b][f]-vals[a][f] for f in fields}
            assert abs(sum(d[j] for j in cols)+d['nonkernel']-d['profile_premium']-d['plain'])<1e-5
            yy=[ps[t,b]['plain']-ps[t,a]['plain'] for t in tags]
            diffs.append(dict(stat=stat,a=a,b=b,**d,paired=median(yy),lo=min(yy),hi=max(yy)))
    write('bridge_delta',diffs)
    print('bridge',len(items),'sets,',len(out['intervals']),'full layer intervals')
if __name__=='__main__':run()
