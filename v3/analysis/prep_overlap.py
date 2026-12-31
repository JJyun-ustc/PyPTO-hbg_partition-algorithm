"""Same-AI-CPU-counter overlap of preparation with observed dispatch windows.
All phase timestamps are diagnostic envelopes. They are not crossed with AI Core clocks.
The data release proxy is deliberately optimistic (it drops dummy/queue work).
"""
from common import *
import bisect,probe,stages,physical,definition,frontier

def merge(s):
    out=[]
    for a,b in sorted(s):
        assert a<=b
        if out and a<=out[-1][-1]:
            out[-1]=(out[-1][0],max(out[-1][-1],b))
        else:
            out.append((a,b))
    return out
class Intersections:
    def __init__(self,s):
        self.r=merge(s)
        self.ends=[b for a,b in self.r]
    def size(self,a,b):
        ans=0;k=bisect.bisect_right(self.ends,a)
        while k<len(self.r) and self.r[k][0]<b:
            r,t=self.r[k]
            ans+=min(t,b)-max(a,r)
            k+=1
        assert 0<=ans<=b-a
        return ans

def one_arm(key,d,graphs,out):
    tag,a=key.values()
    f=probe.flags(a)
    # The segmented shell has an additional certificate for partially
    # resolved external data. Restrict the analysis to uncut frames.
    if f.get('CUT'):return
    q=tracefile(d)
    assert q['chip_swimlane_level']==3
    work=stages.decode(q,f)
    owners=q['metadata']['core_to_thread']
    shell={};prepare=defaultdict(list)
    all_starts=[]; by_graph=defaultdict(list)
    for s in q['scheduler_records']['streams']:
        t=s['scheduler_id']
        for r in s['records']:
            if r['kind']!='graph_prepare':continue
            begin=r['start_cycles'];end=r['end_cycles'];g=r['task_id']
            prepare[t].append((begin,end))
            by_graph[g].append((begin,end,t,r['tasks_processed']))
            all_starts.append(begin)
    exported=int(bool(all_starts))
    fallback=[]
    if not exported:
        # Only the three S and P are present in these traces. An absent
        # helper stream cannot be reconstructed from its cumulative ticks.
        assert f.get('PREP',0)>=3
        assert not prepare and not any(v in owners for v in (3,4))
        ev=(d/'events.log').read_text(errors='replace')
        fallback=probe.parse_lines(ev,'V3-prep')
        assert fallback and sum(v['tasks'] for v in fallback)==11080
        assert all(v['tid'] not in owners for v in fallback)
    if exported:assert sorted(by_graph)==list(range(6,46)), (a,sorted(by_graph))
    skeleton=graphs[frontier.schema(a,f,graphs,6)]['tasks']
    n=len(skeleton)
    all_preps=Intersections([r for rows in prepare.values() for r in rows])
    prep={t:Intersections(prepare[t]) for t in range(6)}
    board=physical.scheduler(q,None)
    outer=[board[c,j] for c,k,j,*_ in q['aicore_tasks'] if k<6]
    assert all(a<=b for a,b in outer) and outer
    pre_fin=max(t[1] for t in outer)
    origin=min(t[0] for t in outer)
    start=min(all_starts) if exported else origin
    # Use only graph-local data edges plus the FIN of all tasks of the
    # preceding shell. For graph 0 skip the external constraint, since
    # irrelevant outer producers need not be its true predecessors.
    first=min(w.posted for w in work.values())
    origin=min(origin,first,start)
    by_task=defaultdict(list)
    for w in work.values():by_task[w.g,w.t].append(w)
    prior=origin
    for g in range(6,46):
        z=by_graph[g];m=len(z)
        if exported:assert sum(r[3] for r in z)==n
        group=defaultdict(Counter)
        ends=[]
        touched=defaultdict(list)
        for item in skeleton:
            t=item['i']
            ready=max([prior]+[ends[j] for j in item['fanin']])
            records=by_task[g,t]
            assert len(records)==item['need']
            ends.append(max([ready]+[r.finished for r in records]))
            for r in records:
                if r.c>=24 or r.kind=='Mix':continue
                c=owners[r.c];kind='QKV' if r.kind in ('Q','K','V') else r.kind
                v=group[kind]
                assert kind in ('O','GU','Down','QKV')
                prev=board[r.c,r.j-1][1] if r.j>1 else origin
                v['n']+=1
                v['before']+=int(r.posted<prev)
                v['early']+=int(r.posted<ready)
                v['occupied']+=max(0,r.posted-prev)
                v['hidden']+=max(0,min(ready,r.posted)-prev)
                u=max(prev,ready)
                if u<r.posted:
                    v['windows']+=1
                    tail=r.posted-u
                    s=prep[c].size(u,r.posted)
                    v['open']+=tail
                    v['same']+=s
                    v['any']+=all_preps.size(u,r.posted)
                    v['covered']+=s>0
                    if s:
                        touched[c].append((u,r.posted))
        prior=max(ends)
        mx=by_task[g,8 if f.get('SPLIT') else 9]
        assert len(mx)==72
        loose=('occupied','hidden','open','same','any')
        gross=Counter()
        for name,x in sorted(group.items()):
            assert x['occupied']==x['hidden']+x['open'] and x['same']<=x['any']<=x['open']
            gross.update(x)
            fields={k:x[k] for k in ('n','windows','early','before','covered')}
            fields.update({k:x[k]/1200 for k in loose})
            if not exported:fields["any"]=""
            out['units'].append(dict(**key,layer=g-6,kind=name,**fields))
        assert gross['n']==375
        fin=max(r.finished for r in mx)
        post=min(r.posted for r in mx)
        row=dict(**key,layer=g-6,begin=(min(z)[0]-origin)/50 if exported else '',end=(max(v[1] for v in z)-origin)/50 if exported else '',
            mixpost=(post-origin)/50,mixfin=(fin-origin)/50,graphfin=(prior-origin)/50,
            slices=m,work=sum(v[1]-v[0] for v in z)/50,participants=len({v[2] for v in z}),
            overlap_cpu=sum(prep[c].size(b,e) for c,wins in touched.items() for b,e in merge(wins))/50,
            **{k:gross[k]/1200 for k in loose})
        if not exported:
            for k in ('slices','work','participants','begin','end','any'):row[k]=''
        shell[g]=row
        out['graphs'].append(row)
    # Overlap on the same core in adjacent windows cannot be double-charged
    # because post <= FIN. overlap_cpu instead uses a per-S union.
    qs=list(shell.values())
    lead=[t['mixpost']-t['end'] for t in qs] if exported else []
    agg={k:sum(t[k] for t in qs) for k in loose+('overlap_cpu',) if k!='any' or exported}
    if not exported:agg['any']=''
    out['summary'].append(dict(**key,exported=exported,source=frontier.schema(a,f,graphs,6)[0],
                to_outer=(pre_fin-origin)/50,to_first=(first-origin)/50,to_first_prep=(start-origin)/50 if exported else '',
                end_g0=qs[0]['end'],post_mix0=qs[0]['mixpost'],fin_mix0=qs[0]['mixfin'],
                to_fin=qs[0]['graphfin'],to_fin2=qs[1]['graphfin'],to_all=qs[-1]['graphfin'],
                lead0=lead[0] if lead else '',min_lead=min(lead) if lead else '',
                total_prep=sum(t['work'] for t in qs) if exported else sum(v['work'] for v in fallback)/50,end_prep=max(t['end'] for t in qs),
                finish_late=sum(t['end']>t['mixfin'] for t in qs) if exported else '',
                **agg,
                first2=sum(t['same'] for t in qs[:2]),after2=sum(t['same'] for t in qs[2:])))

def run(tags=None,preview=False):
    graphs=definition.load(preview)
    out=defaultdict(list)
    if not tags:
        tags=[j['tag'] for j in json.loads((ROOT/'logs/queue.json').read_bytes())
              if j['dev'] and j.get('status')=='completed (exit=0)' and ' V3 trace3 ' in j['lex']]
    for tag in tags:
        for _,a,d in ct.records(RAW,tag):
            if a[0] not in 'FZ':continue
            one_arm(dict(tag=tag,arm=a),d,graphs,out)
    assert 40*len(out['summary'])==len(out['graphs'])>0
    for k,r in out.items():write('prep_'+k,r)
    print('Classified',len(out['graphs']),'uncut frames')
if __name__=='__main__':run(sys.argv[1:] or None,len(sys.argv)>1)
