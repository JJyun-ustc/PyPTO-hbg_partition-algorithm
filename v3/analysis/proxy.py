"""Independently verify dual variables and reconstruct edge penalties from final tickets."""
from micro import *
def calc():
    out=[];tall=[]
    for arm in ('D4','D6'):
        n=int(arm[-1])-1
        model,prog,pos=plan(arm)
        assert prog
        succ=defaultdict(list)
        for j,r in enumerate(model):
            for i in r['pred']:succ[i].append(j)
        for batch in range(2):
            f=V2/'model'/arm/f'cost_2_{n}_{batch}.tsv'
            count,old,new,ns,sol=one(ct.cert(f))
            rho=5+2*batch
            cost=0;num=0;changed=0
            orig={j:one(pos[t]) for t,j,*_ in sol}
            assert set(orig)==set(range(count))
            if n==5:
                _,_,g=plan('G6')
                assert all(orig[i]==one(g[t]) for i,(t,*_) in enumerate(sol))
            for i,(t,j,u,v,*line) in enumerate(sol):
                assert model[t]['head'][1] in ((12,) if batch else (9,10))
                x=one(pos[one(model[t]['pred'])]);y=one(pos[one(succ[t])])
                changed+=int(orig[i][0]!=orig[j][0])
                for k,w in enumerate(line):
                    s,c,b,e=orig[k]
                    if w<0:continue
                    assert b>=x[3] and e<=y[2]
                    def phi(a,gap):
                        d=0 if s==a else (1 if domain(a,n)==domain(s,n) else 3)
                        return d+max(0,rho+d-gap)
                    assert w==phi(x[0],b-x[3])+phi(y[0],y[2]-e)
                    num+=1
            out.append(dict(arm=arm,batch=batch,n=count,old=old,new=new,dual=sum(r[2]+r[3] for r in sol),
                       allowed=num,owner_changes=changed,solver_ns=ns,hash=sha(f.read_bytes())))
    write('v2_proxy',out)
    for a in ('B6','K6','D4','D6'):
        m,p,q=plan(a)
        for role in sorted(set(x['head'][1] for x in m)):
            ts=[i for i,x in enumerate(m) if x['head'][1]==role]
            sizes=[m[t]['head'][6] for t in ts]
            jumps=[max(q[t],key=lambda z:z[3])[3] for t in ts]
            blocks=[s for t in ts for s,c,b,e in q[t]]
            tall.append(dict(arm=a,role=ct.ROLES[role],n=len(ts),blocks=sum(sizes),max_degree=max(len(m[t]['pred']) for t in ts),
                edges=sum(len(m[t]['pred']) for t in ts),last=max(jumps),owners=len(set(blocks)),max_per_s=max(Counter(blocks).values())))
    write('v2_granularity',tall)
    for tag in ('l1core2','l1ab2'):
        rows=[r for r in read('v2_clock') if r['tag']==tag]
        by=groups(rows,['arm'])
        diffs=[]
        for (arm,),rs in sorted(by.items()):
            for key in rs[0]:
                if key in ['tag','arm','layer']:continue
                series=[float(r[key]) for r in rs]
                diffs.append(dict(tag=tag,arm=arm,field=key,mean=mean(series),sd=stddev(series),p05=quantile(series,.05),
                    p95=quantile(series),lo=min(series),hi=max(series)))
        write('v2_jitter_'+tag,diffs)
        if tag=='l1ab2':
            ab=[]
            for key in rs[0]:
                if key in ['tag','arm','layer']:continue
                v=[mean(float(r[key]) for r in by[a+'6',]) for a in 'GMAD']
                g,m,a,d=v
                ab.append(dict(field=key,G=g,M=m,A=a,D=d,G_M=g-m,G_A=g-a,A_D=a-d,M_D=m-d,interaction=g-m-a+d))
            write('v2_l1_factors',ab)
    print('penalty & ticket checks',len(out),'cost matrices')
if __name__=='__main__':calc()
