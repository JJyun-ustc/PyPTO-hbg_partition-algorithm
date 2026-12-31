"""Third-order contrasts for complete 2 x 2 x 2 panels. All clocks in microseconds.
The sign convention is an improvement in the saving of the lower-order combination.
"""
from common import *
from trial_stats import stats
from fractions import Fraction
CUBES={'i2x':['check','defer','second_M'],'i2z':['projection','left','cut_with_archive']}
def invert(values):
    assert len(values)==8
    d=[values[0]-v for v in values]
    for bit in [1,2,4]:
        for i in range(8):
            if i&bit:d[i]-=d[i^bit]
    assert d[0]==0
    for i in range(8):
        assert sum(d[j] for j in range(8) if j&i==j)==values[0]-values[i]
    # Independent difference of conditional pair gains.
    for a,b,c in [(1,2,4),(1,4,2),(2,4,1)]:
        gain=lambda k:values[k|a]+values[k|b]-values[k]-values[k|a|b]
        assert d[a|b]==gain(0) and d[7]==gain(c)-gain(0)
    return d
def describe(label,arms):
    def flags(arm):return json.loads((ROOT/'code/v3/arms'/(arm[:-1]+'.json')).read_bytes())['flags']
    base=flags(arms[0])
    assert all(x[-1]=='6' for x in arms) and len(arms)==8
    for i,a in enumerate(arms):
        if label=='i2x':
            expected=dict(base,PASS=(i&3)*32,PREP=5 if i&4 else 3)
            assert expected['PIPE']==2 and expected['CUT']==5
        else:expected=dict(base,PIPE=(5 if i&2 else 2)+(8 if i&1 else 0),
                      CUT=5 if i&4 else 0,SPLIT=int(bool(i&4)),CACHE=int(bool(i&4)))
        assert expected==flags(a),(label,a)
def test():
    values=[92,90,85,80,78,76,55,50]
    assert invert(values)==[0,2,7,3,14,0,16,0]
    for k in range(1,8):
        q=invert([100-13*int(i&k==k) for i in range(8)])
        assert q[k]==13 and sum(map(abs,q))==13
def run():
    test()
    if '--selftest' in sys.argv:return
    cells=groups(read('trial_process_us'),['batch','tag'])
    specs={s['id']:s for s in json.loads((ROOT/'analysis/orders.json').read_bytes())}
    raw=[];summary=[]
    for batch,terms in CUBES.items():
        spec=specs[batch]
        arms=spec['arms']
        assert len(arms)==len(set(arms))==8
        describe(batch,arms)
        eligible=[r['tag'] for r in spec['rows'] if set(arms)<=set(r['order'])]
        assert len(eligible) in (2,4)
        for measure in ('device','wall','total','bind1'):
            obs=defaultdict(list)
            for t in eligible:
                data={r['arm']:Fraction(r[measure]) for r in cells[batch,t]}
                assert set(arms)<=set(data)
                x=[data[a] for a in arms]
                delta=invert(x)
                for i in range(1,8):
                    name='+'.join(terms[b] for b in range(3) if i>>b&1)
                    obs[name].append(float(delta[i]))
                    raw.append(dict(batch=batch,tag=t,metric=measure,term=name,order=i.bit_count(),
                                    difference=float(delta[i]),versus_none=float(x[0]-x[i])))
            for term,ds in obs.items():summary.append(dict(batch=batch,metric=measure,term=term,**stats(ds)))
    write('cube_raw',raw)
    write('cube_terms',summary)
    print('Cube coefficients',len(raw))
if __name__=='__main__':run()
