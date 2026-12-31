"""How many AI CPU phase intervals actually overlap?
Durations are interval observations in a single clock domain. These are not
hardware IPC/utilization counters and are never subtracted from a measured run.
"""
from common import *
import probe,physical,stages
from prep_overlap import merge

ISSUE={'dispatch','early_dispatch','complete'}
BUILD='graph_prepare'
POLL='resolve_standalone'

def sweep(events):
    now=Counter()
    states=Counter()
    last=None
    for stamp,t,b,m,p,x in sorted(events):
        if last is not None:
            assert stamp>=last
            if stamp>last:
                key=(now['b'],now['m'],now['p'],now['t']-now['b']-now['m']-now['p'],now['x'])
                assert min(key)>=0 and 0<=now['t']<=6 and now['x']<=1
                states[key]+=stamp-last
        now['t']+=t;now['b']+=b;now['m']+=m;now['p']+=p;now['x']+=x
        last=stamp
    assert not any(now.values())
    return states

def add(events,b,e,t,built,m,p,x):
    assert b<=e
    if b==e:return
    events.append((b,t,built,m,p,x))
    events.append((e,-t,-built,-m,-p,-x))

def summarize_states(states):
    a=Counter()
    for (s,m,p,j,x),dur in states.items():
        assert 0<=s+j<=5 and m<=2 and p<=1 and x<=1
        k=s+m+p+j
        a['elapsed']+=dur
        a['width_'+str(k)]+=dur
        a['counted']+=k*dur
        a['dispatch_complete']+=j*dur
        a['prep_S']+=s*dur
        a['prep_M']+=m*dur
        a['P']+=p*dur
        a['at_least_5']+=dur*(k>4)
        a['above_4']+=dur*max(0,k-4)
        a['below_4']+=dur*max(0,4-k)
        a['mix']+=dur*x
        a['prep_with_mix']+=dur*x*(m+s)
        a['prep_with_S']+=dur*(j>0)*(m+s)
        a['prep_with_P']+=dur*p*(m+s)
        a['prep_with_SP']+=dur*p*(j>0)*(m+s)
        a['prep_with_none']+=dur*(not (p or j))*(m+s)
        a['M_any']+=dur*(m>0)
        a['M_both']+=dur*(m==2)
        a['M_both_SP']+=dur*(m==2)*p*(j>0)
        a['M_thread_with_three_S']+=dur*m*(j==3)
        a['M_and_three_S']+=dur*(m>0 and j==3)
        a['only_S_issues']+=dur*(j>0 and not(s or m or p))
    assert a['above_4']-a['below_4']==a['counted']-4*a['elapsed']
    assert a['above_4']==a['width_5']+2*a['width_6']
    assert a['at_least_5']==a['width_5']+a['width_6']
    assert a['counted']==a['dispatch_complete']+a['P']+a['prep_M']+a['prep_S']
    assert a['M_any']+a['M_both']==a['prep_M']
    assert a['prep_with_S']+a['prep_with_P']-a['prep_with_SP']+a['prep_with_none']==a['prep_S']+a['prep_M']
    assert sum(a['width_'+str(i)] for i in range(7))==a['elapsed']
    return a

