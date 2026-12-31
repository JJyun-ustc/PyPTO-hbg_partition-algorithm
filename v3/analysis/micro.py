"""Integrate idle capacity on the measured physical task intervals; recover owners, anchors and matching overlap."""
from common import *
def domain(s,n):return int(n==5 and s>=2)
def owner(c,n):return (c if c<24 else (c-24)//2)%n
def shape(arm):return 3 if arm[0] in 'CBT' else 1
def plan(arm):
    n=int(arm[1])-1
    if arm[0]=='C':return ct.make(2,3),None,defaultdict(list)
    folder=V2/'model'/arm
    model=ct.parse_model(folder/'model_2.tsv')
    ct.verify_model(model,2,shape(arm))
    cfg=ct.plan(folder/f'plan_2_{n}.tsv')
    ct.validate_plan(model,cfg,arm[0],2,n,'D2')
    pos=defaultdict(list)
    for t,j,b,f,s,c,l in cfg['tickets']:pos[t].append((s,c,b,f))
    return model,cfg,pos
def area(h,model,n,t0,t1,landmarks):
    # t0 is final MIX subslot end, t1 the last non-MIX core task in the body.
    cube=[(b,e) for t in range(1,len(model)) for c,b,e in h[t] if c<24]
    assert len(cube)==375
    left=min(a for a,b in cube)
    right=max(b for a,b in cube)
    free=[len(range(k,24,n)) for k in range(n)]
    wait=[0]*n
    events=defaultdict(list)
    hi={t:max(e for _,b,e in h[t]) for t in h}
    for t,v in enumerate(model):
        if not t:continue
        r=max(hi[u] for u in v['pred'])
        for c,b,e in h[t]:
            assert t0<=r<=b<e<=t1,(t,r,b,e)
            if c>=24:continue
            s=owner(c,n)
            events[r].append((s,0,1))
            events[b].append((s,-1,-1))
            events[e].append((s,1,0))
    for k in [t0,left,right,t1,*landmarks]:events[k]
    curr=t0
    result=defaultdict(Counter)
    for t,edits in sorted(events.items()):
        if t>curr and left<=curr<t<=right:
            dt=t-curr
            own=sum(min(f,q) for f,q in zip(free,wait))
            same=min(sum(free),sum(wait)) if n==3 else sum(min(sum(a),sum(b)) for a,b in ((free[:2],wait[:2]),(free[2:],wait[2:])))
            any_s=min(sum(free),sum(wait))
            none=sum(free) if not sum(wait) else 0
            part=sum(free)-any_s-none
            assert 0<=own<=same<=any_s<=sum(free)<=24 and part>=0
            vals=dict(span=24,busy=24-sum(free),idle=sum(free),local=own,same_extra=same-own,far=any_s-same,
                      match=any_s,none=none,partial=part,insufficient=part+none)
            for name in ('all','pre' if curr<landmarks[0] else 'post', 'before_last_dcr' if curr<landmarks[1] else 'after_last_dcr'):
                result[name].update({k:dt*v for k,v in vals.items()})
        for s,a,b in edits:free[s]+=a;wait[s]+=b
        assert min(free)>=0 and min(wait)>=0
        curr=t
    assert sum(free)==24 and not sum(wait)
    assert result['all']['span']==24*(right-left)
    assert result['pre']+result['post']==result['all']==result['before_last_dcr']+result['after_last_dcr']
    return {k:{j:u/1200 for j,u in v.items()} for k,v in result.items()},left,right
def get_shells(p):
    q=tracefile(p)
    assert q['chip_swimlane_level']==1 and len(q['aicore_tasks'])==19208
    shells=defaultdict(lambda:defaultdict(list))
    for c,k,j,b,f,*_ in q['aicore_tasks']:
        if k>>62==1:shells[(k>>32)&0x3fffffff][k&0xffffffff].append((c,b,f))
    assert sorted(shells)==list(range(6,47))
    return shells
def analyze():
    area_rows=[];coverage=[];services=[];paths=[];witness=[];lost=[];tickets=[]
    _,_,gplan=plan('G6')
    _,_,mplan=plan('M6')
    assert plan('A6')[1]==plan('G6')[1] and plan('M6')[1]==plan('D6')[1]
    changes={t for t in gplan if gplan[t][0][0]!=mplan[t][0][0]}
    for tag in ['l1core2','l1ab2']:
        for p in sorted((V2/tag).iterdir()):
            arm=p.name
            model,prog,pos=plan(arm)
            n=int(arm[1])-1
            zs=get_shells(p)
            ids=lambda *roles:[j for j,z in enumerate(model) if z['head'][1] in roles]
            for g in range(7,46):
                key=dict(tag=tag,arm=arm,layer=g-7)
                h=zs[g]
                assert len(h)==len(model)
                lo={t:min(b for _,b,_ in h[t]) for t in h}
                hi={t:max(f for _,_,f in h[t]) for t in h}
                root=lo[0];u=hi[0];v=max(hi.values());nxt=min(b for c,b,f in zs[g+1][0])
                assert sorted(c for c,b,e in h[0])==list(range(72)) and v<=nxt
                first=lambda *roles:min(lo[j] for j in ids(*roles))
                last=lambda *roles:max(hi[j] for j in ids(*roles))
                ready=lambda t:max(hi[a] for a in model[t]['pred'])
                dcr=min(hi[j] for j in ids(13))
                tail=max(hi[j] for j in ids(13))
                allparts,left,right=area(h,model,n,u,v,(dcr,tail))
                for section,vals in allparts.items():
                    area_rows.append(dict(**key,part=section,**vals))
                # Additive exposure cuts. Mixed service cannot be counted again in a surrounding wait.
                cuts=[root,u,first(9,10),first(12),last(12),tail,v,nxt]
                assert cuts==sorted(cuts) and right<=v
                fields=['mix','after_mix','gate_to_down','down_span','last_dcr_lag','after_last_dcr','switch']
                intervals={k:(y-x)/50 for k,x,y in zip(fields,cuts,cuts[1:])}
                ss=ids(11)
                dr=ids(12)
                lastdown=max(dr,key=lambda t:hi[t])
                maxs=max(ss,key=lambda t:hi[t])
                qkv=ids(3,4,5)
                paths.append(dict(**key,**intervals,period=(nxt-root)/50,local=(v-u)/50,first_cube=(left-u)/50,
                    silu_r0=(min(map(ready,ss))-u)/50,silu_r1=(max(map(ready,ss))-u)/50,
                    silu_first=(min(map(lo.get,ss))-u)/50,silu_last=(hi[maxs]-u)/50,
                    down_start=(first(12)-u)/50,down_last=(hi[lastdown]-u)/50,
                    last_down_wait=(lo[lastdown]-ready(lastdown))/50,
                    first_dcr=(dcr-u)/50,last_dcr=(tail-u)/50,
                    first_qkv=(first(3,4,5)-u)/50,last_qkv=(last(3,4,5)-u)/50,
                    qkv_overlap=sum(b<tail for t in qkv for c,b,f in h[t]),qkv_advance=(tail-first(3,4,5))/50,
                    after_mix_first_last=(max(b for c,b,e in h[0])-root)/50,
                    post_mix_skew=(u-min(e for c,b,e in h[0]))/50))
                # Last producer witnesses (one predecessor for every Down).
                for col in range(5):
                    subset=[t for t in dr if model[t]['head'][2]==col]
                    slow=max(subset,key=lambda t:hi[t])
                    assert len(subset)==17
                    witness.append(dict(**key,col=col,max_ready=(max(map(ready,subset))-u)/50,finish=(hi[slow]-u)/50,
                         lag=(hi[slow]-max(map(ready,subset)))/50,last_tile=model[slow]['head'][3],
                         critical=int(hi[slow]==hi[lastdown]),winner_queue=(lo[slow]-ready(slow))/50))
                for role in sorted({x['head'][1] for x in model}):
                    roles=ids(role)
                    vals=[(f-b)/50 for t in roles for c,b,f in h[t]]
                    services.append(dict(**key,role=ct.ROLES[role],blocks=len(vals),work=sum(vals),mu=mean(vals),
                                         med=median(vals),sd=stddev(vals),p95=quantile(vals),mx=max(vals)))
                if not prog:continue
                # Bound changes of ownership using counts for non-singleton launches.
                # Exact for singletons. There is no stable block-to-record identity for multi-block SPMD.
                ctr=Counter({k:0 for k in [
                    'moved_lower','moved_upper','qkv_lower','qkv_upper','others_lower','others_upper',
                    'gate_up_changed','gate_up_helped','down_changed','down_changed_post',
                    'down_helped','down_intersection','down_post','down_unchanged_post','anchor_moved',
                    'changed_latest_down','helped_latest_down','dcr_changed','qkv_cubes','down_cross',
                    'qkv_cross_lower','late_down_changed','late_down_changed_helped','post_down_wait_sum',
                    'post_down_n','down_wait_sum','down_n']})
                for t,node in enumerate(model):
                    if t==0:continue
                    seg=node['head'][1]
                    planned=Counter(x[0] for x in pos[t])
                    actual=Counter(owner(c,n) for c,b,f in h[t])
                    nitems=len(h[t])
                    assert nitems==len(pos[t])==node['head'][6]
                    lb=sum((planned-actual).values())
                    ub=nitems-max([0]+[actual[s]+planned[s]-nitems for s in range(n)])
                    assert lb<=ub
                    group='qkv' if t in qkv else 'others'
                    ctr['moved_lower']+=lb
                    ctr['moved_upper']+=ub
                    ctr[group+'_lower']+=lb
                    ctr[group+'_upper']+=ub
                    if group=='qkv':
                        ctr['qkv_cubes']+=nitems
                        ctr['qkv_cross_lower']+=abs(sum(planned[s]-actual[s] for s in range(n) if domain(s,n)))
                    if nitems!=1:continue
                    pp,aa=one(planned),one(actual)
                    moved=int(aa!=pp)
                    if seg in (8,11,13):ctr['anchor_moved']+=moved
                    if arm not in ('G6','M6','A6','D6'):continue
                    if seg in (9,10):
                        ctr['gate_up_changed']+=int(t in changes)
                        ctr['gate_up_helped']+=moved
                    if seg==12:
                        changed=int(t in changes)
                        post=int(lo[t]>=dcr)
                        late=int(ready(t)>=dcr)
                        ctr['down_n']+=1
                        ctr['down_changed']+=changed
                        ctr['down_changed_post']+=changed*post
                        ctr['down_unchanged_post']+=(1-changed)*post
                        ctr['down_helped']+=moved
                        ctr['down_cross']+=int(domain(aa,n)!=domain(pp,n))
                        ctr['down_intersection']+=moved*changed
                        ctr['down_post']+=post
                        ctr['changed_latest_down']+=changed*int(hi[t]==hi[lastdown])
                        ctr['helped_latest_down']+=moved*int(hi[t]==hi[lastdown])
                        ctr['late_down_changed']+=late*changed
                        ctr['late_down_changed_helped']+=late*changed*moved
                        ctr['down_wait_sum']+=(lo[t]-ready(t))/50
                        ctr['post_down_wait_sum']+=post*(lo[t]-ready(t))/50
                        ctr['post_down_n']+=post
                        tickets.append(dict(**key,t=t,col=node['head'][2],tile=node['head'][3],
                               owner_g=gplan[t][0][0],owner_m=mplan[t][0][0],observed=aa,
                               relocated=moved,post=post,after_ready=late,queue=(lo[t]-ready(t))/50,
                               end=(hi[t]-u)/50,latest=int(hi[t]==hi[lastdown])))
                    if seg==13:ctr['dcr_changed']+=int(t in changes)
                if arm in ('G6','M6','A6','D6'):
                    assert not ctr['anchor_moved'] and not ctr['gate_up_helped']
                    if arm in ('G6','M6'):assert not ctr['moved_lower']
                    assert ctr['qkv_cubes']==70 and not ctr['dcr_changed']
                    coverage.append(dict(**key,**ctr))
                # Compare planned vs actual last producer, including ties. Scores are owner-domain counts.
                if prog['groups']:
                    dest=defaultdict(list)
                    for group,s,*_ in prog['masks']:dest[group].append(s)
                    penalties=Counter({k:0 for k in ('words','model_cross','measured_cross','model_ambiguous','measured_ambiguous','unique','wrong_owner','wrong_domain')})
                    for group,lastid,*_ in prog['groups']:
                        pre=model[lastid]['pred']
                        if not pre:continue
                        def winners(z):
                            mx=max(a for a,b in z)
                            return [b for a,b in z if a==mx]
                        proposal=winners([(f,s) for parent in pre for s,c,b,f in pos[parent]])
                        seen=winners([(f,owner(c,n)) for parent in pre for c,b,f in h[parent]])
                        send=dest[group]
                        penalties['words']+=len(send)
                        for kind,who in [('model',proposal),('measured',seen)]:
                            ds={domain(s,n) for s in who}
                            penalties[kind+'_ambiguous']+=len(send)*int(len(ds)>1)
                            penalties[kind+'_cross']+=sum(domain(s,n) not in ds for s in send)
                        if len(proposal)==len(seen)==1:
                            penalties['unique']+=1
                            penalties['wrong_owner']+=proposal!=seen
                            penalties['wrong_domain']+=domain(proposal[0],n)!=domain(seen[0],n)
                    lost.append(dict(**key,**penalties))
    for name,data,idx in [('v2_regions',area_rows,['part']),('v2_routes',lost,[]),('v2_service',services,['role']),
                          ('v2_down',witness,['col']),('v2_clock',paths,[]),('v2_ownership',coverage,[])]:
        write(name,data)
        write(name+'_mean',summarize(data,['tag','arm']+idx,[k for k in data[0] if k not in ['tag','arm','layer',*idx]]))
    write('v2_witness',tickets)
    print('V2 raw level 1',len(paths),'steady layer intervals and',len(tickets),'Down tickets')
if __name__=='__main__':analyze()
