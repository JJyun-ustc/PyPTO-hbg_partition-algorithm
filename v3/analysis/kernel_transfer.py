"""Translate held-out per-task service changes into predicted makespan.
The loop does not match anonymous blocks, modify a device, or score any candidate.
"""
from common import *
from fractions import Fraction as Fr
from itertools import combinations
import definition,frontier,probe,stages,gap_response as gap

TARGET=['O','GU','Down']
BIT={k:1<<i for i,k in enumerate(TARGET)}
def layouts(tag,arm,p,graphs):
    f=probe.flags(arm)
    q=tracefile(p)
    assert q['chip_swimlane_level']==int(tag[-1])
    works=stages.decode(q,f)
    by=defaultdict(list);first={};series=defaultdict(Counter);lengths=defaultdict(Counter)
    for w in works.values():
        by[w.g].append(w)
        if w.kind in BIT:
            key=w.layer,w.kind
            first[key]=min(w.t,first.get(key,w.t))
    groups=[];counts=Counter();service=Counter()
    end=0
    for g,ws in sorted(by.items()):
        seq=sorted(ws,key=lambda w:(w.start,w.c));it=iter(seq)
        if not groups:start=end=seq[0].start
        tt=graphs[frontier.schema(arm,f,graphs,g)]['tasks']
        pack=[]
        for edge,lat,lag,kind in gap.encode(seq,tt):
            label=None
            if kind!='mix_open':
                w=next(it)
                assert lat==w.end-w.start>0
                if w.kind in BIT:
                    assert kind==w.kind and w.c<24
                    code=kind,w.kernel,w.t-first[w.layer,kind]
                    label=w.layer,code
                    counts[kind]+=1;service[kind]+=lat
                    series[code][w.layer]+=1
                    lengths[code][w.layer]+=lat
            pack.append((edge,lat+lag,lat,label))
        assert next(it,None) is None
        assert end<=seq[0].start
        groups.append((seq[0].start-end,pack))
        end=max(w.end for w in seq)
    assert counts=={'O':2000,'GU':6800,'Down':3400}
    for c in series.values():assert set(c)==set(range(40)) and len(set(c.values()))==1
    return dict(arm=arm,series=series,lengths=lengths,groups=groups,service=service,span=end-start)
def fit(b,a,fields,mode):
    assert b['series']==a['series']
    flip=mode=='parity'
    def fold(l):return l%2 if flip else l//20
    ans={};den=1
    for key,c in b['series'].items():
        if key[0] not in fields:continue
        gap={i:b['lengths'][key][i]-a['lengths'][key][i] for i in c}
        for h in [0,1]:
            train=[i for i in c if fold(i)!=h]
            assert len(train)==20
            val=Fr(sum(gap[i] for i in train),sum(c[i] for i in train))
            den=math.lcm(den,val.denominator)
            for i in c:
                if fold(i)==h:ans[i,key]=val
    for k in fields:
        total=sum(b['series'][key][l]*v for (l,key),v in ans.items() if key[0]==k)
        assert total==b['service'][k]-a['service'][k]
    assert den>0
    return {k:int(v*den) for k,v in ans.items()},den

def evaluation(groups,delta,den,sgn):
    value=[0]*8;clipped=0
    for initial,pack in groups:
        t=[[initial*den]*8]
        for edges,weight,lat,label in pack:
            if len(edges)==1:ready=t[edges[0]]
            else:ready=map(max,zip(*(t[e] for e in edges)))
            row=[x+weight*den for x in ready]
            if label in delta:
                bit=BIT[label[1][0]]
                # Do not remove the attached issue lag.
                amount=sgn*delta[label]
                if lat*den+amount<0:
                    amount=-lat*den
                    clipped+=1
                for m in range(8):
                    if m&bit:row[m]+=amount
            t.append(row)
        value=[x+max(xs) for x,xs in zip(value,zip(*t))]
    return value,clipped

def estimate(b,a,fields,mode,side):
    delta,den=fit(b,a,fields,mode)
    plan,sign=(b,-1) if side=='forward' else (a,1)
    raw,clip=evaluation(plan['groups'],delta,den,sign)
    assert raw[0]==plan['span']*den
    v=[Fr(sign*(x-raw[0]),den*50) for x in raw]
    parts={}
    for k,bit in BIT.items():
        parts[k]=sum((v[m|bit]-v[m])*(1 if m.bit_count()==1 else 2) for m in range(8) if not m&bit)/6
        if k not in fields:assert parts[k]==v[bit]==v[7]-v[7-bit]==0
    assert sum(parts.values())==v[7]
    return v,parts,clip
