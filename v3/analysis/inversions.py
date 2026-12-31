"""Count actual reorderings on the 293-task single-block graph.
An inversion is a witnessed core order, not a counterfactual loss.
"""
from common import *
import stages,probe
def run(tags=None):
    programs=read('elastic_program')
    lut={(int(i['choice']),int(i['row']),int(i['j'])):int(i['elastic']) for i in programs}
    assert len(lut)==3*255
    if not tags:
        tags=[j['tag'] for j in json.loads((ROOT/'logs/queue.json').read_bytes())
              if j.get('status')=='completed (exit=0)' and ' V3 trace' in j['lex']]
    data=[]
    for tag in tags:
        for info,a,p in ct.records(RAW,tag):
            f=probe.flags(a)
            if not f.get('SPLIT') or f['CUT'] or f.get('DIAG',0)>1:continue
            plan=max(f['CHOICE']-1,0)
            trace=tracefile(p)
            obs=stages.decode(trace,f)
            by=defaultdict(list)
            for w in obs.values():by[w.layer,w.kind].append(w)
            for layer in range(40):
                key=dict(tag=tag,arm=a,level=trace['chip_swimlane_level'],layer=layer)
                g=by[layer,'GU'];d=by[layer,'Down']
                assert len(g)==170 and len(d)==85 and len({(x.row,x.col) for x in g+d})==255
                base=max(x.end for x in by[layer,'Mix'])
                gu=max(w.end for w in g)
                gd=max(w.start for w in g)
                end=max(w.end for w in d)
                act=by[layer,'SiLU']
                assert len(act)==17
                sel=lambda w:lut[plan,w.row,w.col]
                assert sum(map(sel,g))==17 and sum(map(sel,d))==52
                y=[w for w in g if sel(w)]
                static=[w for w in g if not sel(w)]
                # Count real same-lane Down before GU. Compare separately to
                # merely concurrent Down while older GU is still in flight.
                last_start=defaultdict(int)
                for w in g:last_start[w.c]=max(last_start[w.c],w.start)
                inv=[w for w in d if w.end<=last_start[w.c]]
                prior=[w for w in d if w.end<=gd]
                on=[w for w in d if w.start<gu]
                assert len(inv)<=len(prior)<=len(on)
                lanes={w.c for w in inv}
                ds=min(x.start for x in d)
                rows={w.row for w in inv}
                data.append(dict(**key,gu=(gu-base)/50,fd=(ds-base)/50,ld=(end-base)/50,
                    gu_dynamic=(max(w.end for w in y)-base)/50,gu_private=(max(w.end for w in static)-base)/50,
                    gu_dynamic_slowest=int(max(w.end for w in y)==gu),
                    silu_span=(max(x.end for x in act)-min(x.end for x in act))/50,
                    overlap=sum(min(x.end,gu)-x.start for x in on)/1200,early=len(on),
                    early_y=sum(map(sel,on)),early_native=sum(bool((not f['YIELD']) if sel(w) else (not f['STATIC'])) for w in on),
                    completed=len(prior),inversions=len(inv),lanes=len(lanes),rows=len(rows),
                    inv_y=sum(map(sel,inv)),inv_cost=sum(x.end-x.start for x in inv)/1200,
                    gu_after=max(0,gu-ds)/50,
                    gu_end_to_down=(end-gu)/50,tail=(max(x.end for x in act)-gu)/50))
    assert data
    ss=summarize([r for r in data if r['layer']<39],['tag','arm','level'],
        [k for k in data[0] if k not in ('tag','arm','level','layer')])
    assert all(r['n_rows']==39 for r in ss)
    write('inversions_layers',data)
    write('inversions_steady',ss)
    print('Single-block graph order',len(ss),'processes',len(data),'layers')
if __name__=='__main__':run(sys.argv[1:] or None)
