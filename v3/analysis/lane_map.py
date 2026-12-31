"""Logical MIX identity from an independent build. Never infer block IDs from completion order."""
from common import *
import probe,stages
from mix_cohorts import late

def intersect(metrics,subset,n):
    # Top n by value. Report all choices tied at the cut, including extrema.
    assert 0<n<len(metrics) and len(subset)==n and set(subset)<=set(metrics)
    cut=sorted(metrics.values())[-n]
    hi={k for k,x in metrics.items() if x>cut}
    border={k for k,x in metrics.items() if x==cut}
    fixed=len(hi&subset)
    low=fixed+max(0,n-len(hi)-len(border-subset))
    high=fixed+min(n-len(hi),len(border&subset))
    assert 0<=low<=high<=n
    return low,high

def decode(words,owners,keys):
    assert len(owners)==72 and Counter(owners)=={i:24 for i in range(3)}
    found={}
    for v in words:
        assert set(v)=={'g','tid'}|{'x'+str(j) for j in range(9)}
        tid=v['tid'];g=v['g']
        assert g in keys and tid in (0,1,2)
        assert all(0<=v['x'+str(j)]<1<<64 for j in range(9))
        trip={}
        for c in range(72):
            byte=(v['x'+str(c//8)]>>(8*(c%8)))&255
            if not byte:continue
            b,l=divmod(byte-1,3)
            assert 0<=b<24 and (c<24)==(l==0) and tid==owners[c]
            assert (b,l) not in trip
            trip[b,l]=c
        assert len(trip)==24 and (g,tid) not in found
        found[g,tid]=trip
    assert len(found)==len(keys)*3
    mapping={}
    for g in sorted(keys):
        sid={}
        for i in range(3):
            for k,v in found[g,i].items():
                assert k not in sid
                sid[k]=v
        assert len(sid)==len(set(sid.values()))==72
        blocks={}
        for b in range(24):
            lanes=tuple(sid[b,l] for l in range(3))
            assert len({owners[c] for c in lanes})==1
            blocks[b]=lanes
        mapping[g]=blocks
    return mapping

def selftest():
    import itertools
    for vals in itertools.product(range(3),repeat=4):
        all_top=[(sum(vals[i] for i in p),len(set(p)&{0,1})) for p in itertools.combinations(range(4),2)]
        best=max(x[0] for x in all_top)
        hits=[n for score,n in all_top if score==best]
        assert (min(hits),max(hits))==intersect(dict(enumerate(vals)),{0,1},2)
    words=[];owners=[-1]*72
    for tid in range(3):
        item=dict(g=31,tid=tid,**{'x'+str(i):0 for i in range(9)})
        for b in range(8*tid,8*tid+8):
            for l,c in enumerate([b,24+b*2,25+b*2]):
                owners[c]=tid
                item['x'+str(c//8)]|=(3*b+l+1)<<(8*(c%8))
        words.append(item)
    assert decode(words,owners,{31})[31][23]==(23,70,71)
    for w in [words[:2],words+[words[0]],words[:2]+[dict(words[2],tid=0)],
              [dict(words[0],x0=0)]+words[1:],[dict(words[0],x0=(1<<65))]+words[1:],
              [dict(words[0],x0=words[0]['x0']^3)]+words[1:]]:
        try:decode(w,owners,{31})
        except AssertionError:continue
        raise AssertionError('corruption was not found')

def analyze(tag,arm,p,out):
    q=tracefile(p)
    f=probe.flags(arm)
    assert f['DIAG']==4 and not f['TUNE'] and q['chip_swimlane_level']==3
    logs=(p/'events.log').read_text(errors='replace')
    marks=probe.parse_lines(logs,'V3-lanemap')
    assert sorted(marks,key=lambda x:x['tid'])==[dict(tid=i,bad=0) for i in range(3)]
    by=defaultdict(dict)
    for w in stages.decode(q,f).values():
        if w.kind=='Mix':
            assert w.c not in by[w.g]
            by[w.g][w.c]=w
    owners=q['metadata']['core_to_thread']
    assert len(by)==40 and all(len(r)==72 for r in by.values())
    links=decode(probe.parse_lines(logs,'V3-triplet'),owners,set(by))
    prev=None
    for layer,g in enumerate(sorted(by)):
        key=dict(tag=tag,arm=arm,layer=layer,g=g)
        mixed=by[g]
        assert all(x.layer==layer for x in mixed.values())
        start=min(x.start for x in mixed.values())
        bmap=links[g]
        fin={b:max(mixed[c].end for c in a) for b,a in bmap.items()}
        arrive={b:max(mixed[c].start for c in a) for b,a in bmap.items()}
        sent={b:max(mixed[c].posted for c in a) for b,a in bmap.items()}
        heavy={b for b in bmap if len(range(b,128,24))==6}
        assert heavy==set(range(8))
        light=set(bmap)-heavy
        phys={c for b in heavy for c in bmap[b]}
        assert len(phys)==24
        ends={c:mixed[c].end for c in range(72)}
        lo,hi=intersect(ends,phys,24)
        bmin,bmax=intersect(fin,heavy,8)
        emin,emax=intersect({b:-v for b,v in arrive.items()},heavy,8)
        pmin,pmax=intersect({b:-v for b,v in sent.items()},heavy,8)
        last={b for b,v in fin.items() if v==max(fin.values())}
        lead=max(fin[b] for b in heavy)-max(fin[b] for b in light)
        same=sorted(late([ends[c] for c in range(72)])&phys)
        assert lo<=len(same)<=hi
        out['waves'].append(dict(**key,late_lo=lo,late_hi=hi,slow_lo=bmin,slow_hi=bmax,
            first_lo=emin,first_hi=emax,post_lo=pmin,post_hi=pmax,max_owner=max(Counter(owners[bmap[b][0]] for b in heavy).values()),
            last_heavy=int(last<=heavy),ties=len(last)-1,span=(max(fin.values())-start)/50,
            separation=(min(fin[b] for b in heavy)-max(fin[b] for b in light))/50,tail=lead/50,
            gap=(median(fin[b] for b in heavy)-median(fin[b] for b in light))/50,
            arrive=(mean(arrive[b] for b in heavy)-mean(arrive[b] for b in light))/50,
            post=(mean(sent[b] for b in heavy)-mean(sent[b] for b in light))/50))
        for b,a in bmap.items():
            out['groups'].append(dict(**key,block=b,cube=a[0],v0=a[1],v1=a[2],owner=owners[a[0]],
               heads=len(range(b,128,24)),start=(arrive[b]-start)/50,end=(fin[b]-start)/50,
               after_arrival=(fin[b]-arrive[b])/50,issue=(sent[b]-min(sent.values()))/50,last=int(b in last)))
        if prev is not None:
            old,prior=prev
            same_slots=sum(bmap[b][l]==old[b][l] for b in bmap for l in range(3))
            out['history'].append(dict(**key,heavy_physical=len(prior&phys),unchanged_roles=same_slots,
                same_triplets=sum(a==old[b] for b,a in bmap.items()),
                same_owner=sum(owners[a[0]]==owners[old[b][0]] for b,a in bmap.items())))
        prev=bmap,phys

def main():
    selftest()
    if '--selftest' in sys.argv:return
    out=defaultdict(list);labels=[]
    for tag in ('lmAp3','lmBp3'):
        row=[]
        for _,arm,p in ct.records(RAW,tag):
            analyze(tag,arm,p,out)
            row.append(arm)
        labels.append(row)
    assert labels[0]==list(reversed(labels[1]))=='ZLMG4 ZLMP4 ZLMG6 ZLMP6'.split()
    assert len(out['groups'])==8*40*24 and len(out['history'])==8*39
    keys=['tag','arm']
    for k,r in out.items():write('lanes_'+k,r)
    for k in ['waves','history']:
        values=[v for v in out[k] if v['layer']>0]
        write('lanes_'+k+'_steady',summarize(values,keys,[c for c in values[0] if c not in keys+['g','layer']]))
    aggregate=[]
    by=matrix(out['groups'],['tag','arm','layer','block'])
    for arm in ['all',*sorted(set(labels[0]))]:
        for label,pred in [('all',lambda l:True),('steady',lambda l:l>0),('first',lambda l:l==0)]:
            q=[x for x in out['waves'] if (arm=='all' or x['arm']==arm) and pred(x['layer'])]
            assert q
            def value(z,i):return by[z['tag'],z['arm'],z['layer'],i]['owner']
            info=dict(arm=arm,depth=label,count=len(q),
                exact=sum(x['slow_lo']==8 and x['late_lo']==24 for x in q),
                last=sum(x['last_heavy'] for x in q),ties=sum(x['ties'] for x in q),
                all_on_one=sum(x['max_owner']==8 for x in q))
            for i in range(3):info['first_on_'+str(i)]=sum(value(x,0)==i for x in q)
            for field in ['separation','tail','arrive','post','span','gap']:
                vals=[x[field] for x in q]
                for name,fn in [('min',min),('mean',mean),('median',median),('max',max)]:info[field+'_'+name]=fn(vals)
            aggregate.append(info)
    write('lanes_aggregate',aggregate)
    print('MIX triplets',len(out['groups']),'matching physical slot records',len(out['groups'])*3)
if __name__=='__main__':main()
