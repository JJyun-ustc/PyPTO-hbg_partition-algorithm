"""Count observed payback within the actual ordered invocations, including cold starts."""
from common import *
def cumulative():
    calls=rows('calls')
    data=defaultdict(list)
    index=[]
    summary=[]
    curves=[]
    for x in calls:
        data[x['tag'],x['label']].append(x)
    for v in rows('pairs'):
        if not v['family'].startswith('p'):continue
        meta={k:v[k] for k in ['family','tag','rep','base','candidate']}
        left=data[v['tag'],v['base']]
        right=data[v['tag'],v['candidate']]
        assert len(left)==len(right)==105
        a,b=Counter(),Counter()
        panel=[]
        for i,(x,y) in enumerate(zip(left,right),1):
            assert i==int(x['inv'])==int(y['inv'])
            # Sum integer nanoseconds recovered exactly from the receipts.
            rec=dict(**meta,inv=i)
            for k in ('wall','device','bind'):
                a[k]+=round(1e6*float(x[k]))
                b[k]+=round(1e6*float(y[k]))
                rec['base_'+k]=a[k]/1e6
                rec['candidate_'+k]=b[k]/1e6
                rec[k+'_ms']=(a[k]-b[k])/1e6
                rec[k+'_pct']=100*(a[k]-b[k])/a[k]
            panel.append(rec)
        curves.extend(panel)
        out=dict(meta)
        for k in ('wall','device','bind'):
            key=k+'_ms'
            gains=[x[key] for x in panel]
            out[k+'_first']=gains[0]
            out[k+'_hot100']=gains[-1]-gains[4]
            out[k+'_total']=gains[-1]
            out[k+'_pct']=panel[-1][k+'_pct']
            out[k+'_first_win']=next((i for i,z in enumerate(gains,1) if z>0),'')
            last_loss=max((i for i,z in enumerate(gains,1) if z<=0),default=0)
            out[k+'_win_to_end']=last_loss+1 if last_loss<len(gains) else ''
        index.append(out)
    write('cumulative',curves)
    write('break_even',index)
    for v in rows('contrasts'):
        if not v['family'].startswith('p'):continue
        meta={k:v[k] for k in ('family','base','candidate')}
        grp=[x for x in index if all(x[k]==q for k,q in meta.items())]
        assert len(grp)==6
        out=dict(meta,n=len(grp))
        for k in ('wall','device','bind'):
            for suffix in ('_first','_hot100','_total','_pct'):
                out[k+suffix]=median(x[k+suffix] for x in grp)
            out[k+'_any_wins']=sum(isinstance(x[k+'_first_win'],int) for x in grp)
            out[k+'_total_wins']=sum(x[k+'_total']>0 for x in grp)
            out[k+'_hot_wins']=sum(x[k+'_hot100']>0 for x in grp)
        summary.append(out)
    write('break_even_summary',summary)
    tail=[]
    for g in rows('groups'):
        if not g['family'].startswith('p'):continue
        z=[r for r in calls if r['family']==g['family'] and r['label']==g['label'] and int(r['hot'])]
        assert len(z)==600
        top=max(z,key=lambda r:float(r['wall']))
        v=dict(family=g['family'],label=g['label'],n=len(z),over1ms=sum(float(r['bind'])>1 for r in z),
            worst_tag=top['tag'],worst_inv=top['inv'],same_device=top['device'],same_bind=top['bind'])
        for name in ('device','wall','bind'):
            arr=[float(r[name]) for r in z]
            v[name+'_max']=max(arr)
            v[name+'_p99']=pctl(arr,.99)
            v[name+'_mean']=mean(arr)
        tail.append(v)
    write('host_tail',tail)
    # Post-hoc robustness only. All allocations remain in the primary decision.
    grouped=defaultdict(list)
    for v in rows('pairs'):
        if v['family'].startswith('p'):
            grouped[v['family'],v['base'],v['candidate']].append(v)
    checks=[]
    for (fam,a,b),items in grouped.items():
        assert len(items)==6
        for held in items:
            keep=[r for r in items if r['tag']!=held['tag']]
            assert len(keep)==5
            check={k:median(float(f[k]) for f in keep) for k in ['dev_p50_pct','dev_p95_pct','wall_p50_pct']}
            checks.append(dict(family=fam,base=a,candidate=b,excluded=held['tag'],**check))
    write('sensitivity',checks)
    print('Cold-through-105 cumulative comparisons',len(index))
if __name__=='__main__':cumulative()
