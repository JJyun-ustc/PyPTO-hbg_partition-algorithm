"""Timestamp-only host companion. No warm calls or preparation are counted as a cold miss."""
from common import *
from grain import extract_calls
import probe
sequence=('sample validate args reserve wire enter_orch mirror header scratch orchestrator sm_handle '
          'graph_state record record_join finish definitions staging frame publish rebase_graph shape unbind '
          'park resume static_arena leases run_staging image_copy image_compact prerequisites handoff').split()
def observe(tag,arm,path,info,out):
    text=(path/'full.log').read_text(errors='replace')
    fields=ct.fields(text,'V3-binding')
    count=info['n']
    seq=groups(fields,['id'])
    assert sorted(seq)==[(i,) for i in range(1,count+1)],(tag,arm,len(seq))
    bind=extract_calls(text,info)
    for (num,),rs in sorted(seq.items()):
        assert [x['stage'] for x in rs]==sequence and [x['slot'] for x in rs]==list(range(1,len(rs)+1))
        key=dict(tag=tag,arm=arm,step=num,phase='cold' if num==1 else 'hot')
        gross=bind[num-1]['bind']
        total=sum(r['ns'] for r in rs)
        assert total<=round(gross*1000)
        sample=rs[0]['ns']/1000
        row=dict(**key,bind_us=gross,before_print_us=total/1000,rest_us=(round(gross*1000)-total)/1000,
               cpu_us=sum(r['cpu'] for r in rs)/1000,faults=sum(r['pages'] for r in rs),
               voluntary=sum(r['wait'] for r in rs),preempt=sum(r['preempt'] for r in rs))
        for x in rs:
            assert min(x[k] for k in ('ns','cpu','wait','preempt','pages','bytes'))>=0
            out['phase'].append(dict(**key,stage=x['stage'],wall=x['ns']/1000,cpu=x['cpu']/1000,
                      faults=x['pages'],vol=x['wait'],preempt=x['preempt'],bytes=x['bytes']))
            row[x['stage']]=x['ns']/1000
        receipts={x['stage']:x['bytes'] for x in rs}
        assert receipts['image_copy']+receipts['image_compact']==receipts['run_staging']
        assert receipts['staging']==receipts['publish']
        out['bind'].append(row)
def calculate(tags=None):
    if tags is None:
        tags=[j['tag'] for j in json.loads((ROOT/'logs/queue.json').read_bytes()) if j.get('status')=='completed (exit=0)'
              and ' V3 audit ' in j['lex']]
    out=defaultdict(list)
    for tag in tags:
        for info,a,p in ct.records(RAW,tag):
            if probe.flags(a).get('DIAG')==3:observe(tag,a,p,info,out)
    if out['phase']:
        for v in out['phase']:v['study']='four_cell' if v['tag'].startswith('cold') else 'initial'
        for keys,items in groups(out['phase'],['study','arm','stage','phase']).items():
            o=dict(zip(('study','arm','stage','phase'),keys))
            for k in ('wall','cpu','faults','vol','preempt','bytes'):
                xs=[x[k] for x in items]
                o[k]=median(xs)
                o[k+'_max']=max(xs)
            out['detail'].append(dict(**o,n=len(items)))
    for k,v in out.items():
        if v:write('host_time_'+k,v)
    return out
if __name__=='__main__':print({k:len(v) for k,v in calculate(sys.argv[1:] or None).items()})
