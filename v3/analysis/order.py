"""Frozen incumbent test and marginal-only expected-max bound; never a counterfactual replay."""
from common import *
from micro import get_shells
def moment(zs):
    # Eq. for the tight max-mean bound with unconstrained correlations, Q09.
    # We only use the elementary upper-bound inequality, valid also for zero-variance columns.
    # Decimal ternary search keeps the *argmin* reproducible on Python 3.10 and
    # 3.12 when the slope vanishes. The bound already agreed to 1e-12 relative.
    from decimal import Decimal,localcontext
    with localcontext() as ctx:
        ctx.prec=48
        data=[[Decimal.from_float(float(x)) for x in col] for col in zs]
        mus=[sum(c)/len(c) for c in data]
        var=[sum((x-m)**2 for x in c)/len(c) for m,c in zip(mus,data)]
        def val(z):
            return z+sum((m-z+((m-z)**2+v).sqrt())/2 for m,v in zip(mus,var))
        width=100*max(var).sqrt()+1
        a=min(mus)-width
        b=max(mus)+width
        for _ in range(96):
            u=(2*a+b)/3;v=(2*b+a)/3
            if val(u)<val(v):b=v
            else:a=u
        z=(a+b)/2
        return float(z),float(val(z))
def calc():
    out=[];events=[];rec=[]
    for tag in ['l1core2','l1ab2']:
        for folder in sorted((V2/tag).iterdir()):
            arm=folder.name
            shells=get_shells(folder)
            down_rows=[x for x in read('v2_down') if x['tag']==tag and x['arm']==arm]
            for kind in ('MIX72','MIX24C','MIX48V','Down5'):
                if kind=='Down5':
                    columns=matrix(down_rows,['layer','col'])
                    obs=[[float(columns[str(i),str(k)]['finish']) for k in range(5)] for i in range(39)]
                else:
                    obs=[]
                    for g in range(7,46):
                        q=shells[g][0]
                        t0=min(b for _,b,e in q)
                        obs.append([(e-t0)/50 for c,b,e in sorted(q) if kind=='MIX72' or (c<24)==(kind=='MIX24C')])
                assert len(obs)==39 and all(len(r)==len(obs[0]) for r in obs)
                xs=list(zip(*obs))
                z,bb=moment(xs)
                top=[max(row) for row in obs];win=[r.index(max(r)) for r in obs]
                ties=sum(r.count(max(r))>1 for r in obs)
                gap=[max(r)-sorted(r)[-2] for r in obs]
                def budget(h):return mean(min(h,d) for d in gap)
                assert max(map(mean,xs))<=mean(top)+1e-6<=bb+2e-6
                common=dict(tag=tag,arm=arm,kind=kind)
                counter=Counter(win)
                fixed=min(counter,key=lambda c:(-counter[c],c))
                score=[max(r)-max([v-5*int(i==fixed) for i,v in enumerate(r)]) for r in obs]
                train=min(range(len(xs)),key=lambda j:-sum(x==j for x in win[:19]))
                test=[max(r)-max([v-5*int(i==train) for i,v in enumerate(r)]) for r in obs[19:]]
                out.append(dict(**common,width=len(xs),top_mu=mean(top),largest_mu=max(map(mean,xs)),q09=bb,z=z,
                          spread=mean(max(r)-min(r) for r in obs),gap=mean(gap),ties=ties,mode=fixed,mode_n=counter[fixed],
                          oracle1=budget(1),oracle5=budget(5),mode5=mean(score),train_w= train,eval5=mean(test),oracle10=budget(10)))
                for i,r in enumerate(obs):
                    events.append(dict(**common,layer=i,first_id=win[i],last_finish=top[i],ties=r.count(max(r)),
                        gap=gap[i],mode5=score[i],oracle5=min(gap[i],5)))
                for i,col in enumerate(xs):
                    rec.append(dict(**common,index=i,mu=mean(col),sd=stddev(col),last=counter[i]))
    write('order_bounds',out);write('order_records',events);write('order_lanes',rec)
    print(len(out),'groups,',len(events),'extrema,',len(rec),'lane summaries')
if __name__=='__main__':calc()
