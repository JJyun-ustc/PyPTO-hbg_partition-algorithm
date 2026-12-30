"""Single-file, offline inspector of the aggregated and per-call receipts."""
from common import *

def render():
    procs={}
    for x in rows('processes'):
        arm=dict(tag=x['tag'],label=x['label'],order=int(x['order']),build=x['build'],warm=int(x['warm']),
                 p='measured/'+x['tag']+'/'+x['order']+'_'+x['label']+'.tsv',seq=int(x['seq']),seed=int(x['seed']),
                 d=[],w=[],b=[],r=[])
        procs.setdefault(x['family'],{}).setdefault(x['tag'],{})[x['label']]=arm
    for v in rows('calls'):
        x=procs[v['family']][v['tag']][v['label']]
        assert int(v['inv'])==len(x['d'])+1
        for k,vn in zip('dwbr',['device','wall','bind','runner']):
            x[k].append(round(float(v[vn])*1e6))
    for x in rows('processes'):
        obj=procs[x['family']][x['tag']][x['label']]
        assert len(obj['d'])==int(x['n'])
        for k,field in zip('dwbr',['dev','wall','bind','runner']):
            v=obj[k][obj['warm']:]
            assert abs(float(x[field+'_p50'])-median(v)/1e6)<1e-7
            assert abs(float(x[field+'_p95'])-pctl(v)/1e6)<1e-7
    measures='ii lb slack mix local gap bubble lead win_idle win_match win_none win_partial inter head tail down_last qkv_tail'.split()
    layers={}
    for z in rows('layers'):
        if not z['tag'].startswith('l1core'):continue
        y=layers.setdefault(z['tag'],{}).setdefault(z['label'],[])
        assert len(y)==int(z['layer'])
        y.append({k:round(float(z[k]),6) for k in measures})
    tests={}
    for row in rows('contrasts'):
        t=tests.setdefault(row['family'],[])
        t.append([row['base'],row['candidate']])
    decided=rows('selection')[-1]['keep']
    bundle=dict(runs=procs,layers=layers,tests=tests,final=decided)
    body=read(BASE/'scripts/inspector.html.in')
    raw=json.dumps(bundle,ensure_ascii=False,separators=(',',':')).replace('<','\\u003c')
    assert body.count('__BUNDLE__')==1
    out=BASE/'evidence/inspect.html'
    out.write_text(body.replace('__BUNDLE__',raw),encoding='utf-8',newline='\n')
    print('Offline inspector',out.stat().st_size,'bytes')
if __name__=='__main__':render()
