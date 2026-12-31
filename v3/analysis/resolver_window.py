"""Bounds on tasks waiting for completion processing on the AI CPU clock.

The timestamps are not queue operations. Distinguish queueing from the interval
between the last FIN sample and entry to complete_task. Neither is device savings.
"""
from common import *
from bisect import bisect_left,bisect_right
import physical,probe,stages

HISTORY='fxp3 kgp3 kwp3 kopxp3 i1gp3 i1hp3 i1wp3 i1mp3 mgAp3 mgB2p3'.split()
MORE='i2fp3 i2kp3 i2jp3 i2cp3 i2ep3 i2mp3 i2dp3'.split()

def restricted(pairs,starts,ends):
    """Independent comparison to all slots, even the ones needed elsewhere."""
    i=0;past=0
    for a,z in sorted(pairs):
        # i is a zero-based lower bound for the next such start, sorted
        # by actual start time. Past bounds the latest guaranteed handoff.
        i=max(i,bisect_left(ends,a))
        assert i<len(ends)
        past=max(past,z)
        if past<starts[i]:yield past,starts[i]
        i+=1

def integrate(arrival,upper,by_s,starts,ends):
    n=len(arrival)
    assert len(upper)==len(starts)==len(ends)==n
    assert all(a<=b for a,b in zip(arrival,upper))
    assert all(a<=b for a,b in zip(arrival,ends))
    # The kth observed resolution cannot correspond to the kth observed FIN by ID.
    # The empirical CDF order survives arbitrary permutations.
    width=max(by_s)+1
    mark=[]
    for source,values,sign in ((0,upper,1),(0,starts,-1),(1,arrival,1),(1,ends,-1)):
        mark.extend((u,source,sign) for u in values)
    for t,pairs in by_s.items():
        for a,b in restricted(pairs,starts,ends):
            mark.extend([(a,2+t,1),(b,2+t,-1)])
    mark.sort()
    now=[0]*(2+width);prev=mark[0][0];area=Counter()
    peak=0
    for t,s,c in mark:
        dt=t-prev
        if dt:
            lo,hi=max(0,now[0]),now[1]
            local=sum(now[2:])
            certain=max(lo,local)
            k=sum(v>0 for v in now[2:])
            assert 0<=certain<=hi and min(now[2:])>=0
            peak=max(peak,certain)
            for key,value in (('low',lo),('high',hi),('strict',certain)):
                area[key]+=dt*value
                area[key+'2']+=dt*(value>=2)
            area['cross2']+=dt*(k>=2)
            area['cross3']+=dt*(k>=3)
        now[s]+=c
        prev=t
    assert not any(now)
    assert area['low']==sum(max(0,b-a) for a,b in zip(upper,starts))
    assert area['high']==sum(ends)-sum(arrival)
    assert area['cross3']<=area['cross2']<=area['strict2']<=area['high2']
    return dict(bound_peak=peak,**{k:area[k]/50 for k in sorted(area)})

def test():
    import itertools
    # Compare every schedule for small traces against the same anonymized bound.
    for inc in itertools.product([0,2,5],repeat=3):
        by=defaultdict(list)
        for s,a in enumerate(inc):by[s%2].append((a,a+1))
        for b in (2,4,7):
            starts=[b,b+2,b+5];ends=[t+1 for t in starts]
            for times in itertools.permutations(starts):
                if any(a>z for a,z in zip(inc,times)):continue
                d=integrate(sorted(inc),sorted(a+1 for a in inc),by,starts,ends)
                work=sum(times)-sum(inc)
                assert d['strict']<=work/50<=d['high']
                cross=sum(len({j%2 for j,(a,z) in enumerate(zip(inc,times)) if a<=t<z})>=2 for t in range(15))
                assert d['cross2']<=cross/50
    starts=[4,4,5];ends=[5,5,6]
    d=integrate([0,1,2],[1,2,3],{0:[(0,1)],1:[(1,2)],2:[(2,3)]},starts,ends)
    assert d['cross3']==1/50 and d['cross2']==2/50

def per_group(by_type,starts,ends,key,out):
    for kind,owners in sorted(by_type.items()):
        events=[]
        for t,pairs in owners.items():
            for a,b in restricted(pairs,starts,ends):
                events.extend(((a,1,t),(b,-1,t)))
        prev=0;states=Counter();area=Counter()
        for stamp,ch,t in sorted(events):
            num=sum(a>0 for a in states.values())
            width=sum(states.values())
            elapsed=stamp-prev
            area['task']+=elapsed*width
            area['any']+=elapsed*(width>0)
            area['two']+=elapsed*(width>=2)
            area['owners2']+=elapsed*(num>=2)
            area['owners3']+=elapsed*(num>=3)
            states[t]+=ch
            assert states[t]>=0
            prev=stamp
        assert not any(states.values())
        out['family'].append(dict(**key,kind=kind,unique=sum(map(len,owners.values())),
            **{k:area[k]/50 for k in ['task','any','two','owners2','owners3']}))

