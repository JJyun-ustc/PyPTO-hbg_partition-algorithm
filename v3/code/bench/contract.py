"""Independent closed decoder contract. All offsets are in elements.

Only the actor/ABI specification enters make(). The recorded task table and
binary program are inputs to validate(), never to contract construction.
"""
from pathlib import Path
from collections import defaultdict,Counter
from copy import deepcopy
from itertools import product
import json,sys,re

ROLES='ordinary SeedQ SeedKV Q K V attention Rms Cast Gate Up SiLU Down DCR MIX InitAttention InitMlp O Join'.split()
def make(phase,width):
    assert phase in (1,2,3) and width in (1,3)
    pro=phase==1
    steady=phase==2
    fp,bf=(4,5) if pro else (21,20)
    nodes=[]
    def mat(i,r=16,c=5120,dt=0,write=False,off=0,pitch=0):
        return [i,off,dt,2*int(write),2,r,pitch or c,c,1]
    def vec(i,count,dt=2,write=False):return [i,0,dt,2*int(write),1,count,1]
    def slot(offset,write=False,cols=5120):
        return mat(fp,16,cols,0,write,offset)
    def vecslot(offset,write=False,cols=5120):
        return mat(bf,16,cols,6,write,offset)
    def add(role,kernel,lane,ts,scalars=(),pred=(),count=1,band=255,tile=255,delta=0,grid=(0,1)):
        ident=len(nodes)
        k=[-1,-1,-1]
        if lane==2:k=[11,12,12]
        else:k[lane]=kernel
        cost={9:40,10:40,12:37,14:292,17:21,3:21,4:21,5:21,16:24,18:15,8:5,11:5}.get(role,4)
        assert len(pred)==len(set(pred)) and all(x<ident for x in pred)
        head=[ident,role,band,tile,delta,lane,count,*grid,cost,3,int(lane==2),len(pred),len(ts),*k]
        nodes.append(dict(head=head,pred=sorted(pred),scalars=list(scalars),ts=ts))
        return ident
    # Independent arena allocation, 1 KiB element-aligned subranges.
    cur=0
    def reserve(width):
        nonlocal cur
        x=cur
        cur+=((width*16+255)//256)*256
        return x
    rms,q,k,v,down,gate,up,out,post,inv=map(reserve,(1,5120,1024,1024,5120,17408,17408,5120,5120,1))
    assert cur==918016
    att=16*5120
    norm=att*2
    tilebuf=norm+att
    assert tilebuf+16*17408==524288
    acc=[q,k,v]
    def init(deps):
        d=int(steady)
        add(16,8,1,[slot(down,True),slot(gate,True,17408),slot(up,True,17408),slot(out,True)],pred=deps,delta=d)
        add(7,4,1,[mat(6 if pro else 1),slot(rms,True,1)],pred=deps,delta=d)
        add(15,3,1,[vecslot(att,True)],pred=deps,delta=d)
    def seeds(deps):
        a=add(1,5,1,[slot(q,True)],pred=deps,delta=int(steady))
        b=add(2,7,1,[slot(k,True,1024),slot(v,True,1024)],pred=deps,delta=int(steady))
        return (a,b,b)
    def projections(deps):
        for p in range(3):
            cols=5120 if not p else 1024
            for band in range(1 if pro else 5):
                sources=[base[p]] if pro else [base[p],deps[band]]
                add(3+p,(6,9,10)[p],0,[slot(acc[p],True,cols),mat(0 if pro else 2,dt=6),
                    mat((1 if pro else 22)+p,5120,cols,6)],[0],sources,(10 if not p else 2)*(5 if pro else 1),
                    255 if pro else band,255 if pro else 0,int(steady),(0,1) if pro else (band,5))
    if pro:
        init([])
        base=seeds([])
        projections([])
        return nodes
    mix=add(14,11,2,[
        [bf,att,6,2,3,16,5120,40,128,128,1],[bf,0,6,2,3,16,5120,40,128,128,1],
        mat(11,704512,128,6,True),mat(12,704512,128,6,True),vec(7,688),
        vec(18,66132544,5,True),vec(19,27840,5,True),slot(q),slot(k,False,1024),
        slot(v,False,1024),mat(4,1,128),mat(5,1,128),mat(9,5500,128),mat(10,5500,128),
        slot(rms,False,1),vec(8,16),vec(6,16)], [0],[],24)
    if steady:base=seeds([mix])
    o=[add(17,14,0,[vecslot(att),mat(13,5120,5120,6),slot(out,True)],[10*c,0],[mix],10,c)
       for c in range(5)]
    casts=[add(8,15+c,1,[vecslot(norm,True),slot(post,True),slot(out),mat(0),mat(17,1)],
               [1024*c,0],[o[c]],1,c) for c in range(5)]
    join=add(18,20,1,[slot(out),mat(0),slot(inv,True,1)],pred=o)
    act=[]
    for first in range(0,17,width):
        w=min(17-first,width)
        deps=[join]
        for c,p in product(range(5),range(2)):
            off=first*1024
            deps.append(add(9+p,21+2*c+p,0,[vecslot(norm),mat(14+p,5120,1024*w,6,False,off,17408),
                mat(fp,16,1024*w,0,True,(gate,up)[p]+off,17408)],[1024*c,0],[casts[c]],w,c,first))
        for t in range(first,first+w):
            act.append(add(11,33,1,[slot(inv,False,1),vecslot(tilebuf,True,17408),
                           slot(gate,False,17408),slot(up,False,17408)],[1024*t],deps,tile=t))
    partial=[[add(12,34,0,[vecslot(tilebuf,False,17408),mat(16,17408,5120,6),slot(down,True)],
                  [1024*t,0,1024*c],[act[t]],1,c,t) for t in range(17)] for c in range(5)]
    done=[]
    for c in range(5):
        def band(i,off=0,write=False,r=16,dt=0):
            return mat(i,r,1024,dt,write,off+c*1024,5120)
        done.append(add(13,35,1,[band(fp,down),band(fp,post),band(1,write=True),band(3,r=1),
                                band(2,write=True,dt=6)],[0],partial[c],1,c))
    if steady:
        init(done)
        projections(done)
    return nodes

def parse_model(p):
    graphs=[]
    for line in p.read_text().splitlines():
        op,*payload=line.split('\t')
        if op=='model':
            graphs.append([])
            continue
        r=list(map(int,payload))
        if op=='v':
            d=r[12]
            assert len(graphs[-1])==r[0] and len(r)>=17+d
            graphs[-1].append(dict(head=r[:17],pred=sorted(r[17:17+d]),scalars=r[17+d:],ts=[]))
        else:
            assert op=='t' and r[0]==len(graphs[-1])-1 and r[1]==len(graphs[-1][-1]['ts'])
            graphs[-1][-1]['ts'].append(r[2:])
    assert graphs and all(g==graphs[0] for g in graphs)
    return graphs[0]

def verify_model(nodes,phase,width):
    expected=make(phase,width)
    assert len(nodes)==len(expected)
    for i,(actual,want) in enumerate(zip(nodes,expected)):
        for k in ('head','pred','scalars','ts'):
            assert actual[k]==want[k], (phase,width,i,k,actual[k],want[k])
    return sum(len(x['pred']) for x in nodes)

def plan(p):
    plans=[]
    for line in p.read_text().splitlines():
        op,*x=line.split('\t')
        xs=list(map(int,x))
        if op=='plan':plans.append(dict(head=xs,tickets=[],groups=[],masks=[]))
        else:plans[-1][op+'s'].append(xs)
    assert plans and all(x==plans[0] for x in plans)
    return plans[0]

def owner_domain(s,team):
    return int(team==5 and s>=2)

def validate_plan(nodes,p,mode,phase,team,variant='D0'):
    n,ii,rec,res,window,span,nbytes,extension,pc,b,storage=p['head']
    assert n==len(nodes) and ii>=max(rec,res,window,span)
    assigned=defaultdict(list)
    streams=defaultdict(list)
    lanes=defaultdict(list)
    for t,j,start,end,s,core,lane in p['tickets']:
        x=nodes[t]['head']
        assert x[5]==lane and 0<=start<end<=ii and 0<=s<team
        assert 0<=core<((24+team-1-s)//team)*(2 if lane==1 else 1)
        assigned[t].append((j,start,end,s,core,lane))
        if lane!=2:
            lanes[s,core,lane].append((start,end))
            streams[s,lane].append((start,t,j))
    for key,rows in lanes.items():
        seq=sorted(rows)
        assert all(r[1]<=s[0] for r,s in zip(seq,seq[1:]))
    for t,node in enumerate(nodes):
        assert sorted(row[0] for row in assigned[t])==list(range(node['head'][6]))
        for u in node['pred']:
            assert max(row[2] for row in assigned[u])<=min(row[1] for row in assigned[t])
    common=dict(phase=phase,S=team,n=n,ii=ii,rec=rec,res=res,window=window,span=span,nbytes=nbytes,
              extension=nbytes-extension if extension else 0,pc=pc,blocks=b,mutable_union_bytes=storage)
    if phase==1 or mode in 'BK':
        assert not p['groups'] and not p['masks'] and extension==0
        return dict(**common,groups=0,arcs=0,words=0,cross_words=0,ambig_words=0)
    keys=defaultdict(list)
    for t,node in enumerate(nodes[1:],1):
        h=node['head']
        keys[h[5],h[4],tuple(node['pred']),t if mode=='S' else 0].append(t)
    expected=sorted(keys.values(),key=lambda v:min(v))
    assert len(expected)==len(p['groups'])
    mapping={}
    cross=0
    ambiguous=0
    origin=[]
    arcs=0
    for g,last,degree,words,*targets in p['groups']:
        assert targets==expected[g] and last==max(targets) and len(nodes[last]['pred'])==degree
        assert sum(w[0]==g for w in p['masks'])==words
        arcs+=degree
        for t in targets:mapping[t]=g
        arrivals=[(r[2],r[3]) for u in nodes[last]['pred'] for r in assigned[u]]
        finish=max(r[0] for r in arrivals)
        origin.append({owner_domain(s,team) for end,s in arrivals if end==finish})
    golden=defaultdict(int)
    for (s,lane),items in streams.items():
        assert len(set(a[0] for a in items))==len(items)
        for i,(_,t,j) in enumerate(sorted(items)):
            golden[mapping[t],s,lane,i//64] |= 1<<(i%64)
    assert len(golden)==len(p['masks'])
    for g,s,lane,word,bits in p['masks']:
        assert golden.pop((g,s,lane,word))==bits
        if len(origin[g])>1:ambiguous+=1
        else:cross+=owner_domain(s,team) not in origin[g]
    assert not golden
    return dict(**common,groups=len(mapping) if mode=='S' else len(expected),arcs=arcs,words=len(p['masks']),
                cross_words=cross,ambig_words=ambiguous)

def cert(path):
    solutions=[]
    for row in path.read_text().splitlines():
        parts=row.split('\t')
        if parts[0]=='matrix':
            n,old,new,ns=map(int,parts[1:])
            solutions.append((n,old,new,ns,[]))
        else:solutions[-1][-1].append(list(map(int,parts)))
    for n,old,new,ns,rows in solutions:
        assert len(rows)==n and len(set(r[0] for r in rows))==n
        assert sorted(r[1] for r in rows)==list(range(n))
        assert old==sum(r[4+i] for i,r in enumerate(rows)) and all(r[4+i]>=0 for i,r in enumerate(rows))
        assert new==sum(r[4+r[1]] for r in rows)==sum(r[2]+r[3] for r in rows)<=old
        for i,(_,j,u,v,*line) in enumerate(rows):
            assert len(line)==n and line[j]>=0 and line[j]==u+rows[j][3]
            assert all(c==-1 or (c>=u+rows[l][3] and 0<=c<=26) for l,c in enumerate(line))
    assert solutions
    return solutions

def mutation_tests():
    ref=make(2,1)
    def reject(f):
        got=deepcopy(ref)
        f(got[14])
        try: verify_model(got,2,1)
        except AssertionError:return
        raise AssertionError('undetected mutation')
    reject(lambda x:x['ts'][1].__setitem__(0,15))
    reject(lambda x:x['ts'][1].__setitem__(1,5120*17408))
    reject(lambda x:x['scalars'].__setitem__(0,1024))
    reject(lambda x:x['pred'].append(x['pred'][0]))
    print('NEGATIVE same-shape substitution, wrong-layer offset, scalar, multiplicity PASS')


def kvs(line):
    def coerce(s):
        try:return int(s)
        except ValueError:return s
    return {k:coerce(v) for k,v in re.findall(r'(\w+)=([^\s",\]]+)',line)}

def fields(data,op):
    return [kvs(line.split('['+op+'] ',1)[1]) for line in data.splitlines() if '['+op+'] ' in line]

def shape_width(variant,mode):
    return 3 if mode in 'CBT' else 1

def records(logs,tag):
    root=logs/tag
    run=(root/'run.log').read_text(errors='replace')
    info=kvs(next(l for l in run.splitlines() if l.startswith('RUN tag=')))
    assert 'FINISHED '+tag in run and info['tag']==tag
    entries=sorted((p for p in root.iterdir() if p.is_dir() and p.name[0].isdigit()),key=lambda p:int(p.name.split('_')[0]))
    for i,p in enumerate(entries,1):
        lab=p.name.split('_')[1]
        assert int(p.name.split('_')[0])==i and 'PASS '+lab+' ' in run
        yield info,lab,p
    assert entries and len(entries)==run.count('\nSTART ')

def base_checks(info,lab,p):
    arm=lab[-2:]
    stdout=(p/'stdout.log').read_text(errors='replace')
    data=(p/'full.log').read_text(errors='replace')
    ev=(p/'events.log').read_text(errors='replace')
    mode=info['mode']
    lines=stdout.splitlines()
    case=next(l for l in lines if l.startswith('CASE ')).split()
    build=arm[0] if arm[0] in 'CF' else lab[:-2] or info['version']
    n=info['n']
    probe=mode in ('gold','audit')
    gold=mode=='gold'
    assert case==list(map(str,['CASE',build,arm,mode,info['device'],n,info['seed'],info['seq'],'probe',probe])),(p,case)
    assert 'verified prebuilt callable' in data and '[qwen] PASSED' in data
    assert not re.search('Traceback|READY_QUEUE_OVERFLOW|Golden mismatch|aclrtSynchronizeStream failed',data)
    for event in ('CHECK','DIRECT','PRESERVE','C_REF','RESET','HBM'):
        num={'CHECK':3,'DIRECT':3,'PRESERVE':2,'C_REF':1,'RESET':int(gold),'HBM':3*int(mode!='verify')}[event]
        assert len([l for l in lines if l.startswith(event+' ')])==num*(n if gold and event!='HBM' else 1),(p,event)
    for step in range(1 if gold else n,n+1):
        if gold:assert ('RESET %d KV=%s OUT=poison'%(step,'uploaded' if step==1 else 'restored')) in lines
        for name,size in [('out',81920),('k_cache',655360),('v_cache',655360)]:
            if name!='out':assert f'PRESERVE {step} {name} 3606446080 bits_equal=1' in lines
            for event in ('CHECK','DIRECT'):
                row=next(x for x in lines if x.startswith(f'{event} {step} {name} {size} '))
                assert row.endswith(' PASS')
                assert all(0<=float(x)<float('inf') for x in row.split()[-3:-1])
    if mode!='verify':
        assert re.findall(r'Config: threads=(\d+), cores=72,',ev)==[arm[-1]]*n,(p,'threads')
    return build,arm,stdout,data,ev

def check_gold(info,lab,p):
    build,arm,stdout,data,ev=base_checks(info,lab,p)
    assert info['mode']=='gold'
    mode=arm[0]
    n=info['n']
    team=int(arm[1])-1
    width=shape_width(build,mode)
    out=dict(build=build,arm=arm,passes=n,shape=info['shape'],plans=[],certs=[])
    if mode=='F':return out
    runs=fields(ev,'Elastic-run')
    assert len(runs)==n
    for r in runs:
        required=dict(threads=team+1,graphs=41,steady=39,resident=41,drained=1,
            direct=7907 if width==3 else 12307,signals=19116 if width==3 else 23516,
            issued=16270,control=0,dynamic=41,next=2730)
        if mode=='Y':required.update(resident=1,direct=7,dynamic=12341,issued=25)
        assert required.items()<=r.items(),(p,r,required)
    out['runs']=runs
    if mode=='C':return out
    model=p/'model'
    for phase in (1,2,3):
        nodes=parse_model(model/f'model_{phase}.tsv')
        edges=verify_model(nodes,phase,width)
        for s in (3,5):
            schedule=plan(model/f'plan_{phase}_{s}.tsv')
            stats=validate_plan(nodes,schedule,mode,phase,s,build)
            stats.update(edges=edges,tensors=sum(len(x['ts']) for x in nodes),
                         scalars=sum(len(x['scalars']) for x in nodes))
            out['plans'].append(stats)
            if phase!=1 and mode in 'MDTPY':
                for batch in ([1] if width==3 else [0,1]):
                    for size,old,new,elapsed,_ in cert(model/f'cost_{phase}_{s}_{batch}.tsv'):
                        assert size==(170 if batch==0 else 85)
                        out['certs'].append(dict(phase=phase,S=s,batch=batch,size=size,old=old,new=new,ns=elapsed))
    on=mode not in 'BK'
    chosen={u['phase']:u for u in out['plans'] if u['S']==team}
    bodies=fields(ev,'V2-body')
    checks=fields(ev,'V2-check')
    ops=fields(ev,'V2-ops')
    assert len(bodies)==3*n and len(checks)==len(ops)==n
    assert Counter(u['phase'] for u in bodies)=={1:n,2:n,3:n}
    for body in bodies:
        u=chosen[body['phase']]
        assert (body['q'],body['a'],body['words'],body['ext_bytes'],body['local'])==(
            u['groups'],u['arcs'],u['words'],u['extension'],u['blocks']),(body,u)
        assert body['mode']==(ord(mode) if on and u['phase']!=1 else 0)
        assert body['slice']==(u['n']+3)//4
    for test,op in zip(checks,ops):
        assert test['ext']==test['probes']==40*on and test['blocks']==16245*on
        assert test['groups']==39*chosen[2]['groups']+chosen[3]['groups']
        assert test['slices']==(1997 if width==3 else 3117) and test['hz']>0
        expect=16245 if mode=='P' else 39*chosen[2]['words']+chosen[3]['words']
        assert op['expected']==expect
        assert op['writes']==(expect if mode!='Y' else 0)
        assert op['requested']-op['lost']==16245*(on and mode!='Y')
    if build=='D2':
        batches=fields(ev,'V2-cohort')
        assert len(batches)==n*team,(p,batches)
        for j in range(n):
            seen=batches[j*team:(j+1)*team]
            assert sorted(r['id'] for r in seen)==list(range(team))
            denied=sum(r['retry'] for r in seen)
            expected=40 if on and mode!='Y' else 0
            assert all(r['launch']+denied==expected for r in seen),(p,seen)
            assert (denied == 0 if not expected else denied < expected)
        out.update(cohorts=batches)
    out.update(bodies=bodies,checks=checks,ops=ops)
    return out

def audit_gold(logs,tags):
    mutation_tests()
    all_results={}
    for tag in tags:
        for info,lab,p in records(logs,tag):
            key=f'{tag}/{p.name}'
            result=check_gold(info,lab,p)
            print('QUALIFIED',key,'steps',result['passes'],'plans',len(result['plans']),'matrices',len(result['certs']))
            all_results[key]=result
    assert all_results
    return all_results

if __name__=='__main__':
    assert __debug__
    values=audit_gold(Path(sys.argv[1]),sys.argv[3:])
    Path(sys.argv[2]).write_text(json.dumps(values,indent=2)+'\n')
    print('GOLD PASS',len(values),sum(r['passes'] for r in values.values()))
