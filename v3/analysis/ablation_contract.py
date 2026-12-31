"""Audit four-arm contrasts using only executed screens from frozen sources and loaded programs.
A balanced factorial contrast estimates implementations, not a decomposition of cycle counters.
"""
from common import *
from series import ORDER
from itertools import combinations
from functools import lru_cache
K=tuple(range(21,33))+(34,)
# width is a runtime selection, all other entries are the declared compile fields.
# Rows are 00,10,01,11 in the first eight panels. The last two are ordered alternatives.
BATCH=dict(role='mt',static='ay',assist='i2x',lazy='i1c',reuse='i2c',pipe='kg',dispatch='kg',projection='ko',cut='wu',terminal='i2f')
PANELS={
 'role':('ZP06 ZM16 ZT16 ZX16',dict(PREP=(0,3,0,3),TAIL=(0,0,1,1)),(),0),
 'static':('ZU06 ZA6 ZY6 ZAY6',dict(STATIC=(0,1,0,1),YIELD=(0,0,1,1)),(),6),
 'assist':('ZWM16 ZWEM16 ZWM26 ZWEM26',dict(PASS=(0,32,0,32),PREP=(3,3,5,5)),(),5),
 'lazy':('ZB6 ZCL6 ZCA6 ZCLA6',dict(PASS=(0,4,8,12)),(),5),
 'reuse':('ZWK6 ZWH6 ZWKL6 ZWHL6',dict(CACHE=(1,0,1,0),PASS=(0,0,4,4)),(),2),
 'pipe':('ZKS26 ZKA26 ZKS36 ZKA36',dict(PIPE=(1,2,3,4)),K,13),
 'dispatch':('ZTP6 ZKA26 ZTP4 ZKA24',dict(PIPE=(0,2,0,2),width=(6,6,4,4)),K,13),
 'projection':('ZKA26 ZKO6 ZKA24 ZKO4',dict(PIPE=(2,10,2,10),width=(6,6,4,4)),(13,14),2),
 'cut':('ZU06 ZW16 ZWC6 ZW26',dict(CUT=(0,3,4,5)),(),0),
 'terminal':('ZKA26 ZFD16 ZFD26 ZFD36',dict(TUNE=(0,12,4,8)),(0,11,12),7)
}

@lru_cache(None)
def source(q):
    d=json.loads((ROOT/'code/v3/arms'/(q+'.json')).read_bytes())
    assert d['label']==q and d['flags']['DIAG']==0
    data={}
    for k,r in d['overlays'].items():
        p=ROOT/'code/v3/revisions'/r['revision']/k
        data[k]=p.read_bytes()
        assert sha(data[k])==r['sha256']
    return d['flags'],data
def collapse(data):
    lines=data.decode('utf8').splitlines(keepends=True)
    i=removed=0
    kept=[]
    while i<len(lines):
        s=lines[i]
        if s.strip()in ('#if V3_STATIC || V3_YIELD','#if (V3_STATIC || V3_YIELD) && V3_DIAG'):
            depth=1
            while depth:
                i+=1
                d=lines[i].strip()
                assert not(depth==1 and d.startswith(('#else','#elif')))
                depth+=int(d.startswith('#if'))-int(d.startswith('#endif'))
            removed+=1
        else:
            s=s.replace('#if SIMPLER_ORCH_PROFILING || SIMPLER_SCHED_PROFILING || V3_DIAG',
                        '#if SIMPLER_ORCH_PROFILING || SIMPLER_SCHED_PROFILING')
            s=s.replace('#if V3_PREP || V3_TAIL || V3_STATIC || V3_YIELD','#if V3_PREP || V3_TAIL')
            kept.append(s)
        i+=1
    return removed,''.join(kept).encode()

def zero():
    # A textual check on the four touched translation inputs. Both region
    # features and diagnostics are zero in the unmodified control.
    names='ZU0 ZA ZY ZAY'.split()
    base,one,both_y,both=map(source,names)
    assert one[1]==both_y[1]==both[1]
    assert all(base[0][k]==0 for k in ('STATIC','YIELD','DIAG'))
    a=base[1];b=one[1]
    assert set(a)<set(b) and {Path(k).name for k in set(b)-set(a)}=={'v3_region.h','v3_rows.h'}
    assert sum(x.count(b'#include "v3_rows.h"')for x in b.values())==1
    assert not any(b'v3_rows.h'in x or b'v3_region.h'in x for x in a.values())
    out=[]
    for k in sorted(a):
        if a[k]==b[k]:continue
        n,s=collapse(b[k])
        assert n and s==a[k],k
        out.append(dict(path=k,guards=n,disabled=sha(s),baseline=sha(a[k]),active_source=sha(b[k])))
    assert len(out)==4 and sum(r['guards']for r in out)==10
    return out

