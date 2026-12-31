"""Sparse CPU markers. Attribute differences using a telescoping critical envelope, no cross-clock arithmetic."""
from common import *
from grain import extract_calls
from ledger import mid
import timestamps
stages=('preamble','arena_wire','sm_reset','graph_build','sched','post_orch','orch')
children=('config_validate','so_load')
fields=['device','init','attach','seed','classify','barrier','run','retire','handback','outer','setup',
        'handshake','first_graph','class_duration','non_run','cleanup']
def stamps(blob):
    prefix='chip.run.runner_run.device_wall.'
    ys=defaultdict(dict)
    for line in blob.splitlines():
        if '[STRACE] ' not in line or 'name='+prefix not in line:continue
        d=ct.kvs(line.split('[STRACE] ')[1])
        i=d['inv'];k=d['name'].removeprefix(prefix)
        assert k not in ys[i]
        ys[i][k]=(d['ts']/1000,(d['ts']+d['dur'])/1000)
    return ys
def check(v,d):
    assert set(d)==set(stages+children),d
    assert all(a>=0 and a<b and b<=v+.002 for a,b in d.values()),(v,d)
    t0,t1,t2,t3,t4,t5,t6=[d[k][1] for k in stages]
    start=d['sched'][0]
    seq=[0,t0,t1,t2,t3,start,t4,t5,t6,v]
    # Some stamps precede a peer's trailing stamp on the same side of a barrier.
    # Call out signed handover skew; don't silently round negative values away.
    dur=lambda name:d[name][1]-d[name][0]
    assert d['graph_build'][0]<=d['so_load'][0] and t3>=d['so_load'][1]
    out=dict(zip(fields[1:10],[b-a for a,b in zip(seq,seq[1:])]))
    assert abs(sum(out.values())-v)<1e-5
    out.update(setup=start,handshake=dur('config_validate'),first_graph=dur('so_load'),
                class_duration=dur('graph_build'),non_run=v-dur('sched'),cleanup=v-t4)
    return out
def validate(p,info,label):
    build=label[:2];arm=label[1:]
    st=(p/'stdout.log').read_text()
    b=(p/'full.log').read_text(errors='replace')
    n=info['n']
    assert 'CASE '+build+' '+arm+' '+info['mode']+' ' in st
    assert 'verified prebuilt callable' in st and '[qwen] PASSED' in st
    assert not re.search('Traceback|READY_QUEUE_OVERFLOW|Golden mismatch|aclrtSynchronizeStream failed',b)
    assert len(re.findall('^CHECK .* PASS$',st,re.M))==len(re.findall('^DIRECT .* PASS$',st,re.M))==3
    assert re.findall(f'PRESERVE {n} (.)_cache 3606446080 bits_equal=1',st)==['k','v']
    assert (p/(build+'.sha')).read_bytes()==(RAW/('phBuild'+build)/(build+'.sha')).read_bytes()
    if info['mode']=='gold':
        ev=(p/'events.log').read_text(errors='replace')
        assert n==1
        assert re.findall(r'Config: threads=(\d+), cores=72,',ev)==[arm[-1]]
    return b
def calc():
    timings=[];golds=[]
    for shape in 'msdw':
        for info,label,p in ct.records(RAW,'phGold'+shape):
            assert info['mode']=='gold'
            validate(p,info,label)
            golds.append((label,shape))
    assert len(set(golds))==len(golds)==24
    for j in range(6):
        tag='phWin'+str(j)
        for info,label,p in ct.records(RAW,tag):
            assert info['mode']=='verify' and info['n']==29 and info['shape']=='m'
            data=validate(p,info,label)
            calls=extract_calls(data,info)
            bounds=stamps(data)
            for r in calls:
                b=bounds[r['i']]
                out=check(r['device'],b)
                timings.append(dict(tag=tag,arm=label[1:],pos=int(p.name.split('_')[0]),**r,**out,
                        **{k+'_'+a:v[j] for k,v in sorted(b.items()) for j,a in enumerate(['start','end'])}))
    assert len(timings)==6*6*29
    warm=[t for t in timings if t['i']>5]
    per=[dict(tag=k[0],arm=k[1],**mid(v,'device',fields)) for k,v in groups(warm,['tag','arm']).items()]
    write('phase_calls',timings)
    write('phase_centers',per)
    write('phase_marginals',summarize(warm,['arm'],fields,median))
    write('phase_means',summarize(warm,['arm'],fields))
    table={k[0]:mid(v,'device',fields) for k,v in groups(per,['arm']).items()}
    write('phase_table',[dict(arm=k,**v) for k,v in table.items()])
    diffs=[]
    pairs=[('F4','C4'),('C4','D4'),('F4','D4'),('F6','C6'),('C6','D6'),('F6','D6'),
           ('F4','F6'),('C4','C6'),('D4','D6')]
    pp=matrix(per,['tag','arm'])
    for a,b in pairs:
        diff={k:table[b][k]-table[a][k] for k in fields}
        yy=[pp['phWin'+str(i),b]['device']-pp['phWin'+str(i),a]['device'] for i in range(6)]
        assert abs(sum(diff[k] for k in fields[1:10])-diff['device'])<1e-5
        diffs.append(dict(a=a,b=b,paired=median(yy),lo=min(yy),hi=max(yy),**diff))
    write('phase_delta',diffs)
    print('timestamps',len(timings),len(warm),'steady. minima',[(k,min(r[k] for r in timings)) for k in fields[1:10]])
if __name__=='__main__':calc()
