"""Preparation on 41 shells. AI CPU clock only. Count visible samples and
split by membership in actual MIX dispatch -> last observed FIN intervals.
First publish cannot be inferred from a graph_prepare completion event.
"""
from common import *
from prep_overlap import Intersections,merge
import probe,stages,physical,definition,frontier


def check_bounds(key,sequence,work,board,root,graphs,f,out):
    # Bounds use only start and end of a slice. No assumption on the
    # instruction at which a particular ready task is enqueued.
    previous=root
    a=key['arm']
    tally=defaultdict(Counter)
    for g in range(6,47):
        z=sorted(sequence[g])
        # A single in-flight token is requeued only after prepare returns.
        # Recording the RHS after the requeue can extend a measured interval.
        # Tied starts would make the order ambiguous and must be rejected.
        assert all(v[0]<w[0] for v,w in zip(z,z[1:]))
        cells=[(b,e) for b,e,s,n in z for _ in range(n)]
        tt=graphs[frontier.schema(a,f,graphs,g)]['tasks']
        assert len(cells)==len(tt)
        observed=defaultdict(list)
        for v in work[g]:observed[v.t].append(v)
        ends=[]
        for t in tt:
            i=t['i'];rs=observed[i]
            assert len(rs)==t['need']
            b,e=cells[i]
            gate=max([previous]+[ends[j] for j in t['fanin']])
            ends.append(max([gate]+[v.finished for v in rs]))
            for v in rs:
                assert v.posted>=b, (a,g,i,v.posted-b)
                prev=board[v.c,v.j-1][1] if v.j>1 else root
                anchor=max(gate,prev)
                k='QKV' if v.kind in 'QKV' else v.kind
                y=tally[g,k]
                y['n']+=1
                y['earlier']+=v.posted<=anchor
                y['early_mat']+=e<=anchor
                y['late']+=b>anchor
                y['unknown']+=b<=anchor<e
                d=max(0,v.posted-anchor)
                l=max(0,b-anchor)
                h=max(0,min(e,v.posted)-anchor)
                assert 0<=l<=h<=d
                y['gap']+=d;y['lo']+=l;y['hi']+=h
        previous=max(ends)
    assert sum(x['n'] for x in tally.values())==19200
    total=Counter()
    for (g,k),v in sorted(tally.items()):
        assert v['early_mat']+v['late']+v['unknown']==v['n']
        fields={k:t/50 if k in {'gap','lo','hi'} else t for k,t in v.items()}
        out['units'].append(dict(**key,g=g,kind=k,**fields))
        if k in ('O','QKV','GU','Down'):total.update(v)
    assert total['n']==15000
    out['deadlines'].append(dict(**key,**{k:t/1200 if k in {'gap','lo','hi'} else t for k,t in total.items()}))

