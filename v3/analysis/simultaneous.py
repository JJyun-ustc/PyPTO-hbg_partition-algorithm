"""Joint margins on the *same* allocation against multiple controls.

A positive result at every metric is more restrictive than positive medians
on different allocations. This descriptive bound neither reranks versions
nor changes the three registered primary tests.
"""
from common import *
from fractions import Fraction as Q
from series import ORDER
from trial_stats import check_balance

def twice_middle(xs):
    y=sorted(xs)
    assert y and len(y)%2==0
    return y[len(y)//2-1]+y[len(y)//2]

def limits(gaps):
    # Exact suffix intercept, and exact slope with zero added setup.
    # Both conditions are strict for a strict win. Units here are ns.
    assert gaps
    rev=[];constant=slope=None
    for j in range(len(gaps),0,-1):
        gap=gaps[j-1]
        u=(gap,j)
        v=(Q(gap,j),j)
        constant=u if constant is None else min(constant,u)
        slope=v if slope is None else min(slope,v)
        assert (constant[0]>0)==(slope[0]>0)
        rev.append((constant,slope))
    return rev[::-1]

def margin(measures,subject,controls):
    # All controls see the same horizon and all rows are kept, including ties.
    assert controls and subject not in controls and len(controls)==len(set(controls))
    who=[*controls,subject]
    n=len(measures[subject])
    assert n>=7 and n%2==1
    for a in who:
        x=measures[a]
        assert len(x)==n
        total=0
        for j,c in enumerate(x,1):
            assert int(c['i'])==j and c['arm']==a
            total+=int(c['wall'])
            assert int(c['cum'])==total
    def value(a,metric):
        x=measures[a]
        if metric=='total':return 2*int(x[-1]['cum'])
        if metric=='first':return 2*int(x[0]['wall'])
        return twice_middle([int(t[metric]) for t in x[5:]])
    def against(f):
        m=min(f(a) for a in controls)
        return m-f(subject),' '.join(sorted(a for a in controls if f(a)==m))
    costs={}
    for metric in ('device','wall','total','first'):
        z,k=against(lambda a:value(a,metric))
        costs[metric]=z/2000
        costs[metric+'_binding']=k
    gaps,active=zip(*(against(lambda a:int(measures[a][j]['cum'])) for j in range(n)))
    assert costs['first']==gaps[0]/1000 and costs['total']==gaps[-1]/1000
    costs.update(joint_session=int(min(costs[k] for k in ('device','wall','total'))>0),
                 joint_all=int(min(costs[k] for k in ('device','wall','total','first'))>0))
    return costs,gaps,active,limits(gaps)

def rows(out,items,batch,setting,entry,controls):
    head=dict(batch=batch,setting=setting,entry=entry,controls=' '.join(controls))
    results=[]
    for tag,observed in items:
        costs,gaps,active,bounds=margin(observed,entry,controls)
        first=next((i for i,t in enumerate(gaps,1) if t>0),len(gaps)+1)
        stable=next((i for i,(lo,_) in enumerate(bounds,1) if lo[0]>0),len(gaps)+1)
        assert first<=stable==1+max((i for i,t in enumerate(gaps,1) if t<=0),default=0)
        costs.update(first_win=first,held_from=stable)
        out['allocation'].append(dict(**head,tag=tag,**costs))
        results.append((costs,gaps,active,bounds))
    n,=set(len(v[1]) for v in results)
    subtotal=dict(**head,rows=len(items),n=n)
    for k in ('device','wall','total','first'):
        x=[r[0][k] for r in results]
        subtotal.update({k:median(x),k+'_wins':sum(t>0 for t in x),k+'_ties':x.count(0)})
    for k in ('joint_session','joint_all'):subtotal[k]=sum(r[0][k] for r in results)
    assert subtotal['joint_all']<=subtotal['joint_session']<=min(subtotal[k+'_wins'] for k in ('device','wall','total'))
    out['summary'].append(subtotal)
    previous=0
    for i in range(n):
        point=[r[1][i] for r in results]
        low=[r[3][i][0][0] for r in results]
        rate=[r[3][i][1][0] for r in results]
        point_wins=sum(u>0 for u in point)
        held=sum(z>0 for z in low)
        assert previous<=held<=point_wins and held==sum(r[0]['held_from']<=i+1 for r in results)
        previous=held
        if i+1 in {1,2,5,10,20,25,50,65,100,n}:
            for (tag,_),r in zip(items,results):
                (h,j),(u,k)=r[3][i]
                out['witness'].append(dict(**head,tag=tag,prefix=i+1,point_ns=r[1][i],binding=r[2][i],
                    setup_ns=h,setup_prefix=j,setup_control=r[2][j-1],per_call_ns=round(float(u),8),
                    per_call_prefix=k,per_call_control=r[2][k-1]))
        out['prefix'].append(dict(**head,prefix=i+1,point_wins=point_wins,held=held,rows=len(items),
            center=median(point)/1000,setup_median=median(low)/1000,setup_min=min(low)/1000,
            per_call_median=round(float(median(rate))/1000,9),per_call_min=round(float(min(rate))/1000,9)))
    assert previous==subtotal['total_wins']

def comparisons(k):
    if k in ('final','crosss','crossd','crossw','permutations'):
        yield 'three','ZFD36','F4 F6 ZFD34'
        if k!='permutations':
            yield 'legacy','ZFD36','F4 F6 C4 C6 D4 D6'
            yield 'twin','ZFD36','ZFD34'
    elif k=='direct':
        baseline='F4 F6 C4 C6 D4 D6 O4'
        for a in ['ZFD34','ZFD36','ZKO4','ZW24','ZW26']:
            yield 'originals',a,baseline
        yield 'three','ZFD36','F4 F6 ZFD34'
        yield 'stack','ZFD36','F4 F6 ZFD34 ZKO4'
        yield 'controller','ZW26','F4 F6 ZW24'
        yield 'all','ZFD36',baseline+' ZFD34 ZKO4 ZW24 ZW26'
        yield 'width','ZFD36','ZFD34 ZKO4'
    elif k=='duty':
        yield 'extra','ZWEM26','ZWE6'
        yield 'same_and_narrow','ZWEM26','ZWE4 ZWE6'
        yield 'legacy','ZWEM26','F4 F6 ZWE4 ZWE6 ZWK6'
    elif k=='separate':
        for a in ['ZFD36','ZKO6']:
            yield 'both4',a,'ZKO4 ZFD34'
        yield 'same_width','ZFD36','ZKO6'
    elif k=='neutral':
        yield 'controller','ZW26','F4 F6 ZW24 ZB4 ZB6 ZFX4 ZFX6'
    elif k=='start':
        for a in ['ZCLA6','ZWHL6']:
            yield 'own4_F',a,'F4 F6 '+a[:-1]+'4'
    elif k=='upstream':
        for a in ['ZFD34','ZFD36']:
            yield 'upstream',a,'F4 O4 R4 R5'
    elif k in ('transfers','transferd','transferw'):
        yield 'stack','ZFD36','F4 O4 ZW24 ZW26 ZKO4'
        yield 'controller','ZW26','F4 O4 ZW24'

def test():
    from itertools import product
    for size in range(1,6):
        for gaps in product((-3,0,2,8),repeat=size):
            for i,(h,u) in enumerate(limits(gaps)):
                assert h==min((gaps[j],j+1)for j in range(i,size))
                assert u==min((Q(gaps[j],j+1),j+1)for j in range(i,size))
    # Each control loses 3 of 4. Neither single loss is simultaneous.
    items=[]
    for i in range(4):
        obs={}
        for a,t in zip('vxy',[10,9 if i==1 else 12,8 if i==2 else 14]):
            obs[a]=[dict(i=k,arm=a,cum=k*t,device=t,wall=t) for k in range(1,8)]
        items.append((str(i),obs))
    o=defaultdict(list)
    for t in ['x','y','xy']:rows(o,items,'test',t,'v',list(t))
    assert [r['device_wins'] for r in o['summary']]==[3,3,2]
    assert [r['joint_all'] for r in o['summary']]==[3,3,2]
    assert o['witness'][0]['setup_prefix']==1 and o['witness'][0]['per_call_prefix']==1

def calculate(specs,calls,partial=False):
    storage=groups(calls,['tag','arm'])
    out=defaultdict(list)
    perms=[]
    for spec in specs:
        k=spec['id']
        if spec['n']<65:continue
        check_balance([r['order'] for r in spec['rows']])
        items=[]
        for r in spec['rows']:
            tag=r['tag']
            data={a:storage[tag,a] for a in r['order']}
            assert all(len(m)==spec['n'] for m in data.values())
            items.append((tag,data))
        if re.fullmatch(r'perm[a-f]',k):perms+=items
        for label,v,c in comparisons(k):
            rows(out,items,k,label,v,c.split())
    if not partial:assert not perms
    if len(perms)==24:
        assert len({t for t,_ in perms})==len(perms)==24
        for label,v,c in comparisons('permutations'):
            rows(out,perms,'permutations',label,v,c.split())
    return out

def run():
    test()
    if '--selftest' in sys.argv:return
    out=calculate(json.loads(ORDER.read_bytes()),read('trial_calls_ns'))
    for k,v in out.items():write('joint_'+k,v)
    print('Within-allocation joint wins and prefix margins',{k:len(v) for k,v in out.items()})
if __name__=='__main__':run()
