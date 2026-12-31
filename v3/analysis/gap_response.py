"""Uniform and targeted gap contraction on an observed AI Core schedule.
Every line is a feasible path length in integer ticks. The model does not
reassign a command, infer instruction cost from stalls or align two clocks.
"""
from common import *
from fractions import Fraction as F
import probe,definition,frontier,stages,prep_replay
LABELS='boundary mix_open mix_skew projection O GU Down vector'.split()
CAT={k:'projection' for k in ('Q','K','V')}
CAT.update({k:k for k in ('O','GU','Down')})
CAT.update({k:'vector' for k in ('Cast','SiLU','Exit','join','control')})
SCALE=50
def encode(order,tt):
    """Construct a source, lag-bearing command nodes and two kinds of zero-work joins."""
    parents=prep_replay.deps(tt)
    begin=order[0].start
    ends=[begin]
    links=[]
    def push(dep,lat,stop,kind):
        lag=stop-lat-max(ends[v] for v in dep)
        assert lat>=0 and lag>=0 and kind in LABELS
        links.append((tuple(dep),lat,lag,kind))
        ends.append(stop)
        return len(links)
    count=Counter(v.t for v in order)
    assert len(order)==sum(t['need'] for t in tt)
    assert all(count[i]==t['need'] for i,t in enumerate(tt))
    done=defaultdict(list)
    owner=[0]*72
    group=[v for v in order if v.kind=='Mix']
    if group:
        assert len(group)==len({v.c for v in group})==72
        assert len({v.t for v in group})==1
    def wait_for(t):
        assert all(len(done[k])==tt[k]['need'] for k in parents[t])
        return {h for k in parents[t] for h in done[k]}
    gang=None
    for v in order:
        deps=wait_for(v.t)
        dep=owner[v.c]
        deps.add(dep)
        if v.kind=='Mix':
            if gang is None:
                deps.update(owner)
                gang=push(deps,0,v.start,'mix_open')
            assert ends[dep]<=ends[gang] and all(ends[j]<=ends[gang] for j in deps)
            edges=(gang,)
            kind='mix_skew'
        else:
            edges=tuple(sorted(deps))
            kind=CAT[v.kind]
        i=push(edges,v.end-v.start,v.end,kind)
        owner[v.c]=i
        done[v.t].append(i)
    assert ends[-1]<=max(ends)==max(v.end for v in order)
    return links
def best(links,p,q,erase=()):
    """At p/q return one maximizing line. Prefer bigger slopes at ties."""
    assert 0<=p<=q and q
    pool=[(0,0)]
    score=(0,0)
    for edges,d,h,k in links:
        z=max(pool[i] for i in edges)
        if k in erase:h=0
        line=z[0]+d*q+h*p,z[1]+h
        pool.append(line)
        score=max(score,line)
    assert (score[0]-p*score[1])%q==0
    return (score[0]-p*score[1])//q,score[1]
def hull(links):
    lo=best(links,0,1)
    hi=best(links,1,1)
    if lo==hi:return [lo]
    # The first and last lines are active at 0 and 1. At each crossing pick
    # the optimum again. If no third line is strictly higher at this crossing,
    # the endpoints and linearity certify the whole interval.
    stack=[(lo,hi)]
    final=[lo]
    while stack:
        u,v=stack.pop()
        p=u[0]-v[0];q=v[1]-u[1]
        assert 0<=p<=q and q>0
        w=best(links,p,q)
        gap=(w[0]-u[0])*q+(w[1]-u[1])*p
        assert gap>=0
        if gap:
            assert u[1]<w[1]<v[1]
            stack.extend([(w,v),(u,w)])
        else:
            assert u==final[-1]
            final.append(v)
    # The right-only tie at 1 has a zero-length interval.
    if len(final)>1 and sum(final[-2])==sum(final[-1]):final.pop()
    return final
def segments(lines):
    right=F(0)
    for i,(w,h) in enumerate(lines):
        left=right
        right=F(w-lines[i+1][0],lines[i+1][1]-h) if i+1<len(lines) else F(1)
        assert 0<=left<right<=1
        yield left,right,w,h
def eval_at(lines,p,q):
    return max(q*w+p*h for w,h in lines)
