"""Symmetric gap and service replacement for the same image at two widths.
No pairing of anonymous multi-block invocations, no crossing clock domains.
"""
from common import *
from fractions import Fraction as Q
from itertools import permutations
import probe,stages,frontier,definition,gap_response
PARTS='ordinary_gap issue_gap mix_length cube_length vector_length'.split()
N=len(PARTS)
ALL=(1<<N)-1
FAC=math.factorial(N)
WEIGHT=[math.factorial(j)*math.factorial(N-j-1) for j in range(N)]
SCALE=50

def shares(values):
    assert len(values)==ALL+1
    x=dict(process=values[ALL],order=values[0])
    for i,name in enumerate(PARTS):
        items=[(values[b+(1<<i)]-values[b],WEIGHT[b.bit_count()]) for b in range(ALL+1) if not b&(1<<i)]
        assert sum(k for d,k in items)==FAC
        mid=sum(d*k for d,k in items)/FAC
        x.update({name:mid,name+'_lo':min(d for d,k in items),name+'_hi':max(d for d,k in items)})
    assert x['process']==x['order']+sum(x[name] for name in PARTS)
    return x

def solve(layout,mask,den):
    # Absolute ticks multiplied by a shared denominator. Nodes include
    # a zero-service gang gate even when they hold no hardware command.
    between,pack=layout
    tail=[0]
    for edges,actual,normal,cost,service,gap in pack:
        t=(actual if mask&service else normal)+(cost if mask&gap else 0)
        if len(edges)==1:t+=tail[edges[0]]
        else:t+=max(map(tail.__getitem__,edges))
        tail.append(t)
    return max(tail)+(between*den if mask&2 else 0)

def one_graph(items,tt,left):
    seq=sorted(items,key=lambda v:(v.start,v.c))
    boundary=seq[0].start-left
    assert boundary>=0
    links=gap_response.encode(seq,tt)
    q=iter(seq)
    groups=defaultdict(list)
    ordered=[]
    for edges,d,lag,k in links:
        gap=2 if k.startswith('mix_') else 1
        if k=='mix_open':
            assert d==0
            ident=None;service=0
        else:
            w=next(q)
            assert d==w.end-w.start and d>0
            ident=w.t,w.kernel,w.kind,int(w.c<24)
            service=4 if w.kind=='Mix' else 8 if w.c<24 else 16
            groups[ident].append(d)
        ordered.append((edges,d,lag,ident,service,gap))
    assert next(q,None) is None
    stop=max(v.end for v in seq)
    return boundary,ordered,groups,stop,stop-left

def with_reference(view,den,ref):
    gap,links,groups,end,span=view
    x=gap,[(p,d*den,ref.get(code,0),lag*den,cat,who) for p,d,lag,code,cat,who in links]
    assert solve(x,ALL,den)==span*den
    return x

