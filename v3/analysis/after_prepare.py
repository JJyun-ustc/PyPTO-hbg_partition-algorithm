"""Are differences ascribed to the definition check still present after
the last observed graph-prepare slice? Keep clocks separate by construction.
"""
from common import *
import stages, probe
ARMS=[('ZKA24','ZQE4'),('ZKA26','ZQE6'),('ZWK6','ZWE6')]
K='total first end period mix to_cube cube_work head inter tail after_cube to_next_mix'.split()

def read_arm(a,d):
    q=tracefile(d)
    assert q['chip_swimlane_level']==3
    fence=max(r['end_cycles'] for s in q['scheduler_records']['streams'] for r in s['records']
               if r['kind']=='graph_prepare')
    idx=stages.decode(q,probe.flags(a))
    dt={(c,j):v for c,_,j,_,_,v,_ in q['aicore_tasks']}
    prior=defaultdict(list);pairs=defaultdict(list)
    for k,w in idx.items():
        if w.kind not in ('GU','Down') or w.layer>=39:continue
        prior[w.layer].append(w.posted)
        key=w.c,w.j+1
        z=idx.get(key)
        if z is None or z.kind not in ('GU','Down') or z.layer!=w.layer:continue
        gap=z.start-w.end
        ready=int(z.posted<w.finished)
        assert gap>=0 and dt[key]>=0
        pairs[w.layer].append((ready,gap,dt[key],w.kind,z.kind))
    last=max(k for k,m in prior.items() if min(m)<=fence)
    assert set(prior)==set(pairs)==set(range(39))
    assert all(min(m)>fence for k,m in prior.items() if k>last)
    assert last<38
    return pairs,last

def part(items):
    assert items
    duration=[g for _,g,h,u,v in items]
    head=[min(g,h)for _,g,h,u,v in items]
    return dict(n=len(duration),cap=sum(duration)/1200,pre=(sum(duration)-sum(head))/1200,
        local=sum(head)/1200,clipped=sum(g<h for _,g,h,u,v in items),
        median=median(duration)/50,p95=quantile(duration)/50,service=median(head)/50)
def run():
    out=defaultdict(list)
    data={a:d for _,a,d in ct.records(RAW,'i2ep3')}
    totals=matrix(read('probe_rollup'),['tag','arm'])
    checks=matrix(read('probe_helper_cert'),['tag','arm'])
    codes=matrix(read('load_positions'),['build','kernel'])
    for p,c in ARMS:
        for k in range(37):
            x,y=[codes[a[:-1],str(k)] for a in (p,c)]
            assert all(x[s]==y[s] for s in ('offset','bytes','digest','fnv'))
        x,xa=read_arm(p,data[p]);y,ya=read_arm(c,data[c])
        r=checks['i2ep3',c]
        assert r['slow']==r['invalid']=='0' and int(r['cert'])+int(r['reuse'])==40+(c=='ZWE6')
        joint=max(xa,ya)+1
        # Both members' GU and Down postings in 'after' follow that run's own fence.
        for a,cells,h in [(p,x,xa),(c,y,ya)]:
            for scope,seq in [('through',range(joint)),('after',range(joint,39))]:
                rs=[item for layer in seq for item in cells[layer]]
                for kind in ['all',0,1]:
                    view=rs if kind=='all' else [s for s in rs if s[0]==kind]
                    if not view:continue
                    out['gaps'].append(dict(base=p,alt=c,arm=a,last=h,cut=joint,period=scope,preposted=kind,**part(view)))
        for j in '123':
            t='i2ep'+j
            v={k:float(totals[t,p][k])-float(totals[t,c][k]) for k in K}
            assert abs(v['total']-v['period']-v['first']-v['end'])<1.e-6
            assert abs(v['period']-sum(v[k] for k in K[4:]))<1.e-6
            out['paired'].append(dict(tag=t,base=p,alt=c,**v))
    for name,rows in out.items():write('postcheck_'+name,rows)
    print('Binding cutoff checks',len(out['paired']),'pairs')
if __name__=='__main__':run()
