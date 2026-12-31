"""Can a different clock scale restore the assumed ordering?
All arithmetic is integer or rational. Do not edit timestamps.
"""
from common import *
from fractions import Fraction
import stages,probe
def exact(data):
    # Keys (worker, command). Values (dispatch, completion, receive, end).
    # CPU = x + alpha*core, alpha must be positive.
    lo=Fraction(0);hi=None
    cut=[];alpha=Fraction(1);first=None
    while True:
        n,d=alpha.numerator,alpha.denominator
        i=max(data,key=lambda k:data[k][0]*d-data[k][2]*n)
        j=min(data,key=lambda k:data[k][1]*d-data[k][3]*n)
        a=data[j][1]-data[i][0]
        b=data[j][3]-data[i][2]
        if first is None:first=a-b
        if a*d>=b*n:return alpha,first,cut
        # x exists only if alpha*b<=a for this ordered pair.
        cut.append((i,j,a,b))
        if b==0:
            assert a<0
            break
        bound=Fraction(a,b)
        if b>0:
            assert bound<alpha and (hi is None or bound<hi)
            hi=bound
        else:
            assert bound>alpha and bound>lo
            lo=bound
        if hi is not None and (hi<=0 or lo>hi):break
        alpha=bound
    assert not feasible(cut)
    return None,first,cut
def feasible(pairs):
    # Direct proof using only the reported inequalities
    lo=max([Fraction(0)]+[Fraction(a,b) for _,_,a,b in pairs if b<0])
    hi=min([Fraction(a,b) for _,_,a,b in pairs if b>0],default=None)
    return all(a>=0 for _,_,a,b in pairs if not b) and (hi is None or (hi>=lo and hi>0))
def brute(data):
    return feasible([(i,j,y[1]-x[0],y[3]-x[2]) for i,x in data.items() for j,y in data.items()])
def test():
    import random
    assert exact({1:(2,4,1,3)})[0]==1
    assert exact({1:(2,3,1,3)})[0]==Fraction(1,2)
    assert exact({1:(1,2,0,1),2:(4,5,2,3)})[0] is None
    assert exact({1:(0,1,0,1),2:(3,4,1,2)})[0] is None
    assert exact({1:(0,3,0,1),2:(5,7,2,3)})[0]==2
    r=random.Random(799)
    for i in range(320):
        data={k:(x,x+a,y,y+b) for k,(x,y,a,b) in enumerate(
            tuple((r.randint(-50,50),r.randint(-50,50),r.randint(1,90),r.randint(1,90))
                for _ in range(r.randint(1,15))))}
        v=exact(data)
        assert (v[0] is not None)==brute(data)
        assert v==exact({k:(x-10**11,f-10**11,y+10**14,e+10**14) for k,(x,f,y,e) in data.items()})
def group_log(item):
    (tag,),cases=item
    rows=[];proof=[]
    paths={a:p for _,a,p in ct.records(RAW,tag)}
    for r in cases:
        arm=r['arm']
        q=tracefile(paths[arm])
        idx=stages.decode(q,probe.flags(arm))
        delta={(c,j):s for c,_,j,b,e,s,_ in q['aicore_tasks']}
        data={k:(w.posted,w.finished,w.start-delta[k],w.end) for k,w in idx.items()}
        sets=defaultdict(dict)
        for k,t in data.items():sets[k[0]][k]=t
        assert len(sets)==72 and len(data)==19200
        bad=[]
        for slot,part in [(-1,data),*sorted(sets.items())]:
            scale,first,cut=exact(part)
            if slot==-1:assert first==int(r['receive_width'])
            else:bad.append(first<0)
            assert (scale==1)==(first>=0)
            if scale is not None:
                a,b=scale.numerator,scale.denominator
                assert max(p*b-u*a for p,f,u,e in part.values())<=min(f*b-e*a for p,f,u,e in part.values())
            key=dict(tag=tag,arm=arm,level=r['level'],slot=slot)
            rows.append(dict(**key,n=len(part),unit_width=first,cuts=len(cut),
                feasible=int(scale is not None),nearest=str(scale) if scale is not None else '',
                change_ppm=float(scale-1)*1.e6 if scale else ''))
            for n,(i,j,a,b) in enumerate(cut,1):
                proof.append(dict(**key,step=n,lo_slot=i[0],lo_command=i[1],hi_slot=j[0],hi_command=j[1],
                       cpu_delta_ticks=a,core_delta_ticks=b))
        assert sum(bad)==int(r['slots_failed'])
    return rows,proof

def run():
    test()
    if '--selftest' in sys.argv:return
    rows=[];proof=[]
    previous=matrix(read('local_setup_clocks'),['tag','arm'])
    from trace_batches import ordered
    for fits,bounds in ordered(group_log,list(groups(previous.values(),['tag']).items())):
        rows.extend(fits)
        proof.extend(bounds)
    assert len(rows)==len(previous)*73
    write('clock_scale',rows)
    write('clock_constraints',proof)
    print('Clock scale',len(rows),'fits checked',len(proof),'separating inequalities')
if __name__=='__main__':run()