def solve(links):
    lines=hull(links)
    span=sum(lines[-1]);floor=lines[0][0]
    assert sum((b-a)*h for a,b,w,h in segments(lines))==span-floor
    h10=10*span-eval_at(lines,9,10)
    half=2*span-eval_at(lines,1,2)
    assert lines[-1][1]>=h10>=half>=span-floor>=lines[0][1]>=0
    values=dict(span=span,order=floor,uniform10=h10/10,uniform50=half/2,full=span-floor,
                local_slope=lines[-1][1],remote_slope=lines[0][1])
    for k in LABELS[1:]:
        independent=span-sum(best(links,1,1,(k,)))
        assert 0<=independent<=span-floor
        values['only_'+k]=independent
    values['only_wide']=span-sum(best(links,1,1,('O','GU','Down')))
    main=set(LABELS[3:])
    values['ordinary']=span-sum(best(links,1,1,main))
    assert span-floor>=values['ordinary']>=values['only_wide']>=0
    last=0
    for t in (1,5,10,25):
        shifted=[(p,w,max(0,d-t) if k in main else d,k) for p,w,d,k in links]
        saving=span-sum(best(shifted,1,1))
        assert last<=saving<=min(values['ordinary'],sum(min(d,t) for p,w,d,k in links if k in main))
        values['flat_'+str(t*20)]=saving
        last=saving
    return lines,values
def run_arm(tag,a,q,graphs,out):
    f=probe.flags(a)
    key=dict(tag=tag,arm=a,level=q['chip_swimlane_level'])
    assert q['metadata']['clock_freq_hz']==SCALE*10**6
    gg=defaultdict(list)
    for v in stages.decode(q,f).values():gg[v.g].append(v)
    first=prev=min(v.start for v in gg[6])
    total=Counter()
    assert sorted(gg)==list(range(6,46+int(f.get('CUT',0)>=2)))
    for g,items in sorted(gg.items()):
        tt=graphs[frontier.schema(a,f,graphs,g)]['tasks']
        seq=sorted(items,key=lambda v:(v.start,v.c))
        boundary=seq[0].start-prev
        assert boundary>=0,(tag,a,g,boundary)
        links=encode(seq,tt)
        lines,r=solve(links)
        assert r['span']==max(v.end for v in seq)-seq[0].start
        prev=max(v.end for v in seq)
        r['only_boundary']=boundary
        r['uniform10']+=boundary/10
        r['uniform50']+=boundary/2
        for n in ('full','span','local_slope','remote_slope'):r[n]+=boundary
        assert r['span']==r['order']+r['full']
        total.update(r)
        out['graphs'].append(dict(**key,g=g,intervals=len(lines),**{k:x/SCALE for k,x in r.items()}))
        for l,h,w,delay in segments(lines):
            out['lines'].append(dict(**key,g=g,lo=str(l),hi=str(h),work=w,slope=delay+boundary))
    assert total['span']==prev-first
    out['summary'].append(dict(**key,**{k:round(x/SCALE,6) for k,x in total.items()}))
def tests():
    from random import Random
    rng=Random(91)
    cases=0
    for i in range(192):
        n=rng.randint(2,30)
        links=[]
        costs=[{(0,0)}]
        for j in range(n):
            choices=tuple(rng.sample(range(j+1),rng.randint(1,min(3,j+1))))
            t,z=rng.randrange(11),rng.randrange(11)
            k=rng.choice(LABELS[1:])
            links.append((choices,t,z,k))
            costs.append({(u+t,v+z) for c in choices for u,v in costs[c]})
        family={v for group in costs for v in group}
        lines,r=solve(links)
        assert set(lines)<=family
        def value(s,x):return eval_at(s,x.numerator,x.denominator)
        grid=set([F(j,16) for j in range(17)])
        for left,right,w,h in segments(lines):grid.update([left,right,(left+right)/2])
        for x in grid:
            assert value(lines,x)==value(family,x)
            cases+=1
    print('Gap response envelopes, 192 enumerated DAGs,',cases,'rational queries')
def group_log(tag):
    from trace_batches import graphs
    data=defaultdict(list)
    for _,a,d in ct.records(RAW,tag):
        if a[0] in 'FZ':run_arm(tag,a,tracefile(d),graphs(),data)
    return data
def run(tags=None):
    tests()
    if '--selftest' in sys.argv:return
    from trace_batches import collect
    if not tags:
        jobs=json.loads((ROOT/'logs/queue.json').read_bytes())
        tags=[j['tag'] for j in jobs if j.get('status')=='completed (exit=0)' and ' V3 trace' in j['lex']]
    data=collect(group_log,tags)
    for k,body in data.items():write('gap_'+k,body)
    print('AI Core schedules',len(data['summary']),'graphs',len(data['graphs']),'support lines',len(data['lines']))
if __name__=='__main__':run(sys.argv[1:])
