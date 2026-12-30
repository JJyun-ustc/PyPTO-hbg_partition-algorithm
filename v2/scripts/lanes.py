"""Physical trace accounting. No extrapolation of timers from declared hint costs."""
from common import *

def owner(c,s):return (c if c<24 else (c-24)//2)%s

def inputs(tag,lab,path):
    info=tag_info(tag)
    build,arm,_,d,e=base_checks(info,lab,path)
    assert info['mode'].startswith('trace') and info['n']==1
    mode=arm[0]
    assert mode!='F'
    team=int(arm[-1])-1
    width=shape_width(build,mode)
    tagdir=None
    for rel,eo in approved().items():
        if eo['shape']!=info['shape']:continue
        if mode=='C':
            if eo['arm']=='B6' and eo['build']=='D0':tagdir=RAW/rel
        elif eo['build']==build and eo['arm']==arm:tagdir=RAW/rel
    assert tagdir
    if mode!='C':
        for suf in ('.artifact','.sha'):
            assert sha(path/(build+suf))==sha(tagdir/(build+suf))
    model={}
    plans={}
    for k in [1,2,3]:
        model[k]=parse_model(tagdir/'model'/f'model_{k}.tsv')
        verify_model(model[k],k,width)
        plans[k]=plan(tagdir/'model'/f'plan_{k}_{team}.tsv')
        validate_plan(model[k],plans[k],'B' if mode=='C' else mode,k,team,build)
    if mode=='C':
        # Original C does not export per-block reservations. Do not fill them with B.
        # Match the recorded graph to C's actual IR counts and prior C edge dump.
        old=list(csv.DictReader((BASE/'evidence'/'v1'/'steady_edges.csv').open(encoding='utf-8')))
        assert sorted((int(r['src']),int(r['dst'])) for r in old)==sorted(
            (u,i) for i,n in enumerate(model[2]) for u in n['pred'])
        plans=None
    raw=json.loads(read(path/'trace'/'chip_swimlane_records.json'))
    assert raw['chip_swimlane_level']==int(info['mode'][-1])
    meta=raw['metadata']
    assert meta['clock_freq_hz']==50000000 and meta['core_types']==['aic']*24+['aiv']*48
    tasks=raw['aicore_tasks']
    assert len(tasks)==19208
    seq=defaultdict(list)
    shells=defaultdict(lambda:defaultdict(list))
    for c,key,j,b,f,*more in tasks:
        assert 0<=c<72 and f>b
        seq[c].append((b,f,j))
        if key>>62==1:
            shell=(key>>32)&0x3fffffff
            t=key&0xffffffff
            shells[shell][t].append((c,b,f))
    assert len(seq)==72 and set(shells)==set(range(6,47))
    for c,trace in seq.items():
        trace.sort()
        assert all(a[1]<=b[0] for a,b in zip(trace,trace[1:]))
    accepted=Counter()
    for g,h in shells.items():
        phase=1 if g==6 else 3 if g==46 else 2
        nodes=model[phase]
        assert set(h)==set(range(len(nodes)))
        for t,items in h.items():
            n=nodes[t]
            lane=n['head'][5]
            if lane==2:assert sorted(x[0] for x in items)==list(range(72))
            else:
                assert len(items)==n['head'][6]
                assert all((c>=24)==(lane==1) for c,_,_ in items)
            for u in n['pred']:assert max(v[-1] for v in h[u])<=min(v[1] for v in items)
            if (g==6 and t==5) or (g!=6 and t==0):continue
            for c,_,_ in items:accepted[owner(c,team)]+=1
    srows=fields(e,'Elastic-S')
    assert len(srows)==team
    assert all(r['accept']==accepted[r['id']]==r['return'] for r in srows)
    assert sum(accepted.values())==16270
    return build,arm,team,d,e,model,plans,raw,shells

def role_routing(h,model,plan,team):
    pos=defaultdict(list)
    for t,j,b,f,s,c,l in plan['tickets']:pos[t].append((j,b,f,s,c,l))
    obs=Counter()
    time=defaultdict(list)
    byrole=defaultdict(Counter)
    for t,node in enumerate(model[1:],1):
        role=ROLES[node['head'][1]]
        data=byrole[role]
        data['total']+=len(h[t])
        if len(h[t])!=1:
            data['multi']+=len(h[t])
            continue
        s=pos[t][0][3]
        actual=owner(h[t][0][0],team)
        data['unique']+=1
        data['moved']+=actual!=s
        data['cross']+=owner_domain(actual,team)!=owner_domain(s,team)
        if node['head'][1] in (9,10,12):
            anchors=[node['pred'][0],next(j for j,other in enumerate(model) if t in other['pred'])]
            for a in anchors:
                assert len(pos[a])==len(h[a])==1
                source=pos[a][0][3]
                dest=owner(h[a][0][0],team)
                data['anchors']+=1
                data['plan_different']+=source!=s
                data['plan_cross']+=owner_domain(source,team)!=owner_domain(s,team)
                data['seen_different']+=dest!=actual
                data['seen_cross']+=owner_domain(dest,team)!=owner_domain(actual,team)
    target=defaultdict(list)
    for g,s,_,_,bits in plan['masks']:target[g].append(s)
    for g,last,degree,words,*members in plan['groups']:
        pred=model[last]['pred']
        if not pred:continue
        expected=[(x[2],x[3],u) for u in pred for x in pos[u]]
        measured=[(f,owner(c,team),u) for u in pred for c,b,f in h[u]]
        def lastof(seq):
            end=max(a[0] for a in seq)
            return [(s,u) for f,s,u in seq if f==end]
        p=lastof(expected)
        a=lastof(measured)
        obs['groups']+=1
        obs['words']+=words
        obs['expected_tie']+=len(p)>1
        obs['seen_tie']+=len(a)>1
        if len(p)==len(a)==1:
            obs['unique_pair']+=1
            obs['different_pred']+=p[0][1]!=a[0][1]
            obs['different_owner']+=p[0][0]!=a[0][0]
            obs['different_domain']+=owner_domain(p[0][0],team)!=owner_domain(a[0][0],team)
        for key,origins in [('plan',p),('seen',a)]:
            origins={owner_domain(s,team) for s,u in origins}
            obs[key+'_ambig']+=words*(len(origins)>1)
            if len(origins)==1:
                obs[key+'_cross']+=sum(owner_domain(s,team) not in origins for s in target[g])
    return obs,byrole

def tick_area(h,nodes,layer,meta,nxt,plan_row,team,tables):
    events=defaultdict(Counter)
    lo={t:min(a[1] for a in slots) for t,slots in h.items()}
    hi={t:max(a[2] for a in slots) for t,slots in h.items()}
    root=lo[0]
    start=hi[0]
    stop=max(hi.values())
    mix=start-root
    period=nxt-root
    assert stop<=nxt
    def inroles(*roles):return [i for i,x in enumerate(nodes) if x['head'][1] in roles]
    def first(*roles):return min(lo[i] for i in inroles(*roles))
    def last(*roles):return max(hi[i] for i in inroles(*roles))
    gate=first(9,10)
    down=first(12)
    proj=first(3,4,5)
    cuts=[start,gate,down,proj,stop]
    assert cuts==sorted(cuts)
    cubes=defaultdict(list)
    cp=[0]*len(nodes)
    projection=[]
    roles=defaultdict(list)
    c_busy=v_busy=0
    silus=[]
    for i,node in enumerate(nodes[1:],1):
        prior=node['pred']
        r=max(hi[u] for u in prior)
        assert start<=r<=lo[i]
        role=node['head'][1]
        cp[i]=max(cp[u] for u in prior)+max(e-b for c,b,e in h[i])
        if role==11:
            silus.append((r-start,lo[i]-start,lo[i]-r))
            tables['silu'].append(dict(**meta,layer=layer,tile=node['head'][3],ready=(r-start)/50,
                launch=(lo[i]-start)/50,wait=(lo[i]-r)/50,done=(hi[i]-start)/50))
        if role in (3,4,5):
            projection.append((r,lo[i],hi[i]))
        for c,b,e in h[i]:
            roles[ROLES[role]].append((e-b)/50)
            if c>=24:
                v_busy+=e-b
                continue
            cubes[c].append((b,e))
            c_busy+=e-b
            events[b]['busy']+=1
            events[e]['busy']-=1
            events[r]['ready']+=1
            events[b]['ready']-=1
            if b>r+400:
                events[r+400]['aged']+=1
                events[b]['aged']-=1
    assert sum(map(len,cubes.values()))==375 and len(silus)==17 and len(projection)==15
    for name,x in roles.items():
        tables['roles_l1'].append(dict(**meta,layer=layer,role=name,n=len(x),avg=mean(x),p50=median(x),p95=pctl(x),total=sum_from_ticks(x,50)))
    for col in range(5):
        z=[j for j in inroles(12) if nodes[j]['head'][2]==col]
        assert len(z)==17
        tables['down'].append(dict(**meta,layer=layer,col=col,
            ready=(max(hi[nodes[j]['pred'][0]] for j in z)-start)/50,
            first=(min(lo[j] for j in z)-start)/50,
            last=(max(hi[j] for j in z)-start)/50,
            dcr_last=(max(hi[t] for t in inroles(13) if nodes[t]['head'][2]==col)-start)/50))
    cube0=min(b for v in cubes.values() for b,e in v)
    cube1=max(e for v in cubes.values() for b,e in v)
    parts=Counter()
    for c in range(24):
        slots=cubes[c]
        a=min((b for b,e in slots),default=cube1)
        z=max((e for b,e in slots),default=cube1)
        busy=sum(e-b for b,e in slots)
        local=Counter(head=a-cube0,inter=z-a-busy,tail=cube1-z)
        assert min(local.values())>=0
        parts.update(local)
        tables['cube'].append(dict(**meta,layer=layer,core=c,owner=c%team,n=len(slots),busy=busy/50,
            **{k:v/50 for k,v in local.items()}))
    capacity=24*(cube1-cube0)
    assert capacity==c_busy+sum(parts.values())
    for mark in [*cuts,cube0,cube1]:events[mark]
    vals=Counter()
    current=start
    stages=[Counter() for _ in range(4)]
    window=Counter()
    for at,change in sorted(events.items()):
        if at>current:
            ix=sum(c<=current for c in cuts)-1
            dt=at-current
            idle=24-vals['busy']
            work=vals['ready']
            assert 0<=idle<=24 and work>=vals['aged']>=0
            point=Counter(elapsed=dt*24,idle=dt*idle,busy=dt*(24-idle),
                match=dt*min(idle,work),aged=dt*min(idle,vals['aged']),
                none=dt*idle*(work==0),partial=dt*max(0,idle-work)*(work>0))
            stages[ix].update(point)
            if current>=cube0 and at<=cube1:window.update(point)
        vals.update(change)
        current=at
    assert window['match']+window['none']+window['partial']==window['idle']==sum(parts.values())
    full=Counter()
    for stage,point in zip(['to_GateUp','to_Down','to_QKV','to_end'],stages):
        tables['stages'].append(dict(**meta,layer=layer,stage=stage,**{k:v/1200 for k,v in point.items()}))
        full.update(point)
    assert full['elapsed']==24*(stop-start) and full['busy']==c_busy
    low=mix+max(c_busy/24,v_busy/48,max(cp))
    assert low<=period
    record=dict(**meta,layer=layer,ii=period/50,mix=mix/50,mix_skew=(max(b for c,b,e in h[0])-root)/50,
        mix_end_skew=(start-min(e for c,b,e in h[0]))/50,local=(stop-start)/50,gap=(nxt-stop)/50,
        cp=max(cp)/50,c_work=c_busy/1200,v_work=v_busy/2400,lb=low/50,slack=(period-low)/50,
        slack_pct=100*(period/low-1),cube_window=capacity/1200,bubble=100*sum(parts.values())/capacity,
        lead=(cube0-start)/50,after=(stop-cube1)/50,
        **{k:v/1200 for k,v in parts.items()},**{'win_'+k:window[k]/1200 for k in ('idle','none','partial','match','aged')},
        **{'all_'+k:full[k]/1200 for k in ('idle','none','partial','match','aged')},
        gate_first=(gate-start)/50,gate_last=(last(9,10)-start)/50,
        silu_ready_first=min(x[0] for x in silus)/50,silu_ready_last=max(x[0] for x in silus)/50,
        silu_launch_first=(first(11)-start)/50,silu_launch_last=max(x[1] for x in silus)/50,
        silu_wait_mean=mean(x[2] for x in silus)/50,
        down_first=(down-start)/50,down_last=(last(12)-start)/50,dcr_last=(last(13)-start)/50,
        qkv_first=(proj-start)/50,qkv_last=(last(3,4,5)-start)/50,
        qkv_tail=(last(3,4,5)-last(12))/50,
        qkv_ahead=sum(lo[j]<last(13) for j in inroles(3,4,5)),
        qkv_blocks_ahead=sum(b<last(13) for j in inroles(3,4,5) for c,b,e in h[j]))
    if plan_row:
        route,classes=role_routing(h,nodes,plan_row,team)
        if route:tables['routes'].append(dict(**meta,layer=layer,**route))
        for name,data in classes.items():
            tables['owners'].append(dict(**meta,role=name,layer=layer,
                **{k:data[k] for k in 'total multi unique moved cross anchors plan_different plan_cross seen_different seen_cross'.split()}))
    tables['layers'].append(record)

def collect(tags):
    tables=defaultdict(list)
    for tag in tags:
        for info,label,path in source(tag):
            build,arm,team,d,e,model,plans,raw,shells=inputs(tag,label,path)
            base=dict(tag=tag,label=label,build=build,arm=arm)
            for shell in range(7,46):
                next_mix=min(row[1] for row in shells[shell+1][0])
                tick_area(shells[shell],model[2],shell-7,base,next_mix,plans[2] if plans else None,team,tables)
            print(tag,label,build,'checked',len(raw['aicore_tasks']),'records')
    grouping=['tag','label','build','arm']
    for name,items in tables.items():
        write(name,items)
        group=grouping+({'cube':['owner'],'roles_l1':['role'],'owners':['role'],'stages':['stage'],
                          'silu':['tile'],'down':['col']}.get(name,[]))
        keys=[k for k in items[0] if k not in group+['core','layer']]
        result=summarise(items,group,keys)
        if name=='layers':
            for row in result:
                sub=[r for r in items if r['tag']==row['tag'] and r['label']==row['label']]
                assert len(sub)==39
                row['bubble_pooled']=100*row['win_idle']/row['cube_window']
                row['relative_pct']=100*(row['ii']/row['lb']-1)
                row['ii_p95']=pctl(r['ii'] for r in sub)
        write(name+'_mean',result)

if __name__=='__main__':collect(sys.argv[1:])
