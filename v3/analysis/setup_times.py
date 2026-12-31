"""Reconstruct the CPU build and the pre-run timings without touching ranked samples."""
from common import *
from setup_source import audited
import shlex
def build_records():
    rows={}
    for p in sorted(RAW.glob('*/*.artifact'),key=lambda p:(p.parent.name.casefold(),p.name.casefold())):
        assert p.stem not in rows
        log=p.parent/'build.log'
        s=log.read_text(errors='replace')
        t=[int(m)*60+float(sec) for m,sec in re.findall(r'^real[ \t]+(\d+)m(\d+(?:\.\d+)?)s$',s,re.M)]
        assert len(t)==2 and min(t)>0,(p,t)
        key=p.read_text().strip()
        assert re.fullmatch(r'[0-9a-f]{64}',key) and key in p.with_suffix('.sha').read_text()
        rows[p.stem]=dict(build=p.stem,tag=p.parent.name,package_s=round(t[0],6),prebuild_s=round(t[1],6),key=key)
    write('cpu_build_times',rows.values())
    return rows

def run(partial):
    receipt=audited()
    by=build_records()
    specs={r['tag']:(s['kind'],s['id'],r['order']) for s in json.loads((ROOT/'analysis/orders.json').read_bytes())
           for r in s['rows'] if s['n']>=65}
    rows=[];seen=set()
    for j in json.loads((ROOT/'logs/queue.json').read_bytes()):
        cmd=shlex.split(shlex.split(j['lex'])[-1])
        if cmd[:2]!=['bash','code/bench/confirmed.sh'] or j.get('status')!='completed (exit=0)':continue
        tag=j['tag']
        if partial and not (RAW/tag/'run.log').exists():continue
        kind,g,order=specs[tag]
        assert tag==cmd[2] and tag not in seen and cmd[4]=='verify' and int(cmd[5])>=65
        assert cmd[7:-1]==order
        seen.add(tag)
        arm_names=[]
        for info,arm,p in ct.records(RAW,tag):
            assert info['mode']=='verify' and info['version']=='V3' and info['n']==int(cmd[5])
            assert (p/'launcher.sha256').read_bytes()==receipt.encode()
            lines=(p/'stdout.log').read_text(errors='replace').splitlines()
            entries=[(i,l) for i,l in enumerate(lines) if l.startswith('SETUP ')]
            i,s=one(entries)
            assert re.fullmatch(r'SETUP \d+ \d+ \d+',s)
            assert any(l.startswith('DIRECT ') for l in lines[:i])
            assert any(l.startswith('[qwen] PASSED') for l in lines[:i])
            fixture,cache,upload=map(int,s.split()[1:])
            assert min(fixture,cache,upload)>0
            artifact=one(p.glob('*.artifact'))
            assert by[artifact.stem]['key']==artifact.read_text().strip()
            assert one(l for l in lines if l.startswith('verified prebuilt callable ')).split()[-1]==by[artifact.stem]['key'][:10]
            arm_names.append(arm)
            rows.append(dict(kind=kind,group=g,tag=tag,position=len(arm_names),shape=info['shape'],arm=arm,
                build=artifact.stem,fixture_ms=fixture/1e6,cache_only_ms=cache/1e6,materialize_upload_ms=upload/1e6,
                jit_count=0,launcher_receipt=sha(receipt.encode())))
        assert arm_names==order
    if not partial:
        balanced={r['tag'] for s in json.loads((ROOT/'analysis/scored_orders.json').read_bytes()) if s['n']>=65 for r in s['rows']}
        assert seen==balanced|{'crossdr0'} and len(rows)==388
    if rows:
        write('setup_samples',rows)
        keys=['group','shape','arm']
        items=[]
        for key,b in groups(rows,keys).items():
            entry=dict(zip(keys,key),n=len(b))
            for field in ['fixture_ms','cache_only_ms','materialize_upload_ms']:
                x=[r[field] for r in b]
                for agg in (min,median,max):entry[field+'_'+agg.__name__]=agg(x)
            items.append(entry)
        write('setup_times',items)
    print('CPU builds',len(by),'confirmatory setup receipts',len(rows))
if __name__=='__main__':run('--partial' in sys.argv)
