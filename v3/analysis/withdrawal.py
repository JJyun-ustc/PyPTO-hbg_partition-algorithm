"""Replay the cutoff before testing the locked, pre-existing candidates.

Review/stopped holds an ordered insertion, never an alternative score source.
Round 3 had no ranked calls. The two successful preflight packs and both failed
CPU attempts remain in the private delivery and on the original work tree.
"""
from common import *
from series import ORDER,resolve
import shlex,interrupted

def bridge():
    stop=ROOT/'review/stopped'
    data=json.loads((stop/'withdrawn.json').read_bytes())
    archive=ROOT/'evidence/excluded/round3'
    off=data['records']
    jobs=json.loads((ROOT/'logs/queue.json').read_bytes())
    idx=[j['tag'] for j in jobs]
    split=idx.index(data['before'])
    assert split==1086 and idx[split-1]==data['after']=='exstorbxdat' and data['before']=='thawBest'
    labels=set(data['labels'])
    assert len(labels)==65 and len(off)==55
    assert not labels&{p.stem for p in (ROOT/'code/v3/arms').glob('*.json')}
    assert not any('pinR3' in j['lex'] for j in jobs)
    assert len({j['tag'] for j in jobs+off})==len(jobs)+len(off)
    assert {x[0] for x in json.loads((stop/'failures.json').read_bytes())}=={
        row['tag'] for row in off if row['status']!='completed (exit=0)'}=={'testR3K','buildZJ0','guR3Hd'}
    guards=[]
    for i,r in enumerate(off,split+1):
        words=r['command'].split()
        assert r['position']==i and (r['tag'] in words or (r['tag'].startswith('ex') and r['tag'][2:] in words))
        assert 'confirmed.sh' not in r['command'] and 'verify' not in words
        if r['npu']:
            assert words[1:5]==['code/bench/compete.sh',r['tag'],'V3','guard']
            assert words[-1]=='$TASK_DEVICE' and all(a[:-1] in labels for a in words[7:-1])
            guards.append(r)
    assert [a['tag'] for a in guards]==['guR3'+group+letter for group,shapes in [('K','msdwe'),('G','msdwe'),('H','msd')] for letter in shapes]
    assert all(a['status']=='completed (exit=0)' for a in guards[:-1])
    assert off[-1]==guards[-1] and guards[-1]['status']=='completed (exit=130)'
    for ch in ('K','G'):
        head=one(read(ch+'_guard_summary',stop))
        assert head['series']=='guR3'+ch
        assert {r['arm'] for r in read(ch+'_guard_arm',stop)}==set(head['arms'].split())
        assert [int(head[k])for k in ('widths','calls','arrays','comparisons','elements')]==[8,88,264,528,122552320]
    if not (ROOT/'evidence/PUBLIC.json').exists():
        originals=json.loads((archive/'queue.json').read_bytes())
        cut=json.loads((archive/'cut.json').read_bytes())
        assert len(originals)==cut['records']==len(off) and cut['after']==split
        assert cut['utc']==data['utc']
        for old,red in zip(originals,off):
            assert old['done'] and old['status']==red['status'] and old['dev']==red['npu']
            assert old['tag']==red['tag'] and shlex.split(old['lex'])[-1]==red['command']
        restored=jobs[:split]+originals
        assert sha((json.dumps(restored,indent=2,ensure_ascii=False)+'\n').encode())==cut['prefix_sha256']
        assert originals[-1]['finished_check']<=jobs[split]['submitted']
        card=[r for r in restored+jobs[split:] if r['dev']]
        assert all(a['finished_check']<=b['submitted'] for a,b in zip(card,card[1:]))
        for k in ('r3kqual','r3gqual'):
            for end in ('dat','sam'):
                name=archive/'packs'/(k+end)
                index=json.loads(name.with_suffix('.json').read_bytes())
                assert sha(name.with_suffix('.tar.gz').read_bytes())==index['sha256']
        assert not {j['id'] for j in originals}&{j['id'] for j in jobs}
    def line(i,r,held):
        return dict(position=i,tag=r['tag'],npu=int(r['npu'] if held else r['dev']),status=r.get('status','pending'),
                     withdrawn=int(held))
    direct=[line(i,j,False)for i,j in enumerate(jobs[:split],1)]
    direct.extend(line(k['position'],k,True) for k in off)
    direct.extend(line(i,j,False) for i,j in enumerate(jobs[split:],split+len(off)+1))
    assert [a['position']for a in direct]==list(range(1,len(direct)+1))
    return direct,labels

