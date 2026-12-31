"""Bind a decision note, the first rows, pinned sources and (after compilation) runtime receipts."""
from pathlib import Path
import hashlib,json,sys,re
from make import read_arm,WORK,HERE,sha
def source(label):
    return read_arm(label)['source_hash'] if label.startswith('Z') else None
def recipe(plan):
    heads=set()
    for spec in plan['designs']:
        assert spec['kind'] in ('screen','formal','ablate','robust','context','supplement')
        for row in spec['rows']:
            assert sorted(row['order'])==sorted(spec['arms'])
            assert row['tag'] not in heads
            heads.add(row['tag'])
        if spec['kind']=='screen':assert len(spec['rows'])==2
    return sorted(set('D2' if arm[0]=='D' else arm[:-1] for d in plan['designs'] for arm in d['arms']))
def contract(plan,tag):
    assert plan['job']==tag
    assert plan['stage'] in ('explore','evolve','formal','validation')
    assert plan['condition'].strip()
    assert plan['source']=={a:source(a) for a in recipe(plan)}
    assert type(plan['binary'])==bool
    if plan['stage'] in ('formal','validation'):assert plan['binary']
    return True
def collect(file):
    name=file.stem
    obj=json.loads(file.read_bytes())
    assert contract(obj,name)
    log=WORK/'logs'
    data={}
    if obj['binary']:
        for b in recipe(obj):
            stamped=(log/(b+'.sha')).read_bytes()
            art=(log/(b+'.artifact')).read_text().strip()
            digest=sha((WORK/(b+'.sha256')).read_bytes())
            if b.startswith('Z'):assert obj['source'][b]==digest
            assert re.fullmatch('[a-f0-9]{64}',art)
            data[b]=dict(manifest=digest,key=art,receipt=sha(stamped))
    folder=log/name
    folder.mkdir(exist_ok=False)
    entry=dict(tag=name,plan=sha(file.read_bytes()),binaries=data)
    (folder/'binding.json').write_text(json.dumps(entry,indent=2,sort_keys=True)+'\n')
    print('PRESPECIFIED',name,'groups',len(obj['designs']),'images',len(data),'digest',entry['plan'])
if __name__=='__main__':
    assert __debug__ and re.fullmatch('[A-Za-z0-9_]+',sys.argv[1])
    collect(HERE/'plans'/(sys.argv[1]+'.json'))
