"""Extract deidentified numeric results from complete device logs."""
from collections import defaultdict
from hashlib import sha256
import argparse
from pathlib import Path
import json
import re
import sys

from approve import validate, contract
from summary import MATRIX, SPECS, METRICS, write, compute
from restore import META

GOLD = ['omvalid2', 'olvalid', 'ouvalid']
NS_NAMES = {'chip.run.runner_run.device_wall':'device', 'chip.run':'wall',
            'chip.run.bind':'bind','chip.run.prepare_execution':'prepare',
            'chip.run.publish_image':'image','chip.run.runner_run':'runner'}


def fingerprint(p,build):
    fixture=next(p.glob('fixture_*.pt.sha256')).read_text().split()[0]
    binaries={Path(path).name:digest for digest,path in
              (s.split('  ') for s in (p/(build+'.sha')).read_text().splitlines())}
    key=(p/(build+'.artifact')).read_text().strip()
    assert re.fullmatch('[0-9a-f]{64}',key)
    return dict(fixture=fixture,artifact=key,host=binaries['libhost_runtime.so'],
                aicpu=binaries['libaicpu_kernel.so'],callable_sha=binaries['callable.bin'])


def parse_times(data,info):
    output=defaultdict(dict)
    for line in data.splitlines():
        if '[STRACE] ' not in line:continue
        d=contract.kvs(line.split('[STRACE] ',1)[1])
        k=NS_NAMES.get(d.get('name'))
        if k is None:continue
        j=d['inv']
        assert j>0 and d['dur']>=0 and k+'_ns' not in output[j]
        output[j][k+'_ns']=d['dur']
        if k=='device':
            assert d['dev_id']==info['device']
            ticks=d['dev_end_cycle']-d['dev_start_cycle']
            assert ticks>0 and d['dev_cnt_hz']==50000000 and abs(d['dur']-ticks*20)<=1
            output[j].update(hz=d['dev_cnt_hz'],cycles=ticks)
    assert sorted(output)==list(range(1,info['n']+1))
    for j,r in sorted(output.items()):
        assert len(r)==len(METRICS)+2 and r['wall_ns']>=r['device_ns']>0
        yield dict(inv=j,hot=int(j>5),hz=r['hz'],cycles=r['cycles'],
                   **{m+'_ns':r[m+'_ns'] for m in METRICS})


def parse_kernels(data):
    codes={}
    for line in data.splitlines():
        if 'Callable code:' not in line: continue
        d=contract.kvs(line)
        v=(d['code_bytes'],d['code_fnv1a64'])
        assert codes.setdefault(d['func_id'],v)==v
    assert sorted(codes)==list(range(37)),len(codes)
    return codes


def checks(lines,meta,raw):
    anchor=next(l.split()[2] for l in lines if l.startswith('ORACLE O4 '))
    anchor_dir=raw/Path(anchor).relative_to('logs')
    assert anchor_dir.is_dir() and anchor_dir.parent.name.endswith('_O4')
    self_id=(raw/meta['tag']/meta['folder'])==anchor_dir.parent
    for l in lines:
        if not l.startswith('DIRECT '):continue
        _,step,tensor,n,eq,worst,avg,ok=l.split()
        key=f'CHECK {step} {tensor} {n} '
        _,_,_,_,maximum,mae,passed=next(x for x in lines if x.startswith(key)).split()
        assert ok==passed=='PASS'
        yield dict(tag=meta['tag'],arm=meta['arm'],shape=meta['shape'],mode=meta['mode'],
                   order=meta['order'],iteration=int(step),tensor=tensor,count=int(n),
                   equal_o4=int(eq),max_abs_o4=float(worst),mae_o4=float(avg),
                   max_abs_torch=float(maximum),mae_torch=float(mae),self_ref=int(self_id and step=='1'),
                   torch_pass=1,o4_pass=1,preserved=3606446080 if tensor!='out' else 0)


