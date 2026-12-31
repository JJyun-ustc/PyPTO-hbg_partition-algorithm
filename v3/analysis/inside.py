"""Instrumented MIX. Durations never contribute a ranking observation."""
from common import *
import probe,stages,images_check
PARENT=['ZKA2','ZFD1','ZFD2','ZFD3']
LABELS=['ZIC'+str(i) for i in range(4)]
PHASE='arrival lookup heads rope sync1 init full last drain sync2 combine store'.split()
HEAD='[V3-inset] '
BASE='[V3-ic] '

def parse(text,k,n):
    assert '[V3-inbad]' not in text
    rows=[]
    for l in text.splitlines():
        if HEAD in l:
            assert l.split(HEAD,1)[1].strip()==f'ok=1 pieces={k} rows=144'
            rows.append({})
        if BASE in l:
            assert rows
            match=re.fullmatch(r'k=(\d+) layer=(\d+) lane=(\d+)((?: [0-9]+){12})',l.split(BASE,1)[1].strip())
            assert match and int(match[1])==k
            layer=int(match[2]);lane=int(match[3])
            assert layer in (9,39) and 0<=lane<72 and (layer,lane) not in rows[-1]
            q=tuple(map(int,match[4].split()))
            assert list(q)==sorted(q) and q[6]>q[5] and q[-1]<=50000000
            if not k:assert q[8]==q[9]
            rows[-1][layer,lane]=q
    assert len(rows)==n
    for one in rows:
        assert len(one)==144
        for layer in [9,39]:assert min(one[layer,i][0] for i in range(72))==0
    return rows

def analyze(key,group,out):
    assert len(group)==72 and all(len(x)==12 for x in group)
    def row(line):
        return [line[0]]+[b-a for a,b in zip(line,line[1:])]
    def expand(v):return {s:a/50 for s,a in zip(PHASE,v)}
    for x in group:assert sum(row(x))==x[-1]
    # Wall attribution is based on the last observed lane at each
    # checkpoint. It is not a sum of all the per-lane durations.
    high=[max(t) for t in zip(*group)];low=[min(t) for t in zip(*group)]
    end=high[-1]
    who=[i for i,x in enumerate(group) if x[-1]==end]
    final=who[0]
    assert low[0]==0
    wall=row(high)
    assert sum(wall)==end and all(v>=0 for v in wall)
    out['boundary'].append(dict(**key,total=end/50,final=final,leaders=len(who),**expand(wall)))
    out['winner'].append(dict(**key,total=end/50,final=final,**expand(row(group[final]))))
    out['spread'].append(dict(**key,**expand([a-b for a,b in zip(high,low)])))
    for r in range(3):
        for s in range(3):
            indices=[g*3+s for g in range(r*8,(r+1)*8)]
            lanes=[group[i] for i in indices]
            durations=[row(q) for q in lanes]
            out['classes'].append(dict(**key,third=r,unit=['C','V0','V1'][s],n=8,
                latest=max(z[-1] for z in lanes)/50,**expand([mean(t) for t in zip(*durations)])))
    return end

def compare(r,groups,key,out,d):
    arm=r['arm'];q=tracefile(d)
    assert q['metadata']['clock_freq_hz']==50000000 and q['chip_swimlane_level']==3
    xs=stages.decode(q,probe.flags(arm))
    for layer in (9,39):
        wave=[v for v in xs.values() if v.layer==layer and v.kind=='Mix']
        assert len(wave)==72
        inner=[groups[layer,i] for i in range(72)]
        size=max(t[-1] for t in inner)-min(t[0] for t in inner)
        full=max(t.end for t in wave)-min(t.start for t in wave)
        # Leave possible timer reversals explicit, with no clock repair.
        out['envelope'].append(dict(**key,layer=layer,total=full/50,inside=size/50,
            gap=(full-size)/50,nonnegative=int(full>=size)))

