"""Re-extract V2 data with paths, identities and absolute epochs removed. No inferred timings."""
from common import *
def normalize(q):
    data=q['aicore_tasks']
    assert q['metadata']['clock_freq_hz']==50000000
    assert q['metadata']['core_types']==['aic']*24+['aiv']*48
    ticks=min(r[3] for r in data)
    for r in data:
        r[3]-=ticks
        r[4]-=ticks
    p=dict(chip_swimlane_level=q['chip_swimlane_level'],metadata=dict(clock_freq_hz=50000000),aicore_tasks=data)
    if 'scheduler_tasks' in q:
        sr=q['scheduler_tasks']['records']
        for r in sr:
            r[2]-=ticks
            r[3]-=ticks
        p['scheduler_tasks']=dict(records=sr)
    if 'scheduler_records' in q:
        streams=[]
        for x in q['scheduler_records']['streams']:
            records=x['records']
            for r in records:
                r['start_cycles']-=ticks
                r['end_cycles']-=ticks
            streams.append(dict(scheduler_id=x['scheduler_id'],capture=x['capture'],records=records,metrics=x['metrics']))
        p['scheduler_records']=dict(streams=streams)
    return p

def extract(v2):
    logs=v2/'evidence'/'raw'
    manifest=[]
    def save(p,data,src,kind):
        put(V2/p,data)
        manifest.append(dict(name=p.as_posix(),sha256=sha(data),origin=src.relative_to(logs).as_posix(),
                             input_sha256=sha(src.read_bytes()),transform=kind))
    timing=[]
    for name in ['p2r'+str(i) for i in range(1,7)]+['a2r1','a2r2']:
        for info,arm,folder in ct.records(logs,name):
            data=ct.base_checks(info,arm,folder)[3]
            src=folder/'full.log'
            nn={'':'wall','.bind':'bind','.prepare_execution':'prepare','.runner_run.device_wall':'device',
                '.runner_run':'runner','.publish_image':'image'}
            inv=defaultdict(dict)
            for l in data.splitlines():
                if '[STRACE] ' not in l:continue
                d=ct.kvs(l.split('[STRACE] ')[1])
                if d['name'].removeprefix('chip.run') not in nn:continue
                k=nn[d['name'].removeprefix('chip.run')]
                rec=inv[d['inv']]
                assert k not in rec
                rec[k]=d['dur']
                if k=='device':
                    assert d['dev_cnt_hz']==50000000
                    rec['cycles']=d['dev_end_cycle']-d['dev_start_cycle']
                    assert abs(rec['cycles']*20-rec[k])<=1
            assert set(inv)==set(range(1,info['n']+1))
            assert all(len(v)==7 for v in inv.values())
            for i,rec in sorted(inv.items()):timing.append(dict(tag=name,arm=arm,i=i,**rec))
            manifest.append(dict(name='time.csv',origin=src.relative_to(logs).as_posix(),input_sha256=sha(src.read_bytes()),transform='timing_ns'))
    write('time',timing,V2)
    for r in manifest:r['sha256']=sha((V2/'time.csv').read_bytes())
    data_index={}
    for tag in ['gm2','ga2']:
        for info,arm,p in ct.records(logs,tag):
            if arm[0]=='Y':continue
            for n in ('model_2','plan_2_'+str(int(arm[1])-1)):
                f=p/'model'/(n+'.tsv')
                save(Path('model')/arm/f.name,f.read_bytes(),f,'unchanged')
            for f in (p/'model').glob('cost_2_*.tsv'):
                if arm not in ['D4','D6']:continue
                save(Path('model')/arm/f.name,f.read_bytes(),f,'unchanged')
            data_index[arm]=p
    for tag in ['l1ab2','l1core2','l2core2','l3core2']:
        for info,arm,p in ct.records(logs,tag):
            if arm[0]!='C':
                assert (p/'D2.sha').read_bytes()==(data_index[arm]/'D2.sha').read_bytes()
            src=p/'trace'/'chip_swimlane_records.json'
            q=normalize(json.loads(src.read_bytes()))
            assert q['chip_swimlane_level']==int(tag[1])
            data=lzma.compress(json.dumps(q,separators=(',',':')).encode(),preset=1)
            save(Path(tag)/arm/'trace'/'chip_swimlane_records.xz',data,src,'relative_50MHz')
    for info,arm,p in ct.records(logs,'audit2'):
        if arm[0]=='C':continue
        ev=p/'events.log'
        clean=[mt[0].strip('"') for s in ev.read_text(errors='replace').splitlines() if (mt:=re.search(r'\[(?:Elastic-(?:S|run)|V2-(?:cohort|body|ops|check))\] [\w =.\-]+',s))]
        assert clean
        save(Path('audit2')/arm/'events.log',('\n'.join(clean)+'\n').encode(),ev,'counters_only')
    write('manifest',manifest,V2)
    print('History',len(manifest),'sources/exports',len(timing),'timings')
if __name__=='__main__':
    assert __debug__
    extract(Path(sys.argv[1]))
