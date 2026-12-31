"""An accounting of logical byte visits and calls, not external memory traffic."""
from common import *
import definition
def cost(y):
    n=len(y['tasks']);e=y['edges'];r=y['roots']
    assert all(t['plan']==3 for t in y['tasks']) and not y['heap'] and not y['relative']
    assert r==sum(not t['fanin'] for t in y['tasks'])
    csr=8*(n+1)+4*e
    aligned=(104+csr+2*r+7)//8*8
    end=aligned+88*n
    assert end+96*y['params']+12*y['scalars']==y['bytes']
    tail=end-8
    fresh=csr+168*n+2*r
    return dict(tasks=n,edges=e,roots=r,csr=csr,root=2*r,offsets=8*n,defs=80*n,limit=end,
             prefix=tail,slow_image=fresh,fast_image=tail,fast_with_literal=2*tail,confirmed=2*tail+csr+2*r,miss=2*tail+fresh,
             slow_calls=4+3*n+r,fast_chunks=(tail+255)//256,
             trailing=y['bytes']-end,binding_tensor=y['params'],scalars=y['scalars'])
def run():
    catalog=definition.load('--partial' in sys.argv)
    results=[];samples=[]
    for label,phases in [('ZP0',[0]),('ZW2',[0,1,2])]:
        sizes=[cost(catalog[label,i]) for i in phases]
        for i,s in zip(phases,sizes):results.append(dict(label=label,phase=i,**s))
        # Accounting under a specified consecutive assignment. Include
        # the six non-graph prelude slots and the final command when distributing.
        for width in [4,6]:
            d=[0]*40 if label=='ZP0' else [0]+[1]*39+[2]
            for plan in ['split','ordered1','ordered2']:
                assignment=[]
                if plan=='split':
                    total=len(d)+7
                    for t in range(width):
                        assignment.append([d[j-6] for j in range(t*total//width,(t+1)*total//width) if 6<=j<total-1])
                else:
                    n=int(plan[-1])
                    if width<6:continue
                    assignment=[d[i::n] for i in range(n)]
                assert Counter(sum(assignment,[]))==Counter(d)
                for w,parts in enumerate(assignment):
                    fresh=[i for p,i in enumerate(parts) if p==0 or parts[p-1]!=i]
                    m=dict(label=label,width=width,plan=plan,reader=w,shells=len(parts),walks=len(fresh),
                        order=' '.join(map(str,fresh)))
                    for k in ('prefix','slow_image','fast_with_literal','confirmed','miss','slow_calls','fast_chunks'):
                        m[k]=sum(sizes[i][k] for i in fresh)
                    samples.append(m)
    # Independent observed participants, not inferred from post order.
    obs=read('meter_worker')
    for arm in ('ZQW26','ZQTP6','ZQTP4'):
        label='ZW2' if arm=='ZQW26' else 'ZP0'
        q=sorted((v for v in obs if v['arm']==arm),key=lambda v:int(v['tid']))
        rows=[r for r in samples if r['plan']=='split' and r['label']==label and r['width']==int(arm[-1])]
        assert len(q)==len(rows)
        for worker,row in zip(q,rows):
            assert int(worker['graphs'])==row['shells'] and int(worker['full'])==row['walks']
    write('prefix_geometry',results)
    write('prefix_readers',samples)
    print('Prefix geometry',len(results),'reader profiles',len(samples))
if __name__=='__main__':run()