def test():
    for k in range(4):
        sample=f'{HEAD}ok=1 pieces={k} rows=144\n'
        for t in (9,39):
            for lane in range(72):
                line=' '.join(str(2*i+lane) for i in [0,1,2,3,4,5,6,7,8,9 if k else 8,10,11])
                sample+=f'{BASE}k={k} layer={t} lane={lane} {line}\n'
        block=one(parse(sample,k,1))
        assert analyze({},[block[9,i] for i in range(72)],defaultdict(list))==93
        for a,b in [('ok=1','ok=0'),('lane=0','lane=1'),('lane=71','lane=72'),('lane=70','lane=−1'),
                    ('rows=144','rows=145'),('layer=9','layer=33'),(' 6 8 ',' 9 8 '),
                    (' 10 12 ',' 10 10 '),('0 2 4 ','1 2 4 '),(' 22\n',' 90000000\n')]:
            assert a in sample
            try:parse(sample.replace(a,b,1),k,1)
            except AssertionError:pass
            else:raise AssertionError((a,b))
    print('Inside kernel checks 4 shapes, 40 damaged record streams rejected')

def run(guard=False):
    images=matrix(read('build_images'),['arm'])
    tests=matrix(read('host_tests'),['arm'])
    ker=matrix(read('build_incore'),['arm','id'])
    shots=groups(read('run_receipts'),['build'])
    out=defaultdict(list);selected=[]
    for k,(label,parent) in enumerate(zip(LABELS,PARENT)):
        cfg=lambda a:json.loads((ROOT/'code/v3/arms'/(a+'.json')).read_bytes())
        a,b=cfg(label),cfg(parent)
        assert a['flags']==dict(b['flags'],DIAG=9) and a['parent']==parent
        assert tests[label,]['inside']=='1'
        changed=[]
        for i in map(str,range(37)):
            x=ker[label,i];y=ker[parent,i]
            assert x['directions']==y['directions'] and x['sig_diff_F']==y['sig_diff_F']=='0'
            for z in (x,y):
                assert z['sig']==sha(images_check.prefix(list(map(int,z['directions'].split())),int(z['n'])))
            assert (x['sig']!=y['sig'])==(x['n']!=y['n'])
            if i not in ('11','12'):assert x['n']==y['n']
            if x['binary']!=y['binary']:changed.append(int(i))
        assert changed==[11,12],(label,changed)
        assert all(images[label,][f]==images[parent,][f] for f in ('units','flags_diff','pin'))
        data=shots[label,]
        assert all(r['mode'] in ('guard','trace3') for r in data)
        if guard:data=[r for r in data if r['mode']=='guard']
        for arm in [label+'4',label+'6']:
            own=[r for r in data if r['arm']==arm]
            assert sorted(r['shape'] for r in own if r['mode']=='guard')==list('demsw')
            if not guard:assert sorted(r['tag'] for r in own if r['mode']=='trace3')==['icAp3','icBp3']
            for r in own:
                d=one((RAW/r['tag']).glob('[0-9]*_'+arm))
                assert r['binary_receipt']==images[label,]['stamp']
                n=int(r['n'])
                assert n==(1 if r['mode']=='trace3' else 3 if r['shape']=='e' else 2)
                observed=parse((d/'full.log').read_text(errors='replace'),k,n)
                for it,rec in enumerate(observed,1):
                    key=dict(tag=r['tag'],arm=arm,mode=r['mode'],step=it,shape=r['shape'])
                    for layer in (9,39):analyze(dict(**key,layer=layer),[rec[layer,i] for i in range(72)],out)
                    if r['mode']=='trace3':compare(r,rec,key,out,d)
            selected.append(arm)
    assert len(out['boundary'])==(176 if guard else 208)
    for table,items in out.items():write('inside_'+table,items)
    terms=['total']+PHASE
    keys=['mode','arm','shape','layer']
    for name in ['boundary','winner']:
        summary=summarize(out[name],keys,terms,mean)
        write('inside_'+name+'_mean',summary)
        for r in summary:assert abs(sum(r[k] for k in PHASE)-r['total'])<1e-8
    print('Inside MIX boundary profiles',len(selected),len(out['boundary']),'waves',72*len(out['boundary']),'lanes')

if __name__=='__main__':
    test()
    if '--selftest' not in sys.argv:run('--guard' in sys.argv)
