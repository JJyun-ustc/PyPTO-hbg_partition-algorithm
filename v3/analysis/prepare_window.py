"""First graph entry, 39 steady cycles and exit under two W2 control contexts.
Each row is from a single trace. Never combine two process clocks.
"""
from common import *
from after_prepare import K
import stages,probe
from materializer import PARENTS

def inspect(tag,a,p,ref):
    q=tracefile(p);f=probe.flags(a)
    assert f['CUT']>=2 and q['metadata']['clock_freq_hz']==50000000
    items=list(stages.decode(q,f).values())
    g=[x for x in items if x.g==6]
    m=[x for x in items if x.g==7 and x.kind=='Mix']
    assert len(m)==72 and len(g)==75 and {x.kind for x in g}=={'control','Q','K','V'}
    start=min(r[3] for r in q['aicore_tasks'])
    b=min(x.start for x in g);c=max(x.end for x in g);d=min(x.start for x in m)
    assert start<=b<c<=d and abs((d-start)/50-float(ref['first']))<1e-8
    assert c==max(x.end for x in g if x.kind!='control')
    row=dict(tag=tag,arm=a,first=(d-start)/50,preg=(b-start)/50,entry=(c-b)/50,wait=(d-c)/50)
    if tag.endswith('3'):
        post=min(x.posted for x in g)
        issue=min(x.posted for x in m)
        done=max(x.finished for x in g)
        row.update(dispatch=(issue-post)/50,g6_finish=(done-post)/50,
             issue_minus_g6=(issue-done)/50)
        # May be negative with queued dispatch and delayed FIN observation.
        records=sorted((r['start_cycles'],r['end_cycles'],r['task_id'],s['scheduler_id'],r['tasks_processed'])
            for s in q['scheduler_records']['streams'] for r in s['records']
            if r['kind']=='graph_prepare' and r['tasks_processed'])
        if not records:
            assert f['PREP'] in (3,5)
        else:
            assert sum(r[-1] for r in records)==12348
            for target in (6,7):
                head=next(r for r in records if r[2]==target)
                u='g'+str(target)+'_'
                earlier=[r for r in records if r[0]<head[0]]
                row.update({u+'start':(head[0]-post)/50,u+'end':(head[1]-post)/50,
                     u+'tid':head[3],u+'first_n':head[4],u+'touched':len(set(r[2] for r in earlier)),
                     u+'prior_slices':len(earlier),u+'issue_gap':(issue-head[1])/50})
    return row

def run():
    rolls=matrix(read('probe_rollup'),['tag','arm'])
    phase=groups(read('probe_intervals'),['tag','arm'])
    data=[];parts=[];bands=[]
    for s in 'emd':
        base='ZWK6' if s=='m' else 'ZWE6'
        targets=[p+'6'for i,p in enumerate(PARENTS) if i%2==(s=='d')]
        for j in '123':
            tag='i2'+s+'p'+j
            flags={a:p for _,a,p in ct.records(RAW,tag)}
            armset=[base,*targets] if s!='e' else ['ZWK6','ZWE6']
            for a in armset:
                data.append(inspect(tag,a,flags[a],rolls[tag,a]))
            if s=='e':continue
            for a in targets:
                key=dict(tag=tag,base=base,arm=a,level=int(j),workers=2 if probe.flags(a)['PREP']==5 else 1)
                x,y=rolls[tag,base],rolls[tag,a]
                d={k:float(x[k])-float(y[k]) for k in K}
                assert abs(d['total']-sum(d[k]for k in K[1:4]))<1e-6
                assert abs(d['period']-sum(d[k]for k in K[4:]))<1e-6
                parts.append(dict(**key,**d))
                # Fixed first eight cycles and remaining 31 cycles.
                z=Counter()
                for name,lo,hi in [('front',0,8),('back',8,39)]:
                    u,v=[sorted(phase[tag,n],key=lambda t:int(t['layer'])) for n in (base,a)]
                    assert len(u)==len(v)==39
                    h={k:sum(float(b[k])-float(c[k])for b,c in zip(u[lo:hi],v[lo:hi])) for k in K[3:]}
                    z.update(h)
                    bands.append(dict(**key,period_band=name,layers=hi-lo,**h))
                assert all(abs(z[k]-d[k])<1e-6 for k in K[3:])
    assert len(data)==36 and len(parts)==24 and len(bands)==48
    write('prep_first_mix',data)
    write('prep_changes',parts)
    write('prep_changes_bands',bands)
    print('W2 entry timing',len(data),'processes,',len(parts),'contrasts')

if __name__=='__main__':run()
