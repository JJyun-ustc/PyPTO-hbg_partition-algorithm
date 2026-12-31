"""Trace the first-call penalty from per-process means, retaining signed differences.
Diagnostic images only. An exact identity does not estimate a counterfactual latency."""
from common import *
from grain import extract_calls
from fractions import Fraction as F
import host_cross as hc
from itertools import product
components='entries callback join definition arenas image other unmeasured prepare publish device extra outside'.split()
def account(tag,arm,info,path,table):
    raw=extract_calls((path/'full.log').read_text(errors='replace'),info)
    assert len(raw)==6 and [v['i'] for v in raw]==list(range(1,7))
    sides=[]
    for temp,sel in [('cold',raw[:1]),('hot',raw[1:])]:
        v=table[tag,arm[-1],temp][arm[:-1]]
        r={k:v[k] for k in components[:8]}
        def sample(k):
            return sum(F(str(t[k])) for t in sel)/len(sel)
        r['prepare']=sample('prepare')
        r['publish']=sample('image')
        r['device']=sample('device')
        r['extra']=sample('runner')-r['device']
        r['outside']=sample('wall')-sample('runner')-r['prepare']-r['publish']-sample('bind')
        assert v['measured']==sample('bind')==sum(r[k] for k in components[:8])
        assert sample('wall')==sum(r.values())
        r.update(wall=sample('wall'),bind=sample('bind'),inner=v['all'],
            residual=v['floor'],recorded=v['recorded'],inside_check=v['check'],
            outside_bind=sample('wall')-sample('bind'),cpu=v['all_cpu'],
            minflt=v['all_faults'],vol=v['all_vol'],preempt=v['all_preempt'])
        assert r['residual']==sum(r[k] for k in components[3:7])
        assert r['residual']==r['inner']-r['entries']-r['recorded']
        sides.append(r)
    a,b=sides
    return {key:a[key]-b[key] for key in a},a,b
def verify(r):
    assert r['wall']==sum(r[k] for k in components)==r['bind']+r['outside_bind']
    assert r['bind']==r['inner']+r['unmeasured']
    assert r['inner']==r['residual']+r['entries']+r['recorded']
    assert r['recorded']==r['callback']+r['join']
def frac(r):
    return {k:float(v) for k,v in r.items()}
def run(history=False):
    table=hc.load_table(history)
    select=['cdA','cdB'] if history else list(hc.layout())
    panel={};out=[];slack=[];contrast=[]
    for tag in select:
        for info,arm,p in ct.records(RAW,tag):
            if arm[:-1] not in hc.NAMES:continue
            penalty,cold,hot=account(tag,arm,info,p,table)
            key=dict(tag=tag,arm=arm,width=arm[-1],position=int(p.name.split('_')[0]))
            panel[tag,arm]=penalty
            for part,r in [('cold',cold),('next5',hot),('penalty',penalty)]:
                verify(r)
                out.append(dict(**key,part=part,**frac(r)))
            # How much of the two attacked costs can remain, retaining all
            # other measured costs? Observer printing is separately bounded.
            for what,base in [('inner',cold['inner']),('outer',cold['bind'])]:
                rem=base-cold['entries']-cold['recorded']
                grant=F(1000)-rem
                assert rem>=0 and cold['entries']+cold['recorded']>0
                frac_ok=grant/(cold['entries']+cold['recorded'])
                assert (frac_ok>1)==(base<1000)
                slack.append(dict(**key,scope=what,
                    **frac(dict(start=base,after_entries=base-cold['entries'],
                        after_record=base-cold['recorded'],after_both=rem,allowance=grant,
                        allowed_fraction=frac_ok)),under_entry=int(base-cold['entries']<1000),
                        under_record=int(base-cold['recorded']<1000),under_both=int(grant>0),under_measured=int(base<1000)))
    assert len(out)==(12 if history else 96)
    if history:return
    for tag,w in product(select,'46'):
        m=[panel[tag,n+w] for n in hc.NAMES]
        terms=defaultdict(dict)
        for k in m[0]:
            for action,v in hc.mix(*(d[k] for d in m)).items():terms[action][k]=v
        for label,row in terms.items():
            verify(row)
            contrast.append(dict(tag=tag,width=w,contrast=label,**frac(row)))
    assert len(contrast)==48 and len(slack)==64
    write('cold_outer',out);write('cold_allowance',slack);write('cold_penalty_effect',contrast)
    print('Reconciled first vs arithmetic mean of 2-6 on 32 diagnostic processes, 48 contrasts')
if __name__=='__main__':run('--history' in sys.argv)
