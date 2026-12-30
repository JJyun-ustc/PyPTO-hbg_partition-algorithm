"""Recheck all BF16 outputs independently from the archived little-endian values."""
from collections import Counter
from pathlib import Path
import numpy as np
import sys
import math
from summary import read,write

def tensor(path,n):
    raw=np.fromfile(path,dtype='<u2')
    assert raw.size==n
    x=(raw.astype('<u4')<<16).view('<f4')
    assert np.isfinite(x).all()
    return raw,x


def verify(raw,out):
    accepted=[row for row in read(out/'receipts.csv') if row['mode']=='gold']
    index={(r['tag'],r['arm'],r['iteration'],r['tensor']):r
            for r in read(out/'accuracy.csv') if r['mode']=='gold'}
    rows=[]
    torch_ref={}
    for r in accepted:
        root=raw/r['tag']/r['folder']
        source=raw/r['reference']
        for name,num in (('out',81920),('k_cache',655360),('v_cache',655360)):
            torch_bits,gold=tensor(root/'round_1'/(name+'.torch.i16'),num)
            assert np.array_equal(torch_bits,torch_ref.setdefault((r['shape'],name),torch_bits))
            o4_bits,control=tensor(source/(name+'.i16'),num)
            for j in range(1,int(r['n'])+1):
                key=(r['tag'],r['arm'],str(j),name)
                observed=index.pop(key)
                bits,x=tensor(root/f'round_{j}'/(name+'.i16'),num)
                equal=int((bits==o4_bits).sum())
                assert equal==int(observed['equal_o4'])
                sample=dict(tag=key[0],arm=key[1],iteration=j,shape=r['shape'],tensor=name,
                            count=num,identical_o4=equal,self_ref=int(observed['self_ref']))
                for title,target in (('torch',gold),('o4',control)):
                    err=np.abs(x-target)
                    bound=0.1+0.05*np.abs(target)
                    assert (err<=bound).all(),key
                    assert float(err.max())==float(observed['max_abs_'+title])
                    assert math.isclose(float(np.mean(err,dtype=np.float64)),float(observed['mae_'+title]),
                                        abs_tol=1e-8,rel_tol=1e-6)
                    sample['max_abs_'+title]=float(err.max())
                    sample['max_tolerance_fraction_'+title]=float((err/bound).max())
                rows.append(sample)
    assert not index and len(rows)==141
    write(out/'bf16.csv',rows)
    for name in ('torch','o4'):
        print(name,'checks',len(rows),'absolute max',max(r['max_abs_'+name] for r in rows),
              'max tolerance fraction',max(r['max_tolerance_fraction_'+name] for r in rows))
    print('Direct controls',len(rows)-sum(r['self_ref'] for r in rows),'non-self vectors',
          sum(r['count'] for r in rows),'BF16 values')
    print('PASS',Counter(r['shape'] for r in rows))


if __name__=='__main__':
    if not __debug__:raise ValueError('Run without -O')
    verify(Path(sys.argv[1]),Path(sys.argv[2]))
