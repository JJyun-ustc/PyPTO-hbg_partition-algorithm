"""How far can the lower-bound dummy windows get through actual release paths?
A scalar transfer model, never an alignment of two clocks. Conditional bounds
under specified interventions only. All LPs are certified in rational arithmetic.
"""
from common import *
from fractions import Fraction as F
import definition,stages,probe,physical,gap_response
from bisect import bisect_left
G=(38,39,40,43)
def lp(A,b,c):
    """Nonnegative primal. Slack-basis dictionary with Bland pivots and exact dual."""
    n=len(c);m=len(b)
    assert all(v>=0 for v in b) and len(A)==m and all(len(r)==n for r in A)
    labels=list(range(n));base=list(range(n,n+m))
    D=[list(map(F,r))+[F(v)]for r,v in zip(A,b)]+[[-F(v)for v in c]+[F(0)]]
    while min(D[m][:-1])<0:
        col=min((j for j,v in enumerate(D[m][:-1])if v<0),key=lambda j:labels[j])
        i=min((k for k in range(m) if D[k][col]>0),key=lambda k:(D[k][-1]/D[k][col],base[k]))
        inv=1/D[i][col]
        t=D[i]=[x*inv for x in D[i]]
        t[col]=inv
        for k,r in enumerate(D):
            if k==i or not r[col]:continue
            z=r[col]
            v=[x-y*z for x,y in zip(r,t)]
            v[col]=-z*inv
            D[k]=v
        labels[col],base[i]=base[i],labels[col]
    x=[F(0)]*n;y=[F(0)]*m
    for i,h in enumerate(base):
        if h<n:x[h]=D[i][-1]
    for j,h in enumerate(labels):
        if h>=n:y[h-n]=D[m][j]
    assert min(x+y)>=0
    assert all(sum(t*v for t,v in zip(r,x))<=w for r,w in zip(A,b))
    assert all(sum(t*v for t,v in zip(r,y))>=w for r,w in zip(zip(*A),c))
    assert sum(t*v for t,v in zip(c,x))==sum(t*v for t,v in zip(b,y))==D[m][-1]
    return x,y

def cost(lines,x):
    return max(v-sum(w for i,w in enumerate(x) if k>>i&1)for k,v in lines.items())
def solve(lines,h,windows):
    # windows[mask] is the capacity eligible for exactly these rows.
    full=max(lines.values());n=len(h)
    A=[];b=[];names=[]
    assert min(h)>=0 and all(0<=k<1<<n for k in lines)
    assert all(0<k<1<<n and v>=0 for k,v in windows.items())
    row=lambda k:[(k>>i)&1 for i in range(n)]
    for k,v in sorted(lines.items()):
        A.append([-t for t in row(k)]+[1]);b.append(full-v);names.append('path'+str(k))
    for i,v in enumerate(h):
        A.append(row(1<<i)+[0]);b.append(v);names.append('cap'+str(i))
    for k in range(1,1<<n):
        A.append(row(k)+[0]);b.append(sum(v for j,v in windows.items()if j&k));names.append('cut'+str(k))
    x,dual=lp(A,b,[0]*n+[1])
    assert full-cost(lines,x[:-1])==x[-1]
    assert x[-1]<=sum(windows.values())
    return x,' '.join(k+'='+str(t) for k,t in zip(names,dual) if t)

def budgets(ranges):
    changes=defaultdict(Counter);work=Counter()
    for i,items in enumerate(ranges):
        assert physical.counts(items)==physical.union(items)
        for a,b in items:
            assert a<=b
            changes[a][i]+=1;changes[b][i]-=1
    active=Counter()
    for t,v in sorted(changes.items()):
        mask=sum(1<<i for i,w in active.items() if w)
        if mask:work[mask]+=t-prev
        active.update(v)
        assert all(w in (0,1)for w in active.values())
        prev=t
    assert not any(active.values())
    assert sum(work.values())==physical.union([z for w in ranges for z in w])
    return work

