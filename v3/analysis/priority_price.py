"""Adversarial assignment of logical tails to issue ranks. Units of 1/71 tick."""
from common import *
import itertools as it
import inside

def order(w,v_first):
    c=24//w
    assert w in (1,2,3)
    if not v_first:
        return [list(range(3*c*j,3*c*(j+1))) for j in range(w)]
    return [list(range(24+2*c*j,24+2*c*(j+1)))+list(range(c*j,c*(j+1))) for j in range(w)]

def bounds(times,tails):
    # No correspondence assumed within each of the two types.
    low=high=0
    for s,h in zip(times,tails):
        assert len(s)==len(h)
        low=max(low,max(x+y for x,y in zip(sorted(s),sorted(h,reverse=True))))
        high=max(high,max(s)+max(h))
    return low,high

def coupled(a,b,h):
    # Min over a COMMON assignment pi of max_j A_j - max_j B_j
    # = min_{j,i} min_{pi:pi(j)=i} max_k A_k - (b_j+h_i).
    # Remove one slot u and tail v. The sorted optimum of the remainder
    # uses unchanged matches on the ends and a one-rank shift in between.
    plain=[max(x+y for x,y in zip(sorted(s),sorted(t,reverse=True))) for s,t in zip(a,h)]
    best=None
    for t in range(2):
        s,z=zip(*sorted(zip(a[t],b[t])))
        q=sorted(h[t],reverse=True)
        n=len(q)
        pre=[0]*(n+1)
        suf=[0]*(n+1)
        for j in range(n):pre[j+1]=max(pre[j],s[j]+q[j])
        for j in range(n-1,-1,-1):suf[j]=max(suf[j+1],s[j]+q[j])
        for u in range(n):
            for delta in (-1,1):
                mid=0
                for v in range(u,n if delta>0 else -1,delta):
                    if v>u:mid=max(mid,s[v]+q[v-1])
                    if v<u:mid=max(mid,s[v+1]+q[v])
                    now=max(plain[1-t],s[u]+q[v],pre[min(u,v)],mid,suf[max(u,v)+1])-z[u]-q[v]
                    if best is None or now<best:best=now
    return best

def test():
    for w in [1,2,3]:
        for vf in (0,1):
            blocks=order(w,vf)
            assert sorted(sum(blocks,[]))==list(range(72))
            assert {len(k)for k in blocks}=={72//w}
            if vf:
                assert all(b[:48//w]==[x for x in b if x>=24] for b in blocks)
    count=0
    # Exhaust all 15 placements and both independent permutations on 2+4 lanes.
    for w in (1,2):
        for d in range(4):
            s=[k//w*d for k in range(6)]
            for h in ([0,0,0,0,0,0],[0,3,6,7,8,9],[1,5,0,4,3,6],[0,6,6,6,0,4],
                      [0,7,0,1,2,3]):
                c,v=tuple(h[:2]),tuple(h[2:])
                all_cost=[]
                for places in it.combinations(range(6),2):
                    slots=[[s[i] for i in range(6)if (i in places)==b]for b in (True,False)]
                    ends=[max(max(x+y for x,y in zip(slots[0],p)), max(x+y for x,y in zip(slots[1],q)))
                            for p in it.permutations(c)for q in it.permutations(v)]
                    assert bounds(slots,[c,v])==(min(ends),max(ends))
                    second=[s[1::3]+s[::3]+s[2::3],s[::-1]][(sum(places)+w)%2]
                    alt=[[second[i] for i in range(6)if (i in places)==b]for b in (True,False)]
                    changed=[max(max(x+y for x,y in zip(alt[0],p)),max(x+y for x,y in zip(alt[1],q)))
                            for p in it.permutations(c)for q in it.permutations(v)]
                    diff=[x-y for x,y in zip(ends,changed)]
                    assert (min(diff),max(diff))==(coupled(slots,alt,[c,v]),-coupled(alt,slots,[c,v]))
                    all_cost.append(max(ends))
                    count+=len(ends)
                assert min(all_cost)==(all_cost[-1] if max(v)>=max(c) else all_cost[0])
    return count

def compute(group):
    step=max(q[0] for q in group)
    assert min(q[0] for q in group)==0 and len(group)==72
    h=[[71*(q[3]-q[0]) for j,q in enumerate(group)if bool(j%3)==bool(t)] for t in (0,1)]
    a,b=map(max,h)
    layout={}
    def calc(w,vf,lag=0):
        times=[[],[]]
        for j,block in enumerate(order(w,vf)):
            for t,c in enumerate(block):
                times[int(c>=24)].append(t*step+int(j!=0)*lag*71)
        layout[w,vf,lag]=times
        lo,hi=bounds(times,h)
        if vf and not lag:assert hi==max(a+(72//w-1)*step,b+(48//w-1)*step)
        return lo,hi
    sl,su=calc(1,0)
    pl,pu=calc(1,1)
    dl,du=calc(3,0)
    jl,ju=calc(3,1)
    if b>=a:assert ju<=du and pu<=su
    z=dict(Hc=a,Hv=b,tick71=step,observed=max(q[3] for q in group)*71,
           normal_lo=sl,normal_hi=su,serial_lo=pl,serial_hi=pu,direct_lo=dl,direct_hi=du,
           first_lo=jl,first_hi=ju,alone=su-pu,on_three=du-ju,
           both=su-ju,extra=pu-ju,guarantee=pl-ju,at_500=pl-calc(3,1,25)[1],
           at_1000=pl-calc(3,1,50)[1])
    base=layout[1,1,0]
    fast=layout[3,1,0]
    z['fixed_min']=coupled(base,fast,h)
    z['fixed_max']=-coupled(fast,base,h)
    z['fixed_1us']=coupled(base,layout[3,1,50],h)
    z['fixed_serial']=coupled(layout[1,0,0],base,h)
    z['fixed_three']=coupled(layout[3,0,0],fast,h)
    assert pl-ju<=z['fixed_min']<=z['fixed_max']<=pu-jl and z['fixed_min']>=0
    assert z['fixed_1us']>=z['fixed_min']-3550
    assert z['both']==z['alone']+z['extra']
    assert z['guarantee']>=z['at_500']>=z['at_1000']
    return dict(**{k:t/3550 for k,t in z.items()},dominant=int(b>=a))

def run(guard):
    n=test()
    data=[]
    for shape in 'msdweAB'[:(5 if guard else 7)]:
        tag='guIC'+shape if shape.islower()else 'ic'+shape+'p3'
        for item,a,p in ct.records(RAW,tag):
            k=int(a[-2])
            rows=inside.parse((p/'full.log').read_text(errors='replace'),k,int(item['n']))
            for step,rec in enumerate(rows,1):
                for layer in (9,39):
                    v=compute([rec[layer,i]for i in range(72)])
                    data.append(dict(tag=tag,arm=a,step=step,layer=layer,**v))
    assert len(data)==(176 if guard else 208)
    write('priority_price',data)
    write('priority_price_mean',summarize(data,['tag','arm'],list(v)))
    print('Priority bounds',len(data),'dominant',sum(r['dominant']for r in data),'brute-force orderings',n)
if __name__=='__main__':run('--guard' in sys.argv)
