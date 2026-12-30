"""Post-hoc: split frozen trace matchability by the *eventual issuer*.

These are identities of the recorded physical issue sequence. They do not
assert queue visibility, claimability or a duration saved by rescheduling.
"""
from common import *
def split(h,nodes,layer,team,meta,reference):
    hi={i:max(f for c,b,f in blocks) for i,blocks in h.items()}
    end=max(hi.values())
    events=defaultdict(list)
    bounds=[hi[0],end]
    per_s=[len(range(s,24,team)) for s in range(team)]
    all_cubes=[]
    for i,node in enumerate(nodes[1:],1):
        ready=max(hi[u] for u in node['pred'])
        for c,b,e in h[i]:
            if c>=24:continue
            assert hi[0]<=ready<=b<e<=end
            s=c%team
            events[ready].append((s,0,1))
            events[b].append((s,1,-1))
            events[e].append((s,-1,0))
            all_cubes.append((b,e))
    left=min(b for b,e in all_cubes)
    right=max(e for b,e in all_cubes)
    # First kernel-observed DCR end is a necessary, never sufficient, event for the helper rule.
    trigger=min(hi[i] for i,n in enumerate(nodes) if n['head'][1]==13)
    for t in [*bounds,left,right,trigger]:events[t]
    totals={'all':Counter(),'pre':Counter(),'post':Counter()}
    idle=per_s[:]
    jobs=[0]*team
    last=bounds[0]
    for t,edits in sorted(events.items()):
        if left<=last<t<=right:
            delta=t-last
            assert all(0<=idle[i]<=per_s[i] and jobs[i]>=0 for i in range(team))
            local=sum(min(a,b) for a,b in zip(idle,jobs))
            dom=local
            if team==5:
                dom=min(sum(idle[:2]),sum(jobs[:2]))+min(sum(idle[2:]),sum(jobs[2:]))
            else:
                assert team==3
                dom=min(sum(idle),sum(jobs))
            any_owner=min(sum(idle),sum(jobs))
            assert local<=dom<=any_owner<=sum(idle)
            point=dict(span=24*delta,idle=sum(idle)*delta,owner=local*delta,
                       domain_extra=(dom-local)*delta,global_extra=(any_owner-dom)*delta,
                       insufficient=(sum(idle)-any_owner)*delta,match=any_owner*delta)
            totals['all'].update(point)
            totals['pre' if last<trigger else 'post'].update(point)
        for s,occupation,job in edits:
            idle[s]-=occupation
            jobs[s]+=job
        last=t
    assert idle==per_s and not any(jobs) and totals['pre']+totals['post']==totals['all']
    for k,q in [('win_match','match'),('win_idle','idle'),('cube_window','span')]:
        assert abs(float(reference[k])-totals['all'][q]/1200)<1.e-6
    for portion,points in totals.items():
        assert points['owner']+points['domain_extra']+points['global_extra']==points['match']
        yield dict(**meta,layer=layer,part=portion,**{k:points[k]/1200 for k in totals['all']})

def routes(tags):
    from lanes import inputs
    reference={(v['tag'],v['label'],int(v['layer'])):v for v in rows('layers')}
    data=[]
    for tag in tags:
        for info,lab,path in source(tag):
            build,arm,team,d,e,model,plans,raw,shells=inputs(tag,lab,path)
            meta=dict(tag=tag,label=lab,build=build,arm=arm)
            for g in range(7,46):
                data.extend(split(shells[g],model[2],g-7,team,meta,reference[tag,lab,g-7]))
    grouping=['tag','label','build','arm','part']
    write('issuer',data)
    write('issuer_mean',summarise(data,grouping,[k for k in data[0] if k not in grouping+['layer']]))
    print(len(data)//3,'physical issuer splits')
if __name__=='__main__':routes(sys.argv[1:])
