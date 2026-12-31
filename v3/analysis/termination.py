"""Enumerate the exact domain of a last-vertex terminal rule. A topology
proof is about logical completion only, never about revoking storage."""
from common import *
import definition

def encode(src):
    n=len(src)
    assert 0<n<=1024
    out=[0]*n
    reach=[];length=[];vol=[];indeg=[]
    for j,row in enumerate(src):
        bit=1<<j;seen=set()
        depth=count=0
        for i in row:
            assert 0<=i<j and i not in seen
            seen.add(i)
            bit |= reach[i];out[i]+=1
            depth=max(depth,length[i]);count+=vol[i]
        indeg.append(len(seen))
        reach.append(bit)
        length.append(depth+1);vol.append(max(1,count))
    sinks=[i for i,v in enumerate(out) if not v]
    # Independent covering tests using reverse and forward reachability.
    cover=0
    for i in sinks:cover|=reach[i]
    full=(1<<n)-1
    assert cover==full
    assert (reach[-1]==full)==(sinks==[n-1])
    assert all(reach[i]>>i==1 for i in range(n))
    # If the rule fires on just the last vertex its ancestor set is
    # a concrete prefix, hence a counterexample when reach is incomplete.
    for j in range(n):
        if (reach[-1]>>j)&1:assert reach[j]&~reach[-1]==0
    return out,reach,length,vol,sinks

def small():
    table=[]
    for n in range(1,7):
        edges=[(i,j) for j in range(n) for i in range(j)]
        full=(1<<n)-1;stats=Counter()
        for mask in range(1<<len(edges)):
            pred=[0]*n;term=full
            for z,(i,j) in enumerate(edges):
                if mask>>z&1:
                    pred[j]|=1<<i
                    term&=~(1<<i)
            # Enumerate all reachable completed sets without assuming the
            # position of any particular sink in the schedule.
            active=[0];found={0};negative=False
            while active:
                state=active.pop();stats['prefixes']+=1
                assert (state&term==term)==(state==full)
                if state>>(n-1) and state!=full:
                    negative=True;stats['early_prefixes']+=1
                for j,r in enumerate(pred):
                    if not (state>>j)&1 and not r&~state:
                        child=state|(1<<j)
                        stats['steps']+=1
                        if child not in found:active.append(child);found.add(child)
            assert negative==(term!=1<<(n-1))
            stats['invalid']+=negative;stats['valid']+=not negative
        assert stats['valid']+stats['invalid']==1<<len(edges)
        table.append(dict(n=n,dags=1<<len(edges),**{k:stats[k] for k in 'prefixes steps valid invalid early_prefixes'.split()}))
    return table

def run():
    cases=small()
    print('Terminal proof', {k:sum(r[k] for r in cases) for k in cases[0] if k!='n'})
    if '--selftest' in sys.argv:return
    rows=[];counter=[];loss=[]
    for (a,g),v in definition.load().items():
        tt=v['tasks'];data=[t['fanin'] for t in tt];n=len(tt)
        deg,reach,length,vol,sinks=encode(data)
        selected=len(sinks)==1
        count=reach[-1].bit_count()
        key=dict(arm=a,phase=g,n=n)
        rows.append(dict(**key,edges=sum(deg),sinks=len(sinks),terminals=' '.join(map(str,sinks)),
           last_ancestors=count-1,omitted=n-count,depth=length[-1],paths=vol[-1],
           accept=int(selected),dummy=sum(t['need']==0 for t in tt),
           commands=sum(t['need'] for t in tt),
           bypass_increments=2*n if selected else 0))
        if not selected:
            counter.append(dict(**key,ordered=' '.join(str(i) for i in range(n) if reach[-1]>>i&1),
                  outstanding=' '.join(str(i) for i in range(n) if not reach[-1]>>i&1)))
        if (a,g)==('ZTP',0):
            assert selected and n==277 and sum(deg)==583
            for j,row in enumerate(data):
                for i in row:
                    cut=data.copy()
                    cut[j]=[z for z in row if z!=i]
                    new,anc,_,_,ends=encode(cut)
                    assert new[i]==deg[i]-1 and (len(ends)>1)==(deg[i]==1)
                    loss.append(dict(**key,u=i,v=j,fanout=deg[i],omitted=n-anc[-1].bit_count(),
                             extra_sink=int(len(ends)>1)))
            for bad in [([0],),([], [0,0]),([], [1]),([1], [0]),([],[-1])]:
                try:encode(bad)
                except AssertionError:pass
                else:raise AssertionError(bad)
    write('term_proof',cases)
    write('term_cover',rows)
    write('term_failure',counter)
    write('term_drop',loss)
    print('Real graph templates',len(rows),'non-covering',len(counter),'edge deletions',len(loss),'new sinks',sum(r['extra_sink'] for r in loss))
if __name__=='__main__':run()
