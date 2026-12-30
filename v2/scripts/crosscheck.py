"""Check that each certified minimum actually labels the emitted schedule."""
from common import *
def verify_batch(model,pre,post,team,matrix,kind):
    n,old,new,ns,rows=matrix
    targets=[i for i,x in enumerate(model) if x['head'][1] in ((9,10) if kind==0 else (12,)) and x['head'][6]==1]
    assert targets==[r[0] for r in rows]
    source={t:(b,f,s,c,l) for t,j,b,f,s,c,l in pre['tickets'] if model[t]['head'][6]==1}
    emitted={t:(b,f,s,c,l) for t,j,b,f,s,c,l in post['tickets'] if model[t]['head'][6]==1}
    allowed=0
    extra_forbidden=0
    moved=0
    for i,(t,j,u,v,*line) in enumerate(rows):
        assert emitted[t]==source[targets[j]],(t,emitted[t],source[targets[j]])
        moved+=i!=j
        a,=model[t]['pred']
        succ,=[z for z,x in enumerate(model) if t in x['pred']]
        assert source[a]==emitted[a] and source[succ]==emitted[succ]
        rho=7 if kind else 5
        for k,cost in enumerate(line):
            b,f,s,_,_=source[targets[k]]
            l=b-source[a][1]
            r=source[succ][0]-f
            if l<0 or r<0:
                assert cost==-1
                continue
            if cost<0:
                extra_forbidden+=1
                continue
            def penalty(x,gap):
                y=source[x][2]
                d=0 if s==y else 1 if owner_domain(s,team)==owner_domain(y,team) else 3
                return d+max(0,rho+d-gap)
            assert cost==penalty(a,l)+penalty(succ,r)
            allowed+=1
    return dict(size=n,old=old,new=new,finite=allowed,other_exclusions=extra_forbidden,moved=moved)
def crosscheck():
    ix={(obj['build'],obj['arm']):RAW/k/'model' for k,obj in approved().items()
        if obj['shape']=='m' and obj['build'].startswith('D')}
    proofs=[]
    for (build,arm),folder in ix.items():
        ctrl={'M6':'G6','D6':'A6','P6':'A6','T6':'B6'}.get(arm)
        if (build,ctrl) not in ix:continue
        for k in [2,3]:
            nodes=parse_model(folder/f'model_{k}.tsv')
            reference=ix[build,ctrl]
            assert nodes==parse_model(reference/f'model_{k}.tsv')
            for s in [3,5]:
                before=plan(reference/f'plan_{k}_{s}.tsv')
                after=plan(folder/f'plan_{k}_{s}.tsv')
                assert before['head'][:6]==after['head'][:6]
                movable={12} if arm=='T6' else {9,10,12}
                fixed=lambda q: sorted(x for x in q['tickets'] if nodes[x[0]]['head'][1] not in movable)
                assert fixed(before)==fixed(after)
                for kind in ([1] if arm=='T6' else [0,1]):
                    matrix=cert(folder/f'cost_{k}_{s}_{kind}.tsv')[0]
                    result=verify_batch(nodes,before,after,s,matrix,kind)
                    proofs.append(dict(build=build,arm=arm,pre=ctrl,phase=k,S=s,batch=kind,**result))
    write('emitted_matching',proofs)
    print('Attached to emitted reservations',len(proofs),'checked finite arcs',sum(p['finite'] for p in proofs))
if __name__=='__main__':crosscheck()
