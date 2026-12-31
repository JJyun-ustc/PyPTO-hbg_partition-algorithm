"""Integrity and error summaries for the 51 settings approved for planned comparisons.
One guard round is distinct from one time trial. Layer summaries split, never
multiply, the tensor-wise guard checks.
"""
from common import *
ORDER=ROOT/'analysis'/'orders.json'
from checks import SIZES,SHAPES
from profile_layers import D,N
def collect(table=OUT,layers=OUT,guard_only=False):
    plans=[x for x in json.loads(ORDER.read_bytes()) if x['n']>=65]
    labels={a for q in plans for a in q['arms']}
    assert len(labels)==51
    guards=matrix(read('guard_arm',table),['arm'])
    raw=[r for r in read('bf16_entries',table) if r['mode']=='guard' and r['arm'] in labels]
    kv=[r for r in read('layer_audit',layers) if r['arm'] in labels]
    cols=['tag','arm','step','shape','tensor','against']
    buckets=groups(kv,cols)
    core=matrix(raw,cols)
    assert set(buckets)=={k for k in core if k[4]!='out'}
    assert len(raw)==3366 and len(kv)==89760
    assert sum(int(r['size']) for r in raw)==1562542080
    for k,g in buckets.items():
        r=core[k]
        assert [int(t['layer']) for t in g]==list(range(1,D+1)) and N*D==int(r['size'])
        assert sum(int(t['equal']) for t in g)==int(r['equal'])
        assert abs(max(float(t['ratio']) for t in g)-float(r['ratio']))<5.2e-11
    repeats=groups(read('repeat_bits',table),['arm'])
    out=[];by=groups(raw,['arm'])
    for a in sorted(labels):
        x=guards[a,];rows=by[a,]
        ys=repeats[a,]
        assert len(ys)==15 and all(int(s['above'])==0 for s in ys)
        assert len(rows)==66 and len({(r['shape'],r['step']) for r in rows})==11
        assert {r['shape'] for r in rows}==set(SHAPES)
        assert len({(r['shape'],r['step'],r['tensor'],r['against']) for r in rows})==66
        z=dict(arm=a,configuration=x['build'],guard_calls=11,comparisons=len(rows),buffers_with_bit_changes=sum(
            int(s['changed'])>0 for s in ys),elements_changed=sum(int(s['changed']) for s in ys),
            elements_repeated=sum(int(s['size']) for s in ys),repeat_ratio=x['repeat_ratio'])
        for who in ('torch','C4'):
            samples=[r for r in rows if r['against']==who]
            assert len(samples)==33 and max(float(y['ratio']) for y in samples)==float(x[who+'_max_ratio'])<=1
            top=max(samples,key=lambda t:float(t['ratio']))
            for f in ('ratio','tensor','shape','step','arg'):z[who+'_'+f]=top[f]
            z[who+'_max']=max(float(y['mx'])for y in samples)
            z[who+'_layer']=int(top['arg'])//N+1 if top['tensor']!='out' else ''
        out.append(z)
    write('checkpoint_guard',out)
    print('Five inputs and two reference targets',len(out),'settings',len(raw),'checks',len(kv),'slices')
    if guard_only:return
    from early_close import FULL
    instances=matrix(read('entry_instances'),['tag','arm'])
    groups_by_key=groups(read('all_checks'),['tag','label'])
    required={(r['tag'],a) for s in plans if s['id'] in FULL for r in s['rows'] for a in s['arms']}
    assert len(instances)==len(required)==380 and set(instances)==required
    report=[]
    for (tag,arm),meta in instances.items():
        rows=groups_by_key[tag,arm]
        assert Counter((t['against'],t['tensor'])for t in rows)==Counter((a,b)for a in ('CHECK','DIRECT') for b in SIZES)
        assert all(t['mode']=='verify' and t['shape']==meta['shape'] and t['step']==meta['calls'] for t in rows)
        assert all(int(t['size'])==SIZES[t['tensor']] for t in rows)
        report.extend((meta['batch'],r)for r in rows)
    summary=[]
    for batch in [s['id']for s in plans]:
        data=[r for k,r in report if k==batch]
        for (target,tensor),xs in groups(data,['against','tensor']).items():
            v=max(xs,key=lambda q:float(q['mx']))
            summary.append(dict(batch=batch,target=target,tensor=tensor,processes=len(xs),
                elements=len(xs)*SIZES[tensor],maximum=float(v['mx']),worst=v['tag'],arm=v['arm'],
                max_mae=max(float(q['mae'])for q in xs)))
    assert len(report)==380*6 and len(summary)==len(FULL)*6
    write('checkpoint_scored',summary)
    print('Final-state checks in the long sessions',len(report),'over',len(FULL),'completed groups')
if __name__=='__main__':collect()
