"""Align events once. Negative cross-counter differences are data, never clipped."""
from lanes import *

def phases(raw,team,meta,tables):
    assert raw['metadata']['core_to_thread']==[owner(c,team) for c in range(72)]
    streams=raw['scheduler_records']['streams']
    assert sorted(s['scheduler_id'] for s in streams)==list(range(team+1))
    for stream in streams:
        i=stream['scheduler_id']
        cap=stream['capture']
        events=stream['records']
        assert cap['committed']==len(events) and cap['dropped']==0 and not cap['truncated']
        counts=Counter()
        intervals=[]
        total=Counter()
        nested=[]
        drains={}
        for r in events:
            b,e=r['start_cycles'],r['end_cycles']
            assert r['run_epoch']==1 and b<=e
            kind=r['kind']
            counts[kind]+=1
            total[kind]+=e-b
            if kind in ('drain_prepare','drain_publish'):
                nested.append((r['loop_iter'],b,e))
                continue
            if kind=='drain':
                assert r['loop_iter'] not in drains
                drains[r['loop_iter']]=(b,e)
            intervals.append((b,e))
        for it,b,e in nested:
            a,z=drains[it]
            assert a<=b<=e<=z
        intervals.sort()
        assert all(a[1]<=b[0] for a,b in zip(intervals,intervals[1:]))
        first=intervals[0][0]
        last=intervals[-1][-1]
        union=sum(e-b for b,e in intervals)
        assert union<=last-first
        row=dict(**meta,thread=i,committed=cap['committed'],dropped=cap['dropped'],child_records=len(nested),
            active=(last-first)/50,union=union/50,unknown=(last-first-union)/50)
        for name in counts:
            row[name+'_n']=counts[name]
            row[name+'_us']=total[name]/50
        if i<team:
            assert set(counts)<=set(['complete','dispatch','graph_prepare','drain_prepare','drain_publish','drain'])
            tables['scheduler'].append(row)
        else:tables['resolver'].append(row)

