"""Clock-local critical envelopes. Never identify the AI CPU epoch with the AI Core epoch."""
from common import *
def union(xs):
    spans=[]
    for a,b in sorted(xs):
        assert a<=b
        if not spans or a>spans[-1][-1]:spans.append([a,b])
        else:spans[-1][-1]=max(b,spans[-1][-1])
    return sum(b-a for a,b in spans)
def counts(xs):
    return sum(b-a for a,b in xs)
def stats(rows,head):
    return {head+'_n':len(rows),head+'_us':sum(e['end_cycles']-e['start_cycles'] for e in rows)/50}
def scheduler(q,key):
    posts={(c,j):(b,e) for c,j,b,e,*_ in q['scheduler_tasks']['records']}
    assert len(posts)==len(q['aicore_tasks'])==len(q['scheduler_tasks']['records'])
    assert all(z>=a for a,z in posts.values())
    return posts
def collapse(folder,key,out):
    q=tracefile(folder)
    assert q['metadata']['clock_freq_hz']==50000000
    arm=key['arm']
    z=q['chip_swimlane_level']
    records=q['aicore_tasks']
    # A single MIX key has exactly one physical entry on every core.
    keys=defaultdict(list);cores=defaultdict(list)
    for r in records:
        c,k,j,b,e=r[:5]
        assert b<e and 0<=c<72
        keys[k].append(r)
        cores[c].append((b,e))
    assert len(cores)==72 and all(union(v)==counts(v) for v in cores.values())
    waves=sorted((min(r[3] for r in rs),max(r[4] for r in rs),k) for k,rs in keys.items()
                 if len(rs)==72 and sorted(r[0] for r in rs)==list(range(72)))
    assert len(waves)==40,(folder,len(waves))
    assert all(a[1]<=b[0] for a,b in zip(waves,waves[1:]))
    mixed={a[-1] for a in waves}
    r0=min(x[3] for x in records)
    r1=max(x[4] for x in records)
    starts=[v[0] for v in waves]
    ends=[v[1] for v in waves]
    parts=defaultdict(list)
    import bisect
    for row in records:
        if row[1] in mixed:continue
        cut=bisect.bisect_right(starts,row[3])-1
        assert cut<0 or row[3]>=ends[cut],(folder,cut,row[3]-ends[cut])
        assert cut==39 or row[4]<=starts[cut+1]
        parts[cut].append(row)
    assert len(parts)==41 and len(records)==sum(map(len,parts.values()))+2880
    posts=scheduler(q,key) if z>=2 else None
    if z>=2:
        for kind,rs in [('mix',[a for a in records if a[1] in mixed]),
                        ('cube',[a for a in records if a[1] not in mixed and a[0]<24]),
                        ('vec',[a for a in records if a[1] not in mixed and a[0]>=24])]:
            # Duration residual is invariant to an unknown constant offset between processor timers.
            values=[((posts[c,j][1]-posts[c,j][0])-(e-b))/50 for c,k,j,b,e,*_ in rs]
            out['posts'].append(dict(**key,kind=kind,n=len(values),residual_mean=mean(values),residual_p50=median(values),
                                     residual_p95=quantile(values),negative=sum(x<0 for x in values)))
    issue=defaultdict(list)
    previous=[]
    cuts=[]
    for i,(begin,finish,k) in enumerate(waves):
        prefix=parts[i-1]
        published=0
        if posts is not None:
            issue[i]=[posts[c,j][0] for c,_,j,*_ in keys[k]]
            previous.append(max(posts[c,j][1] for c,_,j,*_ in prefix))
            published=min(issue[i])
        if i==39:break
        data=parts[i]; following=starts[i+1]
        cubes=[(c,b,e) for c,t,j,b,e,*_ in data if c<24]
        assert cubes
        cube0=min(b for c,b,e in cubes)
        cube1=max(e for c,b,e in cubes)
        finish_body=max(v[4] for v in data)
        span=following-begin
        top=max(r[4]-r[3] for r in keys[k])
        # Fold capacity into average time per core. A completely empty lane contributes to head only.
        aic=sum(e-b for c,b,e in cubes)
        aiv=sum(e-b for c,t,j,b,e,*_ in data if c>=24)
        head=inside=tail=0
        for c in range(24):
            tasks=[(s,t) for cpu,s,t in cubes if cpu==c]
            first=min((a for a,b in tasks),default=cube1)
            last=max((b for a,b in tasks),default=cube1)
            head+=first-cube0
            inside+=last-first-counts(tasks)
            tail+=cube1-last
        assert head+inside+tail+aic==24*(cube1-cube0)
        ticks=dict(mix_max=top*24,mix_extra=(finish-begin-top)*24,to_cube=(cube0-finish)*24,
                   cube_work=aic,head=head,inter=inside,tail=tail,after_cube=(finish_body-cube1)*24,
                   to_next_mix=(following-finish_body)*24)
        assert sum(ticks.values())==span*24 and min(ticks.values())>=0
        row=dict(**key,layer=i,period=span/50,**{k:v/1200 for k,v in ticks.items()},
                 mix=(finish-begin)/50,vm=aiv/2400,nc=len(cubes),nv=len(data)-len(cubes),
                 start_skew=(max(r[3] for r in keys[k])-begin)/50,finish_skew=(finish-min(r[4] for r in keys[k]))/50,
                 post_idle=(head+inside+tail)/1200,nonmix=(finish_body-finish)/50)
        cuts.append(row)
    out['intervals']+=cuts
    vals={k:sum(r[k] for r in cuts) for k in cuts[0] if k not in [*key,'layer']}
    front=(starts[0]-r0)/50;back=(r1-starts[39])/50
    assert abs(front+vals['period']+back-(r1-r0)/50)<1.e-6
    out['rollup'].append(dict(**key,n=len(records),first=front,end=back,total=(r1-r0)/50,**vals))
    if z==1:return
    # Identical counter source on the scheduler side: last non-MIX observation to minimum cohort publication.
    for i in range(40):
        gap=min(issue[i])-previous[i]
        out['transitions'].append(dict(**key,layer=i,from_last_seen=gap/50,
               launch_range=(max(issue[i])-min(issue[i]))/50,early=int(gap<0)))
    if z!=3:return
    streams=q['scheduler_records']['streams']
    drain=defaultdict(dict)
    for x in streams:
        s=x['scheduler_id']; events=x['records']
        assert len(events)==x['capture']['committed'] and x['capture']['dropped']==0 and not x['capture']['truncated']
        buckets=defaultdict(list)
        phases=[]
        for j,r in enumerate(events):
            buckets[r['kind']].append(r)
            if r['kind'] not in ('drain_prepare','drain_publish'):phases.append((r['start_cycles'],r['end_cycles']))
        assert union(phases)==counts(phases)
        wall=(max(b for a,b in phases)-min(a for a,b in phases))/50 if phases else 0
        common=dict(**key,thread=s,records=len(events),thread_span=wall,accounted=union(phases)/50,unknown=wall-union(phases)/50)
        for f in ['dispatch','complete','graph_prepare','drain','drain_prepare','drain_publish','resolve_standalone','dummy']:
            common.update(stats(buckets[f],f))
        common['hits']=sum(r.get('pop_hit',0) for r in x.get('metrics',[]))
        common['misses']=sum(r.get('pop_miss',0) for r in x.get('metrics',[]))
        out['threads'].append(common)
        for f in buckets['drain']:
            d=f['loop_iter']
            same=lambda t:one(v for v in buckets[t] if v['loop_iter']==d)
            left=same('drain_prepare');right=same('drain_publish')
            b,e=f['start_cycles'],f['end_cycles']
            u,v=left['start_cycles'],left['end_cycles']
            a,z1=right['start_cycles'],right['end_cycles']
            assert b<=u<=v<=a<=z1<=e
            drain[s][d]=(b,u,v,a,z1,e)
    team=int(arm[-1])-1 if 'owners' not in key else key['owners']
    if not drain:return
    assert len(drain)==team and all(len(r)==40 for r in drain.values()),(key,len(drain),[len(x) for x in drain.values()])
    for i,vals in enumerate(zip(*[sorted(r.values()) for _,r in sorted(drain.items())])):
        assert set(issue[i])=={r[3] for r in vals},(folder,i)
        # The thread with the earliest timestamp is the witness for this sum. No double counting of peers.
        b,u,v,a,h,e=min(vals,key=lambda z:z[3])
        row=dict(**key,layer=i,before=(b-previous[i])/50,agree=(u-b)/50,prep=(v-u)/50,pre_publish=(a-v)/50,
                 to_first=(a-previous[i])/50,spread=(max(issue[i])-a)/50,
                 avg_post=mean(z[-1]-z[-2] for z in vals)/50,
                 cpu=sum(z[-1]-z[0] for z in vals)/50)
        assert abs(sum(row[t] for t in ('before','agree','prep','pre_publish'))-row['to_first'])<1.e-6
        out['drain'].append(row)
def calculate(src,labels,folder_name,run='v2probe'):
    out=defaultdict(list)
    for tag in labels:
        for path in sorted((src/tag).glob('*')):
            if not path.is_dir() or not (path/'trace').is_dir():continue
            a=path.name.split('_')[-1] if not folder_name else folder_name(path)
            key=dict(tag=tag,arm=a)
            collapse(path,key,out)
    for name,rows in out.items():
        write(run+'_'+name,rows)
        if name in ('intervals','transitions','drain'):
            selected=[r for r in rows if name=='intervals' or r['layer']>0]
            write(run+'_'+name+'_mean',summarize(selected,['tag','arm'],[k for k in rows[0] if k not in ('tag','arm','layer')]))
    print(run,{k:len(v) for k,v in out.items()})
if __name__=='__main__':
    calculate(V2,['l1core2','l2core2','l3core2'],None)
    if (RAW/'v3prof3').is_dir():calculate(RAW,['v3prof'+str(i) for i in range(4)],None,'baseprobe')
