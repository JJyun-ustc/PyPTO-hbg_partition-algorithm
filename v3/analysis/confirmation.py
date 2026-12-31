"""Cross-row evidence for the frozen confirmatory suite.
Keep all quantities in ns through the final paired subtraction. Break down sums
exactly, then take arithmetic means when checking additive identities.
"""
from common import *
from series import ORDER,resolve
from trial_stats import stats
from itertools import combinations
PUBLIC=(ROOT/'evidence'/'PUBLIC.json').exists()

PARTS='device1 device2_5 typical_hot hot_gap bind1 later_bind prepare image extra outside'.split()
def split_cost(xs):
    n=len(xs)
    assert n>=6 and (n-5)%2==0
    assert [int(q['i']) for q in xs]==list(range(1,n+1))
    def col(k):return [int(q[k]) for q in xs]
    wall=col('wall')
    total=sum(wall)
    assert total==int(xs[-1]['cum'])
    ds=col('device')
    for i,v in enumerate(wall):
        r=xs[i]
        assert v==sum(int(r[k]) for k in ('bind','prepare','image','runner','outside'))
        assert int(r['runner'])-ds[i]==int(r['extra'])
    hot=sorted(ds[5:])
    # n-5 even. Use an integer product for the typical hot contribution.
    m=len(hot)//2
    mid2=hot[m-1]+hot[m]
    typical=mid2*m
    result=dict(device1=ds[0],device2_5=sum(ds[1:5]),typical_hot=typical,
                hot_gap=sum(hot)-typical,bind1=int(xs[0]['bind']),later_bind=sum(col('bind')[1:]))
    result.update({k:sum(col(k)) for k in PARTS[6:]})
    assert sum(result.values())==total
    return dict(**result,total=total,first=wall[0],later=total-wall[0],hot_sum=sum(wall[5:]),median2=mid2)

def verify_specs(specs,full):
    if full:
        formal=one(s for s in specs if s['kind']=='formal')
        other=[s for s in specs if s['kind']=='robust']
        assert len(other)==1 and all(s['arms']==formal['arms'] and s['n']==65 for s in other)
        assert {s['shape'] for s in other}=={'s'}
        for s in [formal,*other]:
            assert s['balance']=='williams' and len(s['pairs'])==28
            assert all([a,formal['arms'][1]] in s['pairs'] for a in formal['arms'] if a!=formal['arms'][1])
        from early_close import FULL
        assert sorted(x['id']for x in specs)==FULL
        assert any(s['kind']=='supplement' and {'O4','R5','R4','F4',*formal['arms'][:2]}<=set(s['arms']) for s in specs)
    for s in specs:
        resolve(s)
        assert {frozenset(x) for x in s['pairs']}=={frozenset(x) for x in combinations(s['arms'],2)}
        assert s['shape'] in 'msdw'

def selectors(specs,full):
    want={r['tag']:r['order'] for s in specs for r in s['rows']}
    idx={};out={}
    for j in json.loads((ROOT/'logs/queue.json').read_bytes()):
        tag=j['tag']
        if tag not in want:continue
        assert j['dev'] and j['status']=='completed (exit=0)' and tag not in out
        arms=[];key=0
        for info,a,p in ct.records(RAW,tag):
            arms.append(a)
            ident=int(info['device'])
            key=idx.setdefault(ident,len(idx)+101)
            if PUBLIC and full:assert key==ident
            stamp=one(l.split() for l in (p/'stdout.log').read_text(errors='replace').splitlines() if l.startswith('CASE '))
            assert int(stamp[4])==ident and stamp[2]==a and stamp[3]=='verify'
        assert arms==want[tag]
        out[tag]=key
    assert set(out)==set(want)
    return out