def align(tag,label,p,tables):
    build,arm,team,d,e,model,plans,raw,shells=inputs(tag,label,p)
    meta=dict(tag=tag,label=label,build=build,arm=arm)
    if raw['chip_swimlane_level']==3:phases(raw,team,meta,tables)
    jobs=raw['aicore_tasks']
    control=raw['scheduler_tasks']['records']
    assert len(control)==len(jobs)==19208
    stamps={(c,k):(b,f) for c,k,b,f,epoch in control if epoch==1}
    assert len(stamps)==len(control) and len({(r[0],r[2]) for r in jobs})==len(jobs)
    assert all(0<k<65536 for c,k in stamps)
    mapping=defaultdict(lambda:defaultdict(list))
    counts=Counter()
    packed=Counter()
    pair=Counter()
    diff=[]
    service=[]
    waits=[]
    roles=defaultdict(list)
    groups=defaultdict(list)
    for c,key,k,b,f,setup,epoch in jobs:
        assert epoch==1
        dispatch,finish=stamps[c,k]
        assert finish>=dispatch and f>=b
        diff.append(finish-f)
        service.append(finish-dispatch)
        waits.append(b-dispatch)
        s=owner(c,team)
        packed[s,dispatch]+=1
        pair[s,c,finish]+=1
        if key>>62==1:
            g=(key>>32)&0x3fffffff
            t=key&0xffffffff
            mapping[g][t].append((s,dispatch,finish,c,k))
    rawrow=dict(**meta,n=len(diff),max_id=max(k for _,k in stamps),
        finish_negative=sum(z<0 for z in diff),finish_min_ticks=min(diff),dispatch_negative=sum(z<0 for z in waits),
        dispatch_min_ticks=min(waits),raw_finish_p50_ticks=median(diff),raw_finish_p95_ticks=pctl(diff),
        raw_launch_p50_ticks=median(waits),raw_launch_p95_ticks=pctl(waits),
        combined_p50_us=median(service)/50,combined_p95_us=pctl(service)/50,
        times_same_s=len(packed),shared_dispatch=sum(n for n in packed.values() if n>1),max_batch=max(packed.values()),
        shared_finish_core=sum(n for n in pair.values() if n>1))
    lat=[]
    same=[]
    split=[]
    strict=[]
    by_role=defaultdict(list)
    for g in range(7,46):
        h=mapping[g]
        nodes=model[2]
        for t,node in enumerate(nodes[1:],1):
            tail=max(z[2] for u in node['pred'] for z in h[u])
            stamps_s={z[0] for u in node['pred'] for z in h[u] if z[2]==tail}
            first=min(z[1] for z in h[t])
            active={z[0] for z in h[t] if z[1]==first}
            unique=len(active)==len(stamps_s)==1
            local=unique and active==stamps_s
            delta=(first-tail)/50
            lat.append(delta)
            one_clock=len({z[0] for u in [*node['pred'],t] for z in h[u]})==1
            if one_clock:
                assert local
                strict.append(delta)
                by_role[ROLES[node['head'][1]]].append(delta)
            if local:same.append(delta)
            if unique and not local:split.append(delta)
            roles[ROLES[node['head'][1]]].append((delta,local))
            tables['dispatch_delay'].append(dict(**meta,layer=g-7,task=t,role=ROLES[node['head'][1]],
                last_seen=tail,first_stamp=first,delta=delta,unambiguous=int(unique),same=int(local),one_clock=int(one_clock)))
    assert same and split and min(same)>=0
    for k,data in [('all',lat),('same',same),('different',split),('strict',strict)]:
        rawrow.update({k+'_n':len(data),k+'_negative':sum(z<0 for z in data),k+'_avg':mean(data),
                       k+'_p50':median(data),k+'_p95':pctl(data)})
    tables['alignment'].append(rawrow)
    for name,x in roles.items():
        fixed=by_role[name]
        local=[z for z,ok in x if ok]
        tables['dispatch_roles'].append(dict(**meta,role=name,n=len(x),same_n=len(local),same_mean=mean(local) if local else '',
            same_p50=median(local) if local else '',same_p95=pctl(local) if local else '',
            strict_n=len(fixed),strict_mean=mean(fixed) if fixed else '',strict_p50=median(fixed) if fixed else '',
            strict_p95=pctl(fixed) if fixed else '',all_mean=mean(z for z,_ in x),all_p50=median(z for z,_ in x),all_p95=pctl(z for z,_ in x)))

def collect_control(tags):
    ts=defaultdict(list)
    for tag in tags:
        for _,label,p in source(tag):align(tag,label,p,ts)
    for k,g in groupby(ts['scheduler'],lambda r:(r['tag'],r['label'],r['build'],r['arm'])):
        grp=list(g)
        assert len(grp)==int(k[3][-1])-1
        row=dict(tag=k[0],label=k[1],build=k[2],arm=k[3])
        for col in ['active','union','unknown','committed','dropped','child_records','complete_us','dispatch_us',
                     'graph_prepare_us','drain_us','drain_prepare_us','drain_publish_us','complete_n','dispatch_n','graph_prepare_n']:
            interval=col in ('active','union','unknown') or col.endswith('_us')
            vals=[v.get(col,0) for v in grp]
            row[col]=sum_from_ticks(vals,50) if interval else sum(vals)
        for col in ['union','unknown','complete_us','dispatch_us','graph_prepare_us','drain_us']:
            row[col+'_pct']=100*row[col]/row['active']
        assert abs(row['union']-sum(row[z+'_us'] for z in ['complete','dispatch','graph_prepare','drain']))<1e-5
        ts['s_aggregate'].append(row)
    for name,x in ts.items():write(name,x)
if __name__=='__main__':collect_control(sys.argv[1:])
