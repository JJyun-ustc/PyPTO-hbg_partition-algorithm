"""Independent BF16 comparison of every stored qualification round, plus a receipt census.
KV outside touched rows is checked on the runner before the copy is released.
"""
from common import *
sys.path.append(str(ROOT/'scripts'))
from unpack import stored,available
from functools import lru_cache
# A single verification subprocess reads a closed, verified extraction.
# Preclude re-decoding the same immutable tensor for each reference and digest.
if os.environ.get("V3_COMPACT")=="1":stored=lru_cache(maxsize=48)(stored)
import numpy as np
SHAPES={'m':(1234,3500),'s':(2027,2049),'d':(7301,2113),'w':(9413,2057),'e':(13017,3167)}
SIZES=dict(out=81920,k_cache=655360,v_cache=655360)
def bits(p):
    return np.frombuffer(stored(p),dtype='<u2')
def floats(b):
    x=(b.astype('<u4')<<16).view('<f4')
    assert np.isfinite(x).all()
    return x.astype(np.float64)
def stats(a,b,n):
    assert a.size==b.size==n
    x=floats(a);y=floats(b)
    gap=np.abs(x-y)
    tolerance=.1+.05*np.abs(y)
    ratio=gap/tolerance
    assert np.all(gap<=tolerance)
    return dict(equal=int((a==b).sum()),mx=float(gap.max()),mae=round(float(gap.mean()),12),
                ratio=round(float(ratio.max()),10),arg=int(ratio.argmax()))
def compare(item,tensor,ref,gold,line):
    b=bits(tensor)
    assert b.size==item['size']
    errors=stats(b,bits(ref),b.size)
    assert abs(float(line[-2])-errors['mae'])<2e-7 and abs(float(line[-3])-errors['mx'])<2e-7
    if not gold:assert int(line[4])==errors['equal']
    return dict(**item,against='torch' if gold else 'C4',**errors,
        data_sha=sha(stored(tensor)),target_sha=sha(stored(ref)))
