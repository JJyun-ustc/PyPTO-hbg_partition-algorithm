"""Protocol, compiler and CPU primitive receipts. All U1 on-card timing excludes exported matrices."""
from measure import *
def collect_audit(tags):
    store=defaultdict(list)
    gate=gold_gate()
    known=approved()
    for tag in tags:
        for info,label,p in source(tag):
            build,arm,out,d,e=base_checks(info,label,p)
            assert info['mode']=='audit'
            assert identity(p,build)==gate[build,arm,info['shape']]
            meta=dict(tag=tag,label=label,arm=arm,build=build)
            n=info['n']
            team=int(arm[-1])-1
            times=spans(d)
            assert len(times)==n==3
            assert len(fields(d,'Elastic-archive'))==6
            plans=fields(d,'Elastic-plan')
            body=fields(e,'Elastic-body')
            im=fields(e,'Elastic-image')
            dev=fields(e,'Elastic-run')
            s=fields(e,'Elastic-S')
            mrt=fields(e,'Elastic-MRT')
            assert len(s)==len(mrt)==team*n and len(im)==len(body)==3*n and len(dev)==n
            assert len(plans)==6
            comp={r['phase']:r for r in fields(d,'V2-compile')}
            size={r['phase']:r for r in fields(d,'V2-archive')}
            ir={r['phase']:r for r in fields(d,'Elastic-ir')}
            bmeta={v['outer']:v for v in body}
            extended=build.startswith('D')
            if extended:
                gold=next(q for _,q in known.items() if q['arm']==arm and q['build']==build and q['shape']=='m')
                verified={(r['phase'],r['S']):r for r in gold['plans']}
                assert len(size)==len(comp)==3 and all(r['phase'] in comp and r['hit']==0 for r in fields(d,'V2-restore'))
                assert len(fields(d,'V2-restore'))==3 and not fields(d,'Elastic-cache')
            for r in plans:
                k=r['phase']
                c=next(x for x in im if x['phase']==k)
                cfg=bmeta[c['outer']]
                assert cfg['bytes']==ir[k]['bytes'] and c['tasks']==r['tasks'] and c['edges']==ir[k]['edges']
                if r['S']==team:
                    assert r['II']==c['II']
                    static=max(r['res'],r['rec'],c['window'])
                    store['prediction'].append(dict(**meta,phase=k,period=r['II'],rec=r['rec'],res=r['res'],
                        window=c['window'],lb=static,excess=r['II']-static))
                if not extended:continue
                plan=verified[k,r['S']]
                assert plan['ii']==r['II'] and cfg['tensors']==plan['tensors'] and cfg['scalars']==plan['scalars']
                if r['S']!=team:continue
                both=[verified[k,o] for o in (3,5)]
                schedules=sum(t['nbytes'] for t in both)
                extra=sum(t['extension'] for t in both)
                z=comp[k]
                graph=size[k]
                assert z['bytes']==cfg['bytes']==graph['bytes']-112
                # Cross-check actual storage ABI from the limits executable.
                abi=kvs(next(l for l in read(RAW/('limits'+build[1])/'capacity.log').splitlines() if l.startswith('ABI ')))
                tasks=r['tasks']
                slot=abi['slot']*tasks
                args=abi['tensor']*cfg['tensors']+8*cfg['scalars']
                counters=tasks*(abi['bind']+abi['taskState'])
                first=(abi['execution']+abi['align']-1)//abi['align']*abi['align']
                start=(first+slot+args+counters+7)//8*8
                tail=max(8*(tasks+1)+4*ir[k]['edges']+tasks,z['bytes']+abi['extra8']-8)
                assert start+tail==graph['arena'],(start,tail,graph)
                assert graph['save']==graph['cap']==z['cached']==1 and z['key']<=131072
                store['budget'].append(dict(**meta,phase=k,n=tasks,tensors=cfg['tensors'],scalars=cfg['scalars'],
                  templates=cfg['templates'],key_words=z['key'],graph=graph['bytes'],image=z['bytes'],ir=ir[k]['ir_bytes'],
                  schedule3=both[0]['nbytes'],schedule5=both[1]['nbytes'],ext3=both[0]['extension'],ext5=both[1]['extension'],
                  remainder=z['bytes']-schedules-ir[k]['ir_bytes'],arena=graph['arena'],slots=slot,args=args,
                  counters=counters,header=abi['execution'],state=abi['state'],reserve_copies=39 if k==2 else 1,
                  compile_us=z['ns']/1000,archive_success=graph['save'],cache_admitted=z['cached'],first_restore_miss=1,
                  hot_archive_hits=sum(v['phase']==k for v in fields(d,'Elastic-archive'))))
            for j in range(n):
                run=dev[j]
                owners=s[j*team:(j+1)*team]
                mrt_j=mrt[j*team:(j+1)*team]
                assert sorted(q['id'] for q in owners)==list(range(team))
                assert run['graphs']==run['resident']==41 and run['drained']==1
                assert sum(q['accept'] for q in owners)==sum(q['return'] for q in owners)==16270
                row=dict(**meta,round=j+1,**run,**{z:sum(v[z] for v in owners) for z in ['pending','reserved','relocated','assist','miss']},
                         cross=sum(v['cross'] for v in mrt_j),**times[j+1])
                if extended:
                    if build=='D2':
                        cohort=fields(e,'V2-cohort')[j*team:(j+1)*team]
                        assert len(cohort)==team and len({x['launch'] for x in cohort})==1
                        row['cohort']=cohort[0]['launch']
                        row['cohort_retry']=sum(x['retry'] for x in cohort)
                        assert row['cohort']+row['cohort_retry']==40*(arm[0] not in 'BKY')
                    check=fields(e,'V2-check')[j]
                    ops=fields(e,'V2-ops')[j]
                    row.update(check)
                    row.update(ops)
                    assert check['copied']==sum(z['bytes']*((39-run['reuse']) if k==2 else 1) for k,z in comp.items())
                    assert ops['expected']==ops['writes'] and check['blocks']==ops['requested']-ops['lost']
                    if check['blocks']:
                        assert check['probes']==check['ext']==40 and check['samples']<=check['late']
                        norm=1e9/check['hz']/check['blocks']
                        row.update(post_ns=norm*ops['post_ticks'],claim_ns=norm*ops['claim_ticks'],
                             lost_pct=100*ops['lost']/ops['requested'])
                    else:row.update(post_ns=0,claim_ns=0,lost_pct=0)
                store['audit'].append(row)
    per=store['budget']
    for (tag,lab),grp in groupby(per,lambda z:(z['tag'],z['label'])):
        cases=list(grp)
        assert len(cases)==3
        v=dict(tag=tag,label=lab)
        for col in ['graph','image','arena','slots','args','counters','header','state','tensors','scalars']:
            v[col]=sum(z[col]*z['reserve_copies'] for z in cases)
        v['cpu_compile_sum_us']=sum_from_ticks((z['compile_us'] for z in cases),1000)
        store['per_call_budget'].append(v)
    for v in store['audit']:
        if v.get('samples'):
            v['bracket_mean_us']=1e6*v['dt']/v['hz']/v['samples']
    store['audit_median']=summarise([x for x in store['audit'] if x.get('blocks')],['tag','label'],
       'blocks groups assist cross writes attempts requested lost lost_pct post_ns claim_ns copied late affected'.split(),median)
    for k,v in store.items():write(k,v)

