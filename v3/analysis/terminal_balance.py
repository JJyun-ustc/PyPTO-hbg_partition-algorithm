"""Two disjoint decompositions of the measured 72-slot span.
MIX service includes stalls. Internal phase identities are not inferred.
"""
from common import *
import stages,probe
from itertools import combinations
BASE='ZKA2 ZFD1 ZFD2 ZFD3'.split()
ORDER=[a+w for w in '46' for a in BASE]
INDEX='tag arm level'.split()
def near(a,b):
    assert abs(a-b)<1e-5,(a,b)
def split(starts,ends):
    assert len(starts)==len(ends)==72 and all(a<b for a,b in zip(starts,ends))
    s,e=min(starts),max(ends)
    cube=max(ends[:24])
    vectors=sorted(ends[24:])
    mark=max(cube,vectors[31])
    live=[b-a for a,b in zip(starts,ends)]
    # All span identities in integer device ticks before conversion.
    head=sum(v-s for v in starts);tail=sum(e-v for v in ends)
    assert head+sum(live)+tail==72*(e-s)
    assert 0<=e-s-max(live)<=max(starts)-s
    assert 0<=sum(t>mark for t in ends)<=16
    assert s<=cube<=mark<=e
    times=sorted(ends)
    edge=max(0,vectors[32]-mark)
    assert edge<=e-mark
    gaps=[t-u for u,t in zip(times,times[1:])]
    unique=int(edge>0 and edge==max(gaps) and gaps.count(edge)==1)
    if unique:assert gaps[55]==edge and sum(v>mark for v in vectors)==16
    return dict(mix=(e-s)/50,skew=(max(starts)-s)/50,
        startpad=head/3600,occupied=sum(live)/3600,endpad=tail/3600,
        longest=max(live)/50,align=(e-s-max(live))/50,
        cube=(cube-s)/50,vector_many=(mark-cube)/50,vector16=(e-mark)/50,
        gap16=edge/50,unique16=unique,later=int(e>cube),simultaneous=int(e==cube==vectors[-1]))

def inspect(tag,a,q,totals,allrows,roll,env,waves):
    level=q['chip_swimlane_level']
    assert q['metadata']['clock_freq_hz']==50000000
    lead=dict(tag=tag,arm=a,level=level)
    key=tag,a,str(level)
    start=min(w[3] for w in q['aicore_tasks']);end=max(w[4] for w in q['aicore_tasks'])
    cohorts=defaultdict(dict);last=defaultdict(list)
    for w in stages.decode(q,probe.flags(a)).values():
        if w.kind=='Mix':
            assert w.c not in cohorts[w.layer]
            cohorts[w.layer][w.c]=w
        if w.kind in ('Q','K','V'):last[w.layer].append(w.end)
    prev=start
    rows=[]
    for layer in range(40):
        group=cohorts[layer]
        assert len(group)==72 and len(last[layer])==70
        starts=[group[i].start for i in range(72)]
        ends=[group[i].end for i in range(72)]
        qe=max(last[layer])
        assert prev<=qe<=min(starts)
        row=split(starts,ends)
        row.update(to_q=(qe-prev)/50,q_to_start=(min(starts)-qe)/50)
        wave=waves[key+(str(layer),)]
        for origin,name in [('mix','duration'),('q_to_start','startQ'),('cube','finish_cube'),('longest','longest')]:
            near(row[origin],float(wave[name]))
        if layer:near((max(ends)-prev)/50,float(env[key+(str(layer-1),)]['cycle']))
        prev=max(ends)
        rows.append(row)
        allrows.append(dict(**lead,layer=layer,**row))
    merged={k:sum(r[k] for r in rows) for k in rows[0]}
    merged['first_q']=rows[0]['to_q']
    merged['later_q']=merged['to_q']-merged['first_q']
    merged['exit']=(end-prev)/50
    merged['total']=(end-start)/50
    near(merged['total'],float(roll[key]['total']))
    for keys in ('cube vector_many vector16','startpad occupied endpad','longest align'):
        near(merged['mix'],sum(merged[k] for k in keys.split()))
    near(merged['total'],sum(merged[k] for k in ('first_q','later_q','q_to_start','mix','exit')))
    totals.append(dict(**lead,**merged))
def test():
    # Last 16 vectors all after last cube, then tied with cubes, then just a late cube.
    s=[0]*72;e=[120]*56+[170]*16
    y=split(s,e)
    assert y['unique16']==1 and y['gap16']==y['vector16']==1 and not y['align']
    e[0]=170
    y=split(s,e)
    assert y['gap16']==y['vector16']==0 and y['simultaneous']
    s[0]=20;e[0]=180
    y=split(s,e)
    assert not y['later'] and y['align']==.2
    y=split([0]*72,[60]*24+[70]*32+[80]*16)
    assert y['vector_many']==y['vector16']==.2 and not y['unique16']
    x=10**14
    assert y==split([x]*72,[x+60]*24+[x+70]*32+[x+80]*16)

def run():
    test()
    trial='--selftest' in sys.argv
    legacy='--history' in sys.argv
    if trial and not legacy:return
    runs='i1mp1 i1mp2 i1mp3'.split() if legacy else ['i2fp'+l for l in '123']
    def source(name,layer=False):
        return matrix([r for r in read(name) if r['tag'] in runs],INDEX+(['layer'] if layer else []))
    roll=source('probe_rollup')
    env=source('envelope_layers',True)
    waves=source('launch_wave',True)
    totals=[];rows=[];pairs=[];fit=[]
    for tag in runs:
        rec=list(ct.records(RAW,tag))
        if not legacy:assert [r[1] for r in rec]==ORDER
        for _,a,p in rec:
            if a[0] in 'FZ':
                inspect(tag,a,tracefile(p),totals,rows,roll,env,waves)
    print('Partitioned span identities',len(totals),'runs',len(rows),'layers')
    if legacy:return
    assert len(rows)==960 and len(totals)==24
    meta=matrix(totals,INDEX)
    trials=matrix([r for r in read('trial_pair') if r['batch']=='i2f'],['base','candidate','metric'])
    keys=[k for k in totals[0] if k not in INDEX]
    for tag in runs:
        for w in '46':
            vals=[meta[tag,a+w,int(tag[-1])] for a in BASE]
            diff={}
            for i,j in combinations(range(4),2):
                u,v=vals[i],vals[j];b=u['arm'];a=v['arm']
                d={k:u[k]-v[k] for k in keys}
                diff[i,j]=d
                p=trials[b,a,'device'];dt=float(p['delta'])
                pairs.append(dict(tag=tag,width=w,base=b,candidate=a,**d,
                    uninstrumented=dt,agree=int(dt*d['total']>0),paired_wins=p['wins'],paired_rows=p['rows']))
            for k in keys:
                for i,j,l in combinations(range(4),3):near(diff[i,l][k],diff[i,j][k]+diff[j,l][k])
                if k in ('mix','total','cube','vector16','startpad','endpad','occupied','longest'):
                    sec12=diff[1,2][k]/120
                    sec23=diff[2,3][k]/40
                    fit.append(dict(tag=tag,width=w,component=k,k1_k2_per_stack=sec12,
                        k2_k3_per_stack=sec23,residual=sec23-sec12))
            for k in ('k1_k2_per_stack','k2_k3_per_stack','residual'):
                v={r['component']:r[k] for r in fit if r['tag']==tag and r['width']==w}
                near(v['mix'],v['startpad']+v['occupied']+v['endpad'])
    write('split_layers',rows)
    write('split_totals',totals)
    write('split_pairs',pairs)
    write('split_slopes',fit)

if __name__=='__main__':run()
