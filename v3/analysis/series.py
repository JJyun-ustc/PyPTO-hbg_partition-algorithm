"""Frozen rows, no outcome-based filtering. All chip.run samples stay linked to their allocations."""
from trial_stats import *
from pathlib import Path
import shlex
ORDER=ROOT/'analysis'/'scored_orders.json'
KPI=['device','wall','total','bind1','device1','wall1','bind_hot','device_p95','wall_p95']
EXTRA=KPI+['runner','prepare','image','extra','outside','mean','lo','hi']
def admission(data,base,cand):
    assert len(data) in (2,4)
    def score(rows):
        device=next(x for x in paired(rows,base,cand,['device'])[0])
        wall=next(x for x in paired(rows,base,cand,['wall'])[0])
        return device['delta'],device['wins'],device['loss'],wall['delta']
    s,w,l,t=score(data[:2])
    decision=('advance' if s>=35 and w==2 and t>=-35 else 'drop' if l==2 and s<=-35 else 'extend')
    last=decision
    x,y,z,g=score(data)
    if decision=='extend' and len(data)==4:
        last='reserve' if y>=3 and x>0 and g>=-35 else 'drop'
    return dict(base=base,candidate=cand,first_device=s,first_wall=t,first_wins=w,first=decision,
                rows=len(data),all_device=x,all_wall=g,wins=y,decision=last,
                one_challenge=int(last=='reserve' and x<35))
def resolve(spec):
    codes=spec['arms']
    assert all(a in codes and b in codes and a!=b for a,b in spec['pairs'])
    assert len(set(codes))==len(codes) and len(codes)>1
    assert spec['kind'] in {'screen','ablate','formal','supplement','robust','context'}
    if spec['kind']=='screen':assert spec['n']==25 and spec['shape']=='m' and spec['pairs']
    if spec['kind']=='formal':
        assert spec['n']==105 and spec['shape']=='m' and len(codes)==8
        assert set(codes[2:])==set('F4 F6 C4 C6 D4 D6'.split()) and [a[-1] for a in codes[:2]]==['4','6']
        assert all([base,codes[1]] in spec['pairs'] for base in ('F4','F6',codes[0]))
    if spec['kind']=='robust':
        assert spec['shape'] in 'sdw' and set(codes[2:])==set('F4 F6 C4 C6 D4 D6'.split())
    if spec['kind']=='ablate':assert spec['n']>=65
    orders=spec['rows']
    assert len(orders)==len(set(v['tag'] for v in orders))
    if spec['balance']=='williams':
        assert [v['order'] for v in orders]==williams(codes)
    else:
        assert spec['balance']=='reverse' and len(orders) in (2,4)
        assert orders[0]['order']==codes
        if spec['kind']=='ablate':assert len(orders)==4
        for j in range(0,len(orders),2):
            first=orders[j]['order']
            assert len(set(first))==len(first) and set(first)<=set(codes)
            assert list(reversed(first))==orders[j+1]['order']
    assert len({frozenset(v) for v in spec['pairs']})==len(spec['pairs'])
    for arms in spec.get('factors',[]):assert len(set(arms))==4 and set(arms)<=set(codes)
def load_group(spec,subset=False):
    rows=[];allcalls=[];times=[]
    for pos,v in enumerate(spec['rows'],1):
        tag=v['tag']
        if subset and not (RAW/tag/'run.log').is_file():break
        data,samples,receipt=read_rows(tag)
        assert list(data)==v['order'],(tag,data.keys(),v['order'])
        assert all(x['n']==spec['n'] and x['shape']==spec['shape'] for x in data.values())
        rows.append(data);allcalls.extend(samples);times.append((tag,receipt))
    return rows,allcalls,times
def preliminary(spec,report=True):
    resolve(spec)
    rows,_,_=load_group(spec)
    review=[]
    if report:print('Run          ',' '.join('%10s'%k for k in spec['arms']))
    for d in rows:
        if report:print('%12s  '%next(iter(d.values()))['tag'],' '.join('%10.3f'%d[k]['device'] if k in d else ' '*10 for k in spec['arms']))
    if spec['kind']=='screen':
        for b,c in spec['pairs']:
            matched=[d for d in rows if b in d and c in d]
            dec=admission(matched,b,c)
            review.append(dec)
            if report:print(f"{b:>10} -> {c:<10} {dec['all_device']:+9.3f} us, wall {dec['all_wall']:+9.3f}, {dec['wins']}/{dec['rows']} {dec['decision']}")
    return review

