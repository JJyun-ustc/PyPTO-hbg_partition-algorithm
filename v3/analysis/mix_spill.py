"""Unchanged MIX kernels in the i2k/i2j factorial. Decompose a signed
contrast of within-AI-Core-clock durations, with a new position-balanced probe.
"""
from common import *
from trial_stats import williams
from kernel_joint import CUBES,interaction
import probe,stages

def rotation():
    left,right=[williams(v.split()) for v in CUBES.values()]
    def pair(i):
        a,b=left[i],right[(i+1)%4]
        return b+a if i%2 else a+b
    rows={'res'+ch+'p1':pair(i) for i,ch in enumerate('ABCD')}
    text=(ROOT/'review/iterations/mix_spill.md').read_text(encoding='utf8')
    assert re.findall(r'^\| res[A-D]p1 \| (.+?) \|$',text,re.M)==[' '.join(row) for row in rows.values()]
    for cfg in CUBES.values():
        names=cfg.split()
        freq=Counter();edges=Counter();offset=Counter()
        for full in rows.values():
            seq=[a for a in full if a in names]
            edges.update(zip(seq,seq[1:]))
            for i,a in enumerate(seq):freq[a,i]+=1
            for a,k in zip(names,[-1,1,1,-1]):offset[full.index(a)]+=k
        assert len(freq)==16 and set(freq.values())=={1}
        assert len(edges)==12 and set(edges.values())=={1} and all(x!=y for x,y in edges)
        assert len(offset)==8 and set(offset.values())=={0}
        bias=[13,9,7,5,4,13,-12,10]
        assert sum(interaction([bias[full.index(a)]+i*i for a in names]) for i,full in enumerate(rows.values()))==0
    return rows

def sections(slots):
    assert len(slots)==72 and sorted(w.c for w in slots)==list(range(72))
    # Keep two units per tick for even-sample medians.
    b=[2*w.start for w in slots];e=sorted(2*w.end for w in slots)
    assert max(b)<=min(e)
    u,v=median(e[:48]),median(e[48:])
    mid,last=int(u),int(v)
    assert mid==u and last==v
    t=[min(b),max(b),mid,last,max(e)]
    a,b,c,d=[y-x for x,y in zip(t,t[1:])]
    assert min(a,b,c,d)>=0
    return dict(skew=a,common=b,separation=c,extreme=d,mix=sum([a,b,c,d]),
                vector=max(2*w.end for w in slots if w.c>=24)-t[0],
                cube=max(2*w.end for w in slots if w.c<24)-t[0],
                late_cubes=sum(w.c<24 for w in sorted(slots,key=lambda w:(w.end,w.c))[48:]))
def sample(path,a):
    q=tracefile(path)
    data=stages.decode(q,probe.flags(a))
    seg=defaultdict(list)
    for w in data.values():
        if w.kind=='Mix':
            assert w.kernel==11+int(w.c>=24)
            seg[w.layer].append(w)
    assert set(seg)==set(range(40))
    return [sections(seg[i]) for i in range(40)],2*(max(w.end for w in data.values())-min(w.start for w in data.values()))
def run():
    extra=rotation()
    if '--selftest' in sys.argv:
        print('Rotation verified')
        return
    earlier=matrix(read('joint_observed'),['tag'])
    kernels=matrix(read('load_positions'),['build','kernel'])
    out=defaultdict(list)
    use='--history' not in sys.argv
    m='mix skew common separation extreme cube vector'.split()
    for batch,items in CUBES.items():
        arms=items.split()
        for j in ['11','12']:
            allk=[kernels[a[:-1],j] for a in arms]
            assert len({(x['digest'],x['bytes']) for x in allk})==1
            for x in allk:
                out['code'].append(dict(batch=batch,**x))
        for tag in [batch+'p'+i for i in '123']+(list(extra) if use else []):
            data=list(ct.records(RAW,tag))
            order=[a for _,a,_ in data]
            is_new=tag in extra
            if is_new:assert extra[tag]==order
            lookup={a:p for _,a,p in data}
            key=dict(batch=batch,tag=tag,balanced=int(is_new),slot=' '.join(str(1+order.index(a)) for a in arms))
            waves,wall=zip(*(sample(lookup[a],a) for a in arms))
            for a,ws in zip(arms,waves):
                out['cells'].append(dict(**key,arm=a,eight=sum(w['late_cubes']==8 for w in ws),
                    **{k:sum(w[k] for w in ws)/100 for k in m}))
            effects=[]
            for i,ws in enumerate(zip(*waves)):
                x={k:interaction([w[k] for w in ws]) for k in m}
                assert x['mix']==x['skew']+x['common']+x['separation']+x['extreme']
                effects.append(x)
                out['layer'].append(dict(**key,layer=i,**{k:v/100 for k,v in x.items()}))
            obs={k:sum(w[k] for w in effects)/100 for k in m}
            span=interaction(wall)/100
            if not is_new:
                assert obs['mix']==float(earlier[tag,]['mix']) and span==float(earlier[tag,]['actual'])
            row=dict(**key,span=span,outside=span-obs['mix'],**obs,
                     negative=sum(w['mix']<0 for w in effects),
                     steady=sum(w['mix'] for w in effects[1:])/100,
                     mid=median(w['mix'] for w in effects)/100)
            out['contrast'].append(row)
    if use:
        for (batch,),rows in groups([r for r in out['contrast'] if r['balanced']],['batch']).items():
            assert len(rows)==4
            out['balanced'].append(dict(batch=batch,losses=sum(r['mix']<0 for r in rows),
                **{k:mean(r[k] for r in rows) for k in m+['span','outside','steady','negative']}))
    for name,rows in out.items():write('spill_'+name,rows)
    print('MIX contrasts',len(out['contrast']),'in',len(out['layer']),'matched layers')
if __name__=='__main__':run()
