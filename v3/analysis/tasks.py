"""Report each queue allocation from task receipts and independently checked output folders."""
from common import *
import shlex
from grain import extract_calls
def census():
    jobs=json.loads((ROOT/'logs/queue.json').read_bytes())
    assert jobs and len(jobs)==len(set(j['tag'] for j in jobs))==len(set(j['id'] for j in jobs))
    receipts=matrix(read('run_receipts'),['tag','label'])
    errors=groups(read('all_checks'),['tag','label'])
    rows=[];statuses=[]
    next_ok={}
    guarded={}
    prior=''
    for slot,j in enumerate(jobs):
        name=j['tag'];words=shlex.split(j['lex'])
        assert j['done'] and j['diff']
        assert words[:2]==['task-submit','--device' if j['dev'] else '--no-device']
        assert not j['dev'] or words[2]=='auto'
        assert (words[-1].endswith(' $TASK_DEVICE'))==j['dev']
        assert '--max-time' in words
        good=j['status']=='completed (exit=0)'
        if j['dev']:
            assert prior<=j['submitted'],name
            prior=j['finished_check']
        tag=dict(index=slot+1,tag=name,task=j['id'],npu=int(j['dev']),submitted=j['submitted'],seen=j['finished_check'],
            command=j['lex'],diff=j['diff'],ptoas='queue default' if '--ptoas' not in words else words[words.index('--ptoas')+1],
            limit=int(words[words.index('--max-time')+1]),status=j['status'])
        path=RAW/name
        if not good:
            statuses.append(dict(**tag,reported='excluded failure',summary=j['tail'].strip()))
            continue
        if not j['dev']:
            statuses.append(dict(**tag,reported='host',summary=j['tail'].strip()))
            continue
        assert (path/'run.log').is_file(),name
        labels=[]
        for info,a,p in ct.records(RAW,name):
            labels.append(a)
            ref=receipts[name,a]
            mode=ref['mode'];b=ref['build']
            if mode in ('gold','guard'):next_ok[b,ref['arm'],ref['shape']]=name
            if mode=='guard':
                guarded[b,ref['arm'],ref['shape']]=ref
            if any(('bench/'+p+'.sh ') in j['lex'] for p in ('compete','confirmed')) and mode!='guard':
                assert ref['protocol']
                for shape in 'msdwe':
                    old=guarded[b,ref['arm'],shape]
                    assert all(old[x]==ref[x] for x in ('protocol','binary_receipt','callable_key'))
                    if shape==ref['shape']:assert old['fixture']==ref['fixture']
            g=next_ok[b,ref['arm'],ref['shape']]
            perf={}
            if mode=='verify':
                yy=extract_calls((p/'full.log').read_text(errors='replace'),info)
                assert len(yy)>5
                perf=dict(device_p50_us=median(x['device'] for x in yy[5:]),wall_p50_us=median(x['wall'] for x in yy[5:]),
                    cold_bind_us=yy[0]['bind'],all_calls_us=sum(x['wall'] for x in yy))
            err=errors[name,a]
            assert len(err)==int(ref['checkpoints'])*6
            rows.append(dict(task=j['id'],**ref,gate=g,**perf,checks=len(err),passed=len(err),
                       maxerr_torch=max(float(k['mx']) for k in err if k['against']=='CHECK'),
                       maxerr_C4=max(float(k['mx']) for k in err if k['against']=='DIRECT')))
        statuses.append(dict(**tag,reported='device',summary=f"{info['mode']} {info['shape']} {info['n']} "+' '.join(labels)))
    assert len(rows)==len(receipts)
    write('task_index',statuses)
    write('task_metrics',rows)
    print('Queue',len(jobs),'finished, success',sum(j['status']=='completed (exit=0)' for j in jobs),
        'NPU',sum(j['dev'] for j in jobs),'reported processes',len(rows))
if __name__=='__main__':census()
