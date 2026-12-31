"""Scheduler-only (post through FIN observation) telescoping ledger.

Do not compare AI CPU absolute ticks to those of the AI Core. The signed
post gaps permit posted-ahead work. Each middle boundary is classified by
the layer of the *consumer*, including shifted shells.
"""
from common import *
import stages,probe,physical
from itertools import combinations
def points(b):
    assert b
    return min(w.posted for w in b),max(w.posted for w in b),max(w.finished for w in b)
def run(tags=None):
    if not tags:
        tags=[j['tag'] for j in json.loads((ROOT/'logs/queue.json').read_bytes()) if j['dev'] and
          j.get('status')=='completed (exit=0)' and (' V3 trace3 ' in j['lex'] or ' V3 trace2 ' in j['lex'])]
    result=defaultdict(list)
    keyfields=['tag','arm','level']
    def numeric(d):return {k:v for k,v in d.items() if k not in keyfields}
    fields=['to_Q','q_issue','q_last','post_gap','post_wave','fin_lag']
    for tag in tags:
        for info,a,p in ct.records(RAW,tag):
            if a[0] in 'ODCR':continue
            q=tracefile(p)
            lvl=q['chip_swimlane_level']
            assert lvl in [2,3] and q['metadata']['clock_freq_hz']==50000000
            key=dict(tag=tag,arm=a,level=lvl)
            f=probe.flags(a)
            index=stages.decode(q,f)
            board=physical.scheduler(q,None)
            start=min(b for b,e in board.values())
            end=max(e for b,e in board.values())
            missing=set(board)-set(index)
            assert len(missing)==8
            before=[board[c,j] for c,k,j,*_ in q['aicore_tasks'] if k<6]
            after=[board[c,j] for c,k,j,*_ in q['aicore_tasks'] if (c,j) in missing and k>=6]
            assert len(before)==7 and len(after)==1
            outer_top=max(y for x,y in before)
            waves=defaultdict(list)
            for u in index.values():
                kind='q' if u.kind in ('Q','K','V') else u.kind
                waves[u.layer,kind].append(u)
            previous=start
            first=None
            middle=Counter()
            for i in range(40):
                m=waves[i,'Mix'];op=waves[i,'q']
                assert len(m)==72 and len(op)==70
                x,y,z=points(op);u,v,w=points(m)
                ts=[previous,x,y,z,u,v,w]
                segment={k:b-x0 for k,b,x0 in zip(fields,ts[1:],ts)}
                assert sum(segment.values())==w-previous and w>previous
                if i==0:
                    first=segment;edge={}
                    extra0=dict(out_before=outer_top-start,preQ=x-outer_top,first_issue=u-start,first_fin=w-start)
                    assert extra0['out_before']+extra0['preQ']==segment['to_Q']
                else:
                    _,_,d=points(waves[i-1,'Down'])
                    _,_,e=points(waves[i-1,'Exit'])
                    _,_,o=points(waves[i-1,'O'])
                    _,_,g=points(waves[i-1,'GU'])
                    edge=dict(to_O=o-previous,to_GU=g-o,to_Down=d-g,to_Exit=e-d,exit_Q=x-e)
                    assert sum(edge.values())==segment['to_Q']
                    middle.update(segment);middle.update(edge)
                result['waves'].append(dict(**key,layer=i,total=(w-previous)/50,
                         **{k:y/50 for k,y in {**segment,**edge}.items()}))
                previous=w
            last_post,last_fin=after[0]
            last_exit=points(waves[39,'Exit'])[2]
            tail=dict(to_last=last_exit-previous,last_gap=last_post-last_exit,
                      output=last_fin-last_post,settle=end-last_fin)
            cold=sum(first.values())
            mid=sum(middle[k] for k in fields)
            drain=sum(tail.values())
            assert cold+mid+drain==end-start
            row=dict(first=cold,steady=mid,tail=drain,span=end-start,
                **{'first_'+k:v for k,v in first.items()},**extra0,**middle,**tail)
            result['totals'].append(dict(**key,**{k:v/50 for k,v in row.items()}))
    for (tag,level),rows in groups(result['totals'],['tag','level']).items():
        for a,b in combinations(rows,2):
            same={k:v-b[k] for k,v in numeric(a).items()}
            assert abs(same['span']-same['first']-same['steady']-same['tail'])<1e-7
            result['pairs'].append(dict(tag=tag,base=a['arm'],cand=b['arm'],level=level,**same))
    for name,t in result.items():write('onset_'+name,t)
    print('Scheduler-only ledger',{k:len(v) for k,v in result.items()})
if __name__=='__main__':run(sys.argv[1:])
