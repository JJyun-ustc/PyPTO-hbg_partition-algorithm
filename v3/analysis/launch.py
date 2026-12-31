"""MIX starts in physical command order. Local clocks only, no FAI block identities inferred."""
from common import *
import stages,probe,mix_cohorts
def shape(y):
    xx=sum((x-35.5)**2 for x in range(72))
    center=mean(y)
    xy=sum((x-35.5)*(t-center) for x,t in enumerate(y))
    yy=sum((t-center)**2 for t in y)
    return dict(slope_ns=1000*xy/xx,linear=xy*xy/(xx*yy) if yy else 0)
def breakdown(tag,a,q,out,cohorts=None):
    level=q['chip_swimlane_level']
    key=dict(tag=tag,arm=a,level=level)
    # Decode command identity without assuming lane numbering equals blockIdx.
    xs=stages.decode(q,probe.flags(a))
    waves=defaultdict(dict)
    tails=defaultdict(list)
    for w in xs.values():
        if w.kind=='Mix':waves[w.layer][w.c]=w
        if w.kind in ('Q','K','V'):tails[w.layer].append(w)
    if cohorts is not None:mix_cohorts.evaluate(tag,a,q,waves,cohorts)
    bycore=defaultdict(list)
    for i in range(40):
        group=[waves[i][c] for c in range(72)]
        qend=max(x.end for x in tails[i])
        issue=min(x.start for x in group)
        stop=max(x.end for x in group)
        starts=[(w.start-issue)/50 for w in group]
        ends=[(w.end-issue)/50 for w in group]
        assert issue>=qend
        row=dict(**key,layer=i,**shape(starts),startQ=(issue-qend)/50,lastQ=(max(x.start for x in group)-qend)/50,
           duration=(stop-issue)/50,tailQ=(stop-qend)/50,skew=max(starts),q_end_gap=(stop-min(x.end for x in group))/50,
           cluster=max(ends)-min(ends),longest=max(w.duration() for w in group),
           first_vector=min(starts[24:]),last_vector=max(starts[24:]),first_cube=min(starts[:24]),
           last_cube=max(starts[:24]),finish_cube=max(ends[:24]),finish_vector=max(ends[24:]))
        gaps=[(b-a,n) for n,(a,b) in enumerate(zip(sorted(ends),sorted(ends)[1:]),1)]
        gap,at=max(gaps)
        row.update(contrast=gap,high_count=72-at,high_aic=sum(x>sorted(ends)[at-1] for x in ends[:24]))
        # Fixed cardinality contrast, sampled independently of the largest gap.
        # We see physical slots only. These are not logical Qwen block IDs.
        ordered=sorted(range(72),key=lambda c:(ends[c],c))
        hi=ordered[48:]
        lo=ordered[:48]
        cut=ends[hi[0]]-ends[lo[-1]]
        mids=median(ends[c] for c in hi)-median(ends[c] for c in lo)
        row.update(fixed_gap=cut,band_diff=mids,late_cubes=sum(c<24 for c in hi),
                   final_skew=max(ends)-mean(ends),wave_barrier=max(ends)-max(starts),
                   end24=max(ends[c] for c in hi)-min(ends[c] for c in hi),
                   end48=max(ends[c] for c in lo)-min(ends[c] for c in lo),
                   start24=mean(starts[c] for c in hi),start48=mean(starts[c] for c in lo))
        if level>=3:
            mux=q['metadata']['core_to_thread']
            assert len(mux)==72 and min(mux)==0
            late=Counter(mux[c] for c in hi)
            row.update(owner_k=len(late),owner_top=max(late.values()),
                       one_owner=int(len(late)==1 and cut>0),last_same=int(mux[ordered[-1]]==mux[ordered[48]]))
        if level>=2:
            prev=max(x.finished for x in tails[i])
            row['cpu_observe']=(max(x.finished for x in group)-prev)/50
            row['cpu_post_span']=(max(x.posted for x in group)-min(x.posted for x in group))/50
        out['wave'].append(row)
        for w,begin,end in zip(group,starts,ends):
            bycore[w.c].append((begin,end,w.duration(),int(end==max(ends)),int(begin==0)))
    for c,items in sorted(bycore.items()):
        start,end,dur,late,early=zip(*items)
        out['core'].append(dict(**key,core=c,start=median(start),end=median(end),service=median(dur),
                            first=sum(early),last=sum(late),p95start=quantile(start)))
def calculate(tags=None):
    if not tags:
        tags=[x['tag'] for x in json.loads((ROOT/'logs/queue.json').read_bytes()) if x.get('status')=='completed (exit=0)'
              and ' V3 trace' in x['lex']]
    out=defaultdict(list);cohorts=defaultdict(list)
    for tag in tags:
        for meta,a,path in ct.records(RAW,tag):
            if a[0] in 'FZ':breakdown(tag,a,tracefile(path),out,cohorts)
    for group,xs in groups(out['wave'],['tag','arm','level']).items():
        v=[x for x in xs if x['layer']>0]
        assert len(v)==39
        out['steady']+=summarize(v,['tag','arm','level'],[k for k in v[0] if k not in ['tag','arm','level','layer']])
    if cohorts:mix_cohorts.conclude(cohorts)
    for k,v in out.items():
        if v:write('launch_'+k,v)
    return out
if __name__=='__main__':
    print({k:len(v) for k,v in calculate(sys.argv[1:] or None).items()})
