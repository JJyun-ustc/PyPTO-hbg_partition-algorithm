"""A single local document, no web dependencies. Cumulative times stay in ns until display."""
from common import *
from figures import FIG
from series import ORDER
def render(path,partial=False):
    specs=json.loads(ORDER.read_bytes())
    pairs=groups(read('trial_pair'),['batch','base','candidate'])
    rows=matrix(read('trial_process_us'),['batch','tag','arm'])
    calls=groups(read('trial_calls_ns'),['batch','tag','arm'])
    fields='device wall bind1 wall1 device_p95 wall_p95 total'.split()
    expense=matrix(read('setup_exposure_process_ns'),['group','tag','arm']) if (OUT/'setup_exposure_process_ns.csv').exists() else {}
    windows=groups(read('span_prefix_ns'),['batch','tag','arm']) if (OUT/'span_prefix_ns.csv').exists() else {}
    if not partial:assert len(expense)==len(windows)==380
    assert set(rows)==set(calls)
    data=[]
    order=['formal','robust','supplement','ablate','context','screen']
    for spec in sorted(specs,key=lambda s:0 if s['kind']=='formal' else 1 if s['id']=='direct' else 2+order.index(s['kind'])):
        name=spec['id']
        if partial and not any(k[0]==name for k in rows):continue
        rs=[]
        for o in spec['rows']:
            r=dict(tag=o['tag'])
            for a in o['order']:
                key=name,o['tag'],a
                q=rows[key]
                series=calls[key]
                assert len(series)==spec['n']
                ts=[];total=0
                for i,x in enumerate(series,1):
                    total+=int(x['wall'])
                    assert total==int(x['cum']) and i==int(x['i']) and total<2**53
                    ts.append(total)
                r[a]=dict(s=int(q['slot']),t=ts,**{k:float(q[k]) for k in fields})
                assert r[a]['s']==len(r)-1
                if key in windows:
                    assert len(windows[key])==len(ts)
                    span=[int(x['span']) for x in windows[key]]
                    e=expense[key]
                    u,v,w=(int(e[k]) for k in ('cache','fixture','upload'))
                    assert ts[-1]+u+v+w==int(e['with_setup']) and span[0]==ts[0]
                    assert all(x<=y<2**53 for x,y in zip(ts,span))
                    r[a].update(span=span,cost=[u,v,w])
                else:assert partial or spec['kind']=='screen'
            rs.append(r)
        pp=[]
        for a,b in spec['pairs']:
            matches=[r for r in rs if a in r and b in r]
            stats={}
            for p in pairs[name,a,b]:
                k=p['metric']
                if k not in fields:continue
                diff=[r[a][k]-r[b][k] for r in matches]
                assert len(diff)==int(p['rows']) and sum(v>0 for v in diff)==int(p['wins'])
                assert abs(float(p['delta'])-median(diff))<1e-6
                stats[k]=dict(d=float(p['delta']),w=int(p['wins']),p=float(p['sign_p']),
                    lo=float(p['ci_lo']),hi=float(p['ci_hi']),pct=float(p['pct']),
                    h=float(p['holm']) if p.get('holm') else None)
            assert sorted(stats)==sorted(fields)
            pp.append([a,b,stats])
        data.append(dict(id=name,kind=spec['kind'],n=spec['n'],shape=spec['shape'],
                       target=spec['arms'][1],pairs=pp,rows=rs,
                       extra=all('span' in v for r in rs for a,v in r.items() if a!='tag')))
    assert data and (partial or data[0]['kind']=='formal')
    s=json.dumps(data,ensure_ascii=True,allow_nan=False,separators=(',',':'))
    assert '<' not in s and '>' not in s and '&' not in s and not re.search(r'[^a-zA-Z0-9.,:_{}\[\]"\-+]',s)
    template=(ROOT/'analysis/explorer.html').read_text(encoding='utf8')
    assert template.count('#SERIES#')==1
    put(path,template.replace('#SERIES#',s))
    print('Local interactive results',len(data),'groups',sum(len(p['pairs']) for p in data),'contrasts')
if __name__=='__main__':
    if '--partial' in sys.argv:render(ROOT/'tmp/view-trials.html',True)
    else:render(FIG/'paired.html')
