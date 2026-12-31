"""Redact the host-only compile counters from V2. No process identifiers."""
from common import *
def collect(src):
    v=[]
    for info,arm,p in ct.records(src,'audit2'):
        if arm[0]=='C':continue
        file=p/'stderr.log'
        data=file.read_bytes()
        rows=ct.fields(data.decode('utf8',errors='replace'),'V2-compile')
        for r in sorted(rows,key=lambda x:x['phase']):
            v.append(dict(tag='audit2',arm=arm,log_sha256=sha(data),**r))
    write('compile_counters',v,V2)
def calc():
    totals=[]
    for (arm,),rows in groups(read('compile_counters',V2),['arm']).items():
        assert len(rows)==3 and {int(r['phase']) for r in rows}=={1,2,3}
        assert all(r['mode']==arm[0] and r['cached']=='1' for r in rows)
        totals.append(dict(arm=arm,**{'phase'+r['phase']+'_us':int(r['ns'])/1000 for r in rows},
            sum_build_us=sum(int(r['ns']) for r in rows)/1000,payload=sum(int(r['bytes']) for r in rows)))
    write('v2_compiler',totals)
if __name__=='__main__':
    if sys.argv[1:]:collect(Path(sys.argv[1]))
    calc()
