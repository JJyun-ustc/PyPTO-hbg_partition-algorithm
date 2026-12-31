"""Time to sustained wall-clock advantage on an observed finite horizon.
Use integer ns. Positive means the candidate saved time. A run that never
breaks even by its last call gets an explicit horizon+1 score.
"""
from common import *
from series import ORDER
from math import comb

def ledger(seq):
    n=len(seq)
    assert n>0
    lowest=[0]*n
    lo=seq[-1]
    for i in reversed(range(n)):
        lo=min(lo,seq[i])
        lowest[i]=lo
    first=next((j for j,z in enumerate(seq,1) if z>0),n+1)
    settle=1+max((j for j,z in enumerate(seq,1) if z<=0),default=0)
    assert settle==next((j for j,z in enumerate(lowest,1) if z>0),n+1)
    assert first<=settle<=n+1
    return dict(first=first,settle=settle,held=int(settle<=n),reversal=int(first<settle),
                worst_ns=lo,loss_ns=max(0,-lo),at=seq.index(lo)+1,net_ns=seq[-1],
                ahead=sum(z>0 for z in seq),ties=seq.count(0)),lowest

def check():
    for s,k,b in [([1,-2,5],3,1),([-1,0],3,0),([2,1],1,0),([-1,0,1,2],3,0),
                  ([8,0],3,1),([0,0,0],4,0)]:
        r,lo=ledger(s)
        assert r['settle']==k and r['reversal']==b and lo==[min(s[i:]) for i in range(len(s))]
    assert certainty(8,7)==247/256 and certainty(8,8)==255/256

def certainty(m,rank):
    # One-sided coverage of the population lower median by L_(rank),
    # assuming i.i.d. rows. Order statistics are numbered from one.
    assert 1<=rank<=m
    return sum(comb(m,i) for i in range(rank))/(1<<m)

def study(preview=False):
    check()
    if '--selftest' in sys.argv:return
    specs=json.loads(ORDER.read_bytes())
    keep=[s for s in specs if (s['id'] in ('bb','kg','mp') if preview else s['n']>=65)]
    index={r['tag'] for s in keep for r in s['rows']}
    sampling=groups([r for r in read('trial_calls_ns') if r['tag'] in index],['tag','arm'])
    prior=matrix([r for r in read('trial_cross') if r['tag'] in index],['tag','base','candidate'])
    out=defaultdict(list)
    for spec in keep:
        n=spec['n']
        for a,b in spec['pairs']:
            rowtag=[r['tag'] for r in spec['rows'] if {a,b}<=set(r['order'])]
            if not preview:assert len(rowtag)==len(spec['rows'])
            m=len(rowtag)
            assert m>=2
            head=dict(batch=spec['id'],shape=spec['shape'],n=n,base=a,candidate=b)
            results=[]
            for tag in rowtag:
                x,y=sampling[tag,a],sampling[tag,b]
                assert len(x)==len(y)==n and [int(u['i']) for u in x]==[int(u['i']) for u in y]==list(range(1,n+1))
                z=[int(u['cum'])-int(v['cum']) for u,v in zip(x,y)]
                r,lo=ledger(z)
                e=prior[tag,a,b]
                assert int(e['positive'])==r['ahead'] and int(e['first'] or n+1)==r['first']
                assert int(e['sustained'] or n+1)==r['settle']
                out['rows'].append(dict(**head,tag=tag,**r))
                results.append((r,lo,z))
            t=sorted(q[0]['settle'] for q in results)
            rank=next((i for i in range(1,m+1) if certainty(m,i)>=.95),None)
            report=dict(**head,rows=m,lower_median=t[(m-1)//2],upper_median=t[m//2],
                earliest=t[0],last=t[-1],one_sided_95=t[rank-1] if rank else '',
                one_sided_coverage=certainty(m,rank) if rank else '',maximum_coverage=certainty(m,m),
                reversals=sum(q[0]['reversal'] for q in results),held=sum(q[0]['held'] for q in results),
                worst_loss_ns=max(q[0]['loss_ns'] for q in results))
            sure=0
            for j in range(n):
                mn=[q[1][j] for q in results]
                point=[q[2][j] for q in results]
                wins=sum(u>0 for u in point)
                alive=sum(u>0 for u in mn)
                assert sure<=alive<=wins and alive==sum(u<=j+1 for u in t)
                sure=alive
                if j in {0,1,4,9,19,24,49,64,99,n-1}:
                    out['checks'].append(dict(**head,start=j+1,rows=m,point_wins=wins,held=alive,
                        point_p50_ns=median(point),lowest_p50_ns=median(mn),lowest_min_ns=min(mn)))
            assert sure==report['held']
            out['summary'].append(report)
    if not preview:
        assert len([q for q in out['summary'] if q['batch']=='final'])==28
        for k,t in out.items():write('session_'+k,t)
    print('Cumulative advantage through last recorded call',len(out['summary']),'contrasts',len(out['rows']),'runs')
if __name__=='__main__':study('--preview' in sys.argv)
