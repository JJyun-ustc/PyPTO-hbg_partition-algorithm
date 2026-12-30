"""Preregistered comparison. One paired observation per full queue allocation."""
from common import *
MAIN=['C4','C6','F4','F6','D4','D6']
ABL='C6 B6 K6 S6 G6 M6 D6 T6 A6 P6'.split()
SIDE=['C4','C6','D4','D6']
MAINPAIRS=['C6/D6','F6/D6','D4/D6','C4/D4','F4/D6','F4/D4','C4/C6','F4/F6','C4/D6']
ABLPAIRS=['C6/B6','B6/K6','K6/S6','S6/G6','G6/M6','A6/D6','G6/A6','M6/D6','D6/T6','D6/P6','K6/A6','C6/T6','C6/D6','C6/A6','C6/G6']
def arms(row):
    return [MAIN[(row+x)%6] for x in (0,1,5,2,4,3)]
def allocations(family,rows_):
    m=re.fullmatch(r'([pasd])(\d)',family)
    if m:
        prefix,num=m.groups()
        if prefix=='p':
            return ('m',105,[arms(i) for i in range(6)],MAINPAIRS)
        seq=ABL if prefix=='a' else SIDE
        return (prefix if prefix!='a' else 'm',65,[seq,seq[::-1]],ABLPAIRS if prefix=='a' else ['C6/D6','D4/D6','C4/D4','C4/C6'])
    assert re.fullmatch(r'x[12]',family),family
    seq=rows_[0]
    assert all(len(q)==4 and q[0]=='D' and q[-2:]=='D6' for q in seq)
    assert len(seq)==2 and int(seq[0][1])<int(seq[1][1]) and seq[1][1]==family[-1]
    return ('m',65,[seq,seq[::-1]],['/'.join(seq)])

def identity(p,build):
    return tuple([sha(p/(build+s)) for s in ('.sha','.artifact')]+[sha(next(p.glob('fixture_*.pt.sha256')))])
def gold_gate():
    gate={}
    for rel,v in approved().items():
        b=v['build']
        key=(b,v['arm'],v['shape'])
        value=identity(RAW/rel,b)
        assert gate.setdefault(key,value)==value
    return gate
