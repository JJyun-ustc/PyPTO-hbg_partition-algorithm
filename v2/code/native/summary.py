"""Paired estimator for complete queue allocations. Standard library, no NPU."""
from collections import defaultdict, Counter
import csv
from itertools import permutations
import json
import math
from pathlib import Path
from statistics import median

HERE = Path(__file__).resolve().parent
MATRIX = json.loads((HERE/'matrix.json').read_text())
MAIN = ('O4','V4','C4','C6','F4','F6','D4','D6')
SPECS = {'m':(1234,3500), 's':(2027,2049), 'd':(7301,2113)}
METRICS = ('device','wall','bind','runner','image','prepare')


def write(path, rows):
    assert rows
    path.parent.mkdir(parents=True,exist_ok=True)
    with path.open('w',newline='',encoding='utf8') as file:
        table=csv.DictWriter(file,fieldnames=list(rows[0]),lineterminator='\n')
        table.writeheader()
        table.writerows(rows)


def read(path):
    with path.open(encoding='utf8',newline='') as f:
        return list(csv.DictReader(f))


def pct(x,y):
    return 100*(1-y/x)


def percentile(v,q):
    return sorted(v)[math.ceil(q*len(v))-1]


def sign_p(w,l):
    n=w+l
    if not n:return 1.0
    return min(1.,2*sum(math.comb(n,i) for i in range(min(w,l)+1))/2**n)


def verify_plan():
    all_tags=set()
    for family,rows in MATRIX.items():
        labels=set(rows[0]['order'])
        n=len(labels)
        for row in rows:
            assert row['tag'] not in all_tags
            all_tags.add(row['tag'])
            assert set(row['order'])==labels and len(row['order'])==n
            assert row['rounds']==(105 if family in ('main','upstream') else 65)
            assert row['shape']=={'short':'s','distinct':'d'}.get(family,'m')
        if family=='main':assert set(MAIN)==labels
        if family in ('short','distinct'):
            assert len(rows)==2 and rows[0]['order']==rows[1]['order'][::-1]
        else:
            assert len(rows)==n
            assert all(set(col)==labels for col in zip(*(r['order'] for r in rows)))
            adjacent=Counter(pair for row in rows for pair in zip(row['order'],row['order'][1:]))
            assert adjacent==Counter(permutations(labels,2))
    return all_tags


def compute(calls, partial=False):
    if not __debug__:raise ValueError('Run without -O')
    tags=verify_plan()
    groups=defaultdict(list)
    samples={}
    for row in calls:
        groups[(row['tag'],row['arm'])].append(row)
        assert row['tag'] in tags
    present={k[0] for k in groups}
    assert present and (partial or present==tags)
    processes,summary,pairs,contrasts=[],[],[],[]
    for family,plan in MATRIX.items():
        labels=list(dict.fromkeys(a for rec in plan for a in rec['order']))
        if family=='main':labels=list(MAIN)
        by_arm=defaultdict(list)
        by_pair=defaultdict(list)
        for i,block in enumerate(plan,1):
            tag=block['tag']
            if tag not in present:continue
            within={}
            fixture=set()
            for position,arm in enumerate(block['order'],1):
                rows=groups.pop((tag,arm))
                assert len(rows)==block['rounds'],(tag,arm,len(rows))
                series=defaultdict(list)
                for j,r in enumerate(rows,1):
                    assert r['family']==family and int(r['rep'])==i and int(r['order'])==position
                    assert int(r['inv'])==j and int(r['hot'])==int(j>5)
                    assert r['shape']==block['shape'] and (int(r['seed']),int(r['seq']))==SPECS[block['shape']]
                    fixture.add(r['fixture'])
                    assert samples.setdefault(r['shape'],r['fixture'])==r['fixture']
                    assert int(r['hz'])==50000000 and int(r['cycles'])>0
                    assert abs(int(r['device_ns'])-int(r['cycles'])*20)<=1
                    assert int(r['wall_ns'])>=int(r['device_ns'])>0
                    for m in METRICS:
                        ns=int(r[m+'_ns'])
                        assert ns>=0
                        series[m].append(ns/1e6)
                rec=dict(family=family,tag=tag,rep=i,order=position,arm=arm,n=len(rows),hot=len(rows)-5)
                for m,v in series.items():
                    rec[m+'_p50']=median(v[5:])
                    rec[m+'_p95']=percentile(v[5:],.95)
                    rec[m+'_first']=v[0]
                rec['device_tps']=16000/rec['device_p50']
                rec['wall_tps']=16000/rec['wall_p50']
                processes.append(rec)
                by_arm[arm].append(rec)
                within[arm]=rec
            assert len(fixture)==1
            for a,b in permutations(labels,2):
                pair=dict(family=family,tag=tag,rep=i,base=a,candidate=b)
                for metric in ('device_p50','device_p95','wall_p50','wall_p95','bind_p50','device_first','wall_first'):
                    u=within[a][metric]
                    v=within[b][metric]
                    pair[metric+'_pct']=pct(u,v)
                    pair[metric+'_us']=(u-v)*1000
                pair['device_tps_gain_pct']=100*(within[b]['device_tps']/within[a]['device_tps']-1)
                by_pair[(a,b)].append(pair)
                pairs.append(pair)
        for arm,proc in by_arm.items():
            out=dict(family=family,arm=arm,n=len(proc),hot=sum(r['hot'] for r in proc))
            for m in METRICS:
                for suffix in ('_p50','_p95','_first'):
                    out[m+suffix]=median(t[m+suffix] for t in proc)
            out['device_tps']=16000/out['device_p50']
            out['wall_tps']=16000/out['wall_p50']
            summary.append(out)
        for (a,b),reps in by_pair.items():
            out=dict(family=family,base=a,candidate=b,n=len(reps))
            for m in ('device_p50','device_p95','wall_p50','wall_p95','bind_p50','device_first','wall_first'):
                gains=[r[m+'_pct'] for r in reps]
                wins=sum(x>0 for x in gains)
                losses=sum(x<0 for x in gains)
                out[m+'_pct']=median(gains)
                out[m+'_us']=median(r[m+'_us'] for r in reps)
                out[m+'_wins']=wins
                out[m+'_losses']=losses
                out[m+'_min_pct']=min(gains)
                out[m+'_max_pct']=max(gains)
                if m=='device_p50':
                    out['sign_p_two_sided']=sign_p(wins,losses)
                    leave=[median(gains[:j]+gains[j+1:]) for j in range(len(gains))] if len(gains)>1 else gains
                    out['leave_one_min_pct']=min(leave)
                    out['leave_one_max_pct']=max(leave)
            out['device_tps_gain_pct']=median(t['device_tps_gain_pct'] for t in reps)
            contrasts.append(out)
    assert not groups
    return dict(processes=processes,summary=summary,pairs=pairs,contrasts=contrasts)


def verify(directory):
    values=read(directory/'calls.csv')
    tables=compute(values)
    for name,rows in tables.items():
        disk=read(directory/(name+'.csv'))
        assert len(disk)==len(rows)
        for rec,expected in zip(disk,rows):
            assert rec.keys()==expected.keys()
            for k,v in expected.items():
                if isinstance(v,float):
                    assert math.isclose(float(rec[k]),v,abs_tol=1e-9,rel_tol=1e-10),(name,k,rec[k],v)
                else:
                    assert str(v)==rec[k],(name,k,rec[k],v)
    print('PASS',len(verify_plan()),'allocations',len(tables['processes']),'processes',
          len(values),'calls',len(tables['pairs']),'ordered paired comparisons')
    return tables


if __name__=='__main__':
    import sys
    verify(Path(sys.argv[1]))
