"""Shared parsers for V2 evidence. Python >=3.10. No implicit deduplication or data cleaning."""
from pathlib import Path
from collections import Counter, defaultdict
from statistics import median, mean
from itertools import groupby
import os,sys,math,json,csv,hashlib,re
BASE=Path(__file__).resolve().parents[1]
RAW=Path(os.environ.get('HBG_RAW',BASE/'evidence'/'raw')).resolve()
OUT=Path(os.environ.get('HBG_TABLES',BASE/'evidence'/'tables')).resolve()
sys.path.insert(0,str(BASE/'code'/'bench'))
from contract import (make,parse_model,plan,cert,records,validate_plan,verify_model,shape_width,
                      owner_domain,fields,kvs,base_checks,ROLES,audit_gold)
assert __debug__

def read(path):return path.read_text(encoding='utf-8',errors='replace')
def source(tag):return records(RAW,tag)
def write(name,items):
    assert items,name
    OUT.mkdir(parents=True,exist_ok=True)
    with (OUT/(name+'.csv')).open('w',encoding='utf-8',newline='') as f:
        keys=list(dict.fromkeys(k for row in items for k in row.keys()))
        w=csv.DictWriter(f,fieldnames=keys,lineterminator='\n')
        w.writeheader()
        w.writerows(items)
def rows(name):
    with (OUT/(name+'.csv')).open(encoding='utf-8',newline='') as f:
        return list(csv.DictReader(f))
def pctl(xs,q=.95):
    v=sorted(xs)
    return v[math.ceil(q*len(v))-1]
def summarise(data,keys,metrics,agg=mean):
    groups=defaultdict(list)
    for row in data:groups[tuple(row[k] for k in keys)].append(row)
    return [dict(dict(zip(keys,k)),count=len(g),**{c:agg(x[c] for x in g) for c in metrics}) for k,g in groups.items()]
def sha(path):
    h=hashlib.sha256()
    with path.open('rb') as f:
        for chunk in iter(lambda:f.read(2**20),b''):h.update(chunk)
    return h.hexdigest()
def spans(data):
    series=defaultdict(dict)
    names={'chip.run.runner_run.device_wall':'device','chip.run':'wall','chip.run.bind':'bind',
         'chip.run.prepare_execution':'prepare','chip.run.publish_image':'image','chip.run.runner_run':'runner'}
    for l in data.splitlines():
        if '[STRACE] ' not in l:continue
        d=kvs(l.split('[STRACE] ')[1])
        k=names.get(d.get('name',''))
        if k is None:continue
        i=d['inv']
        row=series[i]
        assert i>0 and k not in row and d['dur']>=0
        row[k]=d['dur']/1e6
        if k=='device':
            row.update(start=d['dev_start_cycle'],end=d['dev_end_cycle'],hz=d['dev_cnt_hz'],dev=d['dev_id'])
            assert row['hz']==50000000 and row['end']>row['start']
            assert abs(d['dur']-(row['end']-row['start'])*20)<=1
    assert series
    for row in series.values():
        assert all(v in row for v in ['device','wall','bind','prepare','image']),row
        assert row['wall']>=row['device']>0
    return dict(sorted(series.items()))
def tag_info(tag):
    return kvs(next(l for l in read(RAW/tag/'run.log').splitlines() if l.startswith('RUN tag=')))
def approved():
    hits={}
    for p in sorted(RAW.glob('*/qualified.json')):
        for rel,obj in json.loads(read(p)).items():
            if rel in hits:assert obj==hits[rel]
            hits[rel]=obj
    return hits

def sum_from_ticks(intervals,ticks_per_us):
    """Sum in the source clock's integer units. The CSV-facing values are lossless unit conversions here."""
    total=0
    for us in intervals:
        ticks=round(us*ticks_per_us)
        assert 0<=ticks<2**50 and ticks/ticks_per_us==us,(us,ticks_per_us)
        total+=ticks
    return total/ticks_per_us
