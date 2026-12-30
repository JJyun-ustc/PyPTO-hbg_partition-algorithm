"""Recompute V1 from the saved measurements. No timing prediction."""
from __future__ import annotations
from pathlib import Path
from collections import Counter, defaultdict
from statistics import mean,median
import csv, math, json, lzma

ROOT=Path(__file__).resolve().parents[1]/'evidence'/'v1'
def rows(key):
    with (ROOT/(key+'.csv')).open(encoding='utf8',newline='') as f:
        return list(csv.DictReader(f))
def emit(key, items):
    with (ROOT/(key+'.csv')).open('w',encoding='utf8',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(items[0]),lineterminator='\n')
        w.writeheader()
        w.writerows(items)
def old_trials():
    d=defaultdict(dict)
    for a in rows('invocations'):
        v=int(a['observed_ns'])
        assert int(a['hz'])==50000000 and abs((int(a['end_tick'])-int(a['start_tick']))*20-v)<=1
        m=d[a['tag'],a['arm']]
        assert int(a['inv']) not in m
        m[int(a['inv'])]=v
    group=defaultdict(list)
    med={}
    dev=defaultdict(set)
    for r in rows('trials'):
        key=(r['tag'],r['arm'])
        t=d[key]
        assert sorted(t)==list(range(1,int(r['n'])+1))
        med[key]=median(v for k,v in t.items() if k>int(r['warm']))/1000
        assert abs(med[key]-float(r['wall']))<0.00051
        group[r['group'],key[1]].append(float(r['wall']))
        dev[key[0]].add(r['device'])
    assert all(len(v)==1 for v in dev.values())
    for r in rows('summary'):
        assert abs(median(group[r['group'],r['arm']])/1000-float(r['wall_p50_ms']))<0.000006
    p=defaultdict(list)
    for r in rows('paired_raw'):
        a,b=r['base'],r['candidate']
        x=100*(1-med[r['tag'],b]/med[r['tag'],a])
        assert abs(x-float(r['wall_saved_pct'])) < .000012
        p[r['group'],a,b].append(x)
    for r in rows('paired'):
        v=p[r['group'],r['base'],r['candidate']]
        assert abs(median(v)-float(r['wall_pct']))<.000012
        assert sum(x>0 for x in v)==int(r['wall_wins'])
    print('Checked',sum(map(len,d.values())),'calls,',len(d),'processes,',len(p),'paired comparisons')
    for g in ['final','strict','short','distinct']:
        v=p[g,'C4','C6']
        print(g, 'C6 saved %', [round(x,4) for x in v])
    print('interaction (DID us, independent local runtime per T)')
    for n in '46':
        v=[(med[t,'C'+n]-med[t,'TN'+n])-(med[t,'DC'+n]-med[t,'DN'+n]) for t in sorted(dev) if t.startswith('cf'+n)]
        print(n, v,median(v))

def trace(arm,stage,roles):
    kinds={0:'M'}
    counts={0:72}
    names={0:'MIX'}
    deps=defaultdict(list)
    for e in rows('steady_edges'):
        i=int(e['dst'])
        kinds[i]=e['kind']
        names[i]=e['consumer']
        counts[i]=int(e['blocks'])
        deps[i].append(int(e['src']))
    assert len(names)==199 and sum(map(len,deps.values()))==479 and sum(counts.values())==480
    shells=defaultdict(lambda:defaultdict(list))
    with lzma.open(ROOT/f'{arm}-lanes.json.xz','rt') as f:
        for c,key,seq,b,e in json.load(f):
            if key>>62==1:
                shells[(key>>32)&0x3fffffff][key&0xffffffff].append((c,b,e))
    bytask=defaultdict(list)
    detail=defaultdict(list)
    for layer in range(39):
        h=shells[7+layer]
        assert len(h)==199
        lo={i:min(b for c,b,e in h[i]) for i in h}
        hi={i:max(e for c,b,e in h[i]) for i in h}
        start=hi[0]
        stop=max(hi.values())
        events=defaultdict(Counter)
        marks=[start]
        marks+=[min(lo[i] for i in h if names[i] in label) for label in [('Gate','Up'),('Down',),('QKV',)]]
        marks.append(stop)
        assert marks==sorted(marks)
        for i in h:
            if not i:continue
            r=max(hi[u] for u in deps[i])
            assert r<=lo[i] and counts[i]==len(h[i])
            for c,b,e in h[i]:
                bytask[names[i]].append((e-b)/50)
                if c>=24:continue
                assert kinds[i]=='C'
                events[b]['busy']+=1
                events[e]['busy']-=1
                events[r]['data']+=1
                events[b]['data']-=1
                if b-r>400:
                    events[r+400]['aged']+=1
                    events[b]['aged']-=1
            detail[names[i]].append((lo[i]-r)/50)
        for m in marks:events[m]
        values=[Counter() for _ in range(4)]
        counters=Counter()
        t=start
        for nxt,v in sorted(events.items()):
            if nxt>t:
                j=sum(m<=t for m in marks)-1
                m=values[j]
                idle=24-counters['busy']
                assert 0<=idle<=24 and counters['data']>=counters['aged']>=0
                dt=nxt-t
                m['busy']+=dt*(24-idle)
                m['idle']+=dt*idle
                m['ready']+=dt*min(idle,counters['data'])
                m['ready8']+=dt*min(idle,counters['aged'])
                m['deep']+=dt*idle*int(counters['data']>=24)
                m['wall_both']+=dt*24*int(idle>0 and counters['data']>0)
                m['idle_ready']+=dt*idle*int(counters['data']>0)
                m['no_work']+=dt*idle*int(counters['data']==0)
                m['partial']+=dt*max(0,idle-counters['data'])*int(counters['data']>0)
            counters.update(v)
            t=nxt
        for j,(code,z) in enumerate(zip(['to_GateUp','to_Down','to_QKV','to_end'],values)):
            assert (marks[j+1]-marks[j])*24==z['busy']+z['idle']
            assert z['ready']+z['partial']==z['idle_ready'] and z['idle_ready']+z['no_work']==z['idle']
            stage.append(dict(arm=arm,layer=layer,interval=code,elapsed=(marks[j+1]-marks[j])/50,
                              **{k:z[k]/1200 for k in ('busy','idle','ready','ready8','deep','wall_both','idle_ready','no_work','partial')}))
    for label,x in bytask.items():
        roles.append(dict(arm=arm,role=label,n=len(x),service_mean=mean(x),service_p50=median(x),
            service_p95=sorted(x)[math.ceil(.95*len(x))-1],first_p50=median(detail[label])))
    row=next(a for a in rows('age_summary') if a['arm']==arm)
    for key,src in [('ready','us0'),('ready8','us8')]:
        assert abs(sum(r[key] for r in stage if r['arm']==arm)/39-float(row[src]))<.00001

if __name__=='__main__':
    assert __debug__
    old_trials()
    stage=[]; roles=[]; report=[]
    for arm in ['C4','C6']:
        trace(arm,stage,roles)
        for k in ['to_GateUp','to_Down','to_QKV','to_end']:
            series=[r for r in stage if r['arm']==arm and r['interval']==k]
            report.append(dict(arm=arm,interval=k,**{key:round(mean(r[key] for r in series),5)
                for key in ('elapsed','busy','idle','ready','ready8','deep','wall_both','idle_ready','no_work','partial')}))
    emit('stage_layers',stage)
    emit('stage_summary',report)
    emit('role_service',roles)
    print('Rebuilt 78 x 4 disjoint intervals from two physical traces.')
