"""Local setup from the sixth AI Core field. Do not fit or correct an absolute clock.
All simulated delays are clipped at the actual resource/dependency gate.
"""
from common import *
import probe,stages,frontier,definition,prep_replay
from source_delta import restore
from itertools import product
SCALE=50
KINDS=['Mix','O','GU','Down','QKV','vector']
def group(w):
    return 'QKV' if w.kind in ['Q','K','V'] else w.kind if w.kind in KINDS else 'vector'
def sources():
    a=restore()['F']
    path='src/a2a3/runtime/host_build_graph/aicore/aicore_executor.cpp'
    body=a[path]
    points=[b'uint64_t receive_time = get_sys_cnt_aicore();',
            b'if (read_dmb_high32() == task_id)',b'receive_time = get_sys_cnt_aicore();',
            b'chip_swimlane_aicore_reserve_task_record(',b'write_reg(RegId::COND, MAKE_ACK_VALUE(task_id));',
            b'uint64_t start_time = get_sys_cnt_aicore();',b'uint64_t end_time = chip_swimlane_enabled ? get_sys_cnt_aicore() : 0;']
    i=0
    for part in points:i=body.index(part,i)+len(part)
    h='src/common/platform/include/aicore/chip_swimlane_collector_aicore.h'
    host='src/common/platform/shared/host/chip_swimlane_collector.cpp'
    assert b'record->receive_to_start_cycles = static_cast<uint32_t>(start_time - receive_time)' in a[h]
    assert b'<< r.start_time << ", " << r.end_time << ", " << r.receive_to_start_cycles' in a[host]
    for f in (ROOT/'code/v3/arms').glob('Z*.json'):
        v=json.loads(f.read_bytes())
        assert not {path,h,host}.intersection(v['overlays']),f.name

def window(intervals):
    lower=max(a for a,b in intervals);upper=min(b for a,b in intervals)
    return upper-lower
def certify(keys,idx,delta,key,out,scope,expected,use_start=False):
    # One lower bound and one upper bound attain the intersection width.
    # Export only within-domain differences and worker/command identifiers.
    def origin(k):return idx[k].start-(0 if use_start else delta[k])
    a=max(keys,key=lambda k:(idx[k].posted-origin(k),k))
    b=min(keys,key=lambda k:(idx[k].finished-idx[k].end,k))
    lo=idx[a];hi=idx[b]
    cpu=hi.finished-lo.posted
    core=hi.end-origin(a)
    assert cpu-core==expected
    out['witness'].append(dict(**key,scope=scope,n=len(keys),
        lo_slot=lo.c,lo_command=lo.j,lo_graph=lo.g,lo_task=lo.t,lo_kind=lo.kind,
        hi_slot=hi.c,hi_command=hi.j,hi_graph=hi.g,hi_task=hi.t,hi_kind=hi.kind,
        cpu_delta_ticks=cpu,core_delta_ticks=core,width_ticks=cpu-core))

def offsets(q,idx,delta,key,out):
    if key['level']==1:return
    by=defaultdict(list)
    kinds=defaultdict(list)
    raw=[];base=[];ids=defaultdict(list)
    for k,w in idx.items():
        # AI CPU observation time minus AI Core time. Only interval widths
        # and per-command sums can be exported. No common zero is assumed.
        lo=w.posted-(w.start-delta[k])
        hi=w.finished-w.end
        assert hi-lo==(w.finished-w.posted)-(w.end-w.start)-delta[k]
        ids[w.c].append(k)
        if hi<lo:certify([k],idx,delta,key,out,'command',hi-lo)
        by[w.c].append((lo,hi));raw.append((lo,hi))
        base.append((w.posted-w.start,hi))
        kinds[group(w)].append(hi-lo)
    assert len(by)==72
    slots=[window(s) for s in by.values()]
    all_width=window(raw)
    worst=min(b-a for a,b in raw)
    assert all_width<=min(slots)<=worst and all_width<=window(base)
    certify(idx,idx,delta,key,out,'global_receive',all_width)
    certify(idx,idx,delta,key,out,'global_start',window(base),True)
    for slot,x in zip(by,slots):
        if x<0:certify(ids[slot],idx,delta,key,out,'slot',x)
    out['clocks'].append(dict(**key,commands=len(raw),start_width=window(base),receive_width=all_width,
        lack_ticks=max(0,-all_width),epsilon_ticks=max(0,-all_width)/2,
        slots_failed=sum(x<0 for x in slots),slot_width_min=min(slots),slot_width_mid=median(slots),
        commands_failed=sum(a>b for a,b in raw),command_width_min=worst))
    for name,v in sorted(kinds.items()):
        out['intervals'].append(dict(**key,group=name,n=len(v),neg=sum(x<0 for x in v),lo=min(v)/SCALE,
             p50=median(v)/SCALE,p95=quantile(v)/SCALE,hi=max(v)/SCALE,avg=mean(v)/SCALE))