def pipeline():
    out=[]
    for label,n_a,n_b in (('ZKS2',16,2),('ZKA2',1,2),('ZKS3',16,3),('ZKA3',1,3)):
        inputs=source(label)[1]
        rows=[]
        for name,data in sorted(inputs.items()):
            if not re.search(r'/(gate|up|down)_proj(_\d+)?\.cpp$',name):continue
            s=data.decode('utf8')
            counts=[len(re.findall(p,s))for p in (r'\bAT at\d+\(',r'\bBT bt\d+\(',
                r'TLOAD\(at',r'TLOAD\(bt',r'TMATMUL\(',r'TMATMUL_ACC\(')]
            assert counts==[n_a,n_b,n_a,16,1,63]
            rows.append(dict(build=label,path=name,a_objects=n_a,b_objects=n_b,a_loads=n_a,b_loads=16,
                            mma=1,acc=63,digest=sha(data)))
        assert len(rows)==13
        out+=rows
    return out

def audit(full=True):
    designs={s['id']:s for s in json.loads(ORDER.read_bytes())}
    lib=matrix(read('build_incore'),['arm','id'])
    ledger=matrix(read('build_images'),['arm'])
    ex=matrix(read('elf_fields'),['build'])
    if full:
        obs=matrix(read('trial_process_us'),['tag','arm'])
        receipts=matrix(read('run_receipts'),['tag','arm'])
    rows=[];sources=[];diffs=[]
    for b,(qs,flags,kernels,count)in PANELS.items():
        arms=qs.split()
        spec=designs[BATCH[b]]
        factor=b not in ('terminal','cut')
        assert set(arms)<=set(spec['arms']) and spec['kind']=='screen' and spec['n']==25
        shared=[r for r in spec['rows']if set(arms)<=set(r['order'])]
        assert len(shared)==(4 if b in ('pipe','reuse')else 2)
        registered=arms in spec.get('factors',[])
        assert registered==(factor and b not in ('dispatch','projection'))
        names=[q[:-1]for q in arms]
        compiled=[dict(source(q)[0],width=int(a[-1]))for a,q in zip(arms,names)]
        changed={k:tuple(x[k]for x in compiled)for k in compiled[0]if len({x[k]for x in compiled})>1}
        assert changed==flags,(b,changed)
        src=[source(q)[1]for q in names]
        ps=sorted(set().union(*(set(o)for o in src)))
        n=0
        for k in ps:
            h=[sha(o[k])if k in o else 'inherited' for o in src]
            if len(set(h))==1:continue
            n+=1
            sources.append(dict(axis=b,batch=BATCH[b],path=k,arms=qs,**{'s'+str(i):v for i,v in enumerate(h)}))
        assert n==count,(b,n,count)
        for i,(q,a)in enumerate(zip(names,arms)):
            sig=ledger[q,]
            assert sig['pin']==ledger['F',]['pin'] and sig['flags_diff']=='0'
            assert ex[q,]['load_sha']==ex['F',]['load_sha']
            if full:
                for r in shared:
                    x=obs[r['tag'],a];y=receipts[r['tag'],a]
                    assert x['batch']==BATCH[b] and int(x['slot'])==r['order'].index(a)+1
                    assert x['n']==y['n']=='25' and y['binary_receipt']==sig['stamp']
        for i,j in combinations(range(4),2):
            left=names[i];right=names[j]
            changed=[]
            for x in range(37):
                a=lib[left,str(x)];c=lib[right,str(x)]
                assert a['directions']==c['directions']
                if a['binary']!=c['binary']:changed.append(x)
            assert tuple(changed)==(kernels if left!=right else ()),(b,left,right,changed)
            u=ledger[left,];v=ledger[right,]
            assert (u['stamp']==v['stamp'])==(left==right)
            diffs.append(dict(axis=b,batch=BATCH[b],base=arms[i],candidate=arms[j],width_only=int(left==right),
                changed=len(changed),ids=' '.join(map(str,changed)),executor_load_equal=1,
                directions_equal=1,same_aicpu=int(u['aicpu']==v['aicpu']),same_receipt=int(u['stamp']==v['stamp'])))
        rows.append(dict(axis=b,batch=BATCH[b],common=len(shared),tags=' '.join(r['tag']for r in shared),
            declared_factor=int(registered),arms=qs,mode='2x2'if factor else 'ordered',n=spec['n'],
            axes=' '.join(k+'='+','.join(map(str,x))for k,x in flags.items()),
            files=n,varying_kernels=' '.join(map(str,kernels)),images=len(set(names))))
    return dict(panel=rows,source=sources,pairs=diffs,disabled=zero(),pipe=pipeline())
def run():
    data=audit()
    for k,v in data.items():write('ablation_'+k,v)
    print('Verified ablation panels',[(k,len(v))for k,v in data.items()])
if __name__=='__main__':run()
