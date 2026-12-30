"""Clock-local accounting around MIX. Supplemental diagnostics, not a selection metric."""
from common import *
from lanes import owner

def collect_seams(tags):
    details=[]
    shells=[]
    for tag in tags:
        if not tag.startswith('l3'):continue
        for info,lab,p in source(tag):
            raw=json.loads(read(p/'trace/chip_swimlane_records.json'))
            assert raw['chip_swimlane_level']==3
            meta=dict(tag=tag,label=lab,build=info['version'] if lab[0]!='C' else 'C')
            team=int(lab[-1])-1
            posts={(c,j):(b,f) for c,j,b,f,e in raw['scheduler_tasks']['records']}
            emitted=defaultdict(list)
            ends=defaultdict(list)
            waves=defaultdict(list)
            for c,key,j,b,f,x,e in raw['aicore_tasks']:
                if key>>62!=1: continue
                g=(key>>32)&0x3fffffff
                t=key&0xffffffff
                s=owner(c,team)
                pub,fin=posts[c,j]
                ends[g,s].append(fin)
                if not t and g>6:
                    emitted[g,s].append(pub)
                    waves[g].append((s,c,b,f))
            for stream in raw['scheduler_records']['streams']:
                s=stream['scheduler_id']
                if s==team:continue
                per=defaultdict(dict)
                prep=[]
                for ev in stream['records']:
                    kind=ev['kind']
                    if kind=='graph_prepare':prep.append(ev['end_cycles'])
                    if not kind.startswith('drain'):continue
                    assert kind not in per[ev['loop_iter']]
                    per[ev['loop_iter']][kind]=(ev['start_cycles'],ev['end_cycles'])
                assert len(per)==40
                for g,it in enumerate(sorted(per),7):
                    se=per[it]
                    start,stop=se['drain']
                    b,f=se['drain_prepare']
                    a,z=se['drain_publish']
                    assert start<=b<=f<=a<=z<=stop
                    assert set(emitted[g,s])=={a} and len(emitted[g,s])==3*len(range(s,24,team))
                    own=max(ends[g-1,s])
                    assert own<=start
                    details.append(dict(**meta,thread=s,g=g,pre_agree=(b-start)/50,prep=(f-b)/50,
                        instr_gap=(a-f)/50,publish=(z-a)/50,post_wait=(stop-z)/50,own_before=(start-own)/50,
                        pre_issue=(a-start)/50,duration=(stop-start)/50,prepare_done=sum(v<=start for v in prep),
                        prepare_n=len(prep),prepare_inflight=int(bool(prep) and prep[-1]>start)))
            for g,xs in sorted(waves.items()):
                assert len(xs)==72
                lo=min(b for s,c,b,f in xs)
                hi=max(f for s,c,b,f in xs)
                for s in range(team):
                    batch=[w for w in xs if w[0]==s]
                    shells.append(dict(**meta,thread=s,g=g,
                        first=(min(x[2] for x in batch)-lo)/50,last=(max(x[2] for x in batch)-lo)/50,
                        intra=(max(x[2] for x in batch)-min(x[2] for x in batch))/50,
                        start_spread=(max(x[2] for x in xs)-lo)/50,
                        duration=(hi-lo)/50,max_body=max(f-b for _,c,b,f in xs)/50,
                        remainder=((hi-lo)-max(f-b for _,c,b,f in xs))/50,
                        final=int(max(x[3] for x in batch)==hi)))
    for key,data in [('drains',details),('mix',shells)]:
        write(key,data)
        cols=['tag','label','build']
        metrics=[k for k in data[0] if k not in cols+['thread','g']]
        for suffix,extra in [('',[]),('_s',['thread'])]:
            write(key+suffix+'_mean',summarise([r for r in data if r['g']!=46],cols+extra,metrics))

if __name__=='__main__':collect_seams(sys.argv[1:])
