"""Barrier-dependent sensitivity. Preserve the real last-lane switches across fronts.
No physical lane identity inferred from a logical lane index.
"""
from common import *
import inside
def metrics(group,k,tag,a,step,shape,l):
    m=range(72)
    idx=dict(tag=tag,arm=a,step=step,shape=shape,layer=l,k=k)
    assert len(group)==72
    hi=lambda j:max(group[i][j] for i in m)
    lo=lambda j:min(group[i][j] for i in m)
    def D(i,b,e):return group[i][e]-group[i][b]
    assert lo(0)==0 and all(len(x)==12 for x in group)
    rope=[i for i in m if i%3!=0 and i//3<16]
    merge=[i for i in m if k>1 and i%3!=0 and i//3<8]
    assert len(rope)==32 and len(merge)==16*int(k>1)
    v=dict(start=hi(0),ready=hi(3),release1=hi(4),margin1=lo(4)-hi(3),
          margin2=lo(9)-hi(8) if k else 0,cycle1=hi(4)-hi(3),cycle2=hi(9)-hi(8),
          finish=hi(11),tail=hi(11)-hi(9),combine=hi(10)-hi(9))
    # First synchronization: an independent delay per pre-barrier path,
    # shrink entrance span to one third or all the way to zero.
    def first(mode):
        return max(D(i,0,3)+((group[i][0]+mode-1)//mode if mode else 0)for i in m)
    assert first(1)==hi(3)
    v['paid_skew']=hi(3)-first(3)
    v['no_skew']=hi(3)-first(0)
    assert 0<=v['paid_skew']<=v['no_skew']<=v['start']
    # Keep a per-lane residual from last sync to final store. Remove
    # the interval 9 -> 10 only from lanes scheduled to perform the merge.
    assert all(D(i,9,10)>=0 for i in m)
    def remaining(scale):
        return max(group[i][11]-(D(i,9,10)*scale//2 if i in merge else 0) for i in m)
    v['drop_merge']=hi(11)-remaining(2)
    v['half_merge']=hi(11)-remaining(1)
    assert 0<=v['half_merge']<=v['drop_merge']<=v['tail']
    if merge:
        for h in (1,2):
            active=[i for i in merge if i%3==h]
            assert len(active)==8
            v['merge_'+str(h+1)]=mean(D(i,9,10) for i in active)
            v['max_'+str(h+1)]=max(group[i][11] for i in active)-hi(9)
    r={z:x/50 for z,x in v.items()}
    for z in ('merge_2','merge_3','max_2','max_3'):r.setdefault(z,'')
    def latest(j):return max(m,key=lambda i:group[i][j])
    for name,j,subset in [('first',3,rope),('last',11,merge)]:
        slow=[i for i in m if group[i][j]==hi(j)]
        r[name+'_ties']=len(slow)
        r[name+'_all']=int(all(i in subset for i in slow))
    r.update(rope_last=int(latest(3) in rope),merge_last=int(latest(11) in merge),
       last_row=(latest(11)%3+1 if latest(11)in merge else 0),
       pre_leader=latest(3),tail_leader=latest(11))
    return dict(**idx,**r)
def run(guards=False):
    out=[]
    for shape in 'msdweAB'[:(5 if guards else 7)]:
        tag='guIC'+shape if shape.islower()else 'ic'+shape+'p3'
        for item,a,p in ct.records(RAW,tag):
            k=int(a[-2])
            assert a.startswith('ZIC') and k in range(4)
            records=inside.parse((p/'full.log').read_text(errors='replace'),k,int(item['n']))
            for step,rec in enumerate(records,1):
                for l in (9,39):
                    out.append(metrics([rec[l,i]for i in range(72)],k,tag,a,step,item['shape'],l))
    assert len(out)==(176 if guards else 208)
    fields='start ready release1 margin1 margin2 cycle1 cycle2 finish tail combine paid_skew no_skew drop_merge half_merge rope_last merge_last'.split()
    if not guards:
        boundary=matrix(read('inside_boundary'),['tag','arm','step','layer'])
        for r in out:
            other=boundary[r['tag'],r['arm'],str(r['step']),str(r['layer'])]
            assert float(other['total'])==r['finish']
            assert float(other['combine'])==r['combine']
    write('inside_exposed',out)
    write('inside_exposed_mean',summarize(out,['tag','arm'],fields))
    write('inside_exposed_rows',summarize([r for r in out if r['k']>1],['tag','arm'],
        'merge_2 merge_3 max_2 max_3'.split()))
    print('Barrier exposure',len(out),'first inversions',sum(r['margin1']<0 for r in out),
          'second inversions',sum(r['margin2']<0 for r in out))
if __name__=='__main__':run('--guard' in sys.argv)
