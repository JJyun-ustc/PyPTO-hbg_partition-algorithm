"""Preregistered denominators and stress cases, exclusively pre-candidate evidence.
Rows on the same exposure are not additive. No tariff in this file is a board calibration.
"""
from common import *
from physical import scheduler
def slots(q):
    for c,k,j,b,e,*_ in q['aicore_tasks']:
        if k>>62==1:yield c,(k>>32)&0x3fffffff,k&0xffffffff,j,b,e
def inside(t):return 44<=t<174 or 191<=t<276
def couples(q):
    by=defaultdict(list)
    for c,g,t,j,b,e in slots(q):
        if c<24 and 6<=g<45 and inside(t):by[c,g].append((b,e,j))
    assert len(by)==24*39
    for (c,g),dd in by.items():
        dd=sorted(dd)
        for (a,b,i),(x,y,j) in zip(dd,dd[1:]):
            assert j==i+1 and x>=b
            yield c,i,j,(x-b)/50
def gate_witness(item):
    # Join (physical core, ordinal) first. All subsequent subtractions are entirely in scheduler time.
    for z in (2,3):
        for arm in ('F4','F6','D4','D6'):
            q=tracefile(one((RAW/f'v3prof{z}').glob('*_'+arm)))
            p=scheduler(q,None);tids=q['metadata'].get('core_to_thread')
            f=arm.startswith('F')
            first=6 if f else 7
            posts=defaultdict(list);mix=set();diff=[];by_thread=defaultdict(list)
            for c,g,t,j,b,e in slots(q):
                a,d=p[c,j]
                posts[g].append((t,a,d,c,j))
                if z==3:by_thread[tids[c]].append((a,g,t,c,j))
            early=0
            for g in range(first,first+40):
                wave=[(a,c,j) for t,a,d,c,j in posts[g] if t==(9 if f else 0)]
                assert sorted(c for a,c,j in wave)==list(range(72))
                latest=max(d for t,a,d,c,j in (posts[g] if f else posts[g-1]) if not f or t in (4,7,8))
                early+=sum(a<latest for a,c,j in wave)
                diff.append((latest-max(a for a,c,j in wave))/50)
                mix.update((c,j) for a,c,j in wave)
            assert len(mix)==2880 and early==(2880 if f else 0)
            pre=f'L{z}_{arm}_';ref=f'v3prof{z} {arm} latest mandatory FIN observation minus MIX stamp'
            item(pre+'MIX_early',early,ref,'slots')
            item(pre+'MIX_min',min(diff),ref,'us')
            if z==2:continue
            categories={};rows={}
            for name in ('early_dispatch','drain_publish'):
                windows=[(v['scheduler_id'],r) for v in q['scheduler_records']['streams']
                         for r in v['records'] if r['kind']==name]
                cats=set();parts=set();words=set()
                for tid,r in windows:
                    b,e=r['start_cycles'],r['end_cycles']
                    matches=[v for v in by_thread[tid] if b<=v[0]<=e]
                    assert len(matches)==r['tasks_processed'],(arm,tid,name,len(matches),r)
                    for ts,g,t,c,j in matches:
                        assert (c,j) not in cats
                        cats.add((c,j));parts.add((tid,ts,g,t));words.add((tid,ts,g,t,c//64))
                assert len(cats)==sum(r['tasks_processed'] for _,r in windows)
                categories[name]=cats;rows[name]=len(windows)
                for key,val,unit in [('windows',len(windows),'windows'),('batches',len(parts),'batches'),
                         ('mask_word_proxy',len(words),'words'),('slots',len(cats),'slots'),
                         ('work',sum(r['end_cycles']-r['start_cycles'] for _,r in windows)/50,'thread_us')]:
                    item(pre+name+'_'+key,val,'v3prof3 '+arm+' time joined '+name,unit)
            ordinary,drain=categories.values()
            assert drain==mix and not (ordinary & drain)
            assert len(ordinary|drain)==len(ordinary)+2880
            if arm=='F4':assert len(ordinary)==2984 and rows=={'early_dispatch':478,'drain_publish':120}
            # These are slots with a positive gate witness under the old schedule, not measured Bfix writes.
            item(pre+'ticket_writes_proxy',2*(len(ordinary)+early),'ordinary ED and MIX gate witnesses','stores')

def replay():
    witness=[]
    def item(key,v,ref,unit):
        witness.append(dict(key=key,value=v,unit=unit,evidence=ref))
        return v
    f=tracefile(one((RAW/'v3prof3').glob('*_F4')))
    d=tracefile(one((RAW/'v3prof3').glob('*_D4')))
    threads=f['metadata']['core_to_thread']
    s=scheduler(f,None)
    ss=f['scheduler_records']['streams']
    claim=Counter(threads[c] for c,g,t,*_ in slots(f) if 64<=t<174 or 191<=t<276)
    cross=item('possible_cross',claim[0]+claim[1],'v3prof3 F4 single GU and Down owners 0+1','blocks')
    item('tracker_polls_proxy',sum(max(x['loop_iter'] for x in v['records']) for v in ss if v['scheduler_id']<3),
         'v3prof3 F4 max loop numbers','iterations')
    prep=defaultdict(list);ed=defaultdict(list)
    for t in ss:
        for row in t['records']:
            if row['kind']=='graph_prepare':prep[row['task_id']].append((row['start_cycles'],t['scheduler_id']))
            if row['kind']=='early_dispatch':ed[t['scheduler_id']].append(row)
    item('holder_changes',sum(a[1]!=b[1] for r in prep.values() for a,b in zip(sorted(r),sorted(r)[1:])),
         'v3prof3 F4 preparation in scheduler order','changes')
    marks=defaultdict(list)
    for c,g,t,j,b,e in slots(f):
        ts=s[c,j][0]
        marks[threads[c]].append((ts,g,t,c))
    all_keys=set();bykind=defaultdict(list);all_groups=set()
    for tid,windows in ed.items():
        for w in windows:
            a,b=w['start_cycles'],w['end_cycles']
            included=[(ts,g,t,c) for ts,g,t,c in marks[tid] if a<=ts<=b]
            assert len(included)==w['tasks_processed']
            def region(t):return 'GU' if 44<=t<174 else 'Q' if t<9 else 'O' if t<38 else 'DCR'
            kind=one({region(t) for ts,g,t,c in included})
            bykind[kind].append((b-a)/50)
            all_keys.update((g,t) for ts,g,t,c in included)
            all_groups.update((g,t,tid,ts) for ts,g,t,c in included)
    for k,x in sorted(bykind.items()):item('ED_'+k,sum(x),'v3prof3 F4 productive windows','thread_us')
    keys=item('ed_keys',len(all_keys),'v3prof3 F4 ED g,t','tasks')
    batches=item('ed_batches',len(all_groups),'v3prof3 F4 ED g,t,owner,stamp','groups')
    dpost=scheduler(d,None)
    sinks=[(g,t,d['metadata']['core_to_thread'][c],dpost[c,j][0]) for c,g,t,j,b,e in slots(d)
            if (g==6 and t in {0,1,2,5,6,7}) or (7<=g<=45 and 291<=t<=308)]
    assert len(sinks)==2920 and len(set(v[:2] for v in sinks))==708
    wb=item('sink_groups',len(set(sinks)),'v3prof3 D4 sink g,t,owner,stamp','groups')
    for z in (2,3):
        x=tracefile(one((RAW/f'v3prof{z}').glob('*_F4')))
        p=scheduler(x,None)
        leads=[(p[c,i][1]-p[c,j][0])/50 for c,i,j,_ in couples(x)]
        assert len(leads)==9009
        for name,fn in [('min',min),('p50',median),('positive',lambda v:sum(x>0 for x in v))]:
            item(f'adjacent_{z}_{name}',fn(leads),f'v3prof{z} F4 FIN-issue','pairs' if name=='positive' else 'us')
    gaps=[]
    for r in read('bridge_calls'):
        if r['arm']=='F4':
            q=tracefile(one((RAW/r['tag']).glob('*_F4'))/('probe'+r['i']))
            gaps.extend(x for *_,x in couples(q))
    assert len(gaps)==624*231
    for a in (0,.50,.55,.60,.65,.70,.75,.80,1):
        item('gap_above_'+str(a),sum(max(x-a,0) for x in gaps)/24/16,'warmb0-3 F4 adjacent GU/Down','us_per_39')
    gate_witness(item)
    write('design_witness',witness)
    return {r['key']:r['value'] for r in witness}

def budgets(a):
    # Re-price one component at a time. gross is a hurdle or conditional opportunity, not a measurement.
    book=[];stress=[]
    def row(arm,parent,graph,op,n,price,share,expose,gross,other,owner,replaces,probe,source,tag='scenario'):
        def triple(v):return (v,v,v) if isinstance(v,(float,int)) else v
        for j,w in enumerate(('low','mid','high')):
            m,p,h,e,g,b=map(lambda arg:triple(arg)[j],(n,price,share,expose,gross,other))
            cpu=m*p/1000
            visible=cpu*h*e
            saved=tag=='possible avoided work'
            book.append(dict(arm=arm,parent=parent,graph=graph,operation=op,case=w,count=m,ns=p,share=h,exposure=e,
                  direction='avoided' if saved else 'charge',gross_us=g,other_us=b,total_work_us=cpu,
                  charge_us=0 if saved else visible,avoided_us=visible if saved else 0,
                  needs_us='' if saved else visible+b,net_us='' if saved else g-visible-b,
                  ns_limit=(g-b)*1000/(m*h*e) if m*h*e and not saved else '',owner=owner,replaced=replaces,
                  falsify=probe,basis=source,count_type=tag,tariff='stress not measured'))
    def stressrow(arm,p,x,cost,gross,source):
        stress.append(dict(arm=arm,variable=p,x=x,cost_us=cost,gross_us=gross,net_us=gross-cost,source=source))
    control=matrix(read('incumbent_control'),['arm'])['F4',]
    bind=matrix(read('baseline_bind_mean'),['phase','arm'])
    role=matrix(read('flow_role'),['arm','role'])
    sw=matrix(read('flow_summary'),['arm'])
    typical=(25,50,100)
    split=(1/3,.5,1)
    span=(.01,.05,.2)
    src='incumbent_control F4'
    w='design_witness'
    avg=float(control['avg'])
    ed=float(control['ed_us'])
    cnt=int(control['ed_staged'])
    ph=matrix(read('phase_means'),['arm'])
    f_class=float(ph['F4',]['classify'])
    for arm in ('F4','F6'):
        c=bind['cold',arm]
        for penalty in (0,100,250,1680.87):
            for n in (25,105):
                stressrow('B'+arm,'extraCold'+str(n),penalty,penalty/(n-1),0,'baseline_bind_mean cold')
        stressrow('B'+arm,'bindWithoutOrch',0,float(c['bind'])-float(c['host_orch']),1000,'baseline_bind_mean cold')
    row('Bfix','F4','F','control RMW',2800,typical,split,span,0,0,'S','load only','excess vs F',src,'measured F slices')
    row('Bfix','F4','F','atomic idle updates',(1560,12000,a['tracker_polls_proxy']*3),(2,6,25),split,span,
        0,0,'S','peer reads','change vs poll','design_witness tracker_polls_proxy')
    assert cnt==a['L3_F4_early_dispatch_slots'] and 2*(cnt+a['L3_F4_MIX_early'])==a['L3_F4_ticket_writes_proxy']
    for stream,n,bulk,winner,h in [('ordinary',cnt,a['ed_batches'],'R or late S',split),
                         ('MIX',a['L3_F4_MIX_early'],a['L3_F4_drain_publish_batches'],'one winner',1)]:
        for op,owner,share in [('deposit','S',split),('return',winner,h),('empty check','S',split),('take',winner,h)]:
            row('Bfix','F4','F',stream+' ticket '+op,n,(3,10,25),share,span,0,0,owner,
                'old table field or none','excess over old path',w+' F4 early and drain','productive proxy')
        row('Bfix','F4','F',stream+' additional dsb after deposit',bulk,(5,25,100),split,span,0,0,
             'S','none','per gated batch',w+' F4 early and drain','proxy')
        # One additional pre-ring barrier per release/ring block. Include empty trips separately in measured counters.
        rings=(a['ed_keys'],a['ed_keys']+bulk/2,a['ed_keys']+bulk) if stream=='ordinary' else 40
        row('Bfix','F4','F',stream+' additional dsb before ring',rings,(5,25,100),h,span,0,0,
             winner,'none','release blocks and late stages',w+' F4 early and drain','productive proxy')
    for h in (1/3,.5,1):
        for price,ex in zip((3,10,25),span):
            stressrow('Bfix','MIX write exposure h='+str(h),price,5760*price*h*ex/1000,0,
                      'share sensitivity only, e='+str(ex)+'; split owner accounting in design_costs')
    row('Bfix','F4','F','stop barrier',4,typical,1,1,0,0,'all','independent retire','retire span','n=4','derived')
    row('B6legacy','B6','F','cross deliveries',a['possible_cross'],(1,3.16,10),1,1,0,0,'S to P',
         'same-cluster','affinity shift',w+' possible_cross','conditional replay')
    row('Broute','Bfix','F','range CAS',(40,160,2800),(10,25,50),split,span,
        tuple(11080*p*h*e/1000 for p,h,e in zip((10,25,50),split,span)),0,'S/R','11080 per-item CAS',
        'cursor vs slices','incumbent_prepare F4','range cases')
    row('Btop','Broute','F','hit reader guards',12,(250,1000,2500),1,1,tuple(f_class*z*11/12 for z in (.1,.5,.9)),
        0,'reader','extra CSR','max reader classify','phase_means F4')
    for copies,label in [(1,'reuse'),(2,'save and restore stress')]:
        row('B','Btop','W','copy bytes '+label,265718*copies,(.2,1,2),1,1,250,(10,25,75),'host','repeat recording',
            'bytes and hits','N T E R S conditional layout','size estimate')
    row('B','Btop','W','slot lock+lookup',41,(20,100,1000),1,1,50,0,'host','lookup without archive','lock hold','41 graph submissions','derived')
    row('Biso','B','F','extra cacheline writes',(1000,4000,12000),(5,25,75),split,span,10,0,'S/M/P','adjacent words',
        'compact pair','layout stress')
    row('Mh','B6','F','held graph / owner change',a['holder_changes'],typical,split,span,0,0,'S','handoff',
        'ownership transitions',w+' holder_changes','possible avoided work')
    row('Ms','Mh','F','removed control handshakes',2400,typical,split,span,0,0,'S','4 vs 12/32',
        'slice counts',src,'possible avoided work')
    row('M1','Ms','F','graph handoff',40,(250,500,1500),1,1,
        tuple(float(control['cpu'])/3*f for f in (0,.05,.1)),(5,20,80),'M','S-held 12/32',
        'first prefix stall',src)
    for count,graph in [(38,'F'),(39,'W')]:
        row('M2','M1',graph,'credit checks',count*97,(3,15,40),1,(.02,.1,1),20,(0,5,30),'M','no credit',
            'p95 prefix and wait',str(count)+' waits x 97 upper','bounded')
    for mode,ncpu,size in [('F',ed,11080),('U',ed-a['ED_GU'],11720)]:
        gross=tuple(ncpu*f/3 for f in (0,.10,.2))
        row('T1','T0',mode,'chain nodes',(a['ed_keys'],a['ed_batches'],2500),typical,1,(.1,.5,1),gross,
            (5,15,60),'T','S rescan','chain throughput, excludes added idle stress',src+' '+w,'F proxy or stress')
        row('T2','T0',mode,'intake scan',size,(3,10,30),1,(.1,.5,1),gross,
            (5,15,60),'T','S rescan','separate rescan and idle stress',mode+' slots','all first visits')
        row('T2','T0',mode,'revisit only',(0,size,8*size),(3,10,30),1,(.1,.5,1),gross,
            (5+.1*3*size/1000,15+.5*10*size/1000,60+30*size/1000),'T','none',
            'excludes idle stress, other includes first visits',mode+' slots x stress','not an upper bound')
    for arm,reads in [('Tidle',4),('T1',3),('T2',12)]:
        for interval in (.1,.25,.5,1,2):
            rounds=35000/interval
            for ns in (.01,.1,1):
                for r,unit in [(1,'whole_round'),(reads,'per_read')]:
                    stressrow(arm,unit+'_delay_'+str(interval),ns,rounds*ns*r/1000,8,
                        f'stress only, {rounds:g} rounds x {r} units per round, limit ns={8000/rounds/r:.6f}')
    row('U','B','F','added prep entries',640,1000*avg/277,1,(.01,.1,.3),85,0,'M/S','F277','outside pipeline',src,'slope estimate')
    row('A','U00','U','publication',880,typical,1,1,tuple(a['gap_above_'+str(x)] for x in (.55,.60,.70)),
        16,'P','stable task queue','coverage and order',w)
    row('A','U00','U','local selection',186*40,(2,10,35),split,span,16,0,'S','native dequeue','poll time and order','training budget')
    ymin=sum((r+1)//2 for r in [13]+[1]*4+[5]*6+[2]*11)*40
    assert ymin==1600
    row('Y','U00','U','CAS and failures',(ymin,2760,8280),(24,24,50),split,1,67.24,44,'S','dynamic fallback',
         'max S and failures','69*40, one/two items, <=two rival failures','bounded')
    row('AY','U00','U','empty scans',(5000,25000,100000),(2,10,40),split,span,16,0,'S','ready checks','per S calls','sensitivity')
    for fails in (0,1,2):
        for portion in (1/3,.5,1):
            stressrow('Y','failures_'+str(fails),portion,2760*24*(1+fails)*portion/1000+44,67.24,'private share sensitivity')
    jump=(float(sw['D4',]['switch'])-float(sw['F4',]['switch']))*39
    row('W1','W0','U','graph expansion net',628,avg/277*1000,1,(0,.1,.3),195,jump+39,'S/M','compact W0',
        'outside steady','flow_summary + '+src,'slope estimate')
    row('W2','W1','W','batch adds',(708,a['sink_groups'],2920),typical,split,1,117,0,'S','none',
        'actual batching',w+' sink_groups','range and proxy')
    row('W2','W1','W','sink final updates',708,typical,split,1,117,0,'S','none',
        'one terminal per sink','6+39*18','derived')
    row('W2','W1','W','sink state store',708,(5,15,50),split,1,117,0,'S','none',
        'publication','6+39*18','derived')
    row('W2','W1','W','outer sealing and root',40,(250,500,1500),1,1,117,0,'S/T','completion-only',
        'true earlier MIX','1+39','derived')
    for count in (708,a['sink_groups'],2920):
        for latency in (25,50,100):
            for portion in (1/3,.5,1):
                raw=((count+708)*latency+708*15)*portion/1000+20
                stressrow('W2','batch_'+str(count)+'_ns_'+str(latency),portion,raw,117,w+'+design')
                stressrow('W1+W2','batch_'+str(count)+'_ns_'+str(latency),portion,jump+39+raw,195+117,'flow_summary+design')
    # Conditional W accounting. Keep only steady-state opportunities. Both success and useful benefit can be zero.
    mix=[]
    for m,u in ((0,0),(1,0),(20,10),(20,20),(39,39),(40,39)):
        for h in (1/3,.5,1):
            cert=((a['sink_groups']+708)*50+708*15)*h/1000+20
            for q in (3,6):
                for extra in (0,1,3,20):
                    for scenario in ('residual-only','incremental'):
                        # In residual-only z also absorbs the stage delta, mask, barriers and promotion work.
                        # In incremental z prices only the serial ring loop. 3 owner batches replay F4 (6 nonempty ORs).
                        # A split of two batches per owner may have 6..12 nonempty words, stress at upper end.
                        mask=q*2*m
                        pre=q*m
                        launch=2*m
                        side=(mask*50/3+(pre+pre-3*m)*25/3+launch*25+m*100)/1000 if scenario=='incremental' else 0
                        serial=72*m*extra/1000
                        head=3*u-cert-side
                        combo=head+195-jump-39
                        mix.append(dict(model=scenario,m=m,u=u,h=h,old_nongated_MMIO=2880,
                          new_nongated_MMIO=(40-m)*72,new_gated_low=72*m,new_ring=72*m,
                          new_ticket_stores=144*m,new_ticket_loads=144*m,
                          common_wmb_baseline=120,common_wmb_new=3*(40-m)+pre,
                          extra_stage_batches_vs_3=pre-3*m,mask_OR_proxy=mask,
                          post_low_dsb=pre,pre_post_ring_dsb=launch,
                          winners=m,batches_per_gated=q,z_ns=extra,cert_us=cert,other_us=side,
                          serial_us=serial,gross_us=3*u,W2_net_us=head-serial,combined_net_us=combo-serial,
                          W2_z_limit_ns=head*1000/(72*m) if m else '',combined_z_limit_ns=combo*1000/(72*m) if m else ''))
    for r in mix:
        assert r['u']<=min(39,r['m']) and r['winners']==r['m']
        assert r['new_nongated_MMIO']+r['new_gated_low']==r['old_nongated_MMIO']
        assert r['new_ring']==r['new_gated_low']==72*r['winners']
        if not r['m']:assert r['gross_us']==0 and r['W2_net_us']<0 and r['W2_z_limit_ns']==''
        if r['model']=='residual-only' and r['m']==39 and r['h']==1/3 and r['z_ns']==3:
            assert abs(r['combined_net_us']+3.3065)<1e-7
    write('design_mix',mix)
    for who,labels,gain,unit in [('K1',['GateUp','Down'],.03,.5),('K2O',['O'],.02,.25),('K2Q',['QKV'],.02,.25)]:
        blocks=sum(float(role['F4',l]['n']) for l in labels)
        work=sum(float(role['F4',l]['work']) for l in labels)
        row(who,'K0' if who=='K1' else 'K1','F','extra pipeline',blocks*40,unit*1000,1/24,1,
            tuple(x*gain*work*40/24 for x in (0,.5,1)),0,'Cube','old transfers','service and last completion','flow_role F4')
        for s in (0,20,33.333333,50,79,100):
            if who=='K1':stressrow(who,'A per saved request ns',s,unit*blocks*40/24,15*s/1000*blocks*40/24,'16 to 1 loads')
    write('design_costs',book);write('design_sensitivity',stress)
    for r in book:
        if r['direction']=='avoided':
            assert r['charge_us']==0 and r['avoided_us']>0 and r['net_us']==r['ns_limit']==r['needs_us']==''
        else:assert r['avoided_us']==0 and abs(r['net_us']+r['needs_us']-r['gross_us'])<1e-8
        if r['arm']=='Ms' and r['case']=='mid':assert abs(r['avoided_us']-3)<1e-8
        if r['arm']=='Y' and r['case']=='low':assert abs(r['ns_limit']-43.575)<1e-8
if __name__=='__main__':budgets(replay())
