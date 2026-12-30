"""Re-read every archived BF16 bit and replay the Torch-style tolerance test with NumPy."""
from common import *
import numpy as np

def bf16(path):
    v=np.fromfile(path,dtype='<u2')
    vals=(v.astype('<u4')<<16).view('<f4')
    assert np.isfinite(vals).all(),path
    return v,vals

def run(tags,check_files=True):
    seen={}
    goldens={}
    raw=[]
    refpath={}
    plans=[]
    matrices=[]
    byhash={}
    qualified=approved()
    res=audit_gold(RAW,tags)
    for rel,obj in res.items():
        assert obj==qualified[rel]
        base=dict(tag=rel.split('/')[0],arm=obj['arm'],build=obj['build'],shape=obj['shape'])
        for plan in obj['plans']:plans.append(dict(**base,**plan))
        for m in obj['certs']:matrices.append(dict(**base,**m))
        p=RAW/rel
        fixkey=sha(next(p.glob('fixture_*.pt.sha256')))
        assert byhash.setdefault(obj['shape'],fixkey)==fixkey
        lines=read(p/'stdout.log').splitlines()
        refs=[l.split()[1] for l in lines if l.startswith('C_REF ')]
        assert len(set(refs))==1 and refs[0].startswith('logs/')
        ref=RAW/refs[0][5:]
        assert ref.parent.name.endswith('C'+obj['arm'][-1]) and tag_info(ref.parents[1].name)['shape']==obj['shape']
        assert refpath.setdefault((obj['shape'],obj['arm'][-1]),ref)==ref
        for r in range(1,obj['passes']+1):
            for name in ['out','k_cache','v_cache']:
                logrow=next(l for l in lines if l.startswith(f'CHECK {r} {name} ')).split()
                pair=next(l for l in lines if l.startswith(f'DIRECT {r} {name} ')).split()
                n=int(pair[3])
                v=dict(**base,order=int(p.name.split('_')[0]),round=r,tensor=name,n=n,ref=refs[0][5:],
                       ref_self=int(ref==p/('round_'+str(r))),equal=int(pair[4]),pct=100*int(pair[4])/n,
                       max_c=float(pair[5]),mae_c=float(pair[6]),max_golden=float(logrow[4]),mae_golden=float(logrow[5]))
                if check_files:
                    g=p/'round_1'/(name+'.torch.i16')
                    hash_=sha(g)
                    assert goldens.setdefault((obj['shape'],name),hash_)==hash_
                    a,x=bf16(p/('round_'+str(r))/(name+'.i16'))
                    assert x.size==n
                    for kind,dest in [('c',ref/(name+'.i16')),('golden',g)]:
                        b,y=bf16(dest)
                        assert x.size==y.size
                        err=np.abs(x-y)
                        tol=np.float32(0.1)+np.float32(0.05)*np.abs(y)
                        assert (err<=tol).all(),(rel,name,kind,r)
                        assert np.max(err)==v['max_'+kind] and abs(np.mean(err,dtype=np.float64)-v['mae_'+kind])<=1e-7
                        if kind=='c':assert np.count_nonzero(a==b)==v['equal']
                        v['relative_to_tolerance_'+kind]=float(np.max(err/tol))
                raw.append(v)
    write('accuracy',raw)
    write('plans',plans)
    write('certificates',matrices)
    totals=[]
    index=defaultdict(list)
    for v in raw:
        if not v['ref_self']:index[v['build'],v['shape'],v['arm'],v['tensor']].append(v)
    for k,data in index.items():
        totals.append(dict(build=k[0],shape=k[1],arm=k[2],tensor=k[3],passes=len(data),
            pct=100*sum(r['equal'] for r in data)/sum(r['n'] for r in data),
            min_pct=min(r['pct'] for r in data),max_pct=max(r['pct'] for r in data),
            max_c=max(r['max_c'] for r in data),max_golden=max(r['max_golden'] for r in data)))
    write('accuracy_nonself',totals)
    print('PASS',len(raw)//3,'full outputs + KV vs Torch and C,',len(plans),'programs,',len(matrices),'matrix certificates')

if __name__=='__main__':run(sys.argv[1:])
