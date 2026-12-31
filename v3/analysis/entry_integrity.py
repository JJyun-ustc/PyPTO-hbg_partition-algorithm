"""Join the contracts for every process in the pre-registered long experiments.
Keep actual default-width observations separate from explicit configuration.
"""
from common import *
from series import ORDER
from setup_source import audited
from trial_stats import check_balance
from interrupted import apply

def selector(p,arm):
    lines=(p/'stdout.log').read_text(encoding='utf8',errors='replace').splitlines()
    key=one(l for l in lines if l.startswith('SELECTOR '))
    assert key==('SELECTOR default 0' if arm in ('O4','R5') else 'SELECTOR explicit '+arm[-1]),(p,key)
    return key[9:]

def run(only=None,source=OUT):
    specs={s['id']:s for s in json.loads(ORDER.read_bytes()) if s['n']>=65 and (not only or s['id'] in only)}
    assert not only or set(specs)==set(only)
    images=matrix(read('build_images',source),['arm'])
    fields=matrix(read('elf_fields',source),['build'])
    chips=matrix(read('load_images',source),['build'])
    sub=groups(read('build_incore',source),['arm'])
    queue=json.loads((ROOT/'logs/queue.json').read_bytes())
    index={j['tag']:k for k,j in enumerate(queue)}
    raw=read('run_receipts',source)
    safe=matrix([q for q in raw if q['mode']=='guard'],['arm','shape'])
    configs=sorted([x for x in raw if x['mode'] in ('gold','trace1','trace2','trace3')],
                   key=lambda r:(r['arm'],r['tag']))
    startup=defaultdict(list)
    for r in configs:
        a=r['arm']
        if a not in ('O4','R4','R5'):continue
        p=one((RAW/r['tag']).glob('[0-9]*_'+a))
        selector(p,a)
        seen=re.findall(r'Config: threads=(\d+), cores=72,',(p/'events.log').read_text(errors='replace'))
        assert seen==[a[-1]]*int(r['n'])
        assert r['binary_receipt']==images[r['build'],]['stamp']
        startup[a].append(r['tag'])
    assert all(len(startup[a])==4 for a in ('O4','R4','R5'))
    if not only:
        ex=matrix(read('executor_per_process'),['tag','arm'])
        tests=matrix(read('setup_samples'),['tag','arm'])
        tel=matrix(read('span_workers_ns'),['tag','arm'])
        receipts=matrix(raw,['tag','label'])
        loads=matrix(read('load_starts'),['tag','label'])
        checks=groups(read('all_checks'),['tag','label'])
        gates=matrix(read('guard_arm'),['arm'])
    launcher=audited().encode()
    pinned={}
    for pin in ('pinFormal','pinValidation'):
        f=ROOT/'code/v3/plans'/(pin+'.json')
        selected=json.loads(f.read_bytes())['designs']
        labels={s['id'] for s in selected}&set(specs)
        if not labels:continue
        buf=json.loads((RAW/pin/'binding.json').read_bytes())
        assert buf['plan']==sha(f.read_bytes())
        for s in selected:
            k=s['id']
            if k not in labels:continue
            assert apply(s)==specs[k] and k not in pinned
            pinned[k]=(pin,buf['binaries'])
    assert set(pinned)==set(specs)
    all_rows=[];cohort={};grid=[]
    for batch,s in specs.items():
        pin,files=pinned[batch]
        check_balance([r['order'] for r in s['rows']])
        orders=s['rows']
        for row in orders:
            tag=row['tag']
            assert index[pin]<index[tag] and queue[index[tag]]['status']=='completed (exit=0)'
            workers=list(ct.records(RAW,tag))
            assert [x[1] for x in workers]==row['order']
            assert len({i['device'] for i,a,p in workers})==1
            for pos,(info,arm,p) in enumerate(workers,1):
                key=tag,arm
                assert info['n']==s['n'] and info['shape']==s['shape'] and info['mode']=='verify'
                build=one(p.glob('*.artifact')).stem
                assert build==('D2' if arm in ('D4','D6') else arm[:-1])
                im=images[build,];elf=fields[build,];c=chips[build,]
                assert files[build]['receipt']==im['stamp']==sha((p/(build+'.sha')).read_bytes())
                assert files[build]['key']==im['key']==(p/(build+'.artifact')).read_text().strip()
                assert files[build]['manifest']==im['source_list']
                assert (p/'executor.sha256').read_text().split()[0]==elf['executor']
                assert (p/'launcher.sha256').read_bytes()==launcher
                assert int(elf['load_equal_F'])==int(build!='R')
                assert len(sub[build,])==37
                changes=sum(int(v['diff_F']) for v in sub[build,])
                assert changes==int(im['changed'])
                if not changes:
                    assert c['per_kernel']==chips['F',]['per_kernel']
                if build!='R':
                    assert im['pin']==images['F',]['pin'] and im['units']==im['common']=='85' and im['flags_diff']=='0'
                if build.startswith('Z'):
                    cfg=json.loads((ROOT/'code/v3/arms'/(build+'.json')).read_bytes())
                    assert cfg['flags']['DIAG']==0
                expected=one(p.glob('fixture_*.pt.sha256')).read_text().split()[0]
                selector_tag=selector(p,arm)
                previous={}
                for shape in 'msdwe':
                    g=safe[arm,shape]
                    assert g['build']==build and g['binary_receipt']==im['stamp'] and g['callable_key']==im['key']
                    assert g['protocol']==(p/'comparator.txt').read_text().strip()
                    assert index[g['tag']]<index[tag]
                    if shape==s['shape']:assert g['fixture']==expected
                    previous[shape]=g['tag']
                if not only:
                    x=receipts[key]
                    assert x['profile']=='0' and x['probe']=='False' and x['checkpoints']=='1'
                    assert tests[key]['jit_count']=='0' and tests[key]['launcher_receipt']==sha(launcher)
                    assert ex[key]['executor']==elf['executor'] and ex[key]['build']==build
                    assert tel[key]['n']==x['n']==ex[key]['calls']
                    assert loads[key]['objects']=='37' and loads[key]['build']==build
                    assert c['chip']==loads[key]['chip'] and c['cores']==loads[key]['cores']
                    assert gates[arm,]['binary']==im['stamp']
                    assert len(checks[key])==6 and all(int(e['step'])==info['n'] for e in checks[key])
                all_rows.append(dict(batch=batch,tag=tag,position=pos,arm=arm,shape=s['shape'],calls=info['n'],
                    prereg=pin,selector=selector_tag,fixture=expected,receipt=im['stamp'],executor=elf['executor'],
                    chip=c['chip'],launcher=sha(launcher),**previous))
                identity=dict(arm=arm,build=build,width=arm[-1],selector=selector_tag,
                    default_check=' '.join(startup[arm]),diff_children=changes,child_ids=im['ids'],
                    same_executor_load=elf['load_equal_F'],load_bytes=elf['code_bytes'],load_sha=elf['load_sha'],
                    flags_equal=int(im['flags_diff']=='0'),pin=im['pin'],executable=im['full'],aicpu=im['aicpu'])
                assert cohort.setdefault(arm,identity)==identity
        width=len(s['arms'])
        grid.append(dict(batch=batch,allocation=width,arms=width,slot_count=width*width,each_position=1,
                         adjacent=width*(width-1),each_ordered_pair=1,iterations=s['n']))
    if not only:
        isolated={k for k in ex if k[0]=='crossdr0'}
        assert len(isolated)==8 and set(ex)==set(tests)==set(tel)|isolated
        assert len(tel)==len(all_rows)==380 and len(grid)==6
        assert sum(q['calls'] for q in all_rows)==35900
    write('entry_instances',all_rows)
    write('entry_variants',[cohort[a]for a in sorted(cohort)])
    write('entry_grid',grid)
    print('Long-run chain of custody',len(cohort),'arms',len(grid),'squares',len(all_rows),'workers')
if __name__=='__main__':run()
