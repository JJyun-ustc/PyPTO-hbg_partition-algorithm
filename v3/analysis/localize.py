"""Predict per-reader misses from outer graph ranges. Cross-check independent runtime audit."""
from common import *
def run():
    threads=[];images=[]
    for info,arm,p in ct.records(RAW,'v3gm'):
        slot=p.name.split('_')[0]
        n=int(arm[-1])
        logs=sorted((RAW/'ascend'/'v3gm'/slot).glob('debug/device-*/*.log'))
        raw='\n'.join(x.read_text(errors='replace') for x in logs)
        counts=re.findall(r'host-orch boot complete \((\d+) tasks\)',raw)
        f=arm[0]=='F'
        total=47 if f else 48
        assert counts==[str(total)]*2,(arm,counts)
        outer=range(6,total-1)
        definitions={g:(0 if f else 1 if g==6 else 3 if g==46 else 2) for g in outer}
        log=(p/'full.log').read_text(errors='replace')
        events=(p/'events.log').read_text(errors='replace')
        profile=one((RAW/'v3prof0').glob('*_'+arm))
        trace=tracefile(profile)
        observed={(k>>32)&0x3fffffff for c,k,*_ in trace['aicore_tasks'] if k>>62==1}
        assert observed==set(outer)
        if f:
            meta={0:0}
        else:
            pieces=ct.fields(log,'Elastic-ir')
            meta={z['phase']:z['bytes'] for z in pieces}
            assert set(meta)=={1,2,3}
            for t in ct.fields(log,'Elastic-ir'):assert t['bytes']==meta[t['phase']]
        for i in range(n):
            a=total*i//n;b=total*(i+1)//n
            gs=[g for g in outer if a<=g<b]
            scans=[definitions[g] for g in gs]
            initial=[x for j,x in enumerate(scans) if not j or x!=scans[j-1]]
            threads.append(dict(arm=arm,idx=i,begin=a,end=b,n_graphs=len(gs),first=min(gs),last=max(gs),
                    cold_phases='-'.join(map(str,initial)) if not f else '',miss=len(initial) if not f else '',
                    reuse=len(scans)-len(initial) if not f else '',image_bytes=sum(meta[h] for h in initial) if not f else ''))
        if f:continue
        active=[r for r in threads if r['arm']==arm]
        audit=ct.fields(events,'Elastic-run')
        nb=sum(t['image_bytes'] for t in active)
        hits=sum(t['reuse'] for t in active)
        assert len(audit)==2 and all(t['graphs']==len(outer) and t['reuse']==hits and t['drained']==1 for t in audit)
        if arm[0]=='D':
            check=ct.fields(events,'V2-check')
            ext=ct.fields((profile/'events.log').read_text(errors='replace'),'V2-check')
            assert len(check)==2 and len(ext)==1 and ext[0]['probes']==0
            assert all(t['copied']==nb for t in check+ext)
        images.append(dict(arm=arm,outer=total,n=n,graphs=len(outer),reused=hits,binds=len(outer)-hits,
                pre=meta[1],steady=meta[2],tail=meta[3],program_bytes=nb,max_reader=max(t['image_bytes'] for t in active),
                last_reader=active[-1]['image_bytes'],audit_copy=nb if arm[0]=='D' else ''))
    write('reader_threads',threads)
    write('reader_images',images)
    print(len(threads),'disjoint outer slices')
if __name__=='__main__':run()
