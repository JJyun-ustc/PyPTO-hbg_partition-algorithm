"""Exact allocation in a max-plus, fixed-record counterfactual game.
The cost at a subset is the maximum over readers of kept clock domains.
This is an accounting convention, not an independent causal intervention.
"""
from common import *
from fractions import Fraction
import itertools
DETAIL="arrival frame storage csr descriptors backwards roots paired pattern fresh_extra aliasExtra other".split()
COARSE={'offset':['arrival'],'headers':['frame','storage'],'indices':['csr','roots'],
        'validation':['descriptors','backwards','paired','pattern'],
        'glue':['fresh_extra','aliasExtra','other']}

def separate(grid):
    n=len(grid[0]);end=1<<n
    assert all(len(r)==n and min(r)>=0 for r in grid)
    peaks=[0]*end
    for row in grid:
        line=[0]*end
        for j in range(1,end):
            bit=j&-j
            line[j]=line[j-bit]+row[bit.bit_length()-1]
            peaks[j]=max(peaks[j],line[j])
    fact=math.factorial
    denominator=fact(n)
    weights=[fact(i)*fact(n-1-i) for i in range(n)]
    detail=[]
    for h in range(n):
        v=1<<h
        marginal=[(peaks[s|v]-peaks[s],s.bit_count()) for s in range(end) if not s&v]
        low,high=min(marginal)[0],max(marginal)[0]
        all_values=sum(z*weights[w] for z,w in marginal)
        assert all(w>=0 and w<n for z,w in marginal)
        portion=Fraction(all_values,denominator)
        direct=peaks[-1]-peaks[end-1-v]
        assert 0<=low<=portion<=high==peaks[v] and low<=direct<=high
        detail.append((portion,low,high,direct))
    assert sum(y[0] for y in detail)==peaks[-1]
    return peaks[-1],detail

def test():
    for g in [[[10,0],[0,10]],[[1,2,3],[4,1,0],[2,2,2]],[[0,8,4,1],[2,3,3,5],[1,4,0,0]]]:
        n=len(g[0]);a,d=separate(g);total=Counter()
        for permutation in itertools.permutations(range(n)):
            acc=[0]*len(g);v=0
            for j in permutation:
                acc=[u+r[j] for u,r in zip(acc,g)]
                total[j]+=max(acc)-v
                v=max(acc)
            assert v==a
        assert [Fraction(total[i],math.factorial(n)) for i in range(n)]==[q[0] for q in d]
    assert sorted(sum(COARSE.values(),[]))==sorted(DETAIL)

def run():
    test()
    if '--selftest' in sys.argv:return
    segments=groups(read('localize_threads'),['tag','arm'])
    samples=matrix(read('meter_worker'),['tag','arm','tid'])
    ready=matrix(read('localize_wave'),['tag','arm'])
    counter=matrix(read('localize_margin'),['tag','arm','remove'])
    charts=[];records={};sums={}
    for (tag,arm),observed in sorted(segments.items()):
        assert len(observed)==int(arm[-1])
        starts=[round(50*float(samples[tag,arm,r['tid']]['startClass'])) for r in observed]
        rows=[]
        for r,t in zip(observed,starts):
            x={name:round(50*float(r[name])) for name in DETAIL if name!='arrival'}
            x.update(arrival=t-min(starts))
            assert sum(x.values())==round(50*float(samples[tag,arm,r['tid']]['endClass']))-min(starts)
            rows.append(x)
        for mode,g in [('detail',{i:[i] for i in DETAIL}),('joint',COARSE)]:
            idx=[[sum(x[i] for i in items) for items in g.values()] for x in rows]
            span,values=separate(idx)
            assert span==round(50*float(ready[tag,arm]['span']))
            sums[tag,arm]=span
            for name,(share,lo,hi,last) in zip(g,values):
                if (tag,arm,name) in counter:
                    assert last==round(50*float(counter[tag,arm,name]['saving']))
                records[tag,arm,mode,name]=share
                charts.append(dict(tag=tag,arm=arm,grouping=mode,component=name,us=float(share/50),
                    last=last/50,minimum=lo/50,maximum=hi/50,numerator=share.numerator,denominator=share.denominator))
    deltas=[];notes=[]
    for mode,items in [('detail',DETAIL),('joint',list(COARSE))]:
        for tag in sorted({k[0] for k in segments}):
            values={n:records[tag,'ZQPH6',mode,n]-records[tag,'ZQPH4',mode,n] for n in items}
            expected=sums[tag,'ZQPH6']-sums[tag,'ZQPH4']
            assert sum(values.values())==expected
            deltas.append(dict(grouping=mode,tag=tag,observed=expected/50,**{k:float(v/50) for k,v in values.items()}))
        for name in ['observed']+items:
            numbers=[r[name] for r in deltas if r['grouping']==mode]
            assert len(numbers)==4
            notes.append(dict(grouping=mode,component=name,mean=mean(numbers),median=median(numbers),
                              minimum=min(numbers),maximum=max(numbers),positive=sum(t>0 for t in numbers)))
    write('phase_shares',charts)
    write('phase_shifts',deltas)
    write('phase_shifts_summary',notes)
    print('Max-plus allocation',len(charts),'matched rows',len(deltas))
if __name__=='__main__':run()
