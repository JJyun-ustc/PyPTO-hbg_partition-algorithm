"""Four L1 calls interleaved with plain hot runs in each fresh process.
This is a perturbation test, never a ranking or a substitute for another repeat.
"""
from common import *
from grain import extract_calls
from bridge import cols
import physical,launch,stages,probe
from itertools import combinations

def measure(tag,info,arm,p,out):
    ix=[8,14,20,26]
    s=(p/'stdout.log').read_text(errors='replace')
    assert info['mode']=='bridge' and info['n']==29 and info['shape']=='m'
    assert re.findall(r'BRIDGE (\d+) level (\d+)',s)==[(str(i),str(int(i in ix))) for i in range(1,30)]
    assert s.count('[qwen] PASSED') and s.count('verified prebuilt callable')
    source=(p/'full.log').read_text(errors='replace')
    records=extract_calls(source,info)
    for r in records:out['clock'].append(dict(tag=tag,arm=arm,profile=int(r['i'] in ix),**r))
    used=set()
    for i in ix:
        ref=[z for z in records if i-2<=z['i']<=i+3 and z['i']!=i]
        assert len(ref)==5 and not used.intersection(r['i'] for r in ref)
        used.update(z['i'] for z in ref)
        path=p/('probe'+str(i))
        key=dict(tag=tag,arm=arm,i=i)
        work=defaultdict(list)
        physical.collapse(path,key,work)
        q=tracefile(path)
        assert q['chip_swimlane_level']==1
        launch.breakdown(tag,arm,q,work)
        top=one(work['rollup'])
        assert top['n']==19208
        periods=work['intervals']
        assert len(periods)==39
        y=records[i-1]
        z=median(x['device'] for x in ref)
        r=dict(**key,plain=z,observed=y['device'],premium=y['device']-z,edge=y['device']-top['total'],
               **{k:top[k] for k in cols})
        assert abs(sum(r[k] for k in cols)+r['edge']-r['premium']-r['plain'])<1.e-5
        waves=work['wave']
        assert len(waves)==40
        for lo,hi,part in [(0,2,'boot'),(2,39,'repeat')]:
            for k in 'period inter tail cube_work mix'.split():
                r[part+'_'+k]=sum(x[k] for x in periods[lo:hi])
        for k in 'startQ lastQ duration tailQ skew contrast high_count high_aic'.split():
            r['wave_'+k]=mean(w[k] for w in waves[1:])
        out['observed'].append(r)
    assert used==set(range(6,30))-set(ix)

def collect():
    tags=[j['tag'] for j in json.loads((ROOT/'logs/queue.json').read_bytes())
          if j.get('status')=='completed (exit=0)' and ' V3 bridge ' in j['lex']]
    out=defaultdict(list)
    for tag in tags:
        arms=[]
        for info,a,p in ct.records(RAW,tag):
            assert a not in arms
            arms.append(a)
            measure(tag,info,a,p,out)
        assert len(set(arms))>=2
    if not out['observed']:return {}
    cols1=[k for k in out['observed'][0] if k not in ('tag','arm','i')]
    # Means preserve the additive accounting. The medians and raw rows are also kept.
    out['center']=summarize(out['observed'],['tag','arm'],cols1)
    out['median']=summarize(out['observed'],['tag','arm'],cols1,median)
    for (tag,),data in groups(out['center'],['tag']).items():
        for x,y in combinations(sorted(data,key=lambda d:d['arm']),2):
            z={k:x[k]-y[k] for k in cols1}
            assert abs(sum(z[k] for k in cols)+z['edge']-z['premium']-z['plain'])<1.e-5
            out['difference'].append(dict(tag=tag,base=x['arm'],candidate=y['arm'],**z,
               flips=int(z['plain']*z['observed']<0),large=int(abs(z['premium'])>abs(z['plain']))))
    for k,v in out.items():write('sandwich_'+k,v)
    return out
if __name__=='__main__':print({k:len(v) for k,v in collect().items()})
