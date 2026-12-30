"""Audit the scope, screening decisions and the per-launch checks from source logs."""
from common import *
def screening():
    cfg=json.loads(read(BASE/'code'/'experiments.json'))
    pp=cfg['groups']
    order=[k['tag'] for k in cfg['replay']]
    versions=['D0','D1','D2']
    kept=versions[0]
    selected=[dict(version=kept,prior='',pairs=0,wins='',adopt=1,keep=kept,screen_pass='',chain_pass=1)]
    comparisons=rows('pairs')
    fixed_replay=RAW!=(BASE/'evidence'/'raw').resolve()
    chain=True
    for i in [1,2]:
        name='x'+str(i)
        checks=[r for r in comparisons if r['family']==name]
        assert len(checks)==2 and [r['tag'] for r in checks]==pp[name]
        assert all(r['base']==kept+'D6' and r['candidate']==versions[i]+'D6' for r in checks)
        wins=sum(float(r['dev_p50_us'])>0 for r in checks)
        old=kept
        assert order.index(pp[name][-1])<order.index(pp['p'+str(i)][0])
        # Replay a fixed set of builds and orders, even if a fresh screen would reject the candidate.
        kept=versions[i]
        chain=chain and wins==2
        if not fixed_replay:assert chain,('eligibility',i,wins)
        selected.append(dict(version=versions[i],prior=old,pairs=2,wins=wins,adopt=1,keep=kept,
                             screen_pass=int(wins==2),chain_pass=int(chain)))
    write('selection',selected)
    print('Frozen campaign',kept,'screen chain',chain,'replay',fixed_replay)
    return kept

def validate():
    cfg=json.loads(read(BASE/'code'/'experiments.json'))
    pp=cfg['groups']
    seq={k['tag']:k['command'].split() for k in cfg['replay']}
    order=list(seq)
    all_tags=cfg['gold']+cfg['l1']+cfg['control']+cfg['audit']+cfg['micro']+cfg['overhead']+sum(pp.values(),[])
    assert len(all_tags)==len(set(all_tags))
    launched={t for t,c in seq.items() if c[1] in ('bench/run.sh','bench/cost.sh','bench/micro.sh')}
    assert set(all_tags)==launched
    distinct=['D0','D1','D2']
    kept=screening()
    v=kept[-1]
    assert set(k for k in pp if k[0] in 'sd')=={'s'+v,'d'+v}
    assert {'a0','a1','a2','p0','p'+v}.issubset(pp)
    assert len(cfg['l1'])==6 and len(cfg['control'])==6
    assert len(cfg['overhead'])==len(cfg['audit'])==3
    summary=[]
    plan={(x['tag'],x['label']):x for x in rows('prediction') if x['phase']=='2'}
    for r in rows('layers_mean'):
        job='audit'+(r['tag'][-1] if r['tag'][-1].isdigit() else '0')
        a=plan[job,r['label']]
        assert a['build']==r['build']
        summary.append(dict(tag=r['tag'],label=r['label'],from_audit=job,lb_plan=a['lb'],calendar=a['period'],
                         lb_frozen=r['lb'],i_obs=r['ii'],residual=float(r['ii'])-int(a['period'])))
    write('calibration',summary)
    gate=approved()
    cases=Counter()
    rounds=[]
    all_checks=[]
    auth=[]
    for tag in order:
        if tag not in launched or tag in cfg['micro']:continue
        for info,lab,p in source(tag):
            mode=info['mode']
            arm=lab[-2:]
            if mode=='overhead':
                build=arm[0] if arm.startswith('C') else info['version']
                ev=read(p/'events.log')
                stdout=read(p/'stdout.log')
            else:
                build,arm,stdout,_,ev=base_checks(info,lab,p)
            if mode=='gold':
                assert (tag+'/'+p.name) in gate
                cases[build,arm,info['shape']]+=info['n']
            expected=info['n'] if mode=='gold' else 1
            device=info['device']
            assert 'a2a3|Ascend910_9392|Ascend910_93' in read(RAW/tag/'run.log')
            found=[x for x in stdout.splitlines() if x.startswith(('DIRECT ','CHECK ','PRESERVE '))]
            assert len(found)==8*expected and '[qwen] PASSED' in stdout
            for line in found:
                a=line.split()
                obj=dict(tag=tag,label=lab,build=build,arm=arm,mode=mode,shape=info['shape'],step=a[1],test=a[0],tensor=a[2],n=a[3])
                if a[0]=='PRESERVE':
                    assert a[4]=='bits_equal=1' and a[3]=='3606446080'
                else:
                    assert a[-1]=='PASS'
                    obj.update(max_abs=a[-3],mae=a[-2])
                    if a[0]=='DIRECT':obj['bit_equal']=a[4]
                all_checks.append(obj)
            if mode not in ('verify','overhead') and build=='D2':
                trace=fields(ev,'V2-cohort')
                team=int(arm[-1])-1
                assert len(trace)==team*info['n']
                for i in range(info['n']):
                    batch=trace[i*team:(i+1)*team]
                    assert sorted(x['id'] for x in batch)==list(range(team))
                    retry=sum(x['retry'] for x in batch)
                    need=0 if arm[0] in 'BKY' else 40
                    assert all(x['retry']==0 or x['id']==0 for x in batch)
                    assert all(x['launch']+retry==need for x in batch)
                    auth.append(dict(tag=tag,label=lab,mode=mode,team=team,iteration=i+1,enabled=int(need>0),
                                     launch=batch[0]['launch'],retry=retry))
            rounds.append(dict(tag=tag,label=lab,mode=mode,build=build,arm=arm,shape=info['shape'],
                   n=info['n'],readbacks=expected,logical_dev=device,HBM=max([int(l.split()[-1]) for l in stdout.splitlines() if l.startswith('HBM ')],default='')))
    for b in ['C','F']+distinct:
        for t in '46':
            key=(b,(b[0] if b in 'CF' else 'D')+t)
            assert cases[key+('m',)]>=(1 if b=='F' else 3)
            for inp in ('s','d'):
                assert cases[key+(inp,)]>=1
            if b!='F':
                assert cases[key+('w',)]>=1
    for b in distinct:
        assert all(cases[b,a+'6','m']>=1 for a in 'BKSGMTAPY')
        assert cases[b,'T6','w']>=1
    assert sum(x['readbacks'] for x in rounds)*8==len(all_checks)
    write('reads',rounds)
    write('checks',all_checks)
    write('cohorts',auth)
    print('Grade and timing launches',len(rounds),'readbacks',len(all_checks)//8,
          'including main & supplementary accuracy',sum(cases.values()),'cohort calls',len(auth))
if __name__=='__main__':validate()