def path_types(nodes):
    # Longest path per exact mask. Permit every command as a stopping point.
    labels=[{0:0}];ends={};caps={}
    for edges,d,g,j in nodes:
        bit=0
        if j in G:
            assert j not in caps
            bit=1<<G.index(j);caps[j]=g
        row={}
        for k in edges:
            for m,t in labels[k].items():
                assert not m&bit
                key=m|bit
                row[key]=max(row.get(key,0),t+d+g)
        labels.append(row)
        for mask,v in row.items():ends[mask]=max(ends.get(mask,0),v)
    return ends,[caps[j] for j in G]

def remap(nodes,x=(0,0,0,0),po=0,gu=0):
    ends=[0]
    for edges,d,g,j in nodes:
        pay=x[G.index(j)]if j in G else po if 11<=j<=36 else gu if 64<=j<=173 else 0
        ends.append(max(ends[k] for k in edges)+d+max(g-pay,0))
    return max(ends)

def test():
    from random import Random
    rnd=Random(83)
    assert budgets([[(0,5)],[(2,6)],[],[(4,7)]])=={1:2,3:2,11:1,10:1,8:1}
    for n in (1,2,3,4):
        # n independent branches and a shared unit budget
        assert solve({1<<i:10 for i in range(n)},[7]*n,{(1<<n)-1:1})[0][-1]==F(1,n)
    assert solve({3:10,0:8},[7,5],{3:4})[0][-1]==2
    assert solve({3:10,1:9},[1,4],{2:4})[0][-1]==1
    for _ in range(128):
        nodes=[(tuple(sorted(rnd.sample(range(i+1),rnd.randint(1,min(i+1,4))))),
                rnd.randrange(1,25),rnd.randrange(23),G[i//3] if i%3==0 else -1) for i in range(12)]
        lines,h=path_types(nodes)
        w={k:rnd.randrange(9)for k in range(1,16)if rnd.randrange(2)}
        x,cert=solve(lines,h,w)
        assert cost(lines,x[:-1])==remap(nodes,x[:-1])
        assert cost(lines,h)==remap(nodes,h)
    print('Certified release interventions, 134 small LPs')

def push_budget(nodes,seq,delta):
    # Remove only pre-receive delay. Partition by posting after vs at/before
    # prior same-worker FIN on AI CPU, without relating the two time origins.
    gates={};late={};at={};prev={}
    it=iter(seq)
    for i,(_,d,h,t) in enumerate(nodes,1):
        if t==-1:continue
        w=next(it)
        assert w.t==t and w.end-w.start==d
        if 11<=t<=36 or 64<=t<=173:
            assert w.c in prev and w.c<24 and prev[w.c].j+1==w.j
            gates[i]=max(0,h-delta[w.c,w.j])
            late[i]=w.posted>prev[w.c].finished
            at[i]=int(t>=64)
        prev[w.c]=w
    assert next(it,None) is None and len(gates)==136
    def gain(a,b,state):
        end=[0]
        for i,(e,d,h,t) in enumerate(nodes,1):
            if i in gates and (state is None or state==late[i]):
                h-=min((a,b)[at[i]],gates[i])
            end.append(max(end[k]for k in e)+d+h)
        return span-max(end)
    span=remap(nodes)
    out={}
    for k,s in enumerate(['po','gu']):
        vals=[i for i in gates if at[i]==k]
        out[s+'_late']=sum(late[i] for i in vals)
        out[s+'_pre']=sum(gates[i]for i in vals)/50
        out[s+'_pre_late']=sum(gates[i]for i in vals if late[i])/50
    for price,label in [(5,'100ns'),(25,'500ns'),(50,'1us'),(10**9,'all')]:
        a,b,c,d,e=[gain(x,y,z) for x,y,z in [(price,0,None),(0,price,None),
                       (price,price,None),(price,price,True),(price,price,False)]]
        assert min(a,b,d,e)>=0 and max(a,b,d,e)<=c<=span-remap(nodes,po=price,gu=price)
        for k,v in zip(['po','gu','both','after','ahead'],[a,b,c,d,e]):
            out['prior_'+label+'_'+k]=v/50
    return out

def run():
    test()
    if '--selftest'in sys.argv:return
    tt=definition.load()['ZTP',0]['tasks']
    evidence=groups(read('resolution_gates'),['tag','arm','layer'])
    head=matrix(read('resolution_cover'),['tag','arm','layer'])
    records={};raw=[]
    for tag,arm,sg in sorted(evidence):
        if tag not in records:records[tag]={a:p for _,a,p in ct.records(RAW,tag)}
    for tag,arm in sorted({(t,a)for t,a,_ in evidence}):
        q=tracefile(records[tag][arm]);f=probe.flags(arm)
        assert q['metadata']['clock_freq_hz']==50000000 and f['SPLIT']==0
        work=defaultdict(list)
        for w in stages.decode(q,f).values():work[w.layer].append(w)
        delta={(c,j):s for c,_,j,b,e,s,_ in q['aicore_tasks']}
        blocks=sorted((r['start_cycles'],r['end_cycles'])for s in q['scheduler_records']['streams']
              if s['scheduler_id']==int(arm[-1])-1 for r in s['records']if r['kind']=='dummy')
        assert blocks and physical.union(blocks)==physical.counts(blocks)
        for g,seq in sorted(work.items()):
            key=tag,arm,str(g)
            gates={int(x['j']):x for x in evidence[key]}
            seq.sort(key=lambda v:(v.start,v.c))
            tail=Counter()
            for v in seq:tail[v.t]=max(tail[v.t],v.finished)
            t0=min(tail.values())
            cuts=[]
            for j in G:
                row=gates[j]
                u=t0+int(row['hand_tick']);v=t0+int(row['earliest_tick'])
                i=max(0,bisect_left(blocks,(u,))-1)
                part=[]
                while i<len(blocks) and blocks[i][0]<v:
                    a,b=blocks[i];i+=1
                    if max(u,a)<min(v,b):part.append((max(u,a),min(v,b)))
                assert physical.counts(part)/50==float(row['dummy'])
                cuts.append(part)
            cap=budgets(cuts)
            assert sum(cap.values())/50==float(head[key]['dummy'])
            it=iter(seq)
            nodes=[(ed,d,h,next(it).t if k!='mix_open'else -1)
                   for ed,d,h,k in gap_response.encode(seq,tt)]
            assert next(it,None) is None
            lines,h=path_types(nodes)
            T=max(lines.values())
            assert T==max(v.end for v in seq)-seq[0].start
            single=[min(physical.counts(z),lim)for z,lim in zip(cuts,h)]
            same=T-cost(lines,single)
            ceiling=T-cost(lines,h)
            if cap:
                p,dual=solve(lines,h,cap)
            else:
                p,dual=[F(0)]*5,''
            assert T-remap(nodes,p[:-1])==p[-1]
            assert 0<=p[-1]<=same<=ceiling
            stats=dict(tag=tag,arm=arm,layer=g,observed=T/50,masks=len(lines),
                  windows=sum(physical.counts(z)for z in cuts)/50,unique=sum(cap.values())/50,
                  possible=ceiling/50,shared=same/50,exclusive=float(p[-1]/50),
                  active=int(p[-1]>0),fractional=int(p[-1].denominator!=1),
                  x_ticks=' '.join(map(str,p[:-1])),gain_ticks=str(p[-1]),dual=dual,
                  path_slack=' '.join(str(k)+'='+str(T-v)for k,v in sorted(lines.items())),
                  caps=' '.join(map(str,h)),eligible=' '.join(str(k)+'='+str(v)for k,v in sorted(cap.items())))
            prev=-1
            for price in (25,50,100,200,400,10**9):
                a,b,c=[(T-remap(nodes,po=t,gu=r))/50 for t,r in [(price,0),(0,price),(price,price)]]
                assert c>=max(a,b,prev)>=min(a,b)>=0
                prev=c
                k=str(price) if price<10**9 else 'all'
                stats.update({'po_'+k:a,'gu_'+k:b,'pair_'+k:c})
            stats.update(push_budget(nodes,seq,delta))
            raw.append(stats)
    assert len(raw)==len(head)
    f=[k for k,v in raw[0].items()if type(v)in(int,float)and k!='layer']
    write('deadline_layers',raw)
    write('deadline_totals',summarize(raw,['tag','arm'],f,sum))
    print('Matched release envelopes',len(raw),'layers,',sum(x['active']for x in raw),'positive in exclusive model')
if __name__=='__main__':run()
