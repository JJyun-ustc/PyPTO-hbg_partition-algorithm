"""Inspect the incumbent only. Batch readiness, workload and placement exposure for the design budget."""
from common import *
from physical import scheduler
from flow import roles
def service():
    items=[];totals=[]
    for path in sorted((RAW/'v3prof3').glob('*_*')):
        if not (path/'trace').is_dir():continue
        q=tracefile(path);posts=scheduler(q,None)
        arm=path.name.split('_')[-1]
        if arm not in ('F4','F6','D4','D6'):continue
        td=q['scheduler_records']['streams']
        ready=defaultdict(list)
        for stream in td:
            for x in stream['records']:
                if x['kind']=='graph_prepare':
                    ready[x['task_id']].append((x['start_cycles'],x['end_cycles'],x['tasks_processed']))
        first=min(min(rs)[0] for rs in ready.values())
        ix=defaultdict(list)
        for c,k,j,*_ in q['aicore_tasks']:
            if k>>62==1:ix[k>>32&0x3fffffff].append(posts[c,j])
        def time(seq):return sum(y-x for x,y,n in seq)/50
        for g,v in sorted(ready.items()):
            events=ix[g];assert events
            lo,hi=min(v)[0],max(b for a,b,n in v)
            w=min(events)[0]
            items.append(dict(arm=arm,g=g,start=(lo-first)/50,end=(hi-first)/50,cpu=time(v),n=len(v),
                         subtasks=sum(n for a,b,n in v),first_issue=(w-first)/50,last_fin=(max(z for a,z in events)-first)/50,
                         late=(hi-w)/50,preissue=sum(max(0,min(b,w)-a) for a,b,n in v)/50))
        xs=[y for y in items if y['arm']==arm]
        ed=[r for s in td for r in s['records'] if r['kind']=='early_dispatch']
        totals.append(dict(arm=arm,n=len(xs),wall=max(x['end'] for x in xs),cpu=sum(x['cpu'] for x in xs),
           avg=mean(x['cpu'] for x in xs),p95=quantile([x['cpu'] for x in xs]),
           active=sum(x['late']>0 for x in xs),peak_late=max(x['late'] for x in xs),
           post_cpu=sum(x['cpu']-x['preissue'] for x in xs),ed_n=len(ed),ed_staged=sum(y['tasks_processed'] for y in ed),
           ed_us=sum(y['end_cycles']-y['start_cycles'] for y in ed)/50))
    write('incumbent_prepare',items);write('incumbent_control',totals)
def batches():
    labels=roles()[0]
    out=[];dur=[];detail=[]
    for r in read('bridge_calls'):
        if r['arm']!='F4':continue
        p=one((RAW/r['tag']).glob('*_F4'))/('probe'+r['i'])
        q=tracefile(p)
        items=defaultdict(lambda:defaultdict(list))
        for c,k,j,b,e,*_ in q['aicore_tasks']:
            if k>>62==1:items[k>>32&0x3fffffff][k&0xffffffff].append((b,e,c))
        for g in range(6,45):
            ids=items[g]
            assert len(ids[9])==72
            t0=max(e for b,e,c in ids[9])
            key=dict(tag=r['tag'],inv=r['i'],layer=g-6)
            def z(t):return max(e-t0 for _,e,c in ids[t])/50
            casts=[z(38+j) for j in range(5)]
            b=max(casts);s=[z(174+k) for k in range(17)]
            d=[max(z(191+j*17+k) for k in range(17)) for j in range(5)]
            last=max(d);first=min(d)
            cube=[[] for _ in range(24)]
            byname=defaultdict(list)
            for t,work in ids.items():
                for x,y,c in work:
                    if c<24 and t>9:
                        cube[c].append((x,y,labels[t]))
                    byname[labels[t]].append((y-x)/50)
            gap=defaultdict(int)
            for lane in cube:
                seq=sorted(lane)
                assert seq
                for (x,y,a),(u,v,h) in zip(seq,seq[1:]):
                    assert u>=y
                    gap[a+'_'+h]+=u-y
            for side,vals in [('Cast',casts),('SiLU',s),('Down',d)]:
                for i,t in enumerate(vals):detail.append(dict(**key,role=side,i=i,t=t,slack=max(vals)-t))
            for kind,dt in byname.items():
                dur.append(dict(**key,role=kind,n=len(dt),mu=mean(dt),sigma=stddev(dt),p05=quantile(dt,.05),p95=quantile(dt)))
            assert len(byname['Down'])==85 and len(byname['GateUp'])==170
            out.append(dict(**key,**{'cast'+str(j):t for j,t in enumerate(casts)},cast_span=b-min(casts),
                join=z(43),silu_span=max(s)-min(s),down_span=last-first,down_gap=last-sorted(d)[-2],down_last=last,
                down_avglead=mean(last-x for x in d),dcr=z(276),
                **{'mu_'+k:mean(byname[k]) for k in ('GateUp','Down','SiLU','DCR','QKV')},
                intra=sum(v for k,v in gap.items() if 'O' not in k)/1200,
                gg=gap['GateUp_GateUp']/1200,gd=gap['GateUp_Down']/1200,dd=gap['Down_Down']/1200,
                o_to_g=gap['O_GateUp']/1200))
    assert len(out)==624
    write('incumbent_layers',out)
    write('incumbent_roles',summarize(dur,['role'],'n mu sigma p05 p95'.split()))
    h=summarize(detail,['role','i'],['t','slack'])
    for k,z in groups(detail,['role','i']).items():
        dst=one(a for a in h if (a['role'],a['i'])==k)
        dst.update(last=sum(v['slack']==0 for v in z),sigma=stddev([v['t'] for v in z]))
    write('incumbent_columns',h)
    write('incumbent_budget',[dict(metric=k,mu=mean(row[k] for row in out),sigma=stddev([row[k] for row in out]),
        p05=quantile([row[k] for row in out],.05),p95=quantile([row[k] for row in out])) for k in out[0] if k not in key])
if __name__=='__main__':
    service();batches()
