"""Physical envelopes and placement checks for V3. Trace timing never enters selection."""
from common import *
from physical import collapse
import flow
def flags(a):
    if a.startswith('Z'):
        desc=json.loads((ROOT/'code/v3/arms'/(a[:-1]+'.json')).read_bytes())
        return {} if desc.get('parent')=='F' and desc['flags']['DIAG']==2 else desc['flags']
    return {}
def prep_owners(a,f):
    if not a.endswith('6') or f.get('PREP',0)<3:return []
    return [3,4] if f['PREP'] in (5,7) else [3]
def extra_roles(a,f):
    # Map a helper to its phase class even if it claimed zero work.
    if not a.endswith('6') or not f.get('PASS',0)&128:return {}
    v=f['CHOICE']
    if f['CUT']==5:return {4:'X'} if v&1 else {}
    if v&128:return {3+i:'J' for i in range((v>>3)&3)}
    r,d=(v>>1)&3,(v>>4)&3
    assert r+d<=2
    return {**{3+i:'R' for i in range(r)},**{4-i:'D' for i in range(d)}}
def rolelog(src):
    # Convert sparse physical indices to ranks within the observed permitted pool.
    def fields(pattern):
        return [tuple(map(int,m)) for m in re.findall(pattern,src)]
    pool=fields(r'set affinity success, aicpu logical index\[(\d+)\], aicpu physical index\[(\d+)\]')
    assert len(pool)==6 and sorted(x for x,y in pool)==list(range(6)),pool
    cpus=sorted(y for x,y in pool)
    rank={c:i for i,c in enumerate(cpus)}
    assert len(rank)==6
    # Cluster membership comes from the platform 4-CPU bucket convention, not the order of callbacks.
    cl=sorted(set(c//4 for c in cpus))
    assert len(cl)==2 and [sum(c//4==x for c in cpus) for x in cl]==[2,4],cpus
    roles=['pool %d %d %d'%(x,rank[y],cl.index(y//4)) for x,y in pool]
    roles+=['allowed %d %d'%a for a in fields(r'allowed_count=(\d+) total_launched=(\d+)')]
    roles+=['slot %d %d'%(x,rank[y]) for x,y in fields(r'allowed\[(\d+)\] = cpu_id (\d+)')]
    roles+=['entry %d %d %d'%(x,rank[y],z) for x,y,z in fields(r'thread idx=(\d+) cpu=(\d+) exec_idx=(\d+) ACTIVE')]
    roles+=['drop %d %d'%(x,rank[y]) for x,y in fields(r'thread idx=(\d+) cpu=(\d+) DROPPED')]
    roles+=['sched %d %d'%a for a in fields(r'Thread (\d+): dispatch starting with (\d+) cores')]
    roles+=['resolve %d %d'%a for a in fields(r'Thread (\d+): resolution \(P\) thread starting, serving (\d+) schedulers')]
    roles+=['exit '+x for x in re.findall(r'Thread (\d+): Completed',src)]
    roles+=['boot %d %d'%a for a in fields(r'Thread (\d+): host-orch boot complete \((\d+) tasks\)')]
    return '\n'.join(sorted(roles))+'\n'
def get_placement(tag,p):
    a=RAW/'ascend'/tag/p.name.split('_')[0]
    pre=a/'placement.txt'
    if pre.is_file():
        assert (ROOT/'evidence'/'PUBLIC.json').exists()
        return pre.read_text()
    raw='\n'.join(f.read_text(errors='replace') for f in sorted(a.glob('debug/device-*/*.log')))
    return rolelog(raw)
def parse_lines(log,tag):
    return [ct.kvs(l.split('['+tag+'] ')[1].split('"')[0]) for l in log.splitlines() if '['+tag+'] ' in l]
def verify_placement(info,a,p,conf,out,key,q):
    layout=get_placement(info['tag'],p)
    n=int(a[-1])
    lit=lambda k:sorted(tuple(int(x) for x in row.split()[1:]) for row in layout.splitlines() if row.startswith(k+' '))
    pool=lit('pool')
    assert len(pool)==6 and sorted(y for x,y,z in pool)==list(range(6))
    assert {y:z for x,y,z in pool}=={i:int(i>=2) for i in range(6)}
    assert lit('allowed')==[(n,6)]
    slots=lit('slot')
    active=lit('entry')
    assert sorted((z,y) for x,y,z in active)==slots
    launch=sorted([(x,y) for x,y,z in active]+lit('drop'))
    assert len(launch)==6 and sorted(x for x,y in launch)==sorted(y for x,y in launch)==list(range(6))
    assert [x for x,y in slots]==list(range(n))
    expect=[2,3,4,5] if n==4 else [2,3,4,0,1,5] if conf and not conf['LEGACY'] else list(range(6))
    pair=bool(n==6 and conf and conf['PASS']&128 and not conf['CUT'] and not conf['CHOICE']&128 and conf['CHOICE']&8)
    if pair:expect=[0,2,3,1,4,5]
    assert [y for x,y in slots]==expect,(key,slots,expect)
    own=key['owners']
    assert lit('resolve')==[(n-1,own)]
    assert lit('exit')==[(i,) for i in range(n)]
    boot=one(lit('boot'))
    assert boot[0]==n-1
    event=(p/'events.log').read_text(errors='replace')
    if conf:
        role=one(parse_lines(event,'V3-role'))
        assert (role['threads'],role['sched'],role['dual'])==(n,3,0)
        assert (role['prep'],role['tail'])==((conf['PREP'],conf['TAIL']) if n==6 else (0,0))
        assert (role['iso'],role['route'],role['topo'],role['cache'])==tuple(conf[t] for t in ['ISOLATE','ROUTE','TOPO','CACHE'])
        for metric in ('prep','tail','inner','layout','tally','sync','credit','route','meter','trace','region','program','cert','pulse','strip','primary','consumer','retire','batch','pace','scatter'):
            for row in parse_lines(event,'V3-'+metric):
                out['helper_'+metric].append(dict(**key,**row))
        if key['level']==3:
            if conf['PREP']>=3:
                preps=parse_lines(event,'V3-prep')
                assert sorted(x['tid'] for x in preps)==prep_owners(a,conf)
            if conf['PASS']&32:
                record=one(parse_lines(event,'V3-cert'))
                assert record['invalid']==0 and record['cert']+record['reuse']+record['slow']==role['graphs']
                if conf['PREP']==3 and conf['PASS']&64:assert record['cert']+record['slow']==3
                if conf['PREP']==5 and conf['PASS']&64:assert record['cert']+record['slow']==4
            if conf['TAIL']:assert len(parse_lines(event,'V3-tail'))==1
        for row in parse_lines((p/'full.log').read_text(errors='replace'),'V3-cache'):
            out['archive'].append(dict(**key,**row))
    hds=one(parse_lines(event,'HDS-STAT'))
    assert hds['threads']==n
    if conf:assert hds['dual']==0
    out['hds'].append(dict(**key,**hds))
    sched=lit('sched')
    assert [x for x,y in sched]==list(range(own)) and sum(y for x,y in sched)==72
    cores=q['metadata'].get('core_to_thread')
    if cores:
        assert len(cores)==72 and sorted(Counter(cores).items())==sched
        if conf:assert cores==[x%3 for x in range(24)]+[(x//2)%3 for x in range(48)]
    else:assert key['level']!=3
    out['affinity'].append(dict(**key,active=n,callbacks=len(launch),drops=len(lit('drop')),
        allowed=' '.join(map(str,expect)),sched_cores=' '.join(str(y) for x,y in sched),p=n-1,
        colocated=int(all(y>=2 for x,y in slots if x<own or x==n-1)),outer=boot[1],
        affinity_sha=sha(layout.encode()),map_sha=sha(bytes(cores)) if cores else ''))
def prep(q,key,out):
    if key['level']!=3:return
    all_phases=[]
    for stream in q['scheduler_records']['streams']:
        for r in stream['records']:
            if r['kind']!='graph_prepare':continue
            all_phases.append((r['start_cycles'],r['end_cycles'],stream['scheduler_id'],r['task_id'],r['tasks_processed']))
    if not all_phases:return
    origin=min(t[0] for t in all_phases)
    rank={t:i for i,t in enumerate(sorted({r[3] for r in all_phases}))}
    seen={}
    rows=[]
    for start,end,owner,g,count in sorted(all_phases):
        # Only the actual publication is ordered. Adjacent DFX envelopes may overlap on hand-off.
        row=dict(**key,index=len(rows),graph=rank[g],owner=owner,n=count,elapsed=(end-start)/50,
                 start=(start-origin)/50,end=(end-origin)/50,first=int(g not in seen),handoff=int(g in seen and owner!=seen[g]))
        rows.append(row)
        seen[g]=owner
    firsts=[r['graph'] for r in rows if r['first']]
    out['prep_slices']+=rows
    out['prep'].append(dict(**key,slices=len(rows),graphs=len(rank),n=sum(x['n'] for x in rows),
        duration=sum(x['elapsed'] for x in rows),changes=sum(x['handoff'] for x in rows),
        start_inversions=sum(i>j for s,i in enumerate(firsts) for j in firsts[s+1:]),
        first_graph=firsts[0],max_graph_finish=max(r['end'] for r in rows)))
def calculate(tags=None,persist=True):
    out=defaultdict(list)
    jobs=json.loads((ROOT/'logs/queue.json').read_bytes())
    if tags is None:tags=[j['tag'] for j in jobs if j['dev'] and ' V3 trace' in j['lex'] and j.get('status')=='completed (exit=0)']
    for tag in tags:
        for info,a,p in ct.records(RAW,tag):
            conf=flags(a)
            key=dict(tag=tag,arm=a,level=int(info['mode'][-1]),owners=3 if conf else int(a[-1])-1)
            q=tracefile(p)
            assert q['chip_swimlane_level']==key['level']
            verify_placement(info,a,p,conf,out,key,q)
            prep(q,key,out)
            collapse(p,key,out)
    if persist:
        for k,v in out.items():
            if v:write('probe_'+k,v)
        for k in ['drain','transitions']:
            if not out[k]:continue
            keys=['tag','arm','level','owners']
            write('probe_'+k+'_sum',summarize(out[k],keys,[f for f in out[k][0] if f not in [*keys,'layer']],sum))
    return out
if __name__=='__main__':
    data=calculate(sys.argv[1:] or None)
    print({k:len(v) for k,v in data.items()})