def micro(tags):
    batches=defaultdict(list)
    for tag in tags:
        data=read(RAW/tag/'micro.log')
        assert data.count('MICRO PASS')==11
        for line in data.splitlines():
            if not line.startswith(('ATOMIC ','HOST ','REPLAY ')):continue
            kind=line.split()[0].lower()
            row=kvs(line)
            if kind=='atomic':
                assert row['blocks']==65536 and row['errors']==0 and row['checksum']==16809984
                assert row['requested']==row['blocks']+row['lost']
                row.update(perblock=row['ns']/row['blocks'],contention=100*row['lost']/row['requested'])
            if kind=='replay':
                assert row['verified']==1 and row['new']<=row['old']
                row['ms']=row['ns']/1e6
            if kind=='host':
                row['net_ms']=sum(v for k,v in row.items() if k.endswith('_ns'))/1e6
            batches[kind].append(dict(tag=tag,**row))
    for kind,keys,metrics,n in [
        ('atomic','workers group width','perblock posts counter_ops claims lost contention',20),
        ('replay','path','n old new ms',12),
        ('host','mode phase S','n ir_ns sched_ns verify_ns encode_ns release_ns net_ms bytes_pre bytes',10)]:
        seq=batches[kind]
        write(kind,seq)
        groups=summarise([r for r in seq if r['repeat']>0],['tag']+keys.split(),metrics.split(),median)
        assert all(x['count']==n for x in groups)
        write(kind+'_median',groups)
        print('CPU',kind,len(seq),len(groups))

def overhead(tags):
    seen=[]
    mask=gold_gate()
    for tag in tags:
        for info,label,p in source(tag):
            level=int(label[0])
            arm=label[1:]
            build='C' if arm[0]=='C' else info['version']
            assert identity(p,build)==mask[build,arm,'m']
            data=read(p/'full.log')
            assert info['mode']=='overhead' and '[qwen] PASSED' in data and info['n']==1
            _,num,t=next(l for l in data.splitlines() if l.startswith('INSTRUMENT ')).split()
            assert int(num)==level
            assert data.count('\nCHECK ')==data.count('\nDIRECT ')==3
            s=spans(data)[1]
            assert s['dev']==info['device']
            d=dict(tag=tag,arm=arm,level=level,worker=int(t)/1e6,**s)
            path=p/'raw/chip_swimlane_records.json'
            assert bool(level)==path.is_file()
            if level:
                records_=json.loads(read(path))
                assert records_['chip_swimlane_level']==level
                assert len(records_['aicore_tasks'])==19208
                d['span']=(max(y[4] for y in records_['aicore_tasks'])-min(y[3] for y in records_['aicore_tasks']))/50000
            seen.append(d)
    for d in seen:
        y,=[z for z in seen if z['arm']==d['arm'] and z['tag']==d['tag'] and z['level']==0]
        for k in ['device','wall','worker']: d[k+'_extra']=d[k]-y[k]
    write('overhead',seen)

def main():
    conf=json.loads(read(BASE/'code'/'experiments.json'))
    collect_audit(conf['audit'])
    micro(conf['micro'])
    overhead(conf['overhead'])
if __name__=='__main__':main()