def collect(tag,arm,q,out):
    assert q['chip_swimlane_level']==3 and q['metadata']['clock_freq_hz']==50000000
    f=probe.flags(arm)
    config=int(f.get('PREP',0))
    team=set(q['metadata']['core_to_thread'])
    p=int(arm[-1])-1
    assert p not in team
    n=len(probe.prep_owners(arm,f))
    added=probe.extra_roles(arm,f)
    outer=physical.scheduler(q,None)
    waves=defaultdict(list)
    for v in stages.decode(q,f).values():
        if v.kind=='Mix':waves[v.layer].append(v)
    assert len(waves)==40 and all(len(y)==72 for y in waves.values())
    mix=merge([(min(u.posted for u in w),max(u.finished for u in w)) for w in waves.values()])
    points=[];ticks=Counter();roles=set();visible=set();omitted=Counter()
    for s in q['scheduler_records']['streams']:
        t=s['scheduler_id']
        assert t not in roles and not s['capture']['dropped'] and not s['capture']['truncated']
        roles.add(t)
        prev=None
        for r in s['records']:
            typ=r['kind']
            if typ.startswith('drain_'):continue
            b,e=r['start_cycles'],r['end_cycles']
            assert b<=e
            # Keep the historical estimator homogeneous. R, D, J and X
            # are reconciled, including dummy work, in role_activity.py.
            if t in added:
                assert typ=={'R':POLL,'D':'dummy','J':'early_dispatch','X':POLL}[added[t]]
                omitted[typ]+=e-b
                continue
            if typ not in ISSUE|{BUILD,POLL} or not r['tasks_processed']:
                omitted[typ]+=e-b
                continue
            assert prev is None or prev<=b
            prev=e
            worker=(t not in team and t!=p)
            if worker:
                assert typ==BUILD and t in (3,4) and n>0
                visible.add(t)
            elif t==p:assert typ==POLL
            else:assert typ in ISSUE|{BUILD}
            add(points,b,e,1,int(typ==BUILD and not worker),int(worker),int(t==p),0)
            ticks[t]+=e-b
    assert set(team)|{p}<=roles
    if not visible and n:
        assert f.get('DIAG',0)!=7 and config<6
    else:assert len(visible)==n
    for a,b in mix:add(points,a,b,0,0,0,0,1)
    origin=min(min(b for b,e in outer.values()),min(t[0] for t in points))
    last=max(max(e for b,e in outer.values()),max(t[0] for t in points))
    add(points,origin,last,0,0,0,0,0)
    states=sweep(points)
    sums=summarize_states(states)
    assert sums['counted']==sum(ticks.values()) and sums['elapsed']==last-origin
    assert sums['mix']==sum(b-a for a,b in mix)
    key=dict(tag=tag,arm=arm,owners=len(team),dedicated=n,observed=len(visible))
    for (s,m,u,j,x),ticks_ in sorted(states.items()):
        out['states'].append(dict(**key,owner_prepares=s,M=m,P=u,S=j,mix=x,ticks=ticks_))
    row=dict(**key,excluded=sum(omitted.values())/50,
        **{k:sums[k]/50 for k in sorted(set(sums)|{'width_'+str(i) for i in range(7)})})
    assert sums['width_6']==0 or arm.endswith('6')
    if len(team)==3 and n<2:assert sums['width_6']==0
    if len(team)==3 and not visible:assert sums['at_least_5']==0
    out['summary'].append(row)

def test():
    events=[]
    for i in range(3):add(events,0,10,1,0,0,0,0)
    add(events,1,9,1,0,0,1,0)
    add(events,2,8,1,0,1,0,0)
    add(events,3,7,1,0,1,0,0)
    add(events,7,7,1,0,0,0,0)
    add(events,6,9,0,0,0,0,1)
    v=summarize_states(sweep(events))
    assert v['at_least_5']==6 and v['width_6']==4 and v['above_4']==10
    assert v['prep_with_mix']==3 and v['prep_with_SP']==10

def run(tags=None):
    test()
    if '--selftest' in sys.argv:return
    if not tags:tags=[j['tag'] for j in json.loads((ROOT/'logs/queue.json').read_bytes())
        if j.get('status')=='completed (exit=0)' and ' V3 trace3 ' in j['lex']]
    out=defaultdict(list)
    for tag in tags:
        for info,arm,d in ct.records(RAW,tag):
            try:collect(tag,arm,tracefile(d),out)
            except Exception as err:raise ValueError(tag,arm) from err
    for k,x in out.items():write('parallel_'+k,x)
    print('Single-clock parallelism',len(out['summary']),'rows',len(out['states']),'states')
if __name__=='__main__':run(sys.argv[1:] or None)
