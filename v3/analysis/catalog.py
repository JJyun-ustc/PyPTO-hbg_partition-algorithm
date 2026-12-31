"""One local index links a declared build, tested widths, measured cells and exact overlays."""
from common import *
from figures import FIG
from series import ORDER
def run(partial):
    root=ROOT/'code'/'v3'
    config={p.stem:json.loads(p.read_bytes()) for p in sorted((root/'arms').glob('Z*.json'))}
    images={r['arm']:r for r in read('build_images') if r['arm'].startswith('Z')}
    tests={r['arm']:r for r in read('host_tests')}
    accepted=groups(read('guard_arm'),['build'])
    runs=groups(read('run_receipts'),['build'])
    plans={s['id']:s for s in json.loads(ORDER.read_bytes())}
    scores=groups(read('trial_process_us'),['arm','batch'])
    comparisons=defaultdict(list)
    for p in read('trial_pair'):
        if p['metric']!='device':continue
        comparison=[p[k] for k in ['batch','base','candidate','delta','rows','wins','kind']]
        for a in sorted({a[:-1] for a in (p['base'],p['candidate']) if a.startswith('Z')}):
            comparisons[a].append(comparison)
    if not partial:assert set(config)==set(images)==set(tests)
    terminal={r['probe']:r['valid']+'/'+r['calls'] for r in read('terminal_coverage')} if (OUT/'terminal_coverage.csv').is_file() else {}
    if not partial:assert set(terminal)=={a for a,c in config.items() if c['flags']['DIAG']==8}
    index=[];files=[];data=[]
    formal=[s for s in plans.values() if s['kind']=='formal']
    targets=([s[:-1] for s in formal[0]['arms'][:2]]) if formal else []
    for name,y in sorted(images.items()):
        v=config[name];t=tests[name]
        assert v['label']==name and y['source_list']==v['source_hash']
        parent=v.get('parent','')
        assert parent in ('','F') or parent in images
        base=config.get(parent,{}).get('overlays',{})
        branch=[];seen={name};item=parent
        while item and item!='F':
            assert item not in seen
            seen.add(item);branch.append(item)
            item=config[item].get('parent','')
        assert set(base)<=set(v['overlays'])
        patches=[]
        for k,q in sorted(v['overlays'].items()):
            f=root/'revisions'/q['revision']/k
            assert f.is_file() and f.resolve().is_relative_to(root.resolve())
            assert sha(f.read_bytes())==q['sha256']
            changed=not base.get(k) or base[k]['sha256']!=q['sha256']
            status='direct' if not parent or parent=='F' else 'changed' if changed else 'inherited'
            path=f.relative_to(ROOT).as_posix()
            patches.append([k,path,status])
            files.append(dict(build=name,parent=parent,path=k,stored=path,status=status,sha256=q['sha256']))
        accepted_arms=sorted(accepted[name,],key=lambda a:a['arm'])
        workers=runs[name,]
        configs=[r['arm'] for r in accepted_arms]
        assert configs and sorted(set(r['arm'] for r in workers))==configs
        guard=[]
        for r in accepted_arms:
            assert r['binary']==y['stamp'] and not int(r['repeat_above'])
            assert max(float(r[k]) for k in ('torch_max_ratio','C4_max_ratio','repeat_ratio'))<=1
            guard.append([r[k] for k in ('arm','series','torch_max_ratio','C4_max_ratio','repeat_ratio')])
        observer=int(bool(v['flags']['DIAG']) or bool(int(t['observer'])))
        assert not observer or all(r['mode']!='verify' for r in workers)
        assert not observer or not comparisons[name]
        batches=sorted(k[1] for k in scores if k[0][:-1]==name)
        perf=sum(len(rr) for (q,k),rr in scores.items() if q[:-1]==name)
        if not partial:
            assert perf==sum(r['mode']=='verify' and r['tag']!='crossdr0' for r in workers)
            assert all(set((a,b))<=set(plans[k]['arms']) and [a,b] in plans[k]['pairs'] for k,a,b,*_ in comparisons[name])
        rating='diagnostic' if observer else 'timed' if perf else 'qualified'
        traces=[r for r in workers if r['mode'].startswith('trace')]
        assert len({(r['tag'],r['arm']) for r in traces})==len(traces)
        rec=dict(build=name,category=rating,parent=parent,ancestry=' '.join(reversed(branch)),intent=v['intent'],
                 widths=' '.join(configs),host=t['job'],image=y['build_tag'],changed_kernel_ids=y['ids'],layers=len(patches),terminal=terminal.get(name,''),
                 guards=len(guard),trace_processes=len(traces),processes=perf,batches=' '.join(sorted(set(batches))),
                 source=y['source_list'],binary=y['stamp'],**v['flags'])
        index.append(rec)
        data.append(dict(meta=rec,flags=v['flags'],links=patches,guards=guard,
            probes=sorted(set(r['tag'] for r in traces)),pairs=comparisons[name]))
    assert len(index)==len(data)>0
    root0=ROOT/'tmp/indexPreview' if partial else OUT
    write('configuration_catalog',index,root0)
    write('configuration_files',files,root0)
    encoded=json.dumps(dict(items=data,selected=targets),ensure_ascii=False,separators=(',',':'),allow_nan=False)
    assert '</script' not in encoded.lower()
    template=(ROOT/'analysis/catalog.html').read_text(encoding='utf8')
    assert template.count('#BOOK#')==1
    put((root0 if partial else FIG)/'configurations.html',template.replace('#BOOK#',encoded))
    print('Verified configuration links',len(index),len(files),'widths',sum(r['guards'] for r in index))
if __name__=='__main__':run('--partial' in sys.argv)
