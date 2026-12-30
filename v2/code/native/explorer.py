"""Build a self-contained browser view of the paired native-control data."""
import json
from pathlib import Path
import sys
from summary import read

HERE=Path(__file__).resolve().parent


def build(src,dest):
    groups={}
    for r in read(src/'processes.csv'):
        key=r['family']
        arm=r['arm']
        entry=groups.setdefault(key,{}).setdefault(arm,[])
        entry.append({k:int(r[k]) if k in ('rep','order','hot') else round(float(r[k])*1000000,4)
                      for k in ('rep','order','hot','device_p50','device_p95','wall_p50','wall_p95','bind_p50','device_first','wall_first')})
    for key,arms in groups.items():
        n=len(next(iter(arms.values())))
        assert all([v['rep'] for v in vals]==list(range(1,n+1)) for vals in arms.values())
    payload=json.dumps(groups,ensure_ascii=False,separators=(',',':')).replace('<','\\u003c')
    src=(HERE/'compare.html.in').read_text(encoding='utf8')
    dest.write_text(src.replace('__PAIRED__',payload),encoding='utf8',newline='\n')
    print('Wrote',dest.name,len(groups),'families')


if __name__=='__main__':
    build(Path(sys.argv[1]),Path(sys.argv[2]))
