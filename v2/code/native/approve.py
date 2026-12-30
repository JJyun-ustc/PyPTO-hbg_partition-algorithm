"""Approve the measured binaries only after checking all of the native gold records."""
from pathlib import Path
from hashlib import sha256
import sys
import json
import re

ROOT=Path(__file__).resolve().parents[1]
WORK=ROOT/'work'
sys.path.insert(0, str(ROOT/'bench'))
import contract
import kernels


def validate(info, lab, p, logs):
    assert lab in ('O4','S4','U4','L5','R4','R5','V4','C4','C6','D4','D6','F4','F6')
    build=lab[0] if lab[0]!='D' else 'D2'
    assert info['version']=='D2'
    actual,arm,stdout,data,ev=contract.base_checks(dict(info,version=build),lab,p)
    assert actual==build and lab==arm
    selector='default' if arm in ('O4','S4','U4','R5','L5') else 'explicit'
    picked=re.findall(r'^SELECTOR (\w+) (\d+|absent)$',stdout,re.M)
    allowed={'absent'} if build=='L' else ({'0',arm[-1]} if selector=='default' else {arm[-1]})
    assert picked and all(kind==selector and t in allowed for kind,t in picked),(p,picked)
    ref='native_{seed}_{seq}_O4'.format(**info)
    ref_file=logs.parent/'refs'/ref
    folder=ref_file.read_text().strip() if ref_file.exists() else (
        next(line.split()[2] for line in stdout.splitlines() if line.startswith('ORACLE O4 ')))
    if logs.resolve()==(WORK/'logs').resolve():
        assert ref_file.is_file()
    assert re.fullmatch('logs/[A-Za-z0-9_]+/[0-9]+_O4/round_1',folder)
    assert stdout.splitlines().count('ORACLE O4 '+folder)==(info['n'] if info['mode']=='gold' else 1)
    if info['mode']!='gold':
        return dict(arm=arm,build=build)
    for j in range(1,info['n']+1):
        for name,num in [('out',81920),('k_cache',655360),('v_cache',655360)]:
            assert (p/f'round_{j}'/(name+'.i16')).stat().st_size==num*2
            if j==1:
                assert (p/'round_1'/(name+'.torch.i16')).stat().st_size==num*2
    if build in ('C','F','D2'):
        return contract.check_gold(info,lab,p)
    return dict(build=build,arm=lab,passes=info['n'],shape=info['shape'],plans=[],certs=[])


def approve(tag,tags):
    assert __debug__ and tags and len(set(tags))==len(tags)
    logs=WORK/'logs'
    dest=logs/tag
    out={}
    pending={}
    contract.mutation_tests()
    for label in ('O','V','S','D2'):
        kernels.check(WORK,label)
    for t in tags:
        for info,lab,p in contract.records(logs,t):
            assert info['mode']=='gold'
            result=validate(info,lab,p,logs)
            build=result['build']
            if build in ('L','R','U'):
                kernels.check(WORK,build)
            assert (p/(build+'.sha')).read_bytes()==(logs/(build+'.sha')).read_bytes()
            assert (p/(build+'.artifact')).read_bytes()==(logs/(build+'.artifact')).read_bytes()
            digest=sha256((p/(build+'.sha')).read_bytes()).hexdigest()
            fixture='fixture_{seed}_{seq}.pt.sha256'.format(**info)
            assert (p/fixture).read_bytes()==(WORK/'tmp'/fixture).read_bytes()
            fhash=(p/fixture).read_text().split()[0]
            gate=WORK/'native_gates'/f"{digest}_{lab}_{info['shape']}_{fhash}"
            assert gate not in pending
            pending[gate]=p
            out[str(p.relative_to(logs))]=result
            print('QUALIFIED',t,p.name,info['shape'],info['n'])
    assert pending
    (dest/'qualified.json').write_text(json.dumps(out,indent=2)+'\n')
    for gate,p in pending.items():
        gate.write_text(str(p)+'\n')
    print('GOLD PASS',len(out),sum(x['passes'] for x in out.values()))


if __name__=='__main__':
    approve(sys.argv[1],sys.argv[2:])