def census(run_files):
    results=[];samples=[];receipts=[];memory=[]
    builds={};fingerprints=defaultdict(set)
    ok=set()
    files=['guard.py','all_layers.py','layered.py','paired.py']
    comparator=sha(''.join(sha((ROOT/'code/bench'/f).read_bytes())+'  '+f+'\n' for f in files).encode())
    # The public export ships comparison records with content digests, without the tensor arrays.
    # Only this explicit format suppresses the BF16 element re-read.
    public=(ROOT/'evidence'/'PUBLIC.json').is_file()
    if public:
        assert json.loads((ROOT/'evidence'/'PUBLIC.json').read_bytes())['tensors']=='receipts_only'
        recorded=matrix(read('bf16_certificates',ROOT/'evidence'),['tag','label','step','tensor','against'])
        print('PUBLIC: checking tensor receipts and numeric summaries, no stored tensor elements.')
    for f in sorted(RAW.glob('*/*.artifact')):
        label=f.stem
        assert label not in builds,label
        c=f.with_suffix('.sha')
        builds[label]=(f.read_bytes(),c.read_bytes())
        assert len(c.read_text().splitlines())>=3
    for path in run_files:
        tag=path.parent.name
        lines=path.read_text(errors='replace').splitlines()
        if 'FINISHED '+tag not in lines:continue  # failed jobs have a separate disposition
        for info,label,p in ct.records(RAW,tag):
            data=(p/'stdout.log').read_text(errors='replace')
            z=data.splitlines()
            cases=[l.split() for l in z if l.startswith('CASE ')]
            if not cases:raise ValueError(str(p))
            _,build,arm,mode,device,n,seed,seq,_,probe=one(cases)
            k=info['shape'];n=int(n)
            assert (int(seed),int(seq))==SHAPES[k]==(info['seed'],info['seq'])
            assert str(info['device'])==device and info['mode']==mode and info['n']==n
            assert 'verified prebuilt callable' in data and '[qwen] PASSED' in data
            assert 'Traceback' not in data
            digest=one(p.glob('fixture_*.pt.sha256')).read_text().split()[0]
            fingerprints[k].add(digest)
            key=(p/(build+'.artifact')).read_bytes()
            stamps=(p/(build+'.sha')).read_bytes()
            assert builds[build]==(key,stamps),p
            assert key.strip() in stamps and len(key.strip())==64
            trial=dict(tag=tag,label=label,shape=k,build=build,arm=arm,mode=mode)
            guard=mode=='guard'
            gold=mode in ('gold','guard')
            compare_key=''
            if (p/'comparator.txt').exists():
                compare_key=(p/'comparator.txt').read_text().strip()
                assert compare_key==comparator
            if guard:
                assert n==(3 if k=='e' else 2) and probe=='False' and compare_key
                if not public:
                    listing=(p/'accepted.sha256').read_text().splitlines()
                    assert len(listing)==5+3*n+(6 if k=='e' else 3)
                    for line in listing:
                        f=p/line[66:]
                        assert f.resolve().is_relative_to(p.resolve()) and sha(stored(f))==line[:64]
                if k=='e':
                    assert 'DIRECTED changed-in-place' in z and 'DIRECTED relocated input-output prior-preserved' in z
            refs=[l.split()[1] for l in z if l.startswith('C_REF ')]
            expected='logs/q0e/1_C4/round_1' if k=='e' else 'logs/v3g'+k+'/1_C4/round_1'
            if k=='e':
                assert guard and refs==[expected,expected[:-1]+'2',expected]
            else:assert refs==[expected]*(n if gold else 1),(p,refs)
            base=RAW/expected.removeprefix('logs/')
            if not public:assert available(base/'out.i16')
            profile=mode.startswith('trace')
            cap=[l.split() for l in z if l.startswith('HBM ')]
            for fields in cap:
                assert len(fields)==8 and int(fields[3])==int(fields[5])+int(fields[7])
                memory.append(dict(**trial,point=fields[1],total=int(fields[3]),free=int(fields[5]),used=int(fields[7])))
            if mode in ('verify','guard'):assert not cap
            if gold:
                if not guard:assert [v[1] for v in cap]==['before_upload','after_upload','before_release']
                ok.add((build,arm,k))
            receipts.append(dict(**trial,n=n,checkpoints=n if gold else 1,probe=probe,profile=int(profile),
                fixture=digest,protocol=compare_key,binary_receipt=sha(stamps),callable_key=key.decode().strip(),
                hbm_max_sample=max((int(v[7]) for v in cap),default='')))
            for t in range(1 if gold else n,n+1):
                step=2 if k=='e' and t==2 else 1
                if gold:
                    reset='RESET %d KV=%s OUT=poison'%(t,'uploaded' if t==1 else 'restored')
                    assert reset+(' KVtouched=poison' if guard else '') in z
                    base=RAW/refs[t-1].removeprefix('logs/')
                for name,size in SIZES.items():
                    if name!='out':assert f'PRESERVE {t} {name} 3606446080 bits_equal=1' in z
                    item=dict(**trial,step=t,tensor=name,size=size)
                    for event in ('CHECK','DIRECT'):
                        line=one(l.split() for l in z if l.startswith(f'{event} {t} {name} {size} '))
                        assert line[-1]=='PASS' and all(math.isfinite(float(c)) for c in line[-3:-1])
                        results.append(dict(**item,against=event,mx=float(line[-3]),mae=float(line[-2]),
                                      same=int(line[4]) if event=='DIRECT' else ''))
                        if not gold:continue
                        if public:
                            who='torch' if event=='CHECK' else 'C4'
                            row=recorded.pop((tag,label,str(t),name,who))
                            assert all(str(v)==row[k] for k,v in item.items())
                            assert abs(float(line[-2])-float(row['mae']))<2e-7
                            assert abs(float(line[-3])-float(row['mx']))<2e-7
                            assert 0<=float(row['ratio'])<=1 and 0<=int(row['equal'])<=size
                            assert all(re.fullmatch('[a-f0-9]{64}',row[c]) for c in ('data_sha','target_sha'))
                            if who=='C4':assert int(line[4])==int(row['equal'])
                            for k in ('mae','mx','ratio'):row[k]=float(row[k])
                            samples.append(row)
                            continue
                        reference=(p/f'round_{step}'/(name+'.torch.i16') if event=='CHECK' else base/(name+'.i16'))
                        if event=='CHECK':assert stored(reference)==stored(base/reference.name)
                        samples.append(compare(item,p/f'round_{t}'/(name+'.i16'),reference,event=='CHECK',line))
    if public:assert not recorded
    assert set(fingerprints)==set(SHAPES) and all(len(f)==1 for f in fingerprints.values())
    for v in receipts:
        assert (v['build'],v['arm'],v['shape']) in ok,(v['tag'],v['label'])
    for datasets,stem in [(memory,'hbm_samples'),(receipts,'run_receipts'),(samples,'bf16_entries'),(results,'all_checks')]:
        write(stem,datasets)
    print('builds',len(builds),'arms',len(receipts),'qualifications',len(ok),'BF16 sections',len(samples),'checks',len(results))
    for key,sel in groups(samples,['against','tensor']).items():
        print(*key,'max',max(r['mx'] for r in sel),'max ratio',max(r['ratio'] for r in sel))
if __name__=='__main__':census(sorted(RAW.glob('*/run.log'),key=lambda p:p.parent.name.casefold()))