def layout(seq,tt,before,delta,stats):
    parents=prep_replay.deps(tt)
    end=[before];owner=[0]*72;done=defaultdict(list);nodes=[]
    mixed=None
    for w in seq:
        dep=parents[w.t]
        assert all(len(done[k])==tt[k]['need'] for k in dep)
        ids={j for k in dep for j in done[k]}
        ids.add(owner[w.c])
        if w.kind=='Mix':
            if mixed is None:
                ids.update(owner)
                mixed=tuple(sorted(ids))
            assert ids.issubset(mixed)
            edges=mixed
        else:edges=tuple(sorted(ids))
        start=max(end[k] for k in edges)
        h=w.start-start
        s=delta[w.c,w.j]
        assert 0<=s<2**32 and h>=0
        local=min(h,s)
        left=h-local
        assert left==max(0,w.start-s-start)
        n=len(end);end.append(w.end)
        assert w.end>w.start and n==len(nodes)+1
        owner[w.c]=n;done[w.t].append(n)
        k=group(w)
        nodes.append((edges,w.end-w.start,left,local,s,k))
        stats[k].append((s,local,left,h))
    assert all(len(done[k])==t['need'] for k,t in enumerate(tt))
    return nodes
def replay(nodes):
    # Coordinate 0 is the original, 1 is service only, 2 is no setup,
    # 3 is only setup, 4..6 save 1/5/10 ticks of setup, 7..12 target one family.
    # Changing an individual gate does not bypass the all-slot MIX dependency.
    zero=(0,)*13
    times=[zero];at={k:i for i,k in enumerate(KINDS,7)}
    for edges,d,left,e,s,k in nodes:
        if len(edges)==1:b=times[edges[0]]
        else:b=tuple(map(max,zip(*(times[i] for i in edges))))
        v=d+e+left
        u=[v+x for x in b];u[1]-=left+e;u[2]-=e;u[3]-=left
        u[4]-=min(1,e);u[5]-=min(5,e);u[6]-=min(10,e)
        u[at[k]]-=e
        times.append(tuple(u))
    v=[max(col) for col in zip(*times)]
    ref,base,no_s,no_left=v[:4]
    assert base<=no_left<=ref and base<=no_s<=v[6]<=v[5]<=v[4]<=ref
    assert all(no_s<=n<=ref for n in v[7:])
    ans=dict(span=ref,order=base,full=ref-base,no_setup=ref-no_s,no_other=ref-no_left,
             setup_first=no_left-base,share_setup2=ref-no_s+no_left-base,share_other2=ref-no_left+no_s-base,
             step20=ref-v[4],step100=ref-v[5],step200=ref-v[6])
    assert ans['share_setup2']+ans['share_other2']==2*(ref-base)
    ans.update({'only_'+k:ref-n for k,n in zip(KINDS,v[7:])})
    return ans

