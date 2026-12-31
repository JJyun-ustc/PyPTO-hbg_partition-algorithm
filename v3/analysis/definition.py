"""Parsed metadata of synthetic descriptors, cross-checked against independent builds."""
from common import *
import shlex
sys.path.insert(0,str(ROOT/'code/v3'))
from map_image import parse
def load(preview=False,persist=False):
    out={};meta=[]
    if preview:
        maps=[('local',ROOT/'tmp'/p) for p in ['definition_map.json','definition_mapD.json']]
    else:
        jobs=json.loads((ROOT/'logs/queue.json').read_bytes())
        maps=[(j['tag'],RAW/j['tag']/'definition_map.json') for j in jobs if j.get('status')=='completed (exit=0)'
            and shlex.split(shlex.split(j['lex'])[-1])[:2]==['bash','code/v3/map_image.sh']]
        refs=matrix([r for r in read('host_geometry') if r['test']=='0'],['tag','arm','number'])
    for tag,index in maps:
        for q in json.loads(index.read_bytes()):
            label=q['arm'];phase=q['phase']
            assert (label,phase) not in out
            if not preview:
                r=refs[q['src'],label,str(phase)]
                assert r['program']==q['program'] and r['img']==q['sha'] and r['key']==q['boundary']
                assert int(r['inner_edges'])==q['edges'] and int(r['inner_tasks'])==len(q['tasks'])
                assert int(r['inner_records'])==q['relative']+q['params']
                if not (ROOT/'evidence/PUBLIC.json').is_file():
                    data=[(index.parent/(f'{label}_{phase}_'+kind+'.bin')).read_bytes() for kind in ['descriptor','layout']]
                    decoded=json.loads(json.dumps(parse(*data)))
                    assert set(q)=={'arm','src','phase','program'}|set(decoded) and all(q[k]==v for k,v in decoded.items())
            out[label,phase]=q
            tt=q['tasks']
            assert all(t['i']==i and len(t['fanin'])==len(set(t['fanin'])) and
                       all(0<=u<i for u in t['fanin']) and t['mask'] in (0,1,2,7)
                       for i,t in enumerate(tt))
            assert sum(len(t['fanin']) for t in tt)==q['edges']
            assert not q['relative'] and not q['heap']
            degree=Counter(i for t in tt for i in t['fanin'])
            anc=[];removed=0
            for t in tt:
                strict=set().union(*(anc[u] for u in t['fanin']))
                removed+=len(strict.intersection(t['fanin']))
                anc.append(strict.union(t['fanin']))
            mx=[t for t in tt if t['mask']==7]
            assert len(mx)<=1 and all(t['blocks']==24 and t['need']==72 and t['ks']==[11,12,12] for t in mx)
            meta.append(dict(tag=tag,**{k:v for k,v in q.items() if k!='tasks'},tasks=len(tt),
                commands=sum(t['need'] for t in tt),mix=len(mx),sinks=len(tt)-len(degree),maxin=max(len(t['fanin']) for t in tt),
                maxout=max(degree.values()),transitive=removed,dummy=sum(t['mask']==0 for t in tt)))
    if persist:write('definition_index',meta)
    return out
if __name__=='__main__':print('Exact DAGs',len(load(persist=True)))
