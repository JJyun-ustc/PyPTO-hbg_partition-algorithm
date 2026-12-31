"""Stress smaller lookup keys with real normalized graph records.
This example set is fixed to the four-layout observations before round 2.
A structurally matching prefix never authorizes inter-program execution.
"""
from common import *
from itertools import combinations
from implementations import rebuild

def descs():
    result=[]
    for tag in ('mapB','mapD','mapR1'):
        path=RAW/tag/'definition_map.json'
        for r in json.loads(path.read_bytes()):
            key=f"{r['arm']}_{r['phase']}"
            prefix=rebuild(r)
            if not (ROOT/'evidence/PUBLIC.json').exists():
                b=(path.parent/(key+'_descriptor.bin')).read_bytes()
                k=(path.parent/(key+'_layout.bin')).read_bytes()
                assert b.startswith(prefix) and sha(b)==r['sha'] and sha(k)==r['boundary']
            d=dict(id=key,program=r['program'],phase=r['phase'],binding=r['boundary'],
                size=r['bytes'],nt=len(r['tasks']),edges=r['edges'],mem=r['space'],
                prefix=sha(prefix),prefix_length=len(prefix),image=r['sha'],label=r['arm'])
            result.append((d,r))
    assert len({d['id'] for d,r in result})==len(result)==27
    return result
def tenant(x):
    a=json.loads((ROOT/'code/v3/arms'/(x+'.json')).read_bytes())
    def fetch(end):
        k=one(v for v in a['overlays'] if v.endswith(end))
        q=a['overlays'][k]
        b=(ROOT/'code/v3/revisions'/q['revision']/k).read_bytes()
        assert sha(b)==q['sha256']
        return b.decode()
    assert a['flags']['CACHE']==1
    archive=fetch('/v3_archive.h')
    for needle in ('args.v3_archive!=this','graph_boundary_arrangement_matches','graph_boundary_tensor_matches',
                   'current_key','std::lock_guard','items_[i].start_offset!=t.start_offset'):
        assert needle in archive,(x,needle)
    s=fetch('/decode_fwd_layers.cpp')
    assert 'static hbg3::Archive intro(1),middle(2),last(3);' in s
    assert 'q.v3_archive=phase==Phase::Prefix?&intro:(phase==Phase::Body?&middle:&last);' in s
    return sha(s.encode())
def counterexamples(rx):
    rows=[];witness=[]
    cols='binding phase size nt edges mem prefix'.split()
    # Compare each unordered pair on every nested candidate key.
    masks=[['binding'],cols[:2],cols[:5],cols[:6],cols[:7],['program','phase','binding']]
    for keys in masks:
        buckets=defaultdict(list)
        for d,r in rx:buckets[tuple(d[k] for k in keys)].append((d,r))
        aliases=distinct=0
        for group in buckets.values():
            for (x,a),(y,b) in combinations(group,2):
                aliases+=1
                if x['image']==y['image']:continue
                distinct+=1
                if len(keys)!=1:continue
                both=zip(a['tasks'],b['tasks'])
                differences=Counter(k for u,v in both for k in u if u[k]!=v[k])
                changed=sum(u!=v for u,v in zip(a['tasks'],b['tasks']))
                witness.append(dict(left=x['id'],right=y['id'],nt_delta=y['nt']-x['nt'],
                    edges_delta=y['edges']-x['edges'],flag_tasks=differences['flags'],
                    fanin_tasks=differences['fanin'],changed_positions=changed,
                    space_delta=y['mem']-x['mem'],size_delta=y['size']-x['size'],
                    same_prefix=int(x['prefix']==y['prefix']),same_program=int(x['program']==y['program'])))
        rows.append(dict(fields=' '.join(keys),records=len(rx),classes=len(buckets),matched=aliases,
               unequal=distinct,identical=aliases-distinct))
    assert rows[0]['unequal']==len(witness)>0 and rows[-1]['unequal']==0
    assert all(a['matched']>=b['matched'] and a['unequal']>=b['unequal'] for a,b in zip(rows[:4],rows[1:5]))
    return rows,witness

def witnesses(rx):
    index={x['id']:(x,a) for x,a in rx}
    out=[]
    for label in ('ZW1','ZWL','ZWC','ZWB'):
        for p in range(3):
            x,a=index['ZW2_'+str(p)];y,b=index[label+'_'+str(p)]
            assert x['binding']==y['binding'] and x['nt']==y['nt']
            targets=[]
            for u,v in zip(a['tasks'],b['tasks']):
                assert u['i']==v['i']
                if u==v:continue
                d={k for k in u if u[k]!=v[k]}
                assert d<={'fanin','flags'}
                id=u['i']
                targets.append(id)
                out.append(dict(phase=p,label=label,index=id,W2_flags=u['flags'],other_flags=v['flags'],
                    W2_from=' '.join(map(str,u['fanin'])),other_from=' '.join(map(str,v['fanin']))))
            if p==2 or label=='ZWC':
                assert x['image']==y['image'] and not targets
            if p==1:
                if label=='ZW1':assert targets==list(range(291,309)) and x['mem']==y['mem'] and x['size']==y['size']
                if label=='ZWL':assert targets==list(range(294,309)) and y['edges']==x['edges']+60
    return out

def layouts(rx):
    meta={q['id']:q for q,a in rx}
    seen=defaultdict(list)
    for r in read('host_geometry'):
        key=r['arm']+'_'+r['number']
        if key not in meta:continue
        q=meta[key]
        assert r['program']==q['program'] and r['img']==q['image'] and r['key']==q['binding']
        seen[(r['program'],r['number'],r['key'])].append(r)
    results=[]
    for key,items in sorted(seen.items()):
        assert len(items)==4
        assert {(r['capacity'],r['external']) for r in items}=={(c,p) for c in ('256','16384') for p in ('0','1')}
        for l,r in combinations(items,2):
            assert l['arm']==r['arm'] and l['img']==r['img']
            results.append(dict(arm=l['arm'],phase=l['number'],trial=l['test'],other=r['test'],
                key=l['key'],definition=l['img'],change_address=int(l['external']!=r['external']),
                change_capacity=int(l['capacity']!=r['capacity'])))
    assert len(results)==6*len(rx)
    return results

def run():
    rx=descs()
    write('identity_layouts',layouts(rx))
    rows,neg=counterexamples(rx)
    witnesses0=witnesses(rx)
    for k in ('ZW2','ZWC','ZWL','ZW1','ZWB'):tenant(k)
    write('identity_cases',[d for d,_ in rx])
    write('identity_keys',rows)
    write('identity_unequal',neg)
    write('identity_w2',witnesses0)
    print('Normalized image identities',len(rx),'examples',len(neg),'different task positions',len(witnesses0))
if __name__=='__main__':run()
