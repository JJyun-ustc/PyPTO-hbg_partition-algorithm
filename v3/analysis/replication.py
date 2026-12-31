"""Secondary four-arm crossover over all 4! orders. Always separate from final."""
from common import *
from itertools import permutations
from fractions import Fraction as Q
from series import ORDER,resolve
from trial_stats import holm,williams
from stability import vector,solve
LABELS='F4 F6 V4 V6'.split()
TERMS=['F','V','G4','G6','B','I']
TARGETS=['G4','G6','V']
SPEC=ROOT/'review/iterations/replication.json'

def contrast(values):
    a,b,c,d=values
    x=dict(F=a-b,V=c-d,G4=a-d,G6=b-d,B=a-c,I=(c-d)-(a-b))
    assert x['B']+x['V']==x['G4'] and x['B']+x['I']==x['G6']
    return x
def summarize_sign(xs):
    w=sum(x>0 for x in xs);l=sum(x<0 for x in xs)
    n=w+l
    p=min(1.,2*sum(math.comb(n,k) for k in range(min(w,l)+1))/2**n)
    return dict(wins=w,loss=l,ties=len(xs)-n,p=p)
def band(xs):
    ys=sorted(xs)
    n=len(ys)
    outside=lambda j:2*sum(math.comb(n,k) for k in range(j))/2**n
    k=max(j for j in range(1,n//2+1) if outside(j)<=.05)
    return k,ys[k-1],ys[-k],1-outside(k)

def design():
    assert sha(SPEC.read_bytes())=='33172aca2fa66750552e849bfadd0553346ce74d3159719d3362627cbed79990'
    assert sha(SPEC.with_suffix('.md').read_bytes())=='79aaab3e764276fdbc6ac5428447c3957cc3bc5e75e8ec919d0387849e402e83'
    spec=json.loads(SPEC.read_bytes())
    assert spec['contrast'].split()==LABELS
    assert (spec['input'],spec['iterations'],spec['hot_after'])==('m',105,5)
    rows=[]
    assert len(spec['squares'])==6
    for i,tail in enumerate(permutations(LABELS[1:])):
        a=[LABELS[0],*tail];r=i%4
        a=a[r:]+a[:r]
        v=spec['squares'][i]
        want=williams(a)
        assert v==dict(id='perm'+chr(97+i),arms=a,rows=want)
        rows+=want
    assert {tuple(r) for r in rows}==set(permutations(LABELS))
    for d in (1,2,3):
        c=Counter((r[i-d],r[i]) for r in rows for i in range(d,4))
        assert len(c)==12 and set(c.values())=={2*(4-d)}
    X=[]
    for i,r in enumerate(rows):
        for j,name in enumerate(r):
            v=[1]+vector(24,i)+vector(4,j)
            for d in range(4):
                v+=vector(4,LABELS.index(r[j-d]) if j>=d else None)
            X.append(v)
    assert len(X)==96 and all(len(v)==39 for v in X)
    return spec,rows,X

def fit(X,y):
    beta,res=solve(X,y)
    def arm(t):
        vals=beta[t:t+3]
        return contrast(vals+[-sum(vals)])
    effects=[arm(27+3*d) for d in range(4)]
    return {k:[r[k] for r in effects] for k in TERMS},max(map(abs,res))

def observations(spec,rows):
    orders=json.loads(ORDER.read_bytes())
    main=one(v for v in orders if v['kind']=='formal')
    mapping=dict(zip(LABELS,['F4','F6',*main['arms'][:2]]))
    def sub(r):return [mapping[k] for k in r]
    tags=[]
    batches={}
    for square in spec['squares']:
        v=one(x for x in orders if x['id']==square['id'])
        resolve(v)
        assert (v['kind'],v['balance'],v['shape'],v['n'])==('context','williams','m',105)
        assert v['arms']==sub(square['arms']) and v['factors']==[sub(LABELS)]
        assert [z['order'] for z in v['rows']]==[sub(z) for z in square['rows']]
        for q in v['rows']:
            tags.append(q['tag']);batches[q['tag']]=v['id']
    assert len(set(tags))==24 and not set(tags)&{x['tag'] for x in main['rows']}
    jobs=json.loads((ROOT/'logs/queue.json').read_bytes())
    assert [r['tag'] for r in jobs if r['tag'] in tags]==tags
    calls=groups([v for v in read('trial_calls_ns') if v['tag'] in tags],['tag','arm'])
    assert len(calls)==96
    receipts=matrix([x for x in read('run_receipts') if x['tag'] in tags or
        x['tag'] in {r['tag'] for r in main['rows']} and x['arm'] in mapping.values()],['tag','arm'])
    for name in mapping.values():
        data=[v for (t,a),v in receipts.items() if a==name]
        assert len(data)==32 and all(len({r[k] for r in data})==1 for k in
            ('binary_receipt','callable_key','fixture','protocol'))
    # All inputs in integer ns. The hot even median becomes an integer in half ns.
    out=defaultdict(list)
    for tag,row in zip(tags,rows):
        for j,name in enumerate(sub(row),1):
            rs=calls[tag,name]
            assert [int(r['i']) for r in rs]==list(range(1,106))
            assert all(int(r['slot'])==j and r['batch']==batches[tag] for r in rs)
            for metric in ('device','wall'):
                out[metric].append(sum(sorted(int(r[metric]) for r in rs[5:])[49:51]))
            out['bind1'].append(2*int(rs[0]['bind']))
            out['wall1'].append(2*int(rs[0]['wall']))
            out['total'].append(2*sum(int(r['wall']) for r in rs))
    return out,tags

def us(v):return round(float(v)/2000,9)
def analyze(rows,X,measure,tags):
    out=defaultdict(list)
    for metric,y in measure.items():
        z,err=fit(X,y)
        evidence=[]
        for i,r in enumerate(rows):
            samples=dict(zip(r,y[4*i:4*i+4]))
            evidence.append(contrast([samples[k] for k in LABELS]))
        test={k:summarize_sign([e[k] for e in evidence]) for k in TERMS}
        adjusted=holm({k:test[k]['p'] for k in TARGETS})
        for k in TERMS:
            ctx=dict(metric=metric,term=k)
            vals=[e[k] for e in evidence];center=median(vals)
            for i,val in enumerate(vals):
                out['row'].append(dict(**ctx,tag=tags[i],square=i//4+1,order=' '.join(rows[i]),delta=us(val)))
            direct,*prev=z[k]
            biases=[-v*Q(4-d,12) for d,v in enumerate(prev,1)]
            raw=Q(sum(vals),24)
            assert raw-direct==sum(biases)
            even=[];odd=[]
            for i,v in enumerate(vals):
                j=rows.index(rows[i][::-1])
                assert i//4==j//4 and i!=j
                if j<i:continue
                mid=Q(v+vals[j],2)
                tilt=Q(v-vals[j],2)
                even.append(mid);odd.append(abs(tilt))
                out['reverse'].append(dict(**ctx,tag=tags[i],opposite=tags[j],midpoint=us(mid),half_diff=us(tilt)))
            assert len(even)==12 and mean(even)==raw
            delete=[];block=[]
            for i in range(0,24,4):
                small=vals[i:i+4];removed=vals[:i]+vals[i+4:]
                block.append(median(small));delete.append(median(removed))
                out['block'].append(dict(**ctx,square=1+i//4,center=us(block[-1]),omit_center=us(delete[-1]),
                    **summarize_sign(small)))
            r,lo,hi,confidence=band(vals)
            assert lo<=center<=hi
            blocks=summarize_sign(block)
            out['estimate'].append(dict(**ctx,center=us(center),low=us(lo),high=us(hi),rank=r,coverage=confidence,
                **test[k],holm=adjusted.get(k,''),min_block=us(min(block)),max_block=us(max(block)),
                block_wins=blocks['wins'],block_loss=blocks['loss'],block_p=blocks['p'],
                omit_lo=us(min(delete)),omit_hi=us(max(delete)),pair_center=us(median(even)),
                half_abs=us(median(odd)),mean=us(raw),direct=us(direct),
                lag1=us(biases[0]),lag2=us(biases[1]),lag3=us(biases[2]),max_residual=us(err)))
    return out

def test(rows,X):
    assert band(list(range(1,25)))[:3]==(7,7,18)
    assert summarize_sign([1,-1,0])['p']==1
    assert summarize_sign([1]*6)['p']==.03125
    beta=[(i-7)*(-1)**i for i in range(39)]
    signal=[sum(x*v for x,v in zip(r,beta)) for r in X]
    b,e=solve(X,signal)
    assert b==beta and not any(e)
    tags=list(map(str,range(24)))
    # Synthetic carryover and position example. Never written to a results table.
    out=analyze(rows,X,{'check':signal,'noise':[v+(j%11) for j,v in enumerate(signal)]},tags)
    assert len(out['row'])==288 and len(out['estimate'])==12
    for a in out['estimate']:
        if a['metric']=='check':assert a['max_residual']==0
    print('24 permutations, 96 rows, 39 exact pivots, deletion and reversal checks passed')

def run():
    spec,rows,X=design()
    test(rows,X)
    if '--selftest' in sys.argv:return
    measure,tags=observations(spec,rows)
    out=analyze(rows,X,measure,tags)
    for name,items in out.items():write('permutation_'+name,items)
    print('Four-arm holdout: 24 allocations, 96 processes, 10080 calls, no primary calls')

if __name__=='__main__':run()
