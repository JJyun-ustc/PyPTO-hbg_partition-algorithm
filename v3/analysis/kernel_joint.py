"""Is the two-factor interaction reproducible by a maximum over unchanged schedules?
Both knobs operate on disjoint sets of commands. No timing-based reranking.
"""
from common import *
from fractions import Fraction as Q
import kernel_transfer as kt
import stages,probe,definition
CUBES={'i2k':'ZKA26 ZKM6 ZKO6 ZKMO6','i2j':'ZWK6 ZWM6 ZWO6 ZWMO6'}
def interaction(v):return v[1]+v[2]-v[0]-v[3]
def estimates(plans,mode):
    # Positive d means time saved. Every entry is a change from observed 00.
    fitted=[kt.fit(plans[0],p,kt.TARGET,mode) for p in plans]
    den=math.lcm(*(n for _,n in fitted))
    model={};allsets={}
    for k in fitted[0][0]:
        d=tuple(mapping[k]*(den//m) for mapping,m in fitted)
        assert d[0]==0
        main=2 if k[1][0]=='O' else 1
        model[k]=tuple(d[main] if u&main else 0 for u in range(4))
        assert interaction(model[k])==0
        allsets[k]=d
    return den,model,allsets
def replay(groups,delta,den,z):
    totals=[0]*4;hist=Counter();clipped=0
    for initial,pack in groups:
        t=[[initial*den]*4]
        for edges,weight,d,label in pack:
            if len(edges)==1:origin=t[edges[0]]
            else:origin=[max(v) for v in zip(*(t[i] for i in edges))]
            row=[v+weight*den for v in origin]
            if label is not None:
                change=delta[label]
                for u in range(4):
                    step=change[z]-change[u]
                    if d*den+step<0:
                        clipped+=1;step=-d*den
                    row[u]+=step
            t.append(row)
        ends=[max(v) for v in zip(*t)]
        hist[interaction(ends)]+=1
        totals=[x+y for x,y in zip(totals,ends)]
    assert interaction(totals)==sum(k*v for k,v in hist.items())
    return totals,hist,clipped
def timeline(tag,arm,p):
    q=tracefile(p)
    d=stages.decode(q,probe.flags(arm))
    g=defaultdict(lambda:defaultdict(list))
    for v in d.values():g[v.layer][v.kind].append(v)
    start=last=min(w.start for w in d.values())
    stop=max(w.end for w in d.values())
    output=[];t=Counter()
    for l in range(40):
        work=g[l]
        programs=[w for k in 'QKV' for w in work[k]]
        events=[min(w.start for w in programs),max(w.end for w in programs),
                min(w.start for w in work['Mix']),max(w.end for w in work['Mix'])]
        events.extend(max(w.end for w in work[k]) for k in ['O','GU','Down','Exit'])
        before=[last]+events[:-1]
        row=dict(zip('to_qkv qkv to_mix mix out gu down exit'.split(),(x-y for x,y in zip(events,before))))
        assert min(v for k,v in row.items() if k!='to_qkv')>=0
        t.update(row);last=events[-1]
        output.append(dict(tag=tag,arm=arm,layer=l,**{k:v/50 for k,v in row.items()}))
    t['suffix']=stop-last
    assert sum(t.values())==stop-start
    return t,output

def test():
    # Max changes sign depending on the competing branch.
    m=(0,('GU',31,1));o=(0,('O',14,1))
    d={m:(0,2,0,2),o:(0,0,2,2)}
    for z in range(4):
        x=4-d[m][z];y=4-d[o][z]
        for right,extra,want in [(0,None,2),(1,7,-1),(1,None,0)]:
            nodes=[((0,),x,x,m),((right,),y,y,o)]
            if extra:nodes.append(((0,),extra,extra,None))
            totals,hist,clipped=replay([(0,nodes)],d,1,z)
            assert interaction(totals)==want and hist==Counter({want:1}) and not clipped
    # A non-additive shift in O on a serial path is preserved.
    assert interaction(replay([(0,[((0,),4,4,m),((1,),4,4,o)])],{m:d[m],o:(0,0,2,1)},1,0)[0])==-1
def run():
    test()
    if '--selftest' in sys.argv:return
    graphs=definition.load()
    if '--history' in sys.argv:
        paths={a:p for tag in ['kwp1','kopxp1'] for _,a,p in ct.records(RAW,tag)}
        arms=['ZTP6','ZKA26','ZKO6','ZKO6']
        plans=[kt.layouts('kwp1',a,paths[a],graphs) for a in arms]
        for z,p in enumerate(plans):
            v,rows=timeline('test',arms[z],paths[arms[z]])
            assert sum(v.values())==p['span']
        for mode in ['parity','half']:
            den,delta,allsets=estimates(plans,mode)
            for z,p in enumerate(plans):
                for d in (delta,allsets):assert replay(p['groups'],d,den,z)[0][z]==p['span']*den
        print('Historical checks only');return
    hashes={(r['build'],int(r['kernel'])):r['digest'] for r in read('load_positions')}
    trials=matrix([r for r in read('trial_interactions') if r['metric']=='device'],['batch','arms'])
    rows=[];parts=[];path=[];summary=[];observed=[]
    for batch,keys in CUBES.items():
        arms=keys.split()
        base,left,right,both=[a[:-1] for a in arms]
        def diff(a):return {k for k in range(37) if hashes[a,k]!=hashes[base,k]}
        k3,output=diff(left),diff(right)
        assert k3 and output and not k3&output
        for k in range(37):
            expect=left if k in k3 else right if k in output else base
            assert hashes[expect,k]==hashes[both,k]
        for level in '123':
            tag=batch+'p'+level
            lead=dict(batch=batch,tag=tag,level=level)
            data={a:p for _,a,p in ct.records(RAW,tag)}
            plans=[kt.layouts(tag,a,data[a],graphs) for a in arms]
            clocks=[]
            for a in arms:
                v,x=timeline(tag,a,data[a]);clocks.append(v);rows.extend(x)
            delta_by={k:interaction([z[k] for z in clocks]) for k in clocks[0]}
            actual=interaction([p['span'] for p in plans])
            assert sum(delta_by.values())==actual
            observed.append(dict(**lead,actual=actual/50,**{k:v/50 for k,v in delta_by.items()}))
            measured=float(trials[batch,keys]['delta'])
            total=defaultdict(list)
            for mode in ['parity','half']:
                den,independent,joint=estimates(plans,mode)
                for z,p in enumerate(plans):
                    term={}
                    for name,costs in [('fixed',independent),('all_means',joint)]:
                        u,h,n=replay(p['groups'],costs,den,z)
                        assert u[z]==p['span']*den
                        s=[Q(x,50*den) for x in u]
                        I=interaction(s)
                        term[name]=I
                        bit=dict(**lead,mode=mode,schedule=arms[z],mechanism=name)
                        path.append(dict(**bit,**{'span'+str(i):float(x) for i,x in enumerate(s)},
                            effect=float(I),clip=n,shells=sum(h.values()),zero=h[0],
                            negative=sum(q for v,q in h.items() if v<0),positive=sum(q for v,q in h.items() if v>0)))
                    term['change_means']=term['all_means']-term['fixed']
                    term['other']=Q(actual,50)-term['all_means']
                    for k,v in term.items():total[k].append(v)
                    parts.append(dict(**lead,mode=mode,schedule=arms[z],**{k:float(v) for k,v in term.items()}))
            stats={}
            for name,values in total.items():
                assert len(values)==8
                stats.update({name:float(mean(values)),name+'_lo':float(min(values)),name+'_hi':float(max(values))})
            assert abs(stats['fixed']+stats['change_means']+stats['other']-actual/50)<1.e-7
            summary.append(dict(**lead,**stats,trace=actual/50,ranking=measured))
    write('joint_layer',rows)
    write('joint_terms',parts)
    write('joint_experiment',path)
    write('joint_observed',observed)
    write('kernel_joint_summary',summary)
    print('Joint kernel checks',len(path),'replays',sum(r['clip'] for r in path),'clips')
if __name__=='__main__':run()