def derive(q,tag,arm,out):
    assert q['chip_swimlane_level']==3 and q['metadata']['clock_freq_hz']==50000000
    s_work={};services=[];owners=q['metadata']['core_to_thread']
    for stream in q['scheduler_records']['streams']:
        assert not stream['capture']['dropped'] and not stream['capture']['truncated']
        s=stream['scheduler_id']
        s_work[s]=[(v['start_cycles'],v['end_cycles']) for v in stream['records'] if v['kind']=='complete']
        svc=[(v['start_cycles'],v['end_cycles'],v['tasks_processed']) for v in stream['records'] if v['kind']=='resolve_standalone']
        if svc:
            assert all(r>=1 and b<=e for b,e,r in svc)
            assert all(x[1]<=y[0] for x,y in zip(svc,svc[1:]))
            services.extend(svc)
    starts=sorted(b for b,e,n in services for _ in range(n))
    ends=sorted(e for b,e,n in services for _ in range(n))
    posts=physical.scheduler(q,None)
    cases=defaultdict(list);ticks=defaultdict(set)
    for c,k,j,b,e,*_ in q['aicore_tasks']:
        t=owners[c];u=posts[c,j][1]
        i=bisect_right(s_work[t],(u,10**30))-1
        assert i>=0 and u<=s_work[t][i][1]
        ticks[t].add(u);cases[k].append((u,s_work[t][i][1],t))
    key=dict(tag=tag,arm=arm,tasks=len(cases),calls=len(starts))
    out['scope'].append(dict(**key,unmatched=len(cases)-len(starts)))
    if len(cases)!=len(starts):
        assert not arm.startswith('Z') and len(cases)>len(starts),key
        return
    next_at={}
    for t,seen in ticks.items():
        values=sorted(seen)
        next_at[t]=dict(zip(values,values[1:]))
    a0=[];a1=[];broad=[];per_s=defaultdict(list)
    flags=probe.flags(arm);by_type=defaultdict(lambda:defaultdict(list))
    for k,commands in cases.items():
        a=max(u for u,_,_ in commands)
        z=max(min(e,next_at[t].get(u,e)) for u,e,t in commands)
        a0.append(a);a1.append(z);broad.append(max(e for _,e,_ in commands))
        # A cross-thread task may have an ambiguous last RMW. Exclude it
        # from the per-owner lower bound even when one FIN was very late.
        single={t for u,e,t in commands}
        if len(single)==1:
            t=one(single)
            per_s[t].append((a,z))
            if k>>62==1:
                kind=stages.name(flags,(k>>32)&0x3fffffff,k&0xffffffff,0)[0]
            else:kind='outside'
            by_type[kind][t].append((a,z))
    per_group(by_type,starts,ends,key,out)
    a0.sort();a1.sort();broad.sort()
    assert all(a<=z for a,z in zip(a1,broad))
    terms=integrate(a0,a1,per_s,starts,ends)
    old=sum(max(0,v-u) for u,v in zip(broad,starts))
    assert old/50<=terms['low']
    coarse=sorted([(v,-1) for v in starts]+[(u,1) for u in broad])
    prev=coarse[0][0];depth=0;duration=0
    for t,c in coarse:
        duration+=(t-prev)*(depth>=2)
        depth+=c;prev=t
    assert duration/50<=terms['low2']
    for t,pairs in sorted(per_s.items()):
        pieces=list(restricted(pairs,starts,ends))
        out['shards'].append(dict(**key,owner=t,unique=len(pairs),positive=len(pieces),area=sum(v-u for u,v in pieces)/50))
    out['waiting'].append(dict(**key,batches=len(services),singles=sum(r==1 for b,e,r in services),
        largest=max(r for b,e,r in services),worker=sum(e-b for b,e,r in services)/50,
        single_s=sum(len(v) for v in per_s.values()),coarse=old/50,coarse2=duration/50,**terms))

def main():
    test()
    if '--selftest' in sys.argv:return
    tags=HISTORY if '--history' in sys.argv else HISTORY+MORE
    out=defaultdict(list)
    for tag in tags:
        for _,a,d in ct.records(RAW,tag):
            try:derive(tracefile(d),tag,a,out)
            except Exception as e:raise ValueError(tag,a) from e
    for k,v in out.items():write('resolver_'+k,v)
    print('Pending resolution bounds',len(out['waiting']),'of',len(out['scope']),'traces, owners',len(out['shards']))

if __name__=='__main__':main()
