"""Small standard-library primitives shared by the reproducible V3 report."""
from pathlib import Path
import sys,os,json,lzma,hashlib,math,csv,re,statistics
from collections import Counter, defaultdict
from statistics import mean,median
ROOT=Path(__file__).resolve().parents[1]
sys.path.append(str(ROOT/'code'/'bench'))
import contract as ct
OUT=Path(os.environ.get('V3_TABLES',ROOT/'tables'))
V2=ROOT/'evidence'/'history'
RAW=Path(os.environ.get('V3_RAW',ROOT/'evidence'/'raw'))
def sha(data):return hashlib.sha256(data).hexdigest()
def put(p,s):
    p.parent.mkdir(parents=True,exist_ok=True)
    p.write_bytes(s.encode() if isinstance(s,str) else s)
def write(name,items,root=OUT):
    p=root/(name+'.csv')
    items=list(items)
    assert items,p
    p.parent.mkdir(parents=True,exist_ok=True)
    mode='x' if os.environ.get('V3_EXCLUSIVE_TABLES')=='1' else 'w'
    with p.open(mode,encoding='utf8',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(dict.fromkeys(k for r in items for k in r)),lineterminator='\n')
        w.writeheader()
        w.writerows(items)
def read(name,root=OUT):
    with (root/(name+'.csv')).open(encoding='utf8',newline='') as f:return list(csv.DictReader(f))
def groups(items,names):
    by=defaultdict(list)
    for row in items:by[tuple(row[n] for n in names)].append(row)
    return by
def quantile(values,p=.95):return sorted(values)[math.ceil(len(values)*p)-1]
def summarize(items,keys,fields=None,fn=mean):
    fields=fields or [k for k in items[0] if k not in keys]
    return [dict(zip(keys,idx),n_rows=len(rows),**{k:fn(r[k] for r in rows) for k in fields}) for idx,rows in groups(items,keys).items()]
def tracefile(path):
    p=path/'trace'/'chip_swimlane_records.json'
    if p.is_file():return json.loads(p.read_bytes())
    if os.environ.get('V3_COMPACT')=='1' and p.with_suffix('.json.z').is_file():
        import zlib
        return json.loads(zlib.decompress(p.with_suffix('.json.z').read_bytes()))
    return json.loads(lzma.decompress(p.with_suffix('.xz').read_bytes()))
def one(xs):
    a,=xs
    return a
def matrix(data,keys):
    x=groups(data,keys)
    return {k:one(v) for k,v in x.items()}
def stddev(data):
    return statistics.pstdev(data)
