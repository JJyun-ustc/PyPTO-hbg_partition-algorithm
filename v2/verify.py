"""Verify public sources, replays, and the measured calls without CANN or a card."""
from collections import Counter, defaultdict
from pathlib import Path
from statistics import median
import csv
import hashlib
import json
import math
import re
import subprocess
import sys
import tarfile

ROOT=Path(__file__).resolve().parent
CODE=ROOT/'code'
TABLE=ROOT/'evidence'/'tables'
NEW=ROOT/'evidence'/'native'
sys.path.insert(0,str(CODE/'native'))
import summary
from restore import META,restore


def csv_rows(path,delimiter=','):
    with path.open(encoding='utf8',newline='') as f:
        return list(csv.DictReader(f,delimiter=delimiter))


def rows(name):
    return csv_rows(TABLE/(name+'.csv'))


def eq(rec,k,x):
    value=float(rec[k])
    if not math.isclose(value,x,abs_tol=1e-8,rel_tol=1e-10):
        raise ValueError((rec.get('tag',rec.get('family')),k,value,x))


def digest(b):
    return hashlib.sha256(b).hexdigest()


def sources():
    for label in META:restore(label,True)
    manifest={r['label']:r for r in rows('source_integrity')}
    def apply(tree,layer):
        result=dict(tree)
        for p in sorted(layer.rglob('*')):
            if p.is_file() and '__pycache__' not in p.parts:
                assert not p.is_symlink()
                result[p.relative_to(layer).as_posix()]=digest(p.read_bytes())
        return result
    version=CODE/'versions'
    with tarfile.open(version/'base.tar.xz','r:xz') as tf:
        tree={item.name:digest(tf.extractfile(item).read()) for item in tf}
    assert len(tree)==732
    for label in ['V','F','C','D0','D1','D2']:
        if label in ('V','F','C'):
            tree=apply(tree,version/label)
            data=tree
        else:data=apply(tree,CODE/'variants'/label)
        text=''.join(data[k]+'  '+k+'\n' for k in sorted(data))
        if label=='V':assert digest(text.encode())==json.loads((version/'digests.json').read_text())['V']['digest']
        else:
            assert len(data)==int(manifest[label]['files'])
            assert digest(text.encode())==manifest[label]['source_manifest'],label
    def run(script,*args):
        return subprocess.run([sys.executable,'-B',str(ROOT/script),*args],cwd=ROOT,
                              stdout=subprocess.PIPE,check=True).stdout.decode('utf8')
    print(run('scripts/check_literature.py').strip())
    for mode,n,devices in [([],94,68),(['--native'],46,30)]:
        l=run('code/reproduce.py','--dry-run',*mode).splitlines()
        assert len(l)==n and sum('--device auto ' in s for s in l)==devices
        assert all(('--device auto ' in s)==('$TASK_DEVICE' in s) for s in l)
        print('Validated',n,'queue commands,',devices,'single-device allocations')


