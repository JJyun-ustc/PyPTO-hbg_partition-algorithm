"""MIX completion ranks held out by one wave. Never infer logical IDs from a slot.
Everything here is a diagnostic conditional on curve/stack hypotheses.
"""
from common import *
def late(v):
    assert len(v)==72
    order=sorted(range(72),key=lambda c:(v[c],c))
    return frozenset(order[48:])
def spread(v):
    y=sorted(v)
    return y[59]+y[60]-y[23]-y[24]  # twice the contrast in ticks
def envelope(base,pieces):
    assert len(base)==len(pieces)
    floor=max(x+y for x,y in zip(sorted(base),sorted(pieces,reverse=True)))
    ceil=max(base)+max(pieces)
    assert min(base)+max(pieces)<=floor<=ceil
    return floor,ceil

def grouped(ends,owner,ways):
    # Exact best and worst, over every compatible *unknown* pairing,
    # of the result attainable after sorting the 24 new loads.
    lo=[];hi=[]
    for tid in sorted(set(owner)):
        cubes=sorted((v for c,v in enumerate(ends) if c<len(ways) and owner[c]==tid),reverse=True)
        vectors=sorted((v for c,v in enumerate(ends) if c>=len(ways) and owner[c]==tid),reverse=True)
        n=len(cubes)
        assert n>0 and len(vectors)==2*n
        lo.extend(max(x,y) for x,y in zip(cubes,vectors[::2]))
        hi.extend(sorted(cubes+vectors,reverse=True)[:n])
    assert len(lo)==len(hi)==len(ways)
    assert all(a<=b for a,b in zip(sorted(lo),sorted(hi)))
    return envelope(lo,ways)[0],envelope(hi,ways)[0]

