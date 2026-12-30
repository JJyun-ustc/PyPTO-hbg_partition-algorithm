"""Account for long chip.run durations using only *host* clock differences.

The physical interval is kept separate. A host wait may overlap device execution.
No subtraction between host and device absolute timestamps.
"""
from common import *

def phases():
    invocations=defaultdict(dict)
    for r in rows('calls'):
        invocations[r['tag'],r['order'],r['label']][int(r['inv'])]=r
    per_call=[]
    per_proc=[]
    cols=['wall','bind','device','runner','outside','entry','between_records','record_to_first_return',
          'between_returns','exit','runner_minus_dev']
    for (tag,order,lab),series in invocations.items():
        vs=defaultdict(dict)
        data=read(RAW/tag/(order+'_'+lab)/'full.log')
        for line in data.splitlines():
            if '[STRACE] ' not in line:continue
            if not any(k in line for k in ('chip.run.proof.record ','chip.run.proof.consume ','chip.run.runner_run ')):continue
            x=kvs(line.split('[STRACE] ')[1])
            k=x['name'].split('.')[-1]
            if k=='runner_run':
                i=x['inv']
                assert 'runner' not in vs[i] and x['dur']>0
                vs[i]['runner']=x
            elif k in ('record','consume'):
                i=x['ep']
                key=k+str(x['role'])
                assert i==x['gen'] and i in series and key not in vs[i]
                vs[i][key]=x
        assert vs.keys()==series.keys()
        hot=[]
        for i,r in series.items():
            data=vs[i]
            start=data['runner']['ts']
            end=start+data['runner']['dur']
            assert int(data['runner']['dur'])==round(float(r['runner'])*1e6)
            for k in ('0','1'):
                a,b=data['record'+k],data['consume'+k]
                assert a['inv']==i and a['ts']<=b['ts'] and b['rc']==0
                assert all(a[v]==b[v] for v in ['ep','gen','role','disp','slot','e','f'])
            marks=[start,data['record0']['ts'],data['record1']['ts'],data['consume1']['ts'],data['consume0']['ts'],end]
            assert marks==sorted(marks),(tag,lab,i,marks)
            pieces=[(b-a)/1e6 for a,b in zip(marks,marks[1:])]
            assert abs(sum(pieces)-float(r['runner']))<1e-7
            fields={k:r[k] for k in ['family','tag','label','order','build','arm','inv','hot']}
            fields.update({k:float(r[k]) for k in cols[:4]})
            fields.update(outside=fields['wall']-fields['runner'],runner_minus_dev=fields['runner']-fields['device'])
            fields.update(dict(zip(cols[5:10],pieces)))
            per_call.append(fields)
            if int(fields['hot']):hot.append(fields)
        met={k:fields[k] for k in ['family','tag','label','order','build','arm']}
        met['n']=len(hot)
        for k in cols:
            dat=[r[k] for r in hot]
            met[k+'_p50']=median(dat)
            met[k+'_p95']=pctl(dat)
            met[k+'_max']=max(dat)
            met[k+'_mean']=mean(dat)
        per_proc.append(met)
    write('host_intervals',per_call)
    write('host_intervals_proc',per_proc)
    print('Same-clock partitions of runner_run',len(per_call),'per-invocation records in',len(per_proc),'processes')
if __name__=='__main__':phases()
