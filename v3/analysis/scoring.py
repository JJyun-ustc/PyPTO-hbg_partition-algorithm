"""Deterministic generation and independent certification of the two-channel program.
Only pre-candidate bridge rows 0 and 1 train the schedule. 2 and 3 are never used to choose it.
All time arithmetic before the final half-up rounding is integral.
"""
from common import *
from itertools import product
from design_costs import slots

def score(indices,detail):
    ns=[[0]*(34 if i<5 else 5) for i in range(22)]
    nl=0
    for ix in indices:
        p=one((RAW/('warmb'+str(ix))).glob('*_F4'))
        for k in (8,14,20,26):
            tasks=defaultdict(list)
            for c,g,t,j,b,e in slots(tracefile(p/('probe'+str(k)))):
                if 6<=g<45:tasks[g].append((c,t,b,e))
            assert len(tasks)==39
            for g,rows in sorted(tasks.items()):
                nl+=1
                ends=defaultdict(list)
                for c,t,b,e in rows:ends[t].append(e)
                def finish(t):return one(ends[t])
                def slack(a):return [max(a)-x for x in a]
                sc=slack([finish(38+i) for i in range(5)])
                ss=slack([finish(174+i) for i in range(17)])
                sd=slack([max(finish(191+17*j+i) for i in range(17)) for j in range(5)])
                for kind,low,high,n,l0,l1 in [('G',44,174,170,0,5),('D',191,276,85,5,22)]:
                    durations=sorted(e-b for c,t,b,e in rows if low<=t<high)
                    assert len(durations)==n and min(durations)>0
                    p95=durations[(95*n+99)//100-1]
                    d=max(0,n*p95-sum(durations))
                    detail.append(dict(bridge=ix,profile=k,g=g,kind=kind,n=n,sum_ticks=sum(durations),
                         p95_ticks=p95,excess_n_ticks=d,cast=' '.join(map(str,sc)),silu=' '.join(map(str,ss)),
                         down=' '.join(map(str,sd))))
                    for i in range(l0,l1):
                        for j in range(len(ns[i])):
                            slack_max=max(sc[i],ss[j//2]) if kind=='G' else max(ss[i-5],sd[j])
                            ns[i][j]+=max(0,d-n*slack_max)*20
    assert nl==len(indices)*4*39
    for i,row in enumerate(ns):
        den=nl*(170 if i<5 else 85)
        for j,num in enumerate(row):row[j]=(2*num+den)//(2*den)
    return ns
def solve(scores):
    # At each exact cardinality retain the optimum and lexicographically least path.
    values=[sorted(row,reverse=True) for row in scores]
    best={0:(0,())}
    bands=[]
    witness=[]
    for i,row in enumerate(values):
        nxt={}
        choices=list(range(1,14,3) if i<5 else (2,5))
        for cost,(neg,path) in best.items():
            for r in choices:
                b=cost+r
                if b>69:continue
                cand=(neg-sum(row[:r]),path+(r,))
                if b not in nxt or cand<nxt[b]:nxt[b]=cand
        best=nxt
        for b,(neg,path) in sorted(best.items()):
            witness.append(dict(nrows=i+1,count=b,value=-neg,r=' '.join(map(str,path))))
        for r in choices[1:]:bands.append((-sum(row[r-3:r]),-i,r))
    neg,b,path=min((neg,b,path) for b,(neg,path) in best.items())
    # Separable discrete concavity check. Prefer the later row for a marginal tie.
    greedy=[1]*5+[2]*17
    for cost,idx,r in sorted(bands):
        if cost>=0 or sum(greedy)+3>69:break
        assert greedy[-idx]+3==r
        greedy[-idx]=r
    assert tuple(greedy)==path and b==sum(greedy)
    assert -neg==sum(sum(row[:r]) for row,r in zip(values,greedy))
    write('elastic_dp',witness)
    return list(path)
def choose(scores,budgets,by_index=False):
    return [list(sorted(range(len(row)),key=lambda j:(0 if by_index else -row[j],j))[:r]) for row,r in zip(scores,budgets)]
def private(rows):
    return [[j for j in range(34 if i<5 else 5) if j not in dyn] for i,dyn in enumerate(rows)]
def phase(rows):
    # 5 Cast rows, all nonempty subsets, 17 prefixes of complete SiLU pairs.
    counts={}
    for i,line in enumerate(private(rows)[:5]):
        for k in range(1,18):
            for phi in range(3):
                counts[i,k,phi]=tuple(sum(j<2*k for j in line[(s-phi)%3::3]) for s in range(3))
    result=[]
    for phi in product(range(3),repeat=5):
        mx=tot=0
        for k in range(1,18):
            sums=[(0,0,0)]
            for mask in range(1,32):
                i=mask.bit_length()-1
                a,b,c=sums[mask^(1<<i)]
                x,y,z=counts[i,k,phi[i]]
                v=(a+x,b+y,c+z)
                sums.append(v)
                d=max(v)-min(v)
                mx=max(mx,d)
                tot+=d
        result.append((mx,tot,phi))
    write('elastic_phi',[dict(maxdiff=a,sumdiff=b,phase=''.join(map(str,p))) for a,b,p in sorted(result)])
    return list(min(result)[-1])+[k%3 for k in range(17)]
def rotate(a,n):return a[-n:]+a[:-n]
def solve_all():
    detail=[]
    score0=score((0,1),detail)
    r=solve(score0)
    assert r==[13,1,1,1,1]+[5]*6+[2]*11,r
    dyn=choose(score0,r)
    phi=phase(dyn)
    variants=[dyn,choose(score0,r,True),choose(score0,rotate(r[:5],2)+rotate(r[5:],8))]
    score1=score((2,3),detail)
    write('elastic_layers',detail)
    lines=[];sums=[]
    for choice,pool in enumerate(variants):
        fixed=private(pool)
        assert sum(map(len,pool))==69
        for i,row in enumerate(score0):
            rank=sorted(range(len(row)),key=lambda j:(-row[j],j))
            assert len(fixed[i])%3==0 and len(set(pool[i]+fixed[i]))==len(row)
            for j,train in enumerate(row):
                dynamic=j in pool[i]
                idx=(pool[i] if dynamic else fixed[i]).index(j)
                lines.append(dict(choice=choice,row=i,j=j,train=train,hold=score1[i][j],rank=rank.index(j),
                                  r=len(pool[i]),phi=phi[i],elastic=int(dynamic),index=idx,
                                  owner=(idx+(i if dynamic else phi[i]))%3))
        focus=[a for a in lines if a['choice']==choice and a['elastic']]
        sums.append(dict(choice=choice,n=len(focus),zero=sum(x['train']==0 for x in focus),
                    train=sum(x['train'] for x in focus),hold=sum(x['hold'] for x in focus)))
    print(sums,phi)
    assert sums[0]['zero']==21 and sums[0]['hold']==146496 and sums[1]['hold']==146288
    write('elastic_program',lines)
    write('elastic_transfer',sums)
    return variants,phi
def cpp(rows,phi):
    out=['// SPDX-License-Identifier: Apache-2.0','// Generated by analysis/scoring.py from the first two F4 bridge blocks.',
         '#pragma once','#include "v3_shape.h"','#include "v3_protocol.h"',
         'namespace hbg3 {','struct Row { uint8_t r, n; uint8_t y[13]; uint8_t a[3][11]; uint64_t dynamic; };',
         'static_assert(V3_CHOICE>=0 && V3_CHOICE<=3,"unknown row policy");']
    def arr(a):return '{'+','.join(map(str,a))+'}'
    for choice in (0,1,2):
        out+=['#if V3_CHOICE<2' if choice==0 else '#elif V3_CHOICE=='+str(choice+1),
              'inline constexpr Row program[22]={']
        fixed=private(rows[choice])
        for i,dyn in enumerate(rows[choice]):
            private_lists=[fixed[i][(s-phi[i])%3::3] for s in range(3)]
            mask=sum(1<<j for j in dyn)
            out.append('    {'+str(len(dyn))+','+str(len(private_lists[0]))+','+arr(dyn)+','+
                       arr([arr(a) for a in private_lists])+','+hex(mask)+'ULL},')
        out.append('};')
    out+=['#endif','} // namespace hbg3']
    return '\n'.join(out)+'\n'
def run(target=None):
    text=cpp(*solve_all())
    if target is not None:put(target,text)
    else:
        reference=ROOT/'code/v3/revisions/ZA/src/common/host_build_graph/v3_rows.h'
        assert reference.read_bytes()==text.encode()
if __name__=='__main__':run(Path(sys.argv[1]) if len(sys.argv)>1 else None)
