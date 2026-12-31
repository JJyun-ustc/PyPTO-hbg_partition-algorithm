"""Sensitivity on observed L1 order. No rescheduling or counterfactual hardware claim."""
from common import *
from micro import plan,get_shells

def graph(m,h):
    # Each non-MIX block waits for all blocks of its input tasks AND the previous
    # block on the *observed* physical core. MIX siblings are represented by one source.
    u=max(e for c,b,e in h[0])
    blocks=sorted((b,e,t,c) for t in h if t for c,b,e in h[t])
    by=defaultdict(list)
    for i,(_,_,t,c) in enumerate(blocks):by[t].append(i)
    last={}
    parents=[];lag=[];cost=[];finish=[];desc=[]
    for i,(b,e,t,c) in enumerate(blocks):
        a=[j for k in m[t]['pred'] for j in by[k] if k!=0]
        if c in last:a.append(last[c])
        assert all(j<i for j in a)
        r=max([u]+[blocks[j][1] for j in a])
        assert r<=b<e
        parents.append(tuple(sorted(set(a))))
        lag.append(b-r);cost.append(e-b);finish.append(e)
        last[c]=i
        desc.append(m[t]['head'][1:4])
    return u,blocks,parents,lag,cost,finish,desc

def run():
    raw=[]
    for tag in ['l1core2','l1ab2']:
        for p in sorted((V2/tag).iterdir()):
            arm=p.name
            m=plan(arm)[0]
            shells=get_shells(p)
            for g in range(7,46):
                u,blocks,parents,lag,cost,finish,desc=graph(m,shells[g])
                def find(*types):return [i for i,(r,_,_) in enumerate(desc) if r in types]
                n=len(blocks)
                dn=find(12);dr=find(13);qkv=find(3,4,5)
                assert len(dn)==85 and len(dr)==5
                def vec(f):
                    return [max(f[i] for i in s) for s in (dn,dr,qkv,range(n))]
                f0=vec(finish)
                last=max(dn,key=finish.__getitem__)
                cand=[i for i in dn if desc[i][1]==4]
                last4=max(cand,key=finish.__getitem__)
                slow=lambda s:max(s,key=finish.__getitem__)
                opts=[('identity',[],False),('down_last',[last],False), ('down_last_lag',[last],True),
                    ('down4_last',[last4],False), ('down4_all',cand,False), ('down4_all_lag',cand,True),
                    ('down_all',dn,False),('silu_last',[slow(find(11))],False),
                    ('dcr_last',[slow(dr)],False), ('qkv_last',[slow(qkv)],False)]
                for name,sel,wait in opts:
                    a=(lag if wait else cost).copy()
                    for i in sel:a[i]=max(0 if wait else 1,a[i]-250)
                    y=lag if not wait else a
                    z=cost if wait else a
                    f=[]
                    for i,pr in enumerate(parents):
                        v=max((f[j] for j in pr),default=u)+y[i]+z[i]
                        assert v<=finish[i] and (name!='identity' or v==finish[i])
                        f.append(v)
                    v=vec(f)
                    delta=[(x-y)/50 for x,y in zip(f0,v)]
                    assert all(k>=0 for k in delta)
                    raw.append(dict(tag=tag,arm=arm,layer=g-7,case=name,n=len(sel),arcs=sum(map(len,parents)),
                        touched=sum((lag if wait else cost)[i]-a[i] for i in sel)/50,
                        last_col=desc[last][1],last_tile=desc[last][2],affected=sum(a>b for a,b in zip(finish,f)),
                        advance_dn=delta[0],advance_dr=delta[1],advance_qkv=delta[2],advance_end=delta[3],
                        moves=int(delta[3]>0),end=(f0[-1]-u)/50))
    write('order_path',raw)
    write('order_path_mean',summarize(raw,['tag','arm','case'],
        'n arcs touched affected advance_dn advance_dr advance_qkv advance_end moves end'.split()))
    print(len(raw),'replays')
if __name__=='__main__':run()
