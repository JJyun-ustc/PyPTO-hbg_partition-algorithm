"""Paired sensitivity and per-invocation residuals. No wall/clock subtraction across calls."""
from collections import defaultdict
from itertools import permutations
from statistics import median
import sys
from pathlib import Path
from summary import read,write


def derive(directory):
    sensitivity=[]
    pairdata=read(directory/'pairs.csv')
    grouped=defaultdict(list)
    for row in pairdata:
        if row['family']=='main':
            grouped[row['base'],row['candidate']].append(row)
    for (base,candidate),allrows in grouped.items():
        for label,skip in [('all',set()),('no_concurrent_build',{'onm1','onm3'})]:
            selected=[r for r in allrows if r['tag'] not in skip]
            assert len(selected)==8-len(skip)
            result=dict(base=base,candidate=candidate,selection=label,n=len(selected))
            for m in ('device_p50','device_p95','wall_p50','wall_p95'):
                data=[float(r[m+'_pct']) for r in selected]
                result[m+'_pct']=median(data)
                result[m+'_wins']=sum(x>0 for x in data)
            sensitivity.append(result)
    write(directory/'sensitivity.csv',sensitivity)
    blocks=defaultdict(lambda:defaultdict(list))
    for row in read(directory/'calls.csv'):
        if not int(row['hot']):continue
        key=(row['family'],row['arm'],row['tag'])
        series=blocks[key]
        w=int(row['wall_ns'])
        d=int(row['device_ns'])
        r=int(row['runner_ns'])
        # Independent medians. These rows are not an additive waterfall.
        for k,v in [('wall_us',w),('device_us',d),('runner_us',r),('wall_minus_device_us',w-d),
                    ('runner_minus_device_us',r-d),('wall_minus_runner_us',w-r),
                    ('bind_us',int(row['bind_ns'])),('prepare_us',int(row['prepare_ns'])),
                    ('image_us',int(row['image_ns']))]:
            series[k].append(v/1000)
    results=[]
    groups=defaultdict(list)
    for (family,arm,tag),metrics in blocks.items():
        data={k:median(v) for k,v in metrics.items()}
        results.append(dict(family=family,arm=arm,tag=tag,hot=len(metrics['wall_us']),**data))
        groups[family,arm].append(data)
    write(directory/'budget.csv',results)
    summary=[]
    for (family,arm),rows in groups.items():
        summary.append(dict(family=family,arm=arm,blocks=len(rows),
                            **{k:median(v[k] for v in rows) for k in rows[0]}))
    write(directory/'budget_summary.csv',summary)
    print('Sensitivity and residuals',len(sensitivity),len(results),len(summary))


if __name__=='__main__':
    if not __debug__:raise ValueError('Run without -O')
    derive(Path(sys.argv[1]))
