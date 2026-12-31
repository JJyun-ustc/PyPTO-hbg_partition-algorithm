"""Validate stored guard samples at layer resolution for all long experiments, anchors and split families.
Use the recorded row order layers[:, kv_index].contiguous(). No timing samples here.
"""
from common import *
from checks import bits,floats,stored,SIZES
import numpy as np
PUBLIC=(ROOT/'evidence/PUBLIC.json').exists()
PARTS=('tag','arm','shape','step','tensor','against')
D=40
N=16*8*128
assert D*N==SIZES['k_cache']==SIZES['v_cache']

def selection(partial):
    labels=set('F4 F6 C4 C6 D4 D6 ZKA24 ZKA26 ZFD14 ZFD16 ZFD24 ZFD26 ZFD34 ZFD36'.split())
    plans=json.loads((ROOT/'analysis/orders.json').read_bytes())
    for q in plans:
        if q['n']>=65:labels.update(q['arms'])
    labels.update(a.stem+w for a in (ROOT/'code/v3/arms').glob('*.json')
       if json.loads(a.read_bytes())['flags'].get('TUNE',0)&12 for w in '46')
    data=[r for r in read('bf16_entries') if r['arm'] in labels and r['mode']=='guard' and r['tensor']!='out']
    actual={x['arm'] for x in data}
    if not partial:
        assert set('F4 F6 C4 C6 D4 D6 ZKA24 ZKA26 ZFD14 ZFD16 ZFD24 ZFD26 ZFD34 ZFD36'.split())<=actual
        assert set(one(z for z in plans if z['kind']=='formal')['arms'])<=actual
        assert {a for z in plans if z['n']>=65 for a in z['arms']}<=actual
    assert len(data)==len(actual)*11*4 and len(matrix(data,PARTS))==len(data)
    return data

def vector(r):
    tag,a,k,t,label,who=[r[q] for q in PARTS]
    p=one((RAW/tag).glob('[0-9]*_'+a))
    ref=(RAW/('q0e' if k=='e' else 'v3g'+k)/'1_C4'/('round_2' if k=='e' and t=='2' else 'round_1'))
    x=p/('round_'+t)/(label+'.i16')
    y=ref/(label+('.i16' if who=='C4' else '.torch.i16'))
    assert sha(stored(x))==r['data_sha'] and sha(stored(y))==r['target_sha']
    bx=bits(x).reshape(D,N);by=bits(y).reshape(D,N)
    delta=floats(bx)-floats(by)
    gap=np.abs(delta);rel=gap/(.1+.05*np.abs(floats(by)))
    assert np.all(rel<=1)
    for i in range(D):
        yield dict(layer=i+1,equal=int((bx[i]==by[i]).sum()),mx=float(gap[i].max()),
              abs_sum=float(gap[i].sum()),signed_sum=float(delta[i].sum()),
              ratio=round(float(rel[i].max()),12),arg=int(rel[i].argmax()))

def validate(r,ls):
    assert len(ls)==D and [q['layer'] for q in ls]==list(range(1,D+1))
    assert sum(q['equal'] for q in ls)==int(r['equal'])
    assert max(q['mx'] for q in ls)==float(r['mx'])
    assert abs(sum(q['abs_sum'] for q in ls)/(D*N)-float(r['mae']))<=5.1e-13
    top=max(q['ratio'] for q in ls)
    assert abs(top-float(r['ratio']))<5.2e-11 and top<=1
    i,j=divmod(int(r['arg']),N)
    assert ls[i]['arg']==j and ls[i]['ratio']==top
    for z in ls:
        assert 0<=z['equal']<=N and 0<=z['arg']<N and 0<=z['ratio']<=1
        assert abs(z['signed_sum'])<=z['abs_sum']+1e-11
        assert z['mx']<=z['abs_sum']<=N*z['mx']+1e-11

def run(partial=False):
    guardians=selection(partial)
    public=groups(read('layer_certificates',ROOT/'evidence'),PARTS) if PUBLIC else {}
    items=[]
    for r in guardians:
        p={q:r[q] for q in PARTS}
        if PUBLIC:
            a=public.pop(tuple(p.values()))
            vs=[{k:(int(v) if k in ('layer','equal','arg') else float(v))
                   for k,v in x.items() if k not in PARTS} for x in a]
        else:vs=list(vector(r))
        validate(r,vs)
        items.extend(dict(**p,**x) for x in vs)
    assert not public
    write('layer_audit',items)
    totals=[]
    for (arm,k,t,b,layer),xs in groups(items,['arm','shape','tensor','against','layer']).items():
        n=len(xs)*N
        assert len(xs)==(3 if k=='e' else 2)
        totals.append(dict(arm=arm,shape=k,tensor=t,against=b,layer=layer,n=n,
                equal=sum(x['equal'] for x in xs),mx=max(x['mx'] for x in xs),ratio=max(x['ratio'] for x in xs),
                mae=sum(x['abs_sum'] for x in xs)/n,signed=sum(x['signed_sum'] for x in xs)/n))
    write('layer_errors',totals)
    report=[]
    for (arm,t,b),xs in groups(totals,['arm','tensor','against']).items():
        assert len(xs)==5*D
        peak=max(xs,key=lambda x:x['ratio'])
        row=dict(arm=arm,tensor=t,against=b,ratio=peak['ratio'],shape=peak['shape'],
                 depth=peak['layer'],max_abs=max(x['mx'] for x in xs))
        for a,l,h in [('early',1,10),('late',31,40),('all',1,40)]:
            subset=[x for x in xs if l<=x['layer']<=h]
            n=sum(x['n'] for x in subset)
            for name in ('mae','signed'):
                row[a+'_'+name]=sum(x[name]*x['n'] for x in subset)/n
        report.append(row)
    write('layer_profile',report)
    print('BF16 per-layer checks',len(items),'full buffers',len(guardians),'summary rows',len(report))
if __name__=='__main__':run('--partial' in sys.argv)
