"""Check only separately compiled observers. Count commands without equating their
placement stamp, ownership transfer, actual final MMIO instruction and bus visibility.
All intervals in this module are in the AI CPU domain, 50 ticks/us.
"""
from common import *
import stages,probe
from clocks import chiptime,SPEC,SHIFT
def armdata(a):
    if not a.startswith('Z'):return None
    return json.loads((ROOT/'code/v3/arms'/(a[:-1]+'.json')).read_bytes())
def split(s):return s.split()
def nonzero(xs):return [x for x in xs if x]
def rows(data,kind,fields):
    xs=probe.parse_lines(data,'V3-measure-'+kind)
    for x in xs:assert set(x)==set(split(fields)),(kind,x)
    return xs
def block(tag,a,path,out):
    arm=armdata(a)
    if not arm or arm['flags']['DIAG']!=2:return
    n=int(a[-1])
    cfg=probe.flags(a)
    who=3 if cfg else n-1
    parents=arm['parent']
    t=chiptime(path)
    # Public JSON uses a zero origin. Printed clock fields use a positive
    # sentinel offset to distinguish timestamp 0 from 'point not observed'.
    offset=SHIFT if (ROOT/'evidence/PUBLIC.json').is_file() else 0
    q=tracefile(path)
    ws=stages.decode(q,cfg)
    def delta(x,y):
        return (x-y)/50 if x and y else ''
    def elapsed(x):return delta(x,t)
    assert q['chip_swimlane_level']==3
    ev=(path/'events.log').read_text(errors='replace')
    key=dict(tag=tag,arm=a,parent=parents+a[-1])
    groups={}
    for k,fields in SPEC['counts'].items():
        items=rows(ev,k,'tid '+fields)
        items.sort(key=lambda x:x['tid'])
        assert [x['tid'] for x in items]==list(range(n)),(k,key,items)
        groups[k]=items
    if (tag,a)==('qfp3','ZQF6') and any(x['bad'] for x in groups['boot']):
        # Immutable pilot observed *only* the P-side store_completed hook.
        # In F6 a different branch also completes on S. Do not impute
        # missing predecessor stamps, even when other metrics look usable.
        assert parents=='F' and '[V3-measure-rate]' not in ev
        totals=[r['bad'] for r in groups['boot']]
        assert sum(totals[:-1])==0 and totals[-1]>0 and sum(x['doneGet'] for x in groups['transfer'])<10604
        points=[r for r in rows(ev,'point','tid g side '+SPEC['indices']) if r['side']==1]
        assert len(points)==40 and any(not r['down'] for r in points)
        out['rejected'].append(dict(**key,bad=totals[-1],missing_down=sum(not r['down'] for r in points),
           transferred=sum(x['doneGet'] for x in groups['transfer']),reason='HDS local completion path unobserved'))
        return
    if '[V3-measure-rate]' in ev:
        fields={"rate":"app pushTry appFull appOk writeCost writeMax","delay":"got stampCost p50q p95q qMax qOver intervals outstanding holeCost holeMax","clock":"readsClock emptyCost withCost"}
        extra={}
        for k,names in fields.items():
            xs=rows(ev,k,'tid '+names)
            extra[k]={r['tid']:r for r in xs}
            assert sorted(extra[k])==list(range(n)) and len(xs)==n
        for t0 in range(n):
            rs={k:v for u,d in extra.items() for k,v in d[t0].items()}
            assert rs['app']==rs['appOk']+rs['appFull']
            assert rs['pushTry']>=rs['appOk'] and not rs['appFull']
            assert rs['got']==groups['queue'][t0]['qDone']
            assert not rs['p50q'] or rs['p50q']<=rs['p95q']<=rs['qMax']
            z=groups['waitQ'][t0]
            costs=dict(net_clock_ns=20*(rs['withCost']-rs['emptyCost'])/rs['readsClock'] if rs['readsClock'] else '',
                total_read_us=(rs['withCost']-rs['emptyCost'])/50 if rs['readsClock'] else '',
                reserve_avg_ns=20*rs['writeCost']/rs['appOk'] if rs['appOk'] else '',
                delay_avg_us=rs['stampCost']/50/rs['got'] if rs['got'] else '',
                busy=groups['queue'][t0]['blocked'],initial_reads=z['sClock'])
            out['delay'].append(dict(**key,**rs,**costs))
        assert sum(x['got'] for x in extra['delay'].values())<=sum(x['appOk'] for x in extra['rate'].values())
    workers=[]
    for i in range(n):
        row={k:v for name,it in groups.items() for k,v in it[i].items()}
        role='P' if i==n-1 else 'S' if i<who else 'M' if i==3 else 'T'
        assert row['bad']==0 and row['reuse']+row['full']==row['graphs']
        assert row['qCas']==row['qDone']+row['qLost']
        assert row['lateTry']==row['lateWon']+row['lateLost']
        assert row['sent']+row['terminal']==row['revisit']
        assert row['enterED']==row['outerED']+row['queuedED']+row['staleED']
        assert row['seals']>=row['sealsSkip']+row['sealsNone']+row['drop']
        assert not row['failED'] and not row['drop']
        row.update(boot_us=delta(row['booted'],row['entry']),class_us=delta(row['endClass'],row['startClass']),
                   wait_us=delta(row['released'],row['endClass']),active_us=delta(row['quit'],row['released']),
                   join_us=delta(row['joined'],row['quit']))
        for k in split(SPEC['counts']['boot'])[:-1]:
            row[k]=elapsed(row[k])
        workers.append(row)
        out['worker'].append(dict(**key,role=role,**row))
    count={k:sum(w[k] for w in workers) for name,s in SPEC['counts'].items() if name!='boot' for k in split(s)
           if k not in ('sTicks','p50','p95','pmax')}
    spans={k:nonzero([x[k] for x in groups['boot']]) for k in split(SPEC['counts']['boot'])[:-1]}
    out['boot'].append(dict(**key,
                entry_skew=(max(spans['entry'])-min(spans['entry']))/50,
                class_span=(max(spans['endClass'])-min(spans['startClass']))/50,
                class_max=max(x['class_us'] or 0 for x in workers),
                release_skew=(max(spans['released'])-min(spans['released']))/50,
                start_to_release=(max(spans['released'])-min(spans['entry']))/50,
                max_active=max(x['active_us'] or 0 for x in workers),
                finish_join=(max(spans['joined'])-max(spans['quit']))/50))
    def check(cond,what):
        assert cond,(key,what,count)
    check(count['donePut']==count['doneGet'],'completion ring')
    check(count['groupGate']+count['groupPlain']==2880,'MIX cardinality')
    check(count['gatedRuns']==count['groupGate']==count['won']*72,'MIX claims')
    check(count['eligible']==count['byR']+count['byLate'],'early commands')
    check(count['ordinary']+count['low']==19208,'publication commands')
    check(count['low']==(count['eligible']+count['groupGate'] if cfg else 0),'tickets')
    for row in workers:
        if row['tid']>=who and cfg:check(not (row['ordinary'] or row['low']),'dispatch owner')
    direct=19208-count['eligible']-count['gatedRuns']
    # Count token atomics at source level. The scoped alternative instead
    # stores one scalar into a generation-private cell for each gated MIX lane.
    scoped=count['groupGate'] if cfg.get('PASS',0)&2 else 0
    ticket=count['low']-scoped
    assert ticket>=0
    out['count'].append(dict(**key,direct=direct,ticket_writes=2*ticket,ticket_reads=2*ticket,
                     scoped=scoped,
                     scans_lost=count['attemptED']-count['casED'],gate_lost=count['casMiss'],
                     sealed_chains=count['seals']-count['sealsSkip']-count['sealsNone'],
                     **count))
    for field in ('abi','stride'):
        data=probe.parse_lines(ev,'V3-measure-'+field)
        assert {x['tid'] for x in data}=={w['tid'] for w in workers if w['graphs']}
        for r in sorted(data,key=lambda x:x['tid']):
            out[field].append(dict(**key,**r))
    shifted=cfg.get('CUT',0)>=2
    ng=40+int(shifted)
    first=6
    check(count['graphs']==ng,'graph count')
    allgraphs=list(range(first,first+ng))
    stamps=defaultdict(dict)
    pergraph=defaultdict(lambda:defaultdict(list))
    for typ,ff in SPEC['graph'].items():
        for x in rows(ev,typ,'tid g '+ff):
            g=x['g']
            assert g in allgraphs and (typ,x['tid']) not in stamps[g]
            stamps[g][typ,x['tid']]=x
            for k in split(ff):
                if x[k]:pergraph[g][k].append(x[k])
    optmax=set('fill tailcmd staged lastsink ext retire'.split())
    clocks=[]
    for g in allgraphs:
        r=pergraph[g]
        times={k:((max if k in optmax else min)(r[k]) if r[k] else 0)
               for typ in ('wave','outer') for k in split(SPEC['graph'][typ])}
        ticks={k:sum(r[k]) for k in split(SPEC['graph']['meter'])}
        clocks.append(times)
        layer=g-6-int(shifted)
        wave=dict(**key,g=g,layer=layer,**ticks)
        wave.update({k:elapsed(v) for k,v in times.items()})
        wave.update({k+'_writers':len(r[k]) for k in ['start','firstcmd','tailcmd','running','winner','terms']})
        if layer>=0:
            mix=[x for x in ws.values() if x.layer==layer and x.kind=='Mix']
            assert len(mix)==72 and ticks['gated']+ticks['plain']==72
            assert ticks['gated'] in (0,72) and len(r['winner'])==ticks['gated']//72
            ready=times['ready']
            if ticks['gated']:
                assert ready and ready<=times['winner']<=times['bell0']<=times['bellN']<=times['finish']
                assert ticks['cas']==1+ticks['lost']
            effective=times['bellN'] if ticks['gated'] else times['tailcmd']
            wave.update(shadow=delta(ready,times['tailcmd']),
                        acquire=delta(times['winner'],ready),
                        register_window=delta(times['bellN'],times['bell0']),
                        after_barrier=delta(times['finish'],times['bellN']),
                        R_to_end=delta(effective,ready),
                        R_to_stage=delta(times['staged'],ready),
                        R_to_start=delta(times['start'],ready),
                        stage_until=delta(times['tailcmd'],times['firstcmd']),
                        firstpost_to_end=delta(effective,min(x.posted for x in mix)+offset),
                        postspan=(max(x.posted for x in mix)-min(x.posted for x in mix))/50,
                        start_before_R=sum(x.posted+offset<ready for x in mix))
            if shifted:
                pred=clocks[-2]
                wave.update(truth_after_certificate=delta(times['ext'],pred['certificate']),
                        request_after_certificate=delta(times['syncTry'],pred['certificate']),
                        eligibility_after_ext=delta(ready,times['ext']),
                        last_sink_to_command=delta(effective,pred['lastsink']))
        out['wave'].append(wave)
    if cfg.get('CUT',0)>=4:
        check(sum(sum(r['terms']) for r in pergraph.values())==708,'certified sinks')
        check(sum(sum(r['blocks']) for r in pergraph.values())==2920,'sink block total')
    pos={}
    for item in rows(ev,'point','tid g side '+SPEC['indices']):
        g=item['g']
        assert g in allgraphs
        for k in split(SPEC['indices']):
            if not item[k]:continue
            j=(g,item['side'],k)
            assert j not in pos,j
            pos[j]=item[k]
    for i,g in enumerate(allgraphs):
        for k in split(SPEC['indices']):
            published=pos.get((g,0,k))
            if not published:
                assert shifted and g==6 and k not in ('root','end'),(g,k)
                continue
            demand=pos.get((g,1,k)) or clocks[i]['ext']
            out['advance'].append(dict(**key,g=g,point=k,publish=elapsed(published),demand=elapsed(demand),
                              slack=delta(demand,published),basis='inner' if (g,1,k) in pos else 'external'))
