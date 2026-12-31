"""Same-input repeat variability in BF16, including the relocated third e trial.
This additional diagnostic never changes the preregistered acceptance rule.
"""
from common import *
from checks import bits,floats,stored
import numpy as np
PUB=(ROOT/'evidence/PUBLIC.json').is_file()
def examine(before,after,words):
    assert len(before)==len(after)==words
    diff=before!=after
    x=floats(before);y=floats(after)
    gap=np.abs(y-x);ratio=gap/(.1+.05*np.abs(x))
    return dict(changed=int(diff.sum()),fraction=round(float(diff.mean()),12),
        max_gap=float(gap.max()),mean_gap=round(float(gap.mean()),12),max_ratio=round(float(ratio.max()),10),
        above=int(np.count_nonzero(ratio>1)))
def gather():
    receipts=matrix([r for r in read('bf16_entries') if r['mode']=='guard' and r['against']=='torch'],
            ['tag','arm','step','tensor'])
    cert=matrix(read('repeat_certificates',ROOT/'evidence'),['tag','arm','tensor']) if PUB else {}
    rows=[]
    for (tag,a,step,t),r in receipts.items():
        if step!='1':continue
        check='3' if r['shape']=='e' else '2'
        q=receipts[tag,a,check,t]
        assert q['target_sha']==r['target_sha'] and q['size']==r['size']
        size=int(r['size'])
        ident=dict(tag=tag,arm=a,shape=r['shape'],trial=int(check),tensor=t,size=size,
                   first=r['data_sha'],again=q['data_sha'])
        if PUB:
            result=cert.pop((tag,a,t))
            assert all(str(x)==result[k] for k,x in ident.items())
            for k in ('trial','size','changed','above'):result[k]=int(result[k])
            for k in ('fraction','max_gap','mean_gap','max_ratio'):result[k]=float(result[k])
        else:
            d=one((RAW/tag).glob('[0-9]*_'+a))
            b=[d/('round_'+k)/(t+'.i16') for k in ('1',check)]
            assert list(map(lambda p:sha(stored(p)),b))==[r['data_sha'],q['data_sha']]
            result=dict(**ident,**examine(bits(b[0]),bits(b[1]),size))
        assert 0<=result['above']<=result['changed']<=size
        assert result['fraction']==round(result['changed']/size,12)
        assert (not result['changed'])==(result['first']==result['again'])
        assert result['max_gap']>=result['mean_gap']>=0 and result['max_ratio']>=0
        rows.append(result)
    assert not cert
    write('repeat_bits',rows)
    summary=[]
    for (label,t),r in groups(rows,['arm','tensor']).items():
        assert Counter(x['shape'] for x in r)==Counter('msdwe'),(label,t)
        summary.append(dict(arm=label,tensor=t,slots=sum(x['size'] for x in r),changed=sum(x['changed'] for x in r),
             maximum=max(x['max_gap'] for x in r),ratio=max(x['max_ratio'] for x in r),above=sum(x['above'] for x in r)))
    write('repeat_diff',summary)
    print('Same-input repeats',len(rows),'nonidentical arrays',sum(x['changed']!=0 for x in rows),
         'largest share of directed threshold',max(x['max_ratio'] for x in rows),'above',sum(x['above'] for x in rows))
if __name__=='__main__':gather()
