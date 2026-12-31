"""Independent re-evaluation of screening and all incidental extra comparisons.
The explicit first decision is never replaced by the sensitivity flag.
"""
from common import *
from fractions import Fraction
from series import ORDER
def run():
    arranged=matrix(read('trial_screen'),['batch','base','candidate'])
    cells=groups([r for r in read('trial_calls_ns') if r['kind']=='screen'],['tag','arm'])
    raw={};n=0
    for k,items in cells.items():
        assert [int(r['i']) for r in items]==list(range(1,26))
        n+=25
        def center(name):
            v=sorted(int(r[name]) for r in items[5:])
            return Fraction(v[9]+v[10],2000)
        raw[k]=[center('device'),center('wall'),Fraction(int(items[-1]['cum']),1000)]
    out=[];totals=[];hit=set()
    for g in json.loads(ORDER.read_bytes()):
        if g['kind']!='screen' or not any(k[0]==g['id'] for k in arranged):continue
        tags=g['rows']
        assert tags[0]['order']==g['arms'] and tags[1]['order']==g['arms'][::-1]
        need=set();decisions=Counter()
        for base,cand in g['pairs']:
            key=g['id'],base,cand
            declared=arranged[key]
            hit.add(key)
            matched=[r['tag'] for r in tags if {base,cand}<=set(r['order'])]
            d,w,c=zip(*[[x-y for x,y in zip(raw[t,base],raw[t,cand])] for t in matched])
            pos=sum(x>0 for x in d)
            hot=median(d[:2]);wall=median(w[:2])
            first=('advance' if min(d[:2])>0 and hot>=35 and wall>=-35 else
                   'drop' if max(d[:2])<0 and hot<=-35 else 'extend')
            full=len(d)==4 and pos>=3 and median(d)>0 and median(w)>=-35
            if first=='extend':
                need.update((base,cand))
                assert len(d)==4
            verdict=first if first!='extend' else 'reserve' if full else 'drop'
            incidental=len(d)==4 and first!='extend'
            overturned=incidental and first=='advance' and not full
            assert declared['decision']==verdict and declared['first']==first
            assert int(declared['wins'])==pos and int(declared['rows'])==len(d)
            for k,v in [('all_device',median(d)),('all_wall',median(w)),('first_device',hot),('first_wall',wall)]:
                assert abs(float(declared[k])-float(v))<1e-7
            decisions[verdict]+=1
            decisions['extra']+=int(incidental)
            decisions['contrary']+=int(overturned)
            out.append(dict(batch=g['id'],phase=g['phase'],base=base,candidate=cand,first=first,
               action=verdict,incidental=int(incidental),contrary=int(overturned),rows=len(d),wins=pos,
               first_device=float(hot),all_device=float(median(d)),all_wall=float(median(w)),total=float(median(c)),
               extra_device=float(median(d[2:])) if len(d)==4 else '',width=int(base[:-1]==cand[:-1])))
        seq=[a for a in g['arms'] if a in need]
        p=len(seq)//2
        rotate=seq[p:]+seq[:p]
        assert [r['order'] for r in tags[2:]]==([rotate,rotate[::-1]] if need else []),g['id']
        totals.append(dict(batch=g['id'],phase=g['phase'],arms=len(g['arms']),extended=len(seq),
                   extra_order=' '.join(rotate),rows=len(tags),processes=2*(len(g['arms'])+len(seq)),pairs=len(g['pairs']),
                   **{k:decisions[k] for k in ('advance','drop','reserve','extra','contrary')}))
    assert len(out)==len(hit)==len(arranged) and sum(r['processes'] for r in totals)==len(cells)
    write('funnel_decisions',out);write('funnel_rounds',totals)
    print('Audited',len(out),'screen decisions',len(cells),'processes',n,'calls',
          sum(r['contrary'] for r in totals),'incidental cautions')
if __name__=='__main__':run()
