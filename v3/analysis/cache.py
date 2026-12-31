"""Reconstruct phase-local, per-operation cache events and compulsory cold misses."""
from common import *
from grain import extract_calls
import probe
def inspect(tag,a,info,p,out):
    cfg=probe.flags(a)
    text=(p/'full.log').read_text(errors='replace')
    fields=ct.fields(text,'V3-cache')
    if not cfg.get('CACHE'):
        assert not fields,(tag,a)
        return
    assert fields,(tag,a)
    phases=groups(fields,['phase'])
    assert len(phases)==(3 if cfg['CUT']>=2 else 1),(tag,a,list(phases))
    z=['save','hit','miss','reject','moved','wait_ns','lookup_ns','copy_ns']
    bound=extract_calls(text,info) if info['mode']=='audit' else []
    for (phase,),events in sorted(phases.items()):
        linked=bool(cfg.get('PASS',0)&8)
        pattern=['hit']*info['n'] if linked else ['miss','save']+['hit']*(info['n']-1)
        assert [x['op'] for x in events]==pattern,(tag,a,phase,list(e['op'] for e in events[:3]))
        size=events[int(not linked)]['n']
        previous=dict.fromkeys(z,0)
        assert 0<size<=256*1024
        if linked:assert size==117620
        for i,e in enumerate(events):
            assert e['n']==(size if linked or i else 0)
            step=i+1 if linked else max(1,i)
            inc={k:e[k]-previous[k] for k in z}
            assert min(inc.values())>=0 and inc['moved']==e['n']
            assert [inc[k] for k in z[:4]]==[int(k==e['op']) for k in z[:4]]
            out['ops'].append(dict(tag=tag,arm=a,mode=info['mode'],phase=phase,step=step,op=e['op'],
                     bytes=e['n'],**inc,bind=bound[step-1]['bind'] if bound else ''))
            previous=e
def run(tags=None):
    out=defaultdict(list)
    if not tags:
        tags=[j['tag'] for j in json.loads((ROOT/'logs/queue.json').read_bytes()) if j.get('status')=='completed (exit=0)'
              and re.search(r' V3 (trace[123]|audit) ',j['lex'])]
    for tag in tags:
        for info,a,path in ct.records(RAW,tag):inspect(tag,a,info,path,out)
    for (tag,a,step),vs in groups(out['ops'],['tag','arm','step']).items():
        out['inv'].append(dict(tag=tag,arm=a,step=step,bind=vs[0]['bind'],n=len(vs),
            phases=len(set(v['phase'] for v in vs)),**{k:sum(v[k] for v in vs) for k in
            'hit miss reject save bytes wait_ns lookup_ns copy_ns'.split()}))
    for k,v in out.items():
        if v:write('cache_'+k,v)
    return out
if __name__=='__main__':print({k:len(v) for k,v in run(sys.argv[1:] or None).items()})