def v2():
    calls=rows('calls')
    index=defaultdict(list)
    for r in calls:index[r['tag'],r['label']].append(r)
    assert len(calls)==16800
    stats={}
    pooled=defaultdict(list)
    members=defaultdict(list)
    devs=defaultdict(set)
    proc=rows('processes')
    for p in proc:
        tag,label=p['tag'],p['label']
        data=index.pop((tag,label))
        tsv=ROOT/'evidence'/'measured'/tag/(p['order']+'_'+label+'.tsv')
        vals=csv_rows(tsv,'\t')
        n=int(p['n'])
        assert len(data)==len(vals)==n and int(p['warm'])==5 and int(p['kernels'])==37
        for j,(r,v) in enumerate(zip(data,vals),1):
            assert int(r['inv'])==int(v['inv'])==j and int(r['hot'])==int(j>5)
            assert all(p[k]==r[k] for k in ['family','label','order','seed','seq','queue_id'])
            devs[tag].add(r['dev'])
            assert int(r['hz'])==int(v['hz'])==50000000
            assert int(r['end'])-int(r['start'])==int(v['cycles'])
            assert abs(int(v['cycles'])*20-int(v['device_ns']))<=1
            for k in summary.METRICS:eq(r,k,int(v[k+'_ns'])/1e6)
        for k in summary.METRICS:
            hot=[int(v[k+'_ns'])/1e6 for v in vals[5:]]
            field='dev' if k=='device' else k
            eq(p,field+'_p50',median(hot))
            eq(p,field+'_p95',summary.percentile(hot,.95))
            eq(p,field+'_first',int(vals[0][k+'_ns'])/1e6)
            pooled[p['family'],label,field].extend(hot)
        eq(p,'tps',16000/float(p['dev_p50']))
        eq(p,'chip_tps',16000/float(p['wall_p50']))
        stats[tag,label]=p
        members[p['family'],label].append(p)
    assert not index and all(len(d)==1 for d in devs.values())
    for r in rows('groups'):
        fam,label=r['family'],r['label']
        group=members.pop((fam,label))
        assert len(group)==int(r['n_proc'])
        for field in ('dev','wall','bind','image','prepare'):
            for key in ('_p50','_p95','_first'):
                k=field+key
                eq(r,k,median(float(v[k]) for v in group))
            xs=pooled[fam,label,field]
            assert len(xs)==int(r['hot_samples'])
            eq(r,field+'_pooled_p95',summary.percentile(xs,.95))
        eq(r,'tps',16000/float(r['dev_p50']))
        eq(r,'wall_tps',16000/float(r['wall_p50']))
    assert not members
    contrasts=defaultdict(list)
    fields=['dev_p50','dev_p95','wall_p50','wall_p95','bind_p50']
    for r in rows('pairs'):
        a=stats[r['tag'],r['base']]
        b=stats[r['tag'],r['candidate']]
        assert a['family']==b['family']==r['family']
        for k in fields:
            x,y=float(a[k]),float(b[k])
            eq(r,k+'_pct',100*(1-y/x))
            eq(r,k+'_us',1000*(x-y))
        contrasts[r['family'],r['base'],r['candidate']].append(r)
    for r in rows('contrasts'):
        data=contrasts.pop((r['family'],r['base'],r['candidate']))
        assert len(data)==int(r['n'])==len({v['tag'] for v in data})
        for k in fields:
            xs=[float(v[k+'_pct']) for v in data]
            eq(r,k+'_pct',median(xs))
            eq(r,k+'_min',min(xs))
            eq(r,k+'_max',max(xs))
            eq(r,k+'_wins',sum(x>0 for x in xs))
            eq(r,k+'_losses',sum(x<0 for x in xs))
            eq(r,k+'_us',median(float(x[k+'_us']) for x in data))
    assert not contrasts
    print('PASS original V2',len(calls),'timing rows',len(proc),'processes')