def calculate(tags=None):
    out=defaultdict(list)
    if tags is None:
        tags=[x['tag'] for x in json.loads((ROOT/'logs/queue.json').read_bytes()) if ' V3 trace3 ' in x['lex']
              and x['status']=='completed (exit=0)']
    for tag in tags:
        for info,a,p in ct.records(RAW,tag):block(tag,a,p,out)
    for key,data in groups(out['advance'],['tag','arm','parent','point']).items():
        ds=[x['slack'] for x in data if x['slack']!='']
        if ds:
            out['visibility'].append(dict(zip(['tag','arm','parent','point'],key),n=len(ds),
                minimum=min(ds),p05=quantile(ds,.05),mid=median(ds),p95=quantile(ds,.95),
                late=sum(x<0 for x in ds),delay=sum(max(0,-x) for x in ds)))
    for key,data in groups(out['wave'],['tag','arm','parent']).items():
        cells=[x for x in data if x['layer']>0]
        row=dict(zip(['tag','arm','parent'],key),n=len(cells))
        for col in ('gated','batches','words','seen','lost','cas','promoted','start_before_R',
                   'shadow','acquire','register_window','after_barrier','R_to_end','R_to_stage','R_to_start',
                   'stage_until','firstpost_to_end','postspan','truth_after_certificate','request_after_certificate',
                   'eligibility_after_ext','last_sink_to_command'):
            vs=[v[col] for v in cells if v.get(col,'')!='']
            row[col+'_n']=len(vs)
            for suff,func in (('total',sum),('median',median),('p95',quantile)):
                row[col+'_'+suff]=func(vs) if vs else ''
        out['steady'].append(row)
    for k,v in out.items():
        if v:write('meter_'+k,v)
    return out
if __name__=='__main__':
    print({k:len(v) for k,v in calculate(sys.argv[1:] or None).items()})
