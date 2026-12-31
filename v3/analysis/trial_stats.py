"""Experiment-independent paired statistics on complete queue allocations.
Hot summaries discard exactly the first five calls. Cold totals keep all calls.
"""
from common import *
from itertools import combinations_with_replacement,product
from functools import lru_cache
from grain import extract_calls
FIELDS='device wall bind1 wall1 device1 bind_hot total device_p95 wall_p95'.split()

def williams(labels):
    n=len(labels)
    assert n>0 and n%2==0 and len(set(labels))==n
    base=[(1+i//2) if i%2 else ((-i//2)%n) for i in range(n)]
    rows=[[labels[(t+x)%n] for x in base] for t in range(n)]
    check_balance(rows)
    return rows
def check_balance(orders):
    labels=set(orders[0]);n=len(labels)
    assert n==len(orders)
    assert all(len(r)==n and set(r)==labels for r in orders)
    assert all({r[j] for r in orders}==labels for j in range(n))
    assert Counter(pair for r in orders for pair in zip(r,r[1:]))==Counter((x,y) for x in labels for y in labels if x!=y)
def read_rows(tag):
    out={};samples=[];receipts={}
    for info,name,p in ct.records(RAW,tag):
        assert name not in out and info['mode']=='verify'
        stdout=(p/'stdout.log').read_text(errors='replace')
        b=(p/'full.log').read_text(errors='replace')
        assert 'Traceback' not in b and 'READY_QUEUE_OVERFLOW' not in b and '[qwen] PASSED' in stdout
        assert 'verified prebuilt callable' in stdout
        assert not re.search(r'^RESET |^HBM |^DIRECTED |\[V[23]-(?:body|check|ops)\]',b,re.M)
        assert not (p/'trace').exists() and not (p/'model').exists()
        case=one(l.split() for l in stdout.splitlines() if l.startswith('CASE '))
        assert case[-2:]==['probe','False'] and case[2:5]==[name,'verify',str(info['device'])]
        assert info['n']>5 and int(case[5])==info['n']
        assert all(sum(l.startswith(t+' ') for l in stdout.splitlines())==m for t,m in [('DIRECT',3),('CHECK',3),('PRESERVE',2)])
        a=extract_calls(b,info)
        meta=dict(tag=tag,arm=name,shape=info['shape'],slot=int(p.name.split('_')[0]))
        # Use integer nanoseconds for all order and accumulation operations.
        rows=[];cum=0
        for i,r in enumerate(a,1):
            assert i==r['i']
            rec={k:round(r[k]*1000) for k in ('bind','prepare','runner','image','device','wall')}
            assert min(rec.values())>=0 and rec['wall']>=rec['device']
            rec['outside']=rec['wall']-rec['runner']-rec['image']-rec['bind']-rec['prepare']
            rec['extra']=rec['runner']-rec['device']
            cum+=rec['wall']
            q=dict(i=i,cycles=r['cycles'],cum=cum,**rec)
            rows.append(q)
            samples.append(dict(**meta,**q))
        hot=rows[5:]
        def med(k):return median(x[k] for x in hot)/1000
        out[name]=dict(**meta,n=len(rows),cool=5,device=med('device'),wall=med('wall'),
            bind1=rows[0]['bind']/1000,wall1=rows[0]['wall']/1000,device1=rows[0]['device']/1000,
            bind_hot=med('bind'),total=cum/1000,device_p95=quantile([x['device'] for x in hot])/1000,
            wall_p95=quantile([x['wall'] for x in hot])/1000,runner=med('runner'),prepare=med('prepare'),
            image=med('image'),extra=med('extra'),outside=med('outside'),mean=mean(x['device'] for x in hot)/1000,
            lo=min(x['device'] for x in hot)/1000,hi=max(x['device'] for x in hot)/1000)
        receipts[name]=rows
    return out,samples,receipts

@lru_cache(None)
def bootstrap_ranks(n):
    """Enumerate the exact empirical bootstrap law of the median. No random seeds."""
    assert 1<=n<=12
    m=(n+1)//2
    def through(t):
        # First m-th order statistic is at most rank t-1.
        return sum(math.comb(n,k)*t**k*(n-t)**(n-k) for k in range(m,n+1))
    pairs=Counter()
    for i in range(n):
        same=through(i+1)-through(i)
        if n%2==0:
            # Distinct middles require m samples at or below i (max i),
            # m at or above j (min j), and none strictly between them.
            for j in range(i+1,n):
                mass=math.comb(n,m)*((i+1)**m-i**m)*((n-j)**m-(n-j-1)**m)
                pairs[i,j]=mass
                same-=mass
        assert same>0
        pairs[i,i]=same
    assert sum(pairs.values())==n**n
    return pairs

def enumerated(n):
    # Independent enumeration of multiplicities for small benchmark sets.
    a,b=(n-1)//2,n//2
    pairs=Counter()
    for r in combinations_with_replacement(range(n),n):
        count=math.factorial(n)//math.prod(math.factorial(v) for v in Counter(r).values())
        pairs[r[a],r[b]]+=count
    assert sum(pairs.values())==n**n
    return pairs
def boot_median(v):
    n=len(v)
    xs=sorted(v)
    data=sorted(((xs[i]+xs[j])/2,c) for (i,j),c in bootstrap_ranks(n).items())
    def q(num):
        count=0
        for x,c in data:
            count+=c
            if count*40>=num*(n**n):return x
        raise AssertionError()
    return q(1),q(39)
def stats(d):
    n=len(d)
    w=sum(x>0 for x in d);l=sum(x<0 for x in d);m=w+l
    p=min(1,2*sum(math.comb(m,i) for i in range(1+min(w,l)))/2**m)
    low,high=boot_median(d)
    return dict(rows=n,wins=w,loss=l,ties=n-m,delta=median(d),mean_delta=mean(d),worst=min(d),best=max(d),
                 ci_lo=low,ci_hi=high,sign_p=p)
def paired(data,base,candidate,fields=FIELDS):
    a=[d[base] for d in data];b=[d[candidate] for d in data]
    assert all(x['tag']==y['tag'] and x['shape']==y['shape'] and x['n']==y['n'] for x,y in zip(a,b))
    out=[];raw=[]
    for metric in fields:
        keys=dict(base=base,candidate=candidate,metric=metric)
        values=[];pct=[]
        for left,right in zip(a,b):
            x,y=left[metric],right[metric]
            z=round(x-y,6)
            assert x>0
            pct.append(100*z/x);values.append(z)
            raw.append(dict(**keys,tag=left['tag'],control=x,test=y,delta=z,pct=pct[-1]))
        out.append(dict(**keys,control=median(x[metric] for x in a),test=median(y[metric] for y in b),
                        pct=median(pct),**stats(values)))
    return out,raw
def holm(p):
    tail=0
    answer={}
    for i,k in enumerate(sorted(p,key=p.get)):
        tail=max(tail,min(1,p[k]*(len(p)-i)))
        answer[k]=tail
    return answer
def factorial(data,arms):
    assert len(arms)==4
    raw=[];summary=[]
    for k in FIELDS:
        scores=[]
        for row in data:
            a,b,c,d=[row[x][k] for x in arms]
            i=round(b+c-a-d,6)
            scores.append(i)
            raw.append(dict(metric=k,tag=row[arms[0]]['tag'],off=a,left=b,right=c,both=d,
                left_alone=a-b,right_alone=a-c,left_after=c-d,right_after=b-d,interaction=i))
        summary.append(dict(metric=k,**stats(scores)))
    return raw,summary
def prefix(data,base,candidate):
    rows=[];cross=[]
    for tag,row in data:
        a,b=row[base],row[candidate]
        assert len(a)==len(b)
        change=[]
        for x,y in zip(a,b):
            delta=x['cum']-y['cum'];change.append(delta)
            rows.append(dict(tag=tag,base=base,candidate=candidate,i=x['i'],parent=x['cum']/1000,test=y['cum']/1000,delta=delta/1000))
        first=next((i for i,x in enumerate(change,1) if x>0),None)
        lastbad=max((i for i,x in enumerate(change,1) if x<=0),default=0)
        cross.append(dict(tag=tag,base=base,candidate=candidate,first=first,
                          sustained=lastbad+1 if lastbad<len(change) else None,positive=sum(x>0 for x in change)))
    return rows,cross

def selftest():
    for size in range(1,13):
        mass=bootstrap_ranks(size)
        assert all(mass[i,j]==mass[size-1-j,size-1-i] for i,j in mass)
        if size<=8:assert mass==enumerated(size)
    assert bootstrap_ranks(12)[0,11]==924
    assert williams(list(range(8)))[0]==[0,1,7,2,6,3,5,4]
    for n in (2,4,6,8):check_balance(williams(list(range(n))))
    assert stats([1]*8)['sign_p']==.0078125 and stats([1]*6+[-1]*2)['sign_p']==.2890625
    assert stats([0]*4)['ties']==4 and stats([1]*4)['sign_p']==.125
    for a in ((1,2),(-1,1,4),(1,1,3,-2),(1,7,3,3,3)):
        whole=[median(x) for x in product(a,repeat=len(a))]
        assert boot_median(a)==(quantile(whole,.025),quantile(whole,.975))
    assert holm({'a':.03,'b':.02,'c':.001})=={'a':.04,'b':.04,'c':.003}
    print('balanced rows, exact bootstrap, signs and Holm PASS')
if __name__=='__main__':selftest()