def bounds(x):
    lo,hi=boot_median(x)
    return dict(median=median(x),lo=lo,hi=hi,min=min(x),max=max(x),rows=len(x))
def analyze(spec,res,complete=True):
    name=spec['id'];kind=spec['kind']
    resolve(spec)
    data,calls,times=load_group(spec)
    head=dict(batch=name,kind=kind)
    def add(k,L):
        res[k].extend(dict(**head,**r) for r in L)
    add('calls_ns',calls)
    add('process_us',[z for d in data for z in d.values()])
    add('centers',summarize([z for d in data for z in d.values()],['arm','shape'],EXTRA,median))
    for who in spec['arms']:
        for k in KPI:
            x=[r[who][k] for r in data if who in r]
            add('spread',[dict(arm=who,metric=k,**bounds(x))])
    declared=[]
    for b,c in spec['pairs']:
        rows=[d for d in data if b in d and c in d]
        if kind=='screen':
            dec=admission(rows,b,c)
            assert not complete or dec['decision']!='extend',(name,b,c)
            add('screen',[dec])
        pair,raw=paired(rows,b,c)
        declared+=pair
        add('diff',raw)
        t,u=prefix([(tag,d) for tag,d in times if b in d and c in d],b,c)
        add('prefix',t);add('cross',u)
        for (i,),rs in groups(t,['i']).items():
            add('curve',[dict(base=b,candidate=c,i=i,**stats([x['delta'] for x in rs]))])
    if kind=='formal':
        p={r['base']:r['sign_p'] for r in declared if r['metric']=='device' and r['candidate']==spec['arms'][1]
           and r['base'] in ('F4','F6',spec['arms'][0])}
        assert len(p)==3
        adj=holm(p)
        for r in declared:
            if r['metric']=='device' and r['candidate']==spec['arms'][1] and r['base'] in adj:
                r['holm']=adj[r['base']]
                r['reject_05']=int(r['holm']<=.05)
            r['majority6']=int(r['delta']>0 and r['wins']>=6)
    add('pair',declared)
    for arms in spec.get('factors',[]):
        matched=[d for d in data if set(arms)<=d.keys()]
        assert len(matched)>=2
        raw,stats1=factorial(matched,arms)
        for k,g in [('interactions',stats1),('four',raw)]:
            add(k,[dict(arms=' '.join(arms),**r) for r in g])
def validate_queue(specs):
    ran={};planned={}
    for j in json.loads((ROOT/'logs'/'queue.json').read_bytes()):
        if j['status']!='completed (exit=0)':continue
        cmd=shlex.split(shlex.split(j['lex'])[-1])
        if cmd[0]=='bash' and cmd[1] in ('code/bench/compete.sh','code/bench/confirmed.sh') and cmd[4]=='verify':
            assert (int(cmd[5])>=65)==(cmd[1]=='code/bench/confirmed.sh')
            assert cmd[2]==j['tag'] and cmd[-1]=='$TASK_DEVICE'
            ran[cmd[2]]=cmd[5:-1]
    for sp in specs:
        for r in sp['rows']:
            assert r['tag'] not in planned
            planned[r['tag']]=[str(sp['n']),sp['shape']]+r['order']
    extra=ran.pop('crossdr0')
    assert extra=='65 d ZFD34 ZFD36 D6 F4 D4 F6 C6 C4'.split()
    assert ran==planned,(ran.keys()-planned.keys(),planned.keys()-ran.keys())
def analyze_all(strict=True):
    specs=json.loads(ORDER.read_bytes())
    assert len(specs)==len({s['id'] for s in specs})
    if strict:
        validate_queue(specs)
        ref=one(s for s in specs if s['kind']=='formal')
        assert ref['balance']=='williams'
        assert {s['shape'] for s in specs if s['kind']=='robust' and s['arms']==ref['arms']}=={'s'}
    res=defaultdict(list)
    for sp in specs:
        analyze(sp,res,strict)
    for k,t in res.items():write('trial_'+k,t)
    print(len(specs),'series,',len(res['process_us']),'independent processes,',len(res['calls_ns']),'observed calls')
if __name__=='__main__':
    if len(sys.argv)==2:
        preliminary(one(sp for sp in json.loads(ORDER.read_bytes()) if sp['id']==sys.argv[1]))
    else:
        selftest()
        analyze_all()