def crunch(families,partial=False):
    calls=[]
    processes=[]
    pairs=[]
    groups=[]
    contrast=[]
    gate=gold_gate()
    kernel_hashes={}
    for fam,tags in families.items():
        tags_arms=[[arm for info,arm,p in source(tag)] for tag in tags]
        shape,n,schedule,tests=allocations(fam,tags_arms)
        assert tags_arms==(schedule[:len(tags)] if partial else schedule),(fam,tags_arms,schedule)
        if fam.startswith('p') and not partial:
            assert len(set((a,b) for seq in tags_arms for a,b in zip(seq,seq[1:])))==30
            assert all(len(set(col))==6 for col in zip(*tags_arms))
        pooled=defaultdict(list)
        individual=defaultdict(list)
        for rep,tag in enumerate(tags,1):
            within={}
            ids=set()
            samples=set()
            for order,(info,label,p) in enumerate(source(tag),1):
                build,arm,stdout,data,ev=base_checks(info,label,p)
                assert info['mode']=='verify' and info['shape']==shape and info['n']==n
                assert info['version']=='D'+fam[-1]
                assert identity(p,build)==gate[build,arm,shape],(tag,p)
                assert not (p/'model').exists() and not (p/'trace').exists()
                samples.add(sha(next(p.glob('fixture*.sha256'))))
                hashes={r['func_id']:(r['code_bytes'],r['code_fnv1a64']) for r in
                    (kvs(l) for l in data.splitlines() if 'Callable code:' in l)}
                assert len(hashes)==37,(p,len(hashes))
                for i,r in hashes.items():assert kernel_hashes.setdefault(i,r)==r,(p,i)
                assert len(kernel_hashes)==37
                raw=spans(data)
                assert list(raw)==list(range(1,n+1))
                meta=dict(family=fam,rep=rep,tag=tag,order=order,label=label,build=build,arm=arm,
                          shape=shape,seed=info['seed'],seq=info['seq'],queue_id=info['device'])
                hot=[val for i,val in raw.items() if i>5]
                for i,v in raw.items():
                    assert v['dev']==info['device']
                    ids.add(v['dev'])
                    calls.append(dict(**meta,inv=i,hot=int(i>5),**v))
                row=dict(**meta,n=n,warm=5,kernels=len(hashes))
                for key in ('device','wall','bind','prepare','image','runner'):
                    if key not in hot[0]:continue
                    numbers=[x[key] for x in hot]
                    field='dev' if key=='device' else key
                    row[field+'_p50']=median(numbers)
                    row[field+'_p95']=pctl(numbers)
                    row[field+'_first']=raw[1][key]
                row['tps']=16000/row['dev_p50']
                row['chip_tps']=16000/row['wall_p50']
                processes.append(row)
                within[label]=row
                pooled[label].extend(hot)
                individual[label].append(row)
            assert len(samples)==len(ids)==1
            for z in tests:
                base,cand=z.split('/')
                a,b=within[base],within[cand]
                record=dict(family=fam,tag=tag,rep=rep,base=base,candidate=cand)
                for key in ['dev_p50','dev_p95','wall_p50','wall_p95','bind_p50']:
                    record[key+'_pct']=100*(1-b[key]/a[key])
                    record[key+'_us']=1000*(a[key]-b[key])
                pairs.append(record)
        for label,values in individual.items():
            v=dict(family=fam,label=label,n_proc=len(values),hot_samples=len(pooled[label]))
            for field in ['dev','wall','bind','image','prepare']:
                raw_key=field if field!='dev' else 'device'
                for suff in ['_p50','_p95','_first']:
                    v[field+suff]=median(t[field+suff] for t in values)
                v[field+'_pooled_p95']=pctl(t[raw_key] for t in pooled[label])
            v['tps']=16000/v['dev_p50']
            v['wall_tps']=16000/v['wall_p50']
            groups.append(v)
        for z in tests:
            base,cand=z.split('/')
            cond=[r for r in pairs if r['family']==fam and r['base']==base and r['candidate']==cand]
            assert len(cond)==len(tags)
            v=dict(family=fam,base=base,candidate=cand,n=len(tags))
            for k in ['dev_p50','dev_p95','wall_p50','wall_p95','bind_p50']:
                seq=[x[k+'_pct'] for x in cond]
                v.update({k+'_pct':median(seq),k+'_min':min(seq),k+'_max':max(seq),
                    k+'_wins':sum(x>0 for x in seq),k+'_losses':sum(x<0 for x in seq),
                    k+'_us':median(x[k+'_us'] for x in cond)})
            contrast.append(v)
    for key,items in [('calls',calls),('processes',processes),('pairs',pairs),('groups',groups),('contrasts',contrast)]:
        write(key,items)
    print('Verified',len(calls),'invocations',len(processes),'processes',len(pairs),'within-allocation comparisons')
    return calls,processes,pairs,groups,contrast

def decision(fam,contrast):
    def item(a,b):return next(v for v in contrast if v['family']==fam and v['base']==a and v['candidate']==b)
    d=item('C6','D6')
    assert d['n']==6
    rules=dict(gain=d['dev_p50_pct']>=.5,wins=d['dev_p50_wins']>=5,
               beats_F6=item('F6','D6')['dev_p50_pct']>0,
               beats_D4=item('D4','D6')['dev_p50_pct']>0,
               preserve_4T=item('C4','D4')['dev_p50_pct']>=-.5,
               tail=not (d['dev_p95_losses']>=4 and d['dev_p95_pct']<-.5))
    for suffix in 'sd':
        row=next((v for v in contrast if v['family']==suffix+fam[-1] and v['base']=='C6' and v['candidate']=='D6'),None)
        if row is not None:
            assert row['n']==2
            rules[suffix]=not (row['dev_p50_losses']==2 and row['dev_p50_pct']<-.5)
    return dict(family=fam,**rules,all_tested_pass=all(rules.values()),best4=item('F4','D6')['dev_p50_pct']>0)

def main():
    conf=json.loads(read(BASE/'code'/'experiments.json'))
    groups=conf['groups']
    _,_,_,_,contrast=crunch(groups)
    write('criteria',[decision(fam,contrast) for fam in groups if fam.startswith('p')])
    for key in groups:
        if not key.startswith('x'):continue
        screen=next(v for v in contrast if v['family']==key)
        assert screen['n']==2
        print(key,'replace',screen['dev_p50_wins']==2,screen['dev_p50_pct'])
if __name__=='__main__':main()