def run(preview=False):
    specs=json.loads(ORDER.read_bytes())
    if preview:
        specs=[s for s in specs if s['id'] in {'bb','mp','kg'}]
        for s in specs:
            s['rows']=s['rows'][:2]
            s['pairs']=[list(q) for q in combinations(s['arms'],2)]
    else:specs=[s for s in specs if s['n']>=65]
    verify_specs(specs,not preview)
    selector=selectors(specs,not preview)
    calls=groups([x for x in read('trial_calls_ns') if x['tag'] in selector],['tag','arm'])
    processes=matrix(read('trial_process_us'),['tag','arm'])
    pairs=matrix(read('trial_pair'),['batch','base','candidate','metric'])
    parts={};rows=defaultdict(list)
    for s in specs:
        batch=s['id'];arms=s['arms']
        info=dict(batch=batch,shape=s['shape'],kind=s['kind'],n=s['n'])
        for r in s['rows']:
            tag=r['tag']
            for i,a in enumerate(r['order'],1):
                ref=processes[tag,a];d=split_cost(calls[tag,a])
                parts[tag,a]=d
                assert int(ref['slot'])==i and int(ref['n'])==s['n']
                assert round(1000*float(ref['total']))==d['total']
                assert round(2000*float(ref['device']))==d['median2']
                rows['cost_ns'].append(dict(**info,tag=tag,allocation_group=selector[tag],arm=a,slot=i,**d))
        for a,b in s['pairs']:
            context=dict(**info,base=a,candidate=b)
            diffs=[]
            for r in s['rows']:
                tag=r['tag']
                l=parts[tag,a];q=parts[tag,b]
                delta={k:l[k]-q[k] for k in l}
                assert sum(delta[k] for k in PARTS)==delta['total']
                row=dict(**context,tag=tag,allocation_group=selector[tag],**delta)
                diffs.append(row)
                rows['difference_ns'].append(row)
            avg={k:sum(x[k] for x in diffs) for k in delta}
            assert sum(avg[k] for k in PARTS)==avg['total']
            rows['contribution_us'].append(dict(**context,rows=len(diffs),
                **{k:v/(len(diffs)*1000) for k,v in avg.items() if k!='median2'},device=avg['median2']/(len(diffs)*2000)))
            for metric,k,scale in [('device','median2',2000),('total','total',1000),('bind1','bind1',1000),('wall1','first',1000)]:
                base=dict(**context,metric=metric)
                by=defaultdict(list)
                for x in diffs:by[x['allocation_group']].append(x[k]/scale)
                values=[x[k]/scale for x in diffs]
                all_stats=stats(values)
                if not preview:
                    ref=pairs[batch,a,b,metric]
                    assert all(math.isclose(float(ref[q]),all_stats[q],abs_tol=1e-9)
                               for q in ('wins','loss','ties','delta','worst','best','ci_lo','ci_hi','sign_p'))
                each=[]
                for z,g in sorted(by.items()):
                    others=[x[k]/scale for x in diffs if x['allocation_group']!=z]
                    rows['groups'].append(dict(**base,allocation_group=z,runs=len(g),wins=sum(t>0 for t in g),
                        center=median(g),remaining=len(others),omitted_center=median(others) if others else ''))
                    if others:each.append(median(others))
                rows['sensitivity'].append(dict(**base,rows=len(values),groups=len(by),
                    max_rows=max(map(len,by.values())),pooled=median(values),
                    equal_weight=median(median(v) for v in by.values()),
                    omit_min=min(each,default=''),omit_max=max(each,default='')))
        if s['kind'] not in ('formal','robust'):continue
        v4,v6=arms[:2]
        for base in ('F','C','D'):
            for metric,k,scale in [('device','median2',2000),('total','total',1000),('bind1','bind1',1000)]:
                z=[]
                for r in s['rows']:
                    tag=r['tag']
                    a,b,c,d=[parts[tag,o][k] for o in (base+'4',base+'6',v4,v6)]
                    # Positive means less widening penalty on V3.
                    gain=b-a-d+c
                    assert gain==(b-d)-(a-c)
                    z.append(gain/scale)
                    rows['widening_rows'].append(dict(**info,tag=tag,metric=metric,family=base,
                        prior=(a-b)/scale,new=(c-d)/scale,net=gain/scale))
                rows['widening'].append(dict(**info,metric=metric,family=base,**stats(z)))
    assert len(parts)==len(calls)==len(rows['cost_ns'])
    if not preview:
        assert len(rows['widening'])==18
        for name,items in rows.items():write('confirm_'+name,items)
    print('Thermal ledgers and selector strata',len(parts),'paired allocations',len(rows['difference_ns']))
if __name__=='__main__':run('--preview' in sys.argv)
