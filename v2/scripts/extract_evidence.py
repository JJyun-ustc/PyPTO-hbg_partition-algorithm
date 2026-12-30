"""Project the six original instrumented spans to safe numeric columns."""
import csv
from pathlib import Path
import re
from collections import defaultdict
import sys

ROOT=Path(__file__).resolve().parents[1]
names=['chip.run.runner_run.device_wall','chip.run','chip.run.bind','chip.run.runner_run',
       'chip.run.publish_image','chip.run.prepare_execution']
short=['device','wall','bind','runner','image','prepare']
SCOPE=dict(zip(names,short))


def parse(data):
    records=defaultdict(dict)
    for line in data.splitlines():
        if '[STRACE] ' not in line:continue
        info=dict(re.findall(r'(\w+)=([^\s",\]]+)',line.split('[STRACE] ',1)[1]))
        kind=SCOPE.get(info.get('name'))
        if not kind:continue
        key=int(info['inv'])
        assert kind not in records[key]
        records[key][kind]=int(info['dur'])
        if kind=='device':
            record=records[key]
            record['hz']=int(info['dev_cnt_hz'])
            record['cycles']=int(info['dev_end_cycle'])-int(info['dev_start_cycle'])
            assert record['hz']==50000000 and abs(record['cycles']*20-record[kind])<=1
    assert records and sorted(records)==list(range(1,len(records)+1))
    for idx,r in sorted(records.items()):
        assert len(r)==8 and all(0<=r[k]<10**13 for k in r)
        yield [idx]+[r[k] for k in short+['cycles','hz']]


def export(logs,out,processes):
    total=0
    for p in processes:
        name=p['tag']+'/'+p['order']+'_'+p['label']
        assert re.fullmatch(r'[A-Za-z0-9_]+/[0-9]+_[A-Za-z0-9_]+',name)
        path=logs/name/'full.log'
        assert path.resolve().is_relative_to(logs.resolve())
        lines=list(parse(path.read_text(encoding='utf8',errors='replace')))
        assert len(lines)==int(p['n'])
        total+=len(lines)
        dest=out/(name+'.tsv')
        dest.parent.mkdir(parents=True,exist_ok=True)
        with dest.open('w',newline='',encoding='utf8') as f:
            w=csv.writer(f,delimiter='\t',lineterminator='\n')
            w.writerow(['inv']+[k+'_ns' for k in short]+['cycles','hz'])
            w.writerows(lines)
    print('Project timing records',total,'calls')


if __name__=='__main__':
    assert __debug__
    with Path(sys.argv[2]).open(encoding='utf8',newline='') as file:
        export(Path(sys.argv[1]),Path(sys.argv[3]),csv.DictReader(file))