def run(partial=False):
    ledger,shelved=bridge()
    lock=ROOT/'review/iterations/lock2.json'
    reg=json.loads(lock.read_bytes())
    specs=json.loads((ROOT/'analysis/orders.json').read_bytes())
    expected={s['id']:s for s in specs}
    active=[q for q in specs if q['kind']!='screen']
    learning=[q for q in specs if q['kind']=='screen']
    assert len(expected)==len(specs) and len(learning)==reg['screen_batches']==24
    assert Counter(x['phase'] for x in learning)==Counter({0:10,1:5,2:9})
    seen={a for o in learning for a in o['arms']}
    admitted={r['arm'] for r in read('guard_arm')}
    assert reg['batches']==[[s['id'],' '.join(s['arms']),s['n'],s['shape']]for s in active]
    assert all(set(q['arms'])<=admitted for q in active)
    assert not any(a[:-1] in shelved for s in specs for a in s['arms'])
    freeze=reg['freeze']
    assert freeze==dict(controller=['ZW24','ZW26'],stack=['ZKO4','ZFD36'],twin='ZFD34',other='ZKO6',
                        helper='ZWEM26',helper_off='ZWE6',upstream='O4')
    assert all(a in seen or a in {'O4','R4','R5','D4','D6','C4','C6'} for q in active for a in q['arms'])
    assert reg['primary']=='final' and reg['same_allocation']=='direct'
    primary=expected['final'];direct=expected['direct']
    assert primary['arms']=='ZFD34 ZFD36 F4 F6 C4 C6 D4 D6'.split()
    assert direct['arms']==primary['arms']+['O4','ZKO4','ZW24','ZW26']
    assert reg['primary_family']==['F4','F6','ZFD34']
    assert set(expected['duty']['arms'])=={'F4','F6','ZWK6','ZWE4','ZWE6','ZWEM26'}
    assert expected['assist']['factors']==[['ZWK6','ZWE6','ZWM26','ZWEM26']]
    for k in 'sdw':
        assert expected['cross'+k]['arms']==primary['arms']
        assert set(expected['transfer'+k]['arms'])=={'ZW24','ZW26','ZKO4','O4','F4','ZFD36'}
    check=[]
    for tag,suite in [('pinFormal',active[:2]),('pinValidation',active[2:])]:
        plan=json.loads((ROOT/'code/v3/plans'/(tag+'.json')).read_bytes())
        assert [interrupted.apply(q) for q in plan['designs']]==suite and plan['binary']
        for h in [*reg['secondary'],sha(lock.read_bytes())]:assert h in plan['condition']
        for s in suite:
            resolve(s)
            assert s['n'] in (65,105) and s['balance']=='williams'
            m=len(s['arms'])
            check.append(dict(lock=tag,batch=s['id'],shape=s['shape'],arms=m,planned_rows=m,planned_workers=m*m,
                n=s['n'],planned_calls=m*m*s['n'],treatments=' '.join(s['arms'])))
    assert sum(r['planned_workers'] for r in check)==972 and sum(r['planned_calls'] for r in check)==84940
    kernels=groups(read('build_incore'),['arm'])
    selected=[]
    for name in 'ZW2 ZCLA ZKO ZFD3 ZWE ZWEM2 ZWHL'.split():
        objs=kernels[name,]
        assert len(objs)==37
        diff=sorted(int(r['id'])for r in objs if int(r['diff_F']))
        assert (not diff)==(name in ('ZW2','ZCLA'))
        selected.append(dict(label=name,category='full'if diff else 'controller',objects=len(objs),
                             changes=len(diff),ids=' '.join(map(str,diff))))
    def image(a):
        return {r['id']:(r['binary'],r['n'],r['directions']) for r in kernels[a,]}
    assert image('F')==image('ZW2')==image('ZCLA')
    assert image('ZWE')==image('ZWEM2')==image('ZWHL')==image('ZWK')
    assert sum(v!=image('ZFD3')[i]for i,v in image('ZKO').items())==5
    if not partial:
        assert not set(r['tag'] for r in ledger if r['withdrawn'])&set(v['tag']for v in read('run_receipts'))
        assert all(x['status']!='pending' for x in ledger)
        write('queue_chronology',ledger)
        write('locked_validation',check)
        write('locked_kernels',selected)
    print('Withdrawal boundary',len(ledger),'jobs including',sum(x['withdrawn']for x in ledger),'shelved.',
          len(check),'locked groups.',[(a['label'],a['changes'])for a in selected])
if __name__=='__main__':run('--partial' in sys.argv)
