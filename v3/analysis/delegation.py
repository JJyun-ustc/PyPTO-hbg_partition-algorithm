"""Separate the front two inter-MIX spans from the remaining 37.
Physical gaps and potential CPU-side exposure share a command identity,
never a clock subtraction. The front split was discovered on mpp1/3.
"""
from common import *
import stages,probe,bisect
from physical import union
class Windows:
    def __init__(self,src):
        seq=sorted((r['start_cycles'],r['end_cycles']) for r in src if r['kind']=='graph_prepare')
        assert union(seq)==sum(b-a for a,b in seq)
        self.starts=[a for a,b in seq]
        self.ends=[b for a,b in seq]
    def inside(self,a,b):
        if b<=a:return 0
        i=bisect.bisect_right(self.ends,a)
        j=bisect.bisect_left(self.starts,b)
        return sum(min(self.ends[k],b)-max(self.starts[k],a) for k in range(i,j))
def inters(q,tag,arm,ledger,out):
    level=q['chip_swimlane_level']
    windows={}
    if level>=3:
        for s in q['scheduler_records']['streams']:
            windows[s['scheduler_id']]=Windows(s['records'])
    mux=q['metadata'].get('core_to_thread')
    indexed=stages.decode(q,probe.flags(arm))
    rs=defaultdict(list)
    for z in indexed.values():
        if z.c<24:rs[z.c].append(z)
    assert len(rs)==24
    d=defaultdict(list)
    for c,vs in sorted(rs.items()):
        vs.sort(key=lambda x:x.j)
        epoch=-1
        prev=None
        for cur in vs:
            if cur.kind=='Mix':
                epoch+=1;assert epoch==cur.layer
                prev=None;continue
            if not (0<=epoch<39):continue
            if prev:
                gap=cur.start-prev.end
                assert gap>=0 and cur.j==prev.j+1
                delay=cur.posted-prev.finished
                inside=windows[mux[c]].inside(prev.finished,cur.posted) if level==3 else 0
                assert 0<=inside<=max(delay,0)
                d[epoch].append((gap,delay,inside,cur.kind))
            prev=cur
    for layer,cells in sorted(d.items()):
        tagrow=dict(tag=tag,arm=arm,level=level,layer=layer)
        account=ledger[tag,arm,str(layer)]
        a,b,g,k=zip(*cells)
        t=24*50
        assert abs(sum(a)/t-float(account['inter']))<1.e-6
        # CPU exposure integrates each owner independently and weights by the
        # affected cube capacity. A host window can span several local cubes.
        rec=dict(**tagrow,count=len(cells),gap=sum(a)/t,
                 gap_max=max(a)/50,gap_p95=quantile(a)/50,unhidden=sum(max(0,x-50) for x in a)/t)
        if level>=2:
            rec.update(late=sum(x>0 for x in b),lag=sum(max(0,x) for x in b)/t,
                posted=sum(x for x,y in zip(a,b) if y<=0)/t,after=sum(x for x,y in zip(a,b) if y>0)/t)
        if level==3:
            rec.update(prep=sum(g)/t,contact=sum(x>0 for x in g),touched=sum(x for x,y in zip(a,g) if y>0)/t)
        out['spans'].append(rec)
        if level==3:
            for kind in sorted(set(k)):
                xs=[(x,y,z) for x,y,z,h in cells if h==kind]
                out['to'].append(dict(**tagrow,kind=kind,n=len(xs),gap=sum(x for x,y,z in xs)/t,
                    lag=sum(max(y,0) for x,y,z in xs)/t,prep=sum(z for x,y,z in xs)/t))
    assert set(d)==set(range(39))
def calculate():
    data=read('probe_intervals')
    ledger=matrix(data,['tag','arm','layer'])
    out=defaultdict(list)
    for tag, in groups(data,['tag']):
        for info,a,p in ct.records(RAW,tag):
            if a[0] in 'FZ':inters(tracefile(p),tag,a,ledger,out)
    for key,items in groups(out['spans'],['tag','arm','level']).items():
        for start,end in [(0,2),(2,39),(0,39)]:
            rows=[r for r in items if start<=r['layer']<end]
            assert len(rows)==end-start
            q=dict(tag=key[0],arm=key[1],level=key[2],start=start,end=end-1)
            for col in 'period mix to_cube cube_work head inter tail after_cube to_next_mix'.split():
                q[col]=sum(float(ledger[r['tag'],r['arm'],str(r['layer'])][col]) for r in rows)
            for col in 'late lag posted after prep contact touched unhidden'.split():
                if col in rows[0]:q[col]=sum(r[col] for r in rows)
            out['segments'].append(q)
    for k,v in out.items():
        if v:write('delegation_'+k,v)
    return out
if __name__=='__main__':print({k:len(v) for k,v in calculate().items()})