def test():
    # A fork where saving time in only one arm changes which arm finishes last.
    a=(0,('GU',31,0));b=(0,('Down',34,0))
    p=[(1,[((0,),10,6,a),((0,),8,7,b),((1,2),3,2,None)])]
    v,n=evaluation(p,{a:5,b:-1},1,-1)
    assert not n and v==[14,14,12,12,14,14,13,13]
    v,n=evaluation(p,{a:16,b:-1},1,-1)
    assert n==1 and v[2]==12 and v[7]==13
    from random import Random
    r=Random(105)
    for n in range(1,26):
        links=[];paths=[[(0,)*8]];delta={}
        for i in range(n):
            edges=tuple(r.sample(range(i+1),r.randint(1,min(3,i+1))))
            k=r.choice(TARGET);label=i,(k,1,1)
            lag=r.randint(0,7);d=r.randint(1,40);cost=r.randint(-9,9)
            links.append((edges,d+lag,d,label));delta[label]=cost
            paths.append([tuple(value+lag+max(0,d+(cost if m&BIT[k] else 0)) for m,value in enumerate(vec))
               for j in edges for vec in paths[j]])
        direct=[max(t) for t in zip(*(v for z in paths for v in z))]
        assert direct==evaluation([(0,links)],delta,1,1)[0]
def run():
    from images_check import prefix as signature
    test()
    if '--selftest' in sys.argv:return
    old='--history' in sys.argv
    scans={'kwp':[('ZTP'+w,'ZKA2'+w) for w in '46'],'i1wp':[('ZW26','ZWK6')],
           'kopxp':[('ZKA26','ZKO6')]}
    if not old:
        for t,labels in [('i2kp','ZKA2 ZKM ZKO ZKMO'),('i2jp','ZWK ZWM ZWO ZWMO')]:
            arms=labels.split()
            scans[t]=[(arms[0]+'4',arms[-1]+'4')]+[(arms[i]+'6',arms[j]+'6') for i,j in [(0,1),(0,2),(0,3),(1,3),(2,3)]]
    graphs=definition.load()
    abi={(r['arm'],int(r['id'])):r for r in read('build_incore')}
    check=matrix(read('local_setup_paths'),['tag','arm'])
    rows=[];summaries=[];effects=[]
    for prefix,pairs in scans.items():
        for level in '123':
            tag=prefix+level
            needed={a for pair in pairs for a in pair}
            variants={a:layouts(tag,a,p,graphs) for _,a,p in ct.records(RAW,tag) if a in needed}
            for b,a in pairs:
                ref=variants[b];alt=variants[a]
                assert all(round(float(check[tag,p['arm']]['span'])*50)==p['span'] for p in (ref,alt))
                assert b[-1]==a[-1]
                switches=probe.flags(a);other=probe.flags(b)
                assert switches['CUT']==other['CUT'] and switches['SPLIT']==other['SPLIT']
                fields=set();expect=set()
                for k in range(37):
                    base=abi[b[:-1],k];cand=abi[a[:-1],k]
                    assert base['directions']==cand['directions']
                    params=list(map(int,base['directions'].split()))
                    for img in [base,cand]:assert img['sig']==sha(signature(params,int(img['n'])))
                    if base['binary']!=cand['binary']:expect.add(k)
                for c in ref['series']:
                    if c[1] in expect:fields.add(c[0])
                assert fields and expect=={k for z,k,t in ref['series'] if z in fields}
                key=dict(tag=tag,base=b,alt=a,level=level,fields=' '.join(k for k in TARGET if k in fields))
                actual=(ref['span']-alt['span'])/50
                predicted=[];by=defaultdict(list)
                for mode in ['parity','half']:
                    for side in ['forward','backward']:
                        v,parts,clip=estimate(ref,alt,fields,mode,side)
                        predicted.append(float(v[7]))
                        rows.append(dict(**key,mode=mode,side=side,actual=actual,predicted=float(v[7]),residual=actual-float(v[7]),
                             clip=clip,**{'only_'+k:float(v[BIT[k]]) for k in TARGET},**{k:float(parts[k]) for k in TARGET}))
                        for k in fields:by[k].append(float(parts[k]))
                eq={k:(ref['service'][k]-alt['service'][k])/1200 for k in TARGET}
                for k in TARGET:
                    if k not in fields:continue
                    effects.append(dict(**key,family=k,equiv=eq[k],min=min(by[k]),avg=mean(by[k]),max=max(by[k])))
                avg=mean(predicted)
                summaries.append(dict(**key,actual=actual,capacity=sum(eq[k] for k in TARGET if k in fields),
                    min=min(predicted),avg=avg,max=max(predicted),residual=actual-avg,
                    unmodified=sum(eq[k] for k in TARGET if k not in fields),**eq))
    assert len(rows)==4*len(summaries)
    write('kernel_transfer',rows)
    write('kernel_transfer_summary',summaries)
    write('kernel_transfer_targets',effects)
    print('Kernel mean transfer',len(rows),'directional cross-fits,',sum(r['clip'] for r in rows),'clips')
if __name__=='__main__':run()