def arm(tag,a,q,graphs,out):
    f=probe.flags(a);level=q['chip_swimlane_level']
    key=dict(tag=tag,arm=a,level=level)
    assert q['metadata']['clock_freq_hz']==SCALE*10**6
    idx=stages.decode(q,f)
    delta={(c,j):s for c,_,j,b,e,s,_ in q['aicore_tasks']}
    assert len(delta)==19208 and len(idx)==19200
    offsets(q,idx,delta,key,out)
    gg=defaultdict(list);per=defaultdict(list)
    for w in idx.values():
        gg[w.g].append(w);per[w.c].append(w)
    # A single physical worker cannot start receiving a new payload in the
    # instrumented local loop until its previous recorded compute interval ends.
    for v in per.values():
        v.sort(key=lambda u:u.start)
        for x,y in zip(v,v[1:]):
            assert x.end<=y.start-delta[y.c,y.j],(key,x,y)
    left=first=min(w.start for w in gg[6])
    whole=Counter();stats=defaultdict(list)
    for g,v in sorted(gg.items()):
        tt=graphs[frontier.schema(a,f,graphs,g)]['tasks']
        seq=sorted(v,key=lambda w:(w.start,w.c))
        assert left<=seq[0].start
        obj=layout(seq,tt,left,delta,stats)
        z=replay(obj);end=max(w.end for w in seq)
        assert z['span']==end-left
        left=end;whole.update(z)
        out['graphs'].append(dict(**key,g=g,**display(z)))
    assert whole['span']==left-first and sum(map(len,stats.values()))==len(idx)
    out['paths'].append(dict(**key,**display(whole)))
    for k,values in sorted(stats.items()):
        setup,touched,other,slack=zip(*values)
        assert sum(touched)+sum(other)==sum(slack)
        out['groups'].append(dict(**key,group=k,n=len(values),
            setup=sum(setup)/SCALE,exposed=sum(touched)/SCALE,other=sum(other)/SCALE,
            clipped=sum(x>y for x,y in zip(setup,touched)),
            min=min(setup)/SCALE,p50=median(setup)/SCALE,p95=quantile(setup)/SCALE,
            avg=mean(setup)/SCALE,hi=max(setup)/SCALE))
def display(z):
    return {k[:-1] if k.endswith('2') else k:v/(2*SCALE if k.endswith('2') else SCALE) for k,v in z.items()}

def tests():
    from random import Random
    rng=Random(247)
    for n in range(1,32):
        nodes=[];paths=[[(0,)*13]]
        for j in range(n):
            edges=tuple(rng.sample(range(j+1),rng.randint(1,min(3,j+1))))
            d=rng.randrange(1,14);h=rng.randrange(13);s=rng.randrange(17);k=rng.randrange(6)
            e=min(h,s);r=h-e
            nodes.append((edges,d,r,e,s,KINDS[k]))
            terms=[d+h,d,d+r,d+e]+[d+max(0,h-min(x,s)) for x in (1,5,10)]
            terms.extend(d+(r if i==k else h) for i in range(6))
            paths.append([tuple(x+y for x,y in zip(u,terms)) for a in edges for u in paths[a]])
        brute=[max(q) for q in zip(*(u for group in paths for u in group))]
        v=replay(nodes)
        assert brute[:4]==[v['span'],v['order'],v['span']-v['no_setup'],v['span']-v['no_other']]
        assert brute[4:]==[v['span']-v[k] for k in ['step20','step100','step200']+['only_'+w for w in KINDS]]
    assert window([(4,6),(1,3)])==-1 and window([(2,8),(4,6)])==2
def group_log(tag):
    from trace_batches import graphs
    out=defaultdict(list)
    for _,a,d in ct.records(RAW,tag):
        if a[0] in 'FZ':arm(tag,a,tracefile(d),graphs(),out)
    return out
def run(tags=None):
    tests();sources()
    if '--selftest' in sys.argv:return
    from trace_batches import collect
    if not tags:tags=[j['tag'] for j in json.loads((ROOT/'logs/queue.json').read_bytes())
                 if j.get('status')=='completed (exit=0)' and ' V3 trace' in j['lex']]
    out=collect(group_log,tags)
    if (OUT/'gap_summary.csv').is_file():
        targets=matrix(read('gap_summary'),['tag','arm'])
        for z in out['paths']:
            if (z['tag'],z['arm']) not in targets and len(sys.argv)>1:continue
            c=targets[z['tag'],z['arm']]
            for name in ['span','full','order']:assert abs(float(c[name])-z[name])<1e-6,(c,z)
        shells=matrix(read('gap_graphs'),['tag','arm','g'])
        for v in out['graphs']:
            k=v['tag'],v['arm']
            if k not in targets and len(sys.argv)>1:continue
            ref=shells[(*k,str(v['g']))]
            for name in ['span','full','order']:assert abs(float(ref[name])-v[name])<1.e-6,(v,ref)
        if len(sys.argv)==1:
            assert set(targets)=={(v['tag'],v['arm']) for v in out['paths']}
            assert len(shells)==len(out['graphs'])
    for k,v in out.items():write('local_setup_'+k,v)
    print('Per-core setup:',len(out['paths']),'traces',len(out['graphs']),'graphs',len(out['clocks']),'clock checks')
if __name__=='__main__':run(sys.argv[1:] or None)
