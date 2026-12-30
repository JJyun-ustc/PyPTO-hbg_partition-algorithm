"""Recheck immutable copies of build, approval, launch and input identities."""
from common import *
def receipts():
    cfg=json.loads(read(BASE/'code'/'experiments.json'))
    seq=cfg['replay']
    tags=[r['tag'] for r in seq]
    assert len(tags)==len(set(tags))
    inputs=read(RAW/'inputs/fixtures.log')
    known={}
    cases=[]
    builds=[]
    flags={}
    approvals={}
    failures=[]
    for j in seq:
        tag=j['tag']
        command=j['command'].split()
        folder=RAW/tag
        script=command[1]
        if script=='bench/build.sh':
            v=command[2]
            assert v not in known
            key=read(folder/(v+'.artifact')).strip()
            files=read(folder/(v+'.sha')).splitlines()
            assert len(files)==3 and re.fullmatch('[0-9a-f]{64}',key)
            assert files[-1].endswith('/'+key+'/callable.bin')
            assert 'BUILT '+v in read(folder/'build.log')
            known[v]=(sha(folder/(v+'.sha')),sha(folder/(v+'.artifact')))
            builds.append(dict(tag=tag,build=v,manifest=sha(folder/'sources.sha256'),key=key,
                  aicpu=files[0][:64],host=files[1][:64],callable=files[2][:64]))
        if script=='bench/flags.sh':
            match=json.loads(read(folder/'selected.json'))
            assert set(match)==set(command[3:])
            assert 'SAME FLAGS' in read(folder/'flags.log')
            for build,units in match.items():assert flags.setdefault(build,units)==units
        if script=='bench/preflight.sh':
            assert 'HOST TESTS PASS' in read(RAW/command[-1]/'host.log')
            log=read(folder/'preflight.log')
            assert 'PREFLIGHT PASS' in log and 'KERNEL MANIFEST PASS 37 entries' in log
        if script=='bench/approve.sh':
            db=json.loads(read(folder/'qualified.json'))
            assert {rel.split('/')[0] for rel in db}==set(command[3:])
            assert all(tags.index(t)<tags.index(tag) for t in command[3:])
            for z in db.values():
                k=(z['build'],z['arm'],z['shape'])
                approvals.setdefault(k,tag)
        if script not in ('bench/run.sh','bench/cost.sh'):continue
        assert command[-1]=='$TASK_DEVICE'
        for info,lab,p in source(tag):
            mode=info['mode']
            arm=lab[-2:]
            v=arm[0] if arm[0] in 'CF' else (lab[:-2] if mode!='overhead' and len(lab)>2 else info['version'])
            assert (sha(p/(v+'.sha')),sha(p/(v+'.artifact')))==known[v]
            fix,=p.glob('fixture*.sha256')
            name=f"fixture_{info['seed']}_{info['seq']}.pt"
            assert fix.name==name+'.sha256'
            assert read(fix).strip() in inputs
            labels=command[4:-1] if mode=='overhead' else command[7:-1]
            assert labels[int(p.name.split('_')[0])-1]==lab
            if mode!='overhead':
                assert (command[2:7]==[tag,info['version'],mode,str(info['n']),info['shape']]),j
            gate='self-test' if mode=='gold' else approvals[v,arm,info['shape']]
            ev=read(p/'events.log')
            errors=[l for l in ev.splitlines() if re.search(r'\[(ERROR|FATAL)',l)]
            unexpected=[l for l in errors if not re.search(r'Init: complete .+requested=(\d+) written=\1 bytes',l)]
            if unexpected:failures.append((p,unexpected[:1]))
            cases.append(dict(tag=tag,lab=lab,mode=mode,build=v,arm=arm,prior_approval=gate,shape=info['shape'],
                seed=info['seed'],seq=info['seq'],fixture=read(fix)[:64],device=info['device'],n=info['n'],
                severity_count=len(errors),other_count=len(unexpected)))
    assert not failures,failures[:3]
    assert set(flags)==set(known)
    shared=set.intersection(*(set(z) for z in flags.values()))
    assert all(flags[b][u]==flags['C'][u] for b in flags for u in shared)
    assert len(shared)>=4
    write('binary_receipts',builds)
    write('launch_receipts',cases)
    print(len(known),'builds',len(shared),'flag sets',len(cases),'launches',len(approvals),'approval keys')
if __name__=='__main__':receipts()