def test():
    from itertools import permutations,product
    for base in product((0,2,7),repeat=4):
        for pieces in ([0,1,2,3],[0,0,2,3],[3,3,1,1]):
            vals=[max(x+y for x,y in zip(base,q)) for q in permutations(pieces)]
            assert envelope(base,pieces)==(min(vals),max(vals))
    for cubes in [(2,4,9),(13,3,1),(0,0,0),(2,2,2)]:
        for vecs in [(10,9,8,7,6,5),(2,1,2,1,3,3),(0,0,0,0,0,0),(9,9,1,0,1,2)]:
            for who in [(0,0,0),(1,0,1),(2,0,1)]:
                owners=who+tuple(k for k in who for _ in range(2))
                for ways in [(1,2,3),(2,2,3),(0,3,4)]:
                    best=[]
                    for order in permutations(range(6)):
                        if any(who[j//2]!=who[k//2] for j,k in enumerate(order)):continue
                        r=[max(cubes[j],vecs[order[2*j]],vecs[order[2*j+1]]) for j in range(3)]
                        best.append(min(max(x+y for x,y in zip(r,a)) for a in permutations(ways)))
                    assert grouped(cubes+vecs,owners,ways)==(min(best),max(best))
def arm_mode(a):
    if a[0]!='Z':return 0
    data=json.loads((ROOT/'code/v3/arms'/(a[:-1]+'.json')).read_bytes())
    return data['flags']['TUNE']
def evaluate(tag,a,q,mix,out):
    level=q['chip_swimlane_level']
    key=dict(tag=tag,arm=a,level=level)
    # A split image has no unsplit sixth head. Do not fit it to this model.
    if arm_mode(a)&12:return
    previous=[]
    for i in range(40):
        group=mix[i];ends=[group[c].end for c in range(72)]
        raw=max(ends);ends=[x-raw for x in ends]
        high=late(ends);cost=spread(ends)
        assert cost>=0
        if i:
            prev,h=previous[-1]
            stats=dict(**key,layer=i,band=cost/100,prev_band=h/100,kept=len(high&prev),
                       exact=int(prev==high),empty=int(not high&prev),cube_now=len([c for c in high if c<24]),
                       first_start=len(high&frozenset(sorted(range(72),key=lambda c:(group[c].start,c))[:24])))
            if level>=2:
                first=frozenset(sorted(range(72),key=lambda c:(group[c].posted,c))[:24])
                lo=max(group[c].posted for c in first);hi=min(group[c].posted for c in range(72) if c not in first)
                stats.update(first_post=len(first&high),post_tie=int(lo==hi),post_exact=int(first==high))
            if level>=3:
                whom=q['metadata']['core_to_thread']
                seen=Counter(whom[c] for c in high)
                stats.update(owners=len(seen),majority=max(seen.values()))
            out['rank'].append(stats)
            for label,chosen,unit in [('lag',prev,h),('now',high,cost)]:
                # 14 numerator units = one tick. The adjusted endpoint
                # gives room for any of the proposed fractional loads.
                original=[14*x-7*unit*int(c in chosen) for c,x in enumerate(ends)]
                assert len(chosen)==24 and max(original)<=0
                for k,parts in [(2,(0,3,4)),(3,(2,2,3))]:
                    loads=[v*unit for v in parts for _ in range(24)]
                    assert sum(loads)==24*7*unit
                    b,w=envelope(original,loads)
                    triads=[v*unit for v in parts for _ in range(8)]
                    owners=q['metadata']['core_to_thread'] if level>=3 else [0]*72
                    l,u=grouped(original,owners,triads)
                    assert b<=l<=u<=w
                    bound=dict(**key,layer=i,partition=k,estimate=label,
                               sorted_worst=-u/700,sorted_best=-l/700,
                               slowest=-w/700,fastest=-b/700,spread=(w-b)/700,
                               uniform=(7-max(parts))*unit/700)
                    assert max(ends)==0 and b<=w
                    out['bounds'].append(bound)
        previous.append((high,cost))

def conclude(out):
    test()
    by=['tag','arm','level']
    rows=[]
    for key,r in groups(out['rank'],by).items():
        assert len(r)==39
        data=dict(zip(by,key),same=sum(x['exact'] for x in r),disjoint=sum(x['empty'] for x in r),
                  retained=mean(x['kept'] for x in r),first_slot=mean(x['first_start'] for x in r),
                  fixed_cube=sum(x['cube_now']==8 for x in r))
        if key[2]>=2:
            data.update(post_same=sum(x['post_exact'] for x in r),post_tie=sum(x['post_tie'] for x in r),
                        post_untied=sum(x['post_exact'] and not x['post_tie'] for x in r),
                        post_retained=mean(x['first_post'] for x in r))
        if key[2]>=3:data.update(owner_peak=mean(x['majority'] for x in r))
        rows.append(data)
    totals=[]
    for key,r in groups(out['bounds'],by+['partition','estimate']).items():
        assert len(r)==39
        fields=('slowest','sorted_worst','sorted_best','fastest','uniform','spread')
        totals.append(dict(zip(by+['partition','estimate'],key),**{k:mean(x[k] for x in r) for k in fields},
            guarantee_positive=sum(x['slowest']>0 for x in r),possible_positive=sum(x['fastest']>0 for x in r)))
    out['summary']=rows;out['range']=totals
    for k,items in out.items():write('cohort_'+k,items)

if __name__=='__main__':
    import probe,stages
    jobs=json.loads((ROOT/'logs/queue.json').read_bytes())
    tags=sys.argv[1:] or [j['tag'] for j in jobs if ' V3 trace' in j['lex'] and j.get('status')=='completed (exit=0)']
    out=defaultdict(list)
    for t in tags:
        for _,a,p in ct.records(RAW,t):
            if a[0] not in 'FZ':continue
            q=tracefile(p)
            mix=defaultdict(dict)
            for w in stages.decode(q,probe.flags(a)).values():
                if w.kind=='Mix':mix[w.layer][w.c]=w
            evaluate(t,a,q,mix,out)
    conclude(out)
    print({k:len(v) for k,v in out.items()})
