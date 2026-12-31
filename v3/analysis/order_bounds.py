"""Finite-sample uncertainty for medians of blocked contrasts.
Report the best attainable coverage from the two extremes when no finite
two-sided central order-statistic interval reaches the requested confidence.
No equivalence margin, candidate choice or loss threshold is fitted here.
"""
from common import *
from fractions import Fraction
def bounds(x,multiplicity=1):
    xs=sorted(x);n=len(xs)
    def error(k):
        return Fraction(2*sum(math.comb(n,j)for j in range(k)),2**n)
    # Equal tail ranks. The attainable error is exact for continuous i.i.d.
    # paired differences, conservative at a mass point.
    ranks=[k for k in range(1,n//2+1)if multiplicity*error(k)<=Fraction(1,20)]
    k=max(ranks,default=0)
    if k:
        assert k==n//2 or multiplicity*error(k+1)>Fraction(1,20)
    return dict(n=n,family=multiplicity,k=k or '',lower=xs[k-1] if k else '',
        upper=xs[n-k] if k else '',min=xs[0],max=xs[-1],
        span_coverage=float(1-error(1)),nominal_coverage=float(1-error(k)) if k else '',
        family_bound=float(1-multiplicity*error(k)) if k else '')
def check():
    for n,k in ((4,0),(6,1),(8,1),(12,3),(24,7)):
        z=bounds(list(range(1,n+1)))
        assert (z['k'] or 0)==k
        if k:assert z['lower']==k and z['upper']==n-k+1
        else:assert z['lower']==z['upper']=='' and z['span_coverage']==.875
    assert bounds([0]*8,3)['family_bound']==.9765625
def run():
    check()
    pairs=matrix(read('trial_pair'),['batch','base','candidate','metric'])
    ds=groups([x for x in read('trial_diff') if x['kind']!='screen'],['batch','base','candidate','metric'])
    out=[]
    for idx,rows in ds.items():
        o=pairs[idx]
        assert len(rows)==int(o['rows'])==len(set(x['tag'] for x in rows))
        assert len(rows)in (4,6,8,12)
        vals=[float(r['delta'])for r in rows]
        assert abs(median(vals)-float(o['delta']))<1e-7
        is_primary=bool(o.get('holm',''))
        if is_primary:assert o['kind']=='formal' and o['metric']=='device'
        row=dict(zip(('batch','base','candidate','metric'),idx))
        report=bounds(vals,3 if is_primary else 1)
        assert abs(report['min']-float(o['worst']))<1e-7 and abs(report['max']-float(o['best']))<1e-7
        out.append(dict(**row,center=median(vals),**report))
    if any(r['batch']=='final' for r in out):assert sum(r['family']==3 for r in out)==3
    write('paired_order_bounds',out)
    print('Order-statistic intervals',len(out),'insufficient rows',sum(not r['k'] for r in out))
if __name__=='__main__':run()
