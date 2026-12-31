"""Partition bind by its measured boundaries. Only intervals wholly or partly inside bind are charged."""
from common import *
from physical import union
def time_fields(text):
    spans=defaultdict(dict)
    for l in text.splitlines():
        if '[STRACE] ' not in l:continue
        m=ct.kvs(l.split('[STRACE] ')[1])
        name=m['name']
        if name not in ('chip.run.bind','chip.run') and not name.startswith('chip.run.bind.'):continue
        row=spans[m['inv']]
        assert name not in row,name
        row[name]=m
    return spans
def analyze(root=RAW):
    ledger=[];part=[];hds=[]
    for j in range(2):
        tag='v3cold'+str(j)
        for info,arm,p in ct.records(root,tag):
            _,_,_,data,_=ct.base_checks(info,arm,p)
            spans=time_fields(data)
            assert set(spans)==set(range(1,11))
            for i,r in sorted(spans.items()):
                x=r['chip.run.bind'];a=x['ts'];b=a+x['dur'];duration=b-a
                v=dict(tag=tag,arm=arm,i=i)
                segs=[];cost={}
                for name,ev in r.items():
                    if not name.startswith('chip.run.bind.'):continue
                    title=name.split('.')[-1]
                    y=ev['ts'];z=y+ev['dur']
                    valid=max(0,min(z,b)-max(y,a))
                    cost[title]=valid/1000
                    if valid:segs.append((max(y,a),min(z,b)))
                    part.append(dict(**v,phase=title,start_us=(y-a)/1000,duration_us=ev['dur']/1000,
                                     inside_us=valid/1000,outside_us=(ev['dur']-valid)/1000,
                                     recorder_cpu_us=ev.get('rec_cpu_ns',0)/1000,
                                     main_cpu_us=ev.get('cpu_ns',0)/1000,faults=ev.get('minflt',0)))
                assert union(segs)==sum(v-u for u,v in segs)
                orch=r['chip.run.bind.host_orch']
                pack=r['chip.run.bind.graph_pack']
                assert duration>=union(segs)
                residual=(duration-union(segs))/1000
                rec=dict(**v,bind=duration/1000,**cost,residual=residual,recorder=orch['rec_cpu_ns']/1000,
                         main=orch['cpu_ns']/1000,pages=orch['minflt'],defs=pack['defs'],packed=pack['bytes'],
                         submissions=pack['submissions'],outer=orch['tasks'],heap=orch['heap_used'])
                assert abs(rec['bind']-sum(cost.values())-residual)<1e-5
                ledger.append(rec)
    for i in range(4):
        tag='v3prof'+str(i)
        for info,arm,p in ct.records(root,tag):
            _,_,_,_,ev=ct.base_checks(info,arm,p)
            q=one(ct.fields(ev,'HDS-STAT'))
            assert q['threads']==int(arm[-1]) and q['dual']==(arm[-1]=='6')
            hds.append(dict(tag=tag,arm=arm,**q))
    write('baseline_HDS',hds)
    write('baseline_bind',ledger)
    write('baseline_fences',part)
    summary=[]
    for k in ['cold','hot']:
        for a in sorted({r['arm'] for r in ledger}):
            rows=[r for r in ledger if r['arm']==a and (r['i']==1 if k=='cold' else r['i']>5)]
            fields=list(dict.fromkeys(f for r in ledger for f in r if f not in ['tag','arm','i']))
            summary.append(dict(phase=k,arm=a,n=len(rows),**{f:mean(x.get(f,0) for x in rows) for f in fields}))
    write('baseline_bind_mean',summary)
    print('Full host phase audit',len(ledger),'invocations',len(part),'records,',len(hds),'HDS witnesses')
if __name__=='__main__':analyze()