def contrast(a,b):
    x,y=a[2],b[2]
    assert {k:len(v) for k,v in x.items()}=={k:len(v) for k,v in y.items()}
    den=2*math.lcm(*(len(v) for v in x.values()))
    r4={k:sum(v)*(den//len(v)) for k,v in x.items()}
    r6={k:sum(v)*(den//len(v)) for k,v in y.items()}
    pool={k:(r4[k]+r6[k])//2 for k in x}
    assert all(2*pool[k]==r4[k]+r6[k] for k in x)
    def cost(ref,masks):
        u,v=[with_reference(row,den,ref) for row in (a,b)]
        return [Q(solve(v,j,den)-solve(u,j,den),den) for j in masks]
    values=cost(pool,range(ALL+1))
    assert values[ALL]==b[-1]-a[-1]
    # Sensitivity of the order term to using only one width as the reference.
    return values,cost(r4,[0])[0],cost(r6,[0])[0]

def build(q,f):
    assert q['metadata']['clock_freq_hz']==SCALE*10**6
    units=defaultdict(list)
    for v in stages.decode(q,f).values():units[v.g].append(v)
    return units

def transfer(info,observations,out):
    # No current graph trains its own duration template. Split by parity and
    # perform a second, temporal split. Both directions keep all held-out graphs.
    gs=sorted(observations)
    assert len(gs) in (39,40)
    for kind in ('parity','halves'):
        def fold(g):return (g-gs[0])%2 if kind=='parity' else int(g>=gs[len(gs)//2])
        result=Counter()
        for i in (0,1):
            fit=[g for g in gs if fold(g)!=i]
            test=[g for g in gs if fold(g)==i]
            assert min(len(fit),len(test))>=19 and not set(fit)&set(test)
            estimates=[]
            for w in range(2):
                sample=defaultdict(list)
                for g in fit:
                    for k,values in observations[g][w][2].items():sample[k].extend(values)
                estimates.append({k:Q(sum(v),len(v)) for k,v in sample.items()})
            x,y=estimates
            assert x.keys()==y.keys()
            refs={'width4':x,'width6':y,'both':{k:(x[k]+y[k])/2 for k in x}}
            agg=Counter()
            for g in test:
                a,b,actual,four,six=observations[g]
                agg.update(dict(delta=actual[ALL],self4=four,self6=six,pool=actual[0],
                    clear=actual[ALL-3],within=actual[3]))
                assert a[2].keys()==b[2].keys()==x.keys()
                for n,ref in refs.items():
                    den=math.lcm(*(t.denominator for t in ref.values()))
                    ints={k:int(v*den) for k,v in ref.items()}
                    u,v=[with_reference(obs,den,ints) for obs in (a,b)]
                    for mask,key in [(0,n),(3,n+'_gaps')]:
                        agg[key]+=Q(solve(v,mask,den)-solve(u,mask,den),den)
            result.update(agg)
            out['fold'].append(dict(**info,split=kind,fold=i,train=len(fit),test=len(test),
                **{k:round(float(v/SCALE),7) for k,v in agg.items()}))
        out['transfer'].append(dict(**info,split=kind,n=len(gs),
            **{k:round(float(v/SCALE),7) for k,v in result.items()}))

def pair(tag,image,q4,q6,graphs,out):
    f=probe.flags(image+'4')
    assert f==probe.flags(image+'6')
    L=q4['chip_swimlane_level']
    assert L==q6['chip_swimlane_level']
    info=dict(tag=tag,image=image,level=L)
    u,v=build(q4,f),build(q6,f)
    assert u.keys()==v.keys()
    left=min(w.start for w in u[6]);right=min(w.start for w in v[6])
    start4,start6=left,right
    both=[Q(0)]*(ALL+1)
    s4=s6=Q(0)
    repeated={}
    def clean(r):
        return {k:round(float(d/SCALE),7) for k,d in r.items()}
    for g in sorted(u):
        tt=graphs[frontier.schema(image+'4',f,graphs,g)]['tasks']
        a=one_graph(u[g],tt,left);b=one_graph(v[g],tt,right)
        left=a[3];right=b[3]
        z,four,six=contrast(a,b)
        if f.get('CUT',0)<2 or 7<=g<=45:repeated[g]=(a,b,z,four,six)
        both=[p+q for p,q in zip(both,z)]
        s4+=four;s6+=six
        out['graphs'].append(dict(**info,g=g,**clean(dict(delta=z[ALL],order=z[0],ref4=four,ref6=six))))
    assert both[ALL]==(right-start6)-(left-start4)
    transfer(info,repeated,out)
    fields=shares(both)
    fields.update(ref4=s4,ref6=s6,clear_gaps=both[ALL-3],keep_gaps=both[3])
    fields['order_low']=min(fields[k] for k in ['order','ref4','ref6'])
    fields['order_high']=max(fields[k] for k in ['order','ref4','ref6'])
    out['summary'].append(dict(**info,**clean(fields)))
    for mask,t in enumerate(both):
        out['costs'].append(dict(**info,mask=mask,numerator=t.numerator,denominator=t.denominator))

def test():
    from random import Random
    rng=Random(431)
    for trial in range(40):
        vals=[Q(rng.randint(-180,300),rng.randint(1,40)) for _ in range(ALL+1)]
        got=shares(vals)
        expected=defaultdict(list)
        for order in permutations(range(N)):
            x=0
            for i in order:
                y=x+(1<<i)
                expected[PARTS[i]].append(vals[y]-vals[x]);x=y
        for name in PARTS:assert got[name]==mean(expected[name])
    # Two commands of a single multi-block task. Swap the observed lengths.
    # No logical matching should be implied by the original order in a list.
    def example(d,e,serial):
        i=(1,6,'Q',1)
        return (0,[((0,),d,0,i,8,1),((int(serial),),e,0,i,8,1)],{i:[d,e]},0,d+e if serial else max(d,e))
    a=example(2,6,False);b=example(6,2,False);c=example(6,2,True)
    vals,l,r=contrast(a,b)
    assert not any(vals) and l==r==0
    raw,l,r=contrast(a,c)
    assert l==r==4 and raw[0]==4 and raw[-1]==2 and shares(raw)['cube_length']==-2
    assert all(x==-y for x,y in zip(raw,contrast(c,a)[0]))
    print('Combined schedules, 4800 direct insertion orders and anonymous-block checks')

def group_log(tag):
    from trace_batches import graphs
    out=defaultdict(list)
    cases={a:p for _,a,p in ct.records(RAW,tag)}
    for label,p in cases.items():
        img=label[:-1]
        if label[-1]!='4' or img+'6' not in cases or img[0] not in 'FZ':continue
        if img.startswith('Z') and json.loads((ROOT/'code/v3/arms'/(img+'.json')).read_bytes())['flags']['DIAG']:continue
        pair(tag,img,tracefile(p),tracefile(cases[img+'6']),graphs(),out)
    return out
def run(tags=None):
    test()
    if '--selftest' in sys.argv:return
    full=not tags
    if full:
        tags=[j['tag'] for j in json.loads((ROOT/'logs/queue.json').read_bytes())
            if j.get('status')=='completed (exit=0)' and ' V3 trace' in j['lex']]
    from trace_batches import collect
    out=collect(group_log,tags)
    if full:
        check=matrix(read('gap_summary'),['tag','arm'])
        for s in out['summary']:
            for result,field in [('process','span'),('clear_gaps','order')]:
                expect=sum(sign*float(check[s['tag'],s['image']+w][field]) for w,sign in [('4',-1),('6',1)])
                assert abs(s[result]-expect)<1e-5
    assert len(out['costs'])==32*len(out['summary'])>0
    for k,w in out.items():write('width_share_'+k,w)
    print('Paired traces with same image',len(out['summary']))
if __name__=='__main__':run(sys.argv[1:] or None)
