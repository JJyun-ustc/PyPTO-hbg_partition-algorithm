"""Bind each round to its written decisions, candidate definitions and screen rows."""
from common import *
sys.path.insert(0,str(ROOT/'code/v3'))
from make import read_arm
def run(partial=False):
    specs={d['id']:d for d in json.loads((ROOT/'analysis/orders.json').read_bytes())}
    out=[];seen=set();families=set()
    for n,path in enumerate(sorted((ROOT/'review/iterations').glob('round[1-3].json')),1):
        note=path.with_suffix('.md')
        assert note.exists()
        data=json.loads(path.read_bytes());assert data['round']==n
        assert data['columns']==['label','purpose','parent','flags']
        group=set();arms=set()
        for k,a,p,reason,*fac in data['groups']:
            assert k not in families
            families.add(k);group.add(k)
            arms.update(x[:-1] for x in a.split())
            if partial and k not in specs:continue
            v=specs[k]
            assert v['phase']==n and v['arms']==a.split() and v['note']==reason
            assert v['pairs']==[z.split() for z in p.split(',')]
            assert v['factors']==[z.split() for z in (fac[0] if fac else [])]
        key='pinR'+str(n)
        pin=ROOT/'code/v3/plans'/(key+'.json')
        if not partial or pin.is_file():
            q=json.loads(pin.read_bytes())
            assert sha(path.read_bytes()) in q['condition']
            assert {z['id'] for z in q['designs']}==group
        for name,why,parent,mask in data['variants']:
            assert name not in seen and name in arms
            seen.add(name)
            if partial and not (ROOT/'code/v3/arms'/(name+'.json')).exists():continue
            arm=read_arm(name)
            src=read_arm(parent)
            assert arm['intent']==why and arm['parent']==parent
            assert arm['flags']==dict(src['flags'],**mask)
            assert not arm['flags']['DIAG']
            modified=sorted(k for k in set(src['overlays'])|set(arm['overlays'])
                            if src['overlays'].get(k)!=arm['overlays'].get(k))
            assert arm['source_hash']!=src['source_hash']
            out.append(dict(iteration=n,label=name,source=arm['source_hash'],parent=parent,
               parent_source=src['source_hash'],changes=' '.join(k+'='+str(v) for k,v in mask.items()),
               modified=len(modified),plan=sha(path.read_bytes()),note=sha(note.read_bytes())))
    if not partial:
        assert families=={k for k,v in specs.items() if v['kind']=='screen' and v['phase']>0}
        write('iteration_lineage',out)
    print('Round checks',len(out),'arms',len(families),'subgroups')
if __name__=='__main__':run('--partial' in sys.argv)
