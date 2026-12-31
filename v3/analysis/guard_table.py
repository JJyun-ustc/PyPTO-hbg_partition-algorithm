"""One line per build/width; count only the five required input families.
All three e invocations and both targets stay visible in the tensor receipts.
"""
from common import *
from checks import SHAPES,SIZES
def run():
    raw=[x for x in read('bf16_entries') if x['mode']=='guard']
    assert len(matrix(raw,['arm','shape','tensor','step','against']))==len(raw)
    pairs=groups(read('repeat_bits'),['arm'])
    census=groups([r for r in read('run_receipts') if r['mode']=='guard'],['arm'])
    arms=[];batches=defaultdict(list);detail=[]
    for a, in sorted(census):
        m=census[a,]
        assert {r['shape'] for r in m}==set(SHAPES) and len(m)==5
        assert all(len({r[k] for r in m})==1 for k in ('protocol','build','binary_receipt','callable_key'))
        assert all(r['tag'].endswith(r['shape']) for r in m),a
        label=m[0]['build']
        b=one(set(r['tag'][:-1] for r in m)) if label.startswith('Z') else 'anchors'
        batches[b].append(a)
        summary=dict(series=b,build=label,arm=a)
        samples=[r for r in raw if r['arm']==a]
        assert len(samples)==66
        for name in ('torch','C4'):
            zs=[e for e in samples if e['against']==name]
            assert len(zs)==33
            summary[name+'_max_ratio']=max(float(q['ratio']) for q in zs)
            summary[name+'_max_abs']=max(float(q['mx']) for q in zs)
            assert summary[name+'_max_ratio']<=1
            for f,r in groups(zs,['tensor']).items():
                length=SIZES[f[0]]
                q=max(r,key=lambda z:float(z['ratio']))
                assert all(0<=int(w['arg'])<int(w['size'])==length and 0<=int(w['equal'])<=length for w in r)
                detail.append(dict(arm=a,build=label,ref=name,tensor=f[0],elements=length*len(r),
                    equal=sum(int(w['equal']) for w in r),mean_abs=mean(float(w['mae']) for w in r),
                    peak=max(float(w['mx']) for w in r),ratio=q['ratio'],worst=q['tag'],index=q['arg'],step=q['step']))
        z=pairs[a,]
        assert len(z)==15
        arms.append(dict(**summary,repeats=len(z),repeat_diff=sum(x['first']!=x['again'] for x in z),
            repeat_ratio=max(float(x['max_ratio']) for x in z),repeat_above=sum(int(x['above']) for x in z),
            binary=m[0]['binary_receipt']))
    tab=[]
    for label,subset in sorted(batches.items()):
        m=[v for v in arms if v['arm'] in subset]
        n=len(m)
        tab.append(dict(series=label,arms=' '.join(sorted(subset)),images=len(set(v['build'] for v in m)),widths=n,
           workers=n*5,calls=n*11,arrays=n*33,comparisons=n*66,elements=n*11*sum(SIZES.values()),
           torch=max(v['torch_max_ratio'] for v in m),C4=max(v['C4_max_ratio'] for v in m),
           abs_max=max(max(v['torch_max_abs'],v['C4_max_abs']) for v in m),
           repeat_ratio=max(v['repeat_ratio'] for v in m),repeat_above=sum(v['repeat_above'] for v in m)))
    assert sum(q['comparisons'] for q in tab)==len(raw)
    for k,l in [('arm',arms),('details',detail),('summary',tab)]:write('guard_'+k,l)
    print('Guards',len(arms),'widths',len(batches),'groups')
if __name__=='__main__':run()