def collect(raw,out,partial=False):
    qualified={}
    for tag in GOLD:
        path=raw/tag/'qualified.json'
        if partial and not path.exists(): continue
        for key,res in json.loads(path.read_text()).items():
            assert key not in qualified
            qualified[key]=res
    assert qualified
    calls,accuracy,receipts,hbm,threads=[],[],[],[],[]
    identities={}
    sources={}
    kernels={}
    references={}
    fixtures={}
    def process(info,arm,p):
        result=validate(info,arm,p,raw)
        build=result['build']
        f=fingerprint(p,build)
        gold=info['mode']=='gold'
        seq=info['shape']
        assert (info['seed'],info['seq'])==SPECS[seq] and p.parent.name==info['tag']
        meta=dict(tag=info['tag'],arm=arm,shape=seq,order=int(p.name.split('_')[0]),
                  build=build,mode=info['mode'],folder=p.name,n=info['n'])
        identity=(seq,arm)
        assert fixtures.setdefault(seq,f['fixture'])==f['fixture']
        data=(p/'full.log').read_text(errors='replace')
        assert (p/'full.log').read_bytes()==(p/'stdout.log').read_bytes()+(p/'stderr.log').read_bytes()
        assert 'verified prebuilt callable '+f['artifact'][:10] in data
        codes=parse_kernels(data)
        assert kernels.setdefault(build,codes)==codes
        blob_id=sha256(json.dumps(codes,sort_keys=True).encode()).hexdigest()
        lines=(p/'stdout.log').read_text().splitlines()
        selector,chosen=next(l.split()[1:] for l in lines if l.startswith('SELECTOR '))
        evidence=(p/'events.log').read_text(errors='replace')
        observed=re.findall('Config: threads=(\\d+), cores=(\\d+), cores_per_thread=(\\d+)',evidence)
        if gold:
            proof=qualified[p.relative_to(raw).as_posix()]
            assert result==proof and identity not in identities
            identities[identity]=f
            assert len(observed)==info['n']
            for j,(t,cores,share) in enumerate(observed,1):
                assert int(t)==int(arm[-1]) and int(cores)==72
                threads.append(dict(tag=info['tag'],arm=arm,shape=seq,rep=j,selector=selector,
                                    configured=chosen,threads=t,cores=cores,cores_per_thread=share))
            for line in lines:
                if not line.startswith('HBM '):continue
                _,at,_,total,_,free,_,used=line.split()
                assert int(used)==int(total)-int(free)
                hbm.append(dict(tag=info['tag'],arm=arm,shape=seq,point=at,total=int(total),used=int(used)))
        else:
            assert info['mode']=='verify' and f==identities[identity]
            assert not (p/'model').exists() and not (p/'trace').exists()
        ref=next(line.split()[2] for line in lines if line.startswith('ORACLE O4 '))
        assert references.setdefault(seq,ref)==ref
        assert ref.startswith('logs/') and ref.endswith('_O4/round_1')
        accuracy.extend(checks(lines,meta,raw))
        receipts.append(dict(**meta,selector=selector,selected=chosen,**f,code_id=blob_id,
                             upstream=META.get(build,[''])[0],reference=ref.split('/',1)[1]))
        return meta,f,data
    for t in sorted({key.split('/')[0] for key in qualified}):
        for info,lab,p in contract.records(raw,t):
            assert info['mode']=='gold'
            process(info,lab,p)
    assert len(identities)==len(qualified)
    for family,plan in MATRIX.items():
        for i,block in enumerate(plan,1):
            tag=block['tag']
            if partial and not (raw/tag/'run.log').exists():continue
            if family=='upstream':
                assert 'SIMPLER_DEVICE_STRACE_ENABLE=1' in (raw/tag/'run.log').read_text()
            rows=list(contract.records(raw,tag))
            assert [lab for info,lab,p in rows]==block['order']
            assert len({item[0]['device'] for item in rows})==1
            for info,lab,p in rows:
                assert info['mode']=='verify' and info['n']==block['rounds'] and info['shape']==block['shape']
                meta,f,data=process(info,lab,p)
                for rec in parse_times(data,info):
                    calls.append(dict(family=family,tag=tag,rep=i,order=meta['order'],arm=lab,
                                      shape=info['shape'],seed=info['seed'],seq=info['seq'],
                                      fixture=f['fixture'],**rec))
    # In-core binaries must agree throughout the same-pin comparisons.
    for peers in ('O S V C F D2','U R'):
        codes=[kernels[x] for x in peers.split() if x in kernels]
        if codes:assert all(c==codes[0] for c in codes)
    incores=[dict(build=build,index=i,bytes=n,fnv1a64=h)
             for build,items in sorted(kernels.items()) for i,(n,h) in sorted(items.items())]
    tables=compute(calls,partial=partial)
    for k,rows in dict(calls=calls,accuracy=accuracy,receipts=receipts,hbm=hbm,
                       threads=threads,kernels=incores,**tables).items():
        write(out/(k+'.csv'),rows)
    print('Verified',len(calls),'calls',len(threads),'gold executions',len(accuracy),'tensor comparisons')
    for v in tables['summary']:
        print(v['family'],v['arm'],v['n'],*(round(v[k],5) for k in ['device_p50','device_p95','wall_p50']))
    print('Distinct 37-kernel manifests',len({r['code_id'] for r in receipts}))


if __name__=='__main__':
    if not __debug__:raise ValueError('Run without -O')
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('raw',type=Path)
    ap.add_argument('out',type=Path)
    ap.add_argument('--partial',action='store_true')
    a=ap.parse_args()
    collect(a.raw,a.out,a.partial)