def measure(tag,a,p,out,graphs):
    f=probe.flags(a)
    if f.get('CUT',0)<2:return
    key=dict(tag=tag,arm=a)
    q=tracefile(p)
    assert q['chip_swimlane_level']==3
    ws=stages.decode(q,f)
    owners=q['metadata']['core_to_thread']
    entries=defaultdict(list)
    by_worker=defaultdict(list)
    for s in q['scheduler_records']['streams']:
        t=s["scheduler_id"]
        for r in s["records"]:
            if r["kind"]!='graph_prepare':continue
            b,e,g,n=[r[k] for k in ('start_cycles','end_cycles','task_id','tasks_processed')]
            assert 6<=g<=46 and b<=e and n>=0
            entries[g].append((b,e,t,n))
            by_worker[t].append((b,e))
    if not entries:
        assert f['PREP']>=3
        data=(p/'events.log').read_text(errors='replace')
        markers=probe.parse_lines(data,'V3-prep')
        assert markers and sum(v['tasks'] for v in markers)==12348
        assert all(v['tid'] not in owners for v in markers)
        out['absent'].append(dict(**key,workers=len(markers),work=sum(v['work'] for v in markers)/50))
        return
    assert sorted(entries)==list(range(6,47))
    w=defaultdict(list)
    for v in ws.values():w[v.g].append(v)
    outer=physical.scheduler(q,None)
    starts=[outer[c,j][0] for c,k,j,*_ in q['aicore_tasks'] if k<6]
    origin=min(starts+[b for z in entries.values() for b,e,t,n in z]+[v.posted for v in ws.values()])
    maxg=max(v.finished for v in ws.values())
    def mix(g):
        m=[v for v in w[g] if v.kind=='Mix']
        assert len(m)==72
        return min(v.posted for v in m),max(v.finished for v in m)
    intervals=[mix(g) for g in range(7,47)]
    mx=Intersections(intervals)
    first,last=intervals[0]
    own={t:Intersections(r) for t,r in by_worker.items()}
    allwork=sum(e-b for r in by_worker.values() for b,e in r)
    assert sum(e-b for t in own.values() for b,e in t.r)==allwork
    assert max(e for z in entries.values() for b,e,t,n in z)<=maxg
    check_bounds(key,entries,w,outer,origin,graphs,f,out)
    rows=[]
    for g,z in sorted(entries.items()):
        n=sum(v[3] for v in z)
        assert n==(8 if g==6 else 289 if g==46 else 309)
        start=min(b for b,e,t,v in z)
        end=max(e for b,e,t,v in z)
        launch=min(v.posted for v in w[g])
        finish=max(v.finished for v in w[g])
        T=sum(e-b for b,e,t,v in z)
        pre=sum(max(0,min(e,first)-b) for b,e,t,v in z)
        during=sum(mx.size(b,e) for b,e,t,v in z)
        rest=T-pre-during
        assert rest>=0
        row=dict(**key,g=g,n=n,slices=len(z),nonempty=sum(v>0 for b,e,t,v in z),
            owners=len(set(t for b,e,t,v in z)),begin=(start-origin)/50,end=(end-origin)/50,
            launch=(launch-origin)/50,finish=(finish-origin)/50,lead=(launch-end)/50,
            before_fin=(finish-end)/50,work=T/50,before=pre/50,inside=during/50,other=rest/50)
        rows.append(row)
    out['shells']+=rows
    out['summary'].append(dict(**key,n=sum(v['n'] for v in rows),slices=sum(v['slices'] for v in rows),
         workers=len(own),largest=max(sum(b-a for a,b in r) for r in by_worker.values())/50,
         **{k:sum(v[k] for v in rows) for k in ('work','before','inside','other')},
         prefix_work=rows[0]['before']+rows[1]['before'],initial_lead=rows[0]['lead'],
         first_lead=rows[1]['lead'],late=sum(v['lead']<0 for v in rows),
         after_2=sum(v['lead']<0 for v in rows[2:]),
         later_min=min(v['lead'] for v in rows[2:]),
         shells=sum(v['begin']<=(first-origin)/50 for v in rows),
         begun=sum(v['begin']<=(last-origin)/50 for v in rows),
         completed=sum(v['end']<=(last-origin)/50 for v in rows),
         first=(first-origin)/50,fin=(last-origin)/50,end=max(v['end'] for v in rows),
         mix_union=sum(e-b for b,e in mx.r)/50,stop=(maxg-origin)/50))
def run(tags=None):
    graphs=definition.load(bool(tags))
    out=defaultdict(list)
    if not tags:
        tags=[j['tag'] for j in json.loads((ROOT/'logs/queue.json').read_bytes())
            if j['dev'] and j.get('status')=='completed (exit=0)' and ' V3 trace3 ' in j['lex']]
    for tag in tags:
        for _,a,p in ct.records(RAW,tag):measure(tag,a,p,out,graphs)
    assert len(out['summary'])*41==len(out['shells'])>0
    for k,v in out.items():write('cut_prep_'+k,v)
    print('Cut timing',len(out['summary']),'unobserved streams',len(out.get('absent',())))
if __name__=='__main__':run(sys.argv[1:] or None)
