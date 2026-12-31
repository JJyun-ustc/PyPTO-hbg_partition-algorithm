"""Exploratory sensitivity of the eight- and twelve-allocation Williams squares.
All raw, paired medians keep priority. No subtraction or exclusion from ranking.
"""
from common import *
from trial_stats import check_balance,williams
from series import ORDER
from fractions import Fraction as Q

def vector(n,i):
    # Sum-zero coding. 'No predecessor' has zero effect because it occurs
    # only at position 0. A free intercept for it would duplicate position.
    if i is None:return [0]*(n-1)
    assert 0<=i<n
    return [int(i==j)-int(i==n-1) for j in range(n-1)]

def matrix_for(rows,labels):
    n=len(labels)
    check_balance(rows)
    ix={k:i for i,k in enumerate(labels)}
    return [[1]+vector(n,i)+vector(n,p)+vector(n,ix[v])+vector(n,ix[r[p-1]] if p else None)
            for i,r in enumerate(rows) for p,v in enumerate(r)]

def solve(x,y):
    # Rational normal equations. Require all pivots, verify residual orthogonality.
    cols=list(zip(*x));n=len(cols)
    assert len(x)>n and all(len(r)==n for r in x)
    def dot(a,b):return sum(e*f for e,f in zip(a,b))
    a=[[Q(dot(u,v)) for v in cols]+[Q(dot(u,y))] for u in cols]
    for j in range(n):
        k=next(i for i in range(j,n) if a[i][j])
        a[j],a[k]=a[k],a[j]
        scale=a[j][j]
        a[j]=[v/scale for v in a[j]]
        for i in range(n):
            if i==j or not a[i][j]:continue
            f=a[i][j]
            a[i]=[u-f*v for u,v in zip(a[i],a[j])]
    b=[r[-1] for r in a]
    e=[v-dot(b,u) for u,v in zip(x,y)]
    assert all(dot(v,e)==0 for v in cols)
    return b,e

def test():
    bigger=list(range(12))
    z=matrix_for(williams(bigger),bigger)
    assert len(z)==144 and len(z[0])==45
    signal=[(i*i+3)%13-6 for i in range(45)]
    beta,err=solve(z,[sum(a*b for a,b in zip(signal,row)) for row in z])
    assert not any(err) and beta==signal
    labels=list(range(8))
    x=matrix_for(williams(labels),labels)
    assert len(x)==64 and len(x[0])==29
    for k in (0,1,7,14,21,22,28):
        y=[9*z[k]-13 for z in x]
        b,e=solve(x,y)
        assert not any(e) and all(t==9*(j==k)-13*(j==0) for j,t in enumerate(b))

def model(spec,output):
    batch=spec['id'];names=spec['arms'];n=len(names)
    rows=spec['rows'];orders=[x['order'] for x in rows]
    assert len(orders)==n=={'final':8,'direct':12}[batch] and spec['n']==105
    mat=matrix_for(orders,names)
    raw=[x for x in read('trial_calls_ns') if x['batch']==batch]
    by=groups(raw,['tag','arm'])
    assert len(by)==n*n
    metrics=defaultdict(list)
    for row in rows:
        tag=row['tag']
        for k,label in enumerate(row['order'],1):
            calls=by[tag,label]
            assert [int(x['i']) for x in calls]==list(range(1,106))
            assert all(int(x['slot'])==k for x in calls)
            def hot(start,end,field):
                return Q(sum(sorted(int(x[field]) for x in calls[start:end])[(end-start)//2-1:(end-start)//2+1]),2)
            for m in ['device','wall']:
                metrics[m].append(hot(5,105,m))
                metrics[m+'_early'].append(hot(5,55,m))
                metrics[m+'_late'].append(hot(55,105,m))
            metrics['total'].append(Q(sum(int(x['wall']) for x in calls)))
            metrics['bind1'].append(Q(int(calls[0]['bind'])))
    def us(x):return round(float(x/1000),7)
    for field,y in metrics.items():
        b,e=solve(mat,y)
        context=dict(batch=batch,metric=field)
        effects=[]
        for g,kind in enumerate(['row','slot','direct','previous']):
            terms=b[1+g*(n-1):1+(g+1)*(n-1)]
            terms=terms+[-sum(terms)]
            effects.append(terms)
            for i,q in enumerate(terms):
                index=[rows[i]['tag'],i+1,names[i],names[i]][g]
                output['effects'].append(dict(**context,kind=kind,key=index,offset=us(q)))
        arm=effects[2]
        observed=[]
        for i,r in enumerate(rows):
            measured={}
            for p,label in enumerate(r['order']):
                j=i*n+p
                measured[label]=y[j]
                output['residuals'].append(dict(**context,tag=r['tag'],arm=label,position=p+1,
                    preceding=r['order'][p-1] if p else '',value=us(y[j]),residual=us(e[j])))
            observed.append(measured)
        for base,cand in spec['pairs']:
            vals=[r[base]-r[cand] for r in observed]
            loo=[median(vals[:i]+vals[i+1:]) for i in range(n)]
            raw=mean(vals)
            direct=arm[names.index(base)]-arm[names.index(cand)]
            pred=effects[3][names.index(base)]-effects[3][names.index(cand)]
            # Each arm follows each OTHER one exactly once, and appears first once.
            assert raw==direct-pred/n
            m=median(vals)
            output['sensitivity'].append(dict(**context,base=base,candidate=cand,paired=us(m),
                wins=sum(v>0 for v in vals),loo_min=us(min(loo)),loo_max=us(max(loo)),
                raw_mean=us(raw),adjusted=us(direct),prior_bias=us(-pred/n),
                row_span=us(max(effects[0])-min(effects[0])),
                slot_span=us(max(effects[1])-min(effects[1])),
                residual_max=us(max(map(abs,e)))))
if __name__=='__main__':
    test()
    if '--test' not in sys.argv:
        out=defaultdict(list)
        for batch in ('final','direct'):
            model(one(x for x in json.loads(ORDER.read_bytes()) if x['id']==batch),out)
        for k,v in out.items():write('williams_'+k,v)
    print('Williams sensitivity checks passed')
