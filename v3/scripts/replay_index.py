"""Maintainer command. Freeze successful TaskQueue recipes separate from raw evidence export."""
from pathlib import Path
import json,re,shlex,sys
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT))
import reproduce
from scripts.focused import official
def put(p,v):
    p.write_bytes((json.dumps(v,indent=2,ensure_ascii=False)+'\n').encode())
def write(tasks):
    seq=[];skip=[]
    for j in tasks:
        assert j['done'],j['tag']
        argv=shlex.split(j['lex'])
        name=j['tag']
        if j['status']!='completed (exit=0)' or not argv[-1].startswith('bash code/'):
            skip.append(dict(tag=name,kind='evidence' if j['status']=='completed (exit=0)' else 'failure'))
            continue
        item=dict(tag=name,npu=j['dev'],command=argv[-1],limit=int(argv[argv.index('--max-time')+1]))
        assert reproduce.submission(item)==argv,name
        seq.append(item)
    formal=official(seq,json.loads((ROOT/'analysis/orders.json').read_bytes()))
    for selector,jobs in [('formal',formal),('all',seq)]:
        jobs.append(dict(tag='replayReport',npu=False,limit=1800,
                         command='bash code/v3/score_replay.sh replayReport '+selector))
        for job in jobs:reproduce.submission(job)
    put(ROOT/'experiments.json',dict(replay=seq,confirmatory=formal,omitted=skip))
    put(ROOT/'frozen.json',reproduce.fingerprint())
if __name__=='__main__':write(json.loads((ROOT/'logs/queue.json').read_bytes()))
