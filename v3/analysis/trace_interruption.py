"""Retain the failed diagnostic, verify integrity, then exclude the whole prefix."""
from common import *
import shlex,tarfile
OLD,NEW='mgBp3','mgB2p3'
NOTE=ROOT/'review/iterations/incomplete_trace.json'
def collect():
    src=ROOT/'evidence/excluded'/OLD/'badmg'
    meta=json.loads(src.with_suffix('.json').read_bytes())
    archive=src.with_suffix('.tar.gz')
    assert sha(archive.read_bytes())==meta['sha256']
    seen=meta['files'].copy()
    traces=[]
    with tarfile.open(archive,'r:gz') as tar:
        for item in tar:
            assert item.isfile() and item.name.startswith(OLD+'/')
            data=tar.extractfile(item).read()
            assert [len(data),sha(data)]==seen.pop(item.name)
            if item.name==OLD+'/run.log':
                raw=data.decode(errors='replace')
                assert raw.rstrip().endswith('No space left on device') and 'FINISHED' not in raw
                start=re.findall(r'^START (\w+) ',raw,re.M)
                passed=re.findall(r'^PASS (\w+) trace3 1$',raw,re.M)
            if item.name.endswith('/chip_swimlane_records.json'):
                label=item.name.split('/')[1].split('_')[1]
                try:json.loads(data);ok=True
                except json.JSONDecodeError:ok=False
                traces.append(dict(arm=label,bytes=len(data),complete_json=ok,sha256=sha(data)))
    assert not seen
    return dict(tag=OLD,rerun=NEW,failure='No space left on device',started=start,
                passed=passed,export=meta['sha256'],records=traces)
def run():
    jobs=json.loads((ROOT/'logs/queue.json').read_bytes())
    select={r['tag']:i for i,r in enumerate(jobs)}
    i,j=select[OLD],select[NEW]
    old,new=jobs[i],jobs[j]
    assert old['status']=='completed (exit=1)' and new['status']=='completed (exit=0)'
    assert old['dev'] and new['dev'] and i<select['exbadmg']<j
    assert jobs[select['exbadmg']]['status']=='completed (exit=0)'
    assert old['lex'].count(OLD)==1 and old['lex'].replace(OLD,NEW)==new['lex']
    assert not any(u['dev'] for u in jobs[i+1:j])
    args=shlex.split(old['lex'])[-1].split()
    assert args[4:7]==['trace3','1','m'] and args[-1]=='$TASK_DEVICE'
    arms=args[7:-1]
    assert len(arms)==8 and len(set(arms))==8
    meta=json.loads(NOTE.read_bytes())
    if not (ROOT/'evidence/PUBLIC.json').exists():
        assert meta==collect() and meta['failure'] in old['tail']
    assert meta['tag']==OLD and meta['rerun']==NEW
    assert meta['passed']==arms[:5] and meta['started']==arms[:6]
    assert [r['arm'] for r in meta['records']]==arms[:6]
    assert [r['complete_json'] for r in meta['records']]==[True]*5+[False]
    assert [x for _,x,p in ct.records(RAW,NEW)]==arms
    assert not (RAW/OLD).exists()
    assert OLD not in {r['tag'] for r in read('run_receipts')}
    print('Excluded 5 completed traces and 1 truncated trace, repeated all 8')
if __name__=='__main__':run()