def native():
    verified=set()
    for line in (NEW/'onsite.sha256').read_text(encoding='ascii').splitlines():
        want,filename=line.split('  ',1)
        assert Path(filename).name==filename and filename.endswith('.csv')
        assert digest((NEW/filename).read_bytes())==want,filename
        assert filename not in verified
        verified.add(filename)
    assert verified=={p.name for p in NEW.glob('*.csv')}-{'diagnostic_only.csv','jobs.csv'}
    jobs=summary.read(NEW/'jobs.csv')
    assert len(jobs)==len({j['tag'] for j in jobs})
    assert [j['tag'] for j in jobs if j['status']!='completed (exit=0)']==['obuildL','omvalid','ogL','onu1']
    for j in jobs:
        assert ('--device auto ' in j['command'])==('$TASK_DEVICE' in j['command'])==(j['queue']=='NPU')
    excluded=summary.read(NEW/'diagnostic_only.csv')
    assert len(excluded)==840 and all(r['tag']=='onu1' and r['eligible']=='0' for r in excluded)
    assert sum(not r['device_ns'] for r in excluded)==105
    tables=summary.verify(NEW)
    assert {r['tag'] for r in tables['processes']}.isdisjoint({'onu1'})
    assert sum(p['n'] for p in tables['processes'])==15520
    assert sum(p['hot'] for p in tables['processes'])==14720
    print('PASS',len(verified),'on-site digests,',len(jobs),'jobs and excluded group')
    receipts=summary.read(NEW/'receipts.csv')
    drivers=summary.read(NEW/'driver.csv')
    assert len(drivers)==len(receipts)
    assert {(r['tag'],r['arm'],r['mode']) for r in drivers}=={(r['tag'],r['arm'],r['mode']) for r in receipts}
    assert all(r['other_alarm']=='0' and int(r['logs'])>0 for r in drivers)
    gold={}
    timed={}
    roles=Counter()
    hashes={}
    for r in receipts:
        label,tag=r['arm'],r['tag']
        arm=(r['shape'],label)
        assert r['selected'] in ({'absent'} if label=='L5' else ({'0',label[-1]} if label in ('O4','S4','U4','R5') else {label[-1]}))
        assert r['selector']==('default' if label in ('O4','S4','U4','R5','L5') else 'explicit')
        assert r['upstream']==META.get(r['build'],[''])[0]
        ident=tuple(r[k] for k in ('fixture','artifact','host','aicpu','callable_sha','code_id','reference'))
        assert r['reference'].endswith('_O4/round_1')
        assert hashes.setdefault(r['build'],r['code_id'])==r['code_id']
        if r['mode']=='gold':
            assert arm not in gold
            gold[arm]=ident
            roles[tag,label]=int(r['n'])
        else:
            assert r['mode']=='verify' and gold[arm]==ident
            assert (tag,label) not in timed
            timed[tag,label]=r
    assert len(gold)==21 and len(timed)==len(tables['processes'])==160
    for proc in tables['processes']:
        r=timed.pop((proc['tag'],proc['arm']))
        assert int(r['n'])==proc['n'] and int(r['order'])==proc['order']
    assert not timed
    records=summary.read(NEW/'threads.csv')
    assert len(records)==47 and Counter((r['tag'],r['arm']) for r in records)==roles
    assert all(r['arm'][-1]==r['threads'] and int(r['cores'])==72 for r in records)
    code=defaultdict(dict)
    for r in summary.read(NEW/'kernels.csv'):
        code[r['build']][int(r['index'])]=(int(r['bytes']),r['fnv1a64'])
    for b,items in code.items():
        assert sorted(items)==list(range(37))
        assert digest(json.dumps(items,sort_keys=True).encode())==hashes[b]
        if b!='L':assert items==code['O']
    assert sum(code['L'][i]!=code['O'][i] for i in range(37))==10
    checks=summary.read(NEW/'accuracy.csv')
    detail=summary.read(NEW/'bf16.csv')
    assert len(checks)==621 and len(detail)==141
    assert all(r['torch_pass']==r['o4_pass']=='1' for r in checks)
    assert all(int(r['preserved'])==(0 if r['tensor']=='out' else 3606446080) for r in checks)
    assert sum(int(r['count']) for r in detail)==65454080
    assert sum(1-int(r['self_ref']) for r in detail)==132
    assert all(float(r['max_tolerance_fraction_'+k])<=1.0 for k in ['torch','o4'] for r in detail)
    print('PASS original vs upstream and V2, 47 gold runs, 621 tensor pairs, 37 kernels')


def manifest():
    index=ROOT/'PUBLIC.sha256'
    count=0
    for line in index.read_text(encoding='utf8').splitlines():
        expected,name=line.split('  ',1)
        p=ROOT/name
        assert p.resolve().is_relative_to(ROOT) and p.is_file() and not p.is_symlink()
        assert digest(p.read_bytes())==expected,name
        count+=1
    print('PASS',count,'public artifacts')


if __name__=='__main__':
    if not __debug__:raise RuntimeError('Please run without -O.')
    manifest()
    sources()
    v2()
    native()
