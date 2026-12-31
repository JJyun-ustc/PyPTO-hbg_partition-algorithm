"""Recover all variant source digests offline, including variants never selected.
Attest each computed Cube program and reproduce the event-graph negative controls.
"""
from common import *
from source_delta import restore
from pathlib import PurePosixPath
sys.path[:0]=[str(ROOT/'code/v3'),str(ROOT/'code/v3/tests')]
from make import SWITCHES,read_arm,HERE,PREFIX,header
from kernels import replacements,emit
from pipe_dag import test_arm
import shlex
def audit(partial=False):
    snapshots=restore()
    ref=snapshots['F']
    inventory={k:sha(b) for k,b in ref.items()}
    archive=ROOT/'code/v3'
    available={}
    for p in (archive/'revisions').rglob('*'):
        if not p.is_file() or '__pycache__' in p.parts:continue
        assert not p.is_symlink()
        available[p.relative_to(archive/'revisions').as_posix()]=sha(p.read_bytes())
    used=set()
    manifests=[];emitted=[];programs=[];contents=[]
    tasks=json.loads((ROOT/'logs/queue.json').read_bytes())
    proof={};deployed=set()
    for j in tasks:
        if j.get('status')!='completed (exit=0)':continue
        cmd=shlex.split(shlex.split(j['lex'])[-1])
        if cmd[:2]==['bash','code/v3/pipe_guard.sh']:
            file=RAW/j['tag']/'schedule.jsonl'
            if partial and not file.exists():continue
            rows=[json.loads(s) for s in file.read_text().splitlines()]
            assert len(rows)==len(cmd[3:])
            for label,block in zip(cmd[3:],rows):
                assert label not in proof and all(r['label']==label for r in block)
                proof[label]=block
        if cmd[0]=='bash' and cmd[1] in ('code/bench/compete.sh','code/bench/confirmed.sh'):
            for a in cmd[7:-1]:
                if not a.startswith('Z'):continue
                deployed.add(a[:-1])
                if read_arm(a[:-1])['flags']['PIPE'] and not partial:
                    assert a[:-1] in proof,(j['tag'],a)
    images={x['arm']:x for x in read('build_images')}
    for p in sorted((archive/'arms').glob('Z*.json')):
        label=p.stem
        d=read_arm(label)
        by=dict(inventory)
        flags=d['flags'];mapping=replacements(flags)
        assert set(mapping)<=set(d['overlays'])
        for name,change in d['overlays'].items():
            assert not PurePosixPath(name).is_absolute() and '..' not in PurePosixPath(name).parts
            item=change['revision']+'/'+name
            assert available[item]==change['sha256']
            by[name]=available[item]
            used.add(item)
            contents.append(dict(label=label,path=name,revision=change['revision'],original=inventory.get(name,''),digest=by[name]))
            if name in mapping:
                code=emit(ref[name].decode('utf8'),mapping[name],flags).encode('utf8')
                assert sha(code)==by[name]
                emitted.append(dict(label=label,kernel=mapping[name],bytes=len(code),digest=by[name]))
        conf=PREFIX+'v3_config.h'
        assert conf not in by
        by[conf]=sha(header(flags))
        manifest=''.join(by[k]+'  '+k+'\n' for k in sorted(by)).encode()
        digest=sha(manifest)
        assert digest==d['source_hash']
        if label in images:assert images[label]['source_list']==digest
        if not partial and label in deployed:assert label in images
        if flags['PIPE']:
            tests=test_arm(label,False)
            programs+=tests
            if label in proof:assert tests==proof[label]
        manifests.append(dict(label=label,parent=d.get('parent',''),intent=d['intent'],deployed=int(label in deployed),
            receipt=int(label in images),files=len(by),overlay=len(d['overlays']),manifest=digest,**flags))
    assert set(available)==used,(set(available)-used)
    if not partial:
        for k,v in [('variants',manifests),('variant_files',contents),('emit',emitted),('schedules',programs)]:
            if v:write(k,v)
    print(len(manifests),'source lists',len(used),'objects',len(emitted),'emitted kernels',len(programs),'event graphs')
if __name__=='__main__':audit('--partial' in sys.argv)
