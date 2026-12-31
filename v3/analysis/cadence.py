"""Conservative per-core accounting for all 39 adjacent MIX boundaries.
The on-core contribution includes time inside the program (including waits).
The CPU-side post and finish stamps only classify edges; they are never used
as timestamps on the compute clock. Unmatched outer tasks are rejected.
"""
from common import *
import stages, probe
def bucket(w):return 'QKV' if w.kind in ('Q','K','V') else w.kind
NC=dict(O=50,GU=170,Down=85,QKV=70)
def cycle(tag,a,q,out):
    ts=stages.decode(q,probe.flags(a))
    base=dict(tag=tag,arm=a,level=q['chip_swimlane_level'])
    data=defaultdict(list)
    for w in ts.values():
        if w.kind=='Mix':data[w.layer,'Mix'].append(w)
        elif w.c<24:data[w.layer-int(bucket(w)=='QKV'),bucket(w)].append(w)
    bins=defaultdict(list)
    for l in range(39):
        left=data[l,'Mix'];right=data[l+1,'Mix']
        begin=min(w.start for w in left)
        origin=max(w.end for w in left)
        terminal=min(w.start for w in right)
        assert begin<origin<terminal
        lane=defaultdict(list)
        row=dict(**base,layer=l,period=(terminal-begin)/50,mix=(origin-begin)/50)
        for k,n in NC.items():
            cells=data[l,k]
            assert len(cells)==n
            for w in cells:lane[w.c].append(w)
            finish=sorted(w.end for w in cells)
            first=min(w.start for w in cells)
            service=sum(w.end-w.start for w in cells)
            row[k]=service/1200
            out['stage'].append(dict(**base,layer=l,kind=k,commands=n,live=len(set(x.c for x in cells)),
                begin=(first-origin)/50,head=(finish[0]-first)/50,to_first=(finish[0]-origin)/50,
                to_end=(finish[-1]-origin)/50,last_gap=(finish[-1]-finish[-2])/50,
                mean=service/50/n,service=service/1200,span=(finish[-1]-first)/50,
                unassigned=(24*(finish[-1]-first)-service)/1200))
        acc=Counter();nr=Counter()
        for c in range(24):
            commands=sorted(lane[c],key=lambda w:w.j)
            assert commands and commands[0].start>=origin and commands[-1].end<=terminal
            acc['front']+=commands[0].start-origin
            acc['back']+=terminal-commands[-1].end
            for x,y in zip(commands,commands[1:]):
                assert x.j+1==y.j and x.end<=y.start
                p= bucket(x);r=bucket(y)
                label=p+'_gap' if p==r else 'change'
                t=y.start-x.end
                acc[label]+=t
                nr[label]+=1
                hint='unknown' if base['level']==1 else ('before' if y.posted<x.finished else 'after_or_tie')
                bins[p,r,hint].append(t)
        assert sum(nr.values())==sum(NC.values())-24
        for name in ['front','back','change']+[k+'_gap' for k in NC]:
            row[name]=acc[name]/1200
        row['same']=sum(row[k+'_gap'] for k in NC)
        row['service']=sum(row[k] for k in NC)
        row['idle']=sum(acc.values())/1200
        assert 24*(terminal-origin)==sum(acc.values())+sum(w.end-w.start for ws in lane.values() for w in ws)
        assert abs(row['mix']+row['service']+row['idle']-row['period'])<1e-7
        out['cycles'].append(row)
    assert sum(map(len,bins.values()))==39*351
    for (p,r,hint),xs in sorted(bins.items()):
        out['edges'].append(dict(**base,producer=p,consumer=r,stamp=hint,n=len(xs),mean=mean(xs)/50,
          p05=quantile(xs,.05)/50,mid=median(xs)/50,p95=quantile(xs)/50,maximum=max(xs)/50,total=sum(xs)/1200,
          over1=sum(max(0,t-50) for t in xs)/1200,over2=sum(max(0,t-100) for t in xs)/1200,
          over5=sum(max(0,t-250) for t in xs)/1200))
def collect(tags=None):
    if not tags:tags=[q['tag'] for q in json.loads((ROOT/'logs/queue.json').read_bytes())
            if q.get('status')=='completed (exit=0)' and ' V3 trace' in q['lex']]
    out=defaultdict(list)
    for tag in tags:
        for info,a,p in ct.records(RAW,tag):
            if a[0] in 'FZ':cycle(tag,a,tracefile(p),out)
    for name,other,group in [('cycles','steady',[]),('stage','operators',['kind'])]:
        keys=['tag','arm','level']+group
        out[other]=summarize(out[name],keys,[k for k in out[name][0] if k not in keys+['layer']])
        assert all(r['n_rows']==39 for r in out[other])
    for k,xs in out.items():write('cadence_'+k,xs)
    return out
if __name__=='__main__':print({k:len(v) for k,v in collect(sys.argv[1:]).items()})
