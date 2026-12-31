"""Bounded adversarial examples for the R/D design. These are deliberately
small state spaces, not a C++ implementation or a complete ARM memory model.
States record guaranteed visibility. A read of a released completion may
be stale if this thread has no synchronizes-with path to the release.
"""
from common import *
from itertools import permutations,product
from functools import lru_cache

def transfer(rows,close=True,move=True):
    # Granting a completion bit also transfers the corresponding payload.
    # One list per predecessor. Each moves to closed exactly once.
    # Inserting into a list owns the waiter's state up to (not after) CAS.
    n=1+max(i for row in rows for i in row)
    assert all(len(set(row))==len(row) for row in rows)
    init=(0,0,tuple(('read',len(row)-1,0) for row in rows))
    transitions=done=stale=escape=lost=0
    def put(t,k,v):return t[:k]+(v,)+t[k+1:]
    @lru_cache(None)
    def visit(state):
        nonlocal transitions,done,stale,escape,lost
        finished,closed,records=state
        assert not closed&~finished
        nxt=set()
        for i in range(n):
            bit=1<<i
            if not finished&bit:
                nxt.add((finished|bit,closed,records))
            elif not closed&bit:
                # Detach all, on the resolver of i. Conservatively let
                # detached nodes progress in either order.
                other=[]
                for row,(op,cursor,view) in zip(rows,records):
                    if op=='listed' and row[cursor]==i:
                        other.append(('read',cursor,bit|(view if move else 0)))
                    else:other.append((op,cursor,view))
                nxt.add((finished,closed|bit,tuple(other)))
        for k,(row,(op,cursor,view)) in enumerate(zip(rows,records)):
            assert not view&~finished
            want=sum(1<<v for v in row)
            if cursor<0:
                assert op=='released'
                if want&~view:
                    lost+=1
                    if close and move:raise ValueError('publication lacks payload')
                continue
            v=1<<row[cursor]
            if op=='listed':
                assert not (closed&v)
                continue
            def step(name,pos,known):
                nxt.add((finished,closed,put(records,k,(name,pos,known))))
            if op=='read':
                if v&finished:
                    step('read' if cursor else 'released',cursor-1,view|v)
                if not v&view:
                    if finished&v:stale+=1
                    step('link',cursor,view)
            else:
                assert op=='link'
                if closed&v:
                    # Either the first load sees the sentinel or a CAS
                    # fails against it. The next scan cannot read initial.
                    if close:step('read',cursor,view|v)
                    else:escape+=1  # same scan with no new visibility permitted
                else:step('listed',cursor,view)
        transitions+=len(nxt)
        if not nxt:
            if not close:return
            assert closed==(1<<n)-1 and all(r[0]=='released' for r in records)
            done+=1
        # A violation involving cursor, payload or ownership would be visible
        # at the release above. The cursor decreases on any visible predecessor.
        for s in nxt:visit(s)
    visit(init)
    case=dict(producers=n,chains=' '.join(''.join(map(str,r))for r in rows),acquire=int(close),
         transfer=int(move),states=visit.cache_info().currsize,transitions=transitions,
         terminal=done,stale_choices=stale,can_repeat=escape,missing_payload=lost)
    visit.cache_clear()
    return case

def ring(lengths,capacity=4,readers=2,release=True):
    # Bound a head-of-line stall under concurrent range reservations.
    # A producer returns false before reservation or publishes the entire
    # range after reservation. Retry only the unreserved case. Consumer
    # reclamation may run out of order and a later producer may publish
    # before a hole at the head. Empty reads are stutters.
    assert min(lengths)>0 and max(lengths)<=capacity
    # Each slot holds next sequence, pending label, and publication bit.
    seq=tuple((i,-1,0)for i in range(capacity))
    prod=tuple((-1,0) for _ in lengths)
    initial=(0,0,seq,prod,(-1,)*readers,0,())
    st=0;gap=0;skips=0;lost=0;complete=set();reclaim=0
    def change(v,k,item):return v[:k]+(item,)+v[k+1:]
    @lru_cache(None)
    def walk(state):
        nonlocal st,gap,skips,lost,reclaim
        end,head,slots,units,held,seen,order=state
        assert 0<=head<=end<=sum(lengths) and end-head<=capacity
        ready=[]
        def put(*x):
            nonlocal st
            ready.append(x);st+=1
        for p,(first,used) in enumerate(units):
            m=lengths[p]
            if first<0:
                ok=0
                for j in range(m):
                    if slots[(end+j)%capacity][0]!=end+j:break
                    ok+=1
                if ok==m:
                    put(end+m,head,slots,change(units,p,(end,0)),held,seen,order+(p,))
                elif ok:skips+=1
            elif used<m:
                i=first+used
                assert slots[i%capacity]==(i,-1,0)
                # The producer publishes payload before sequence release.
                y=change(slots,i%capacity,(i+1,i,int(release)))
                put(end,head,y,change(units,p,(first,used+1)),held,seen,order)
        at=slots[head%capacity]
        if head<end and at[0]!=head+1 and any(v[1]>head for v in slots):gap+=1
        for r,k in enumerate(held):
            if k<0:
                if head<end and at[0]==head+1:
                    assert at[1]==head and not (seen>>head)&1
                    if not at[2]:lost+=1
                    put(end,head+1,slots,units,change(held,r,head),seen|(1<<head),order)
            else:
                assert slots[k%capacity][1]==k and k<head
                if any(0<=v<k for v in held):reclaim+=1
                y=change(slots,k%capacity,(k+capacity,-1,0))
                put(end,head,y,units,change(held,r,-1),seen,order)
        if not ready:
            assert head==sum(lengths) and seen==(1<<head)-1 and max(held)<0
            complete.add(order)
        for s in ready:walk(s)
    walk(initial)
    assert complete==set(permutations(range(len(lengths)))) and gap>0
    result=dict(sizes=' '.join(map(str,lengths)),cap=capacity,consumers=readers,
                release=int(release),states=walk.cache_info().currsize,transitions=st,orders=len(complete),
                head_hole=gap,rejected_range=skips,late_return=reclaim,missing_payload=lost)
    walk.cache_clear()
    return result

def cursors():
    # Old writer edits the cursor after successful CAS. A resolving
    # thread can process higher-priority nodes before this write.
    counts=[]
    for before in (False,True):
        writer=['cursor','link'] if before else ['link','cursor']
        steps=writer+['detach','read']
        p=bad=0
        for order in permutations(steps):
            i=order.index
            if not (i(writer[0])<i(writer[1]) and i('link')<i('detach')<i('read')):continue
            p+=1;bad+=int(i('cursor')>i('read'))
        counts.append(dict(before_cas=int(before),orders=p,early_read=bad))
    assert counts[0]['early_read']>0==counts[1]['early_read']
    return counts

def stop():
    # A logical sink is not the reclamation point. Producers finish
    # logical publication before a dependent can become terminal, but a
    # producer's remaining private accesses need not have completed.
    stats=[]
    for n in range(1,7):
        orders=0;too_soon=0;unsafe=0
        for order in permutations(range(n+1)):
            k=order.index(n)
            for old in range(1<<n):
                orders+=1
                visible=old
                for i in order[:k]:visible|=1<<i
                if visible!=(1<<n)-1:too_soon+=1
                for i in order[k+1:]:visible|=1<<i
                if visible!=(1<<n)-1:unsafe+=1
        assert unsafe==0 and too_soon>0
        stats.append(dict(participants=n,models=orders,unjoined=too_soon,after_join=unsafe))
    return stats

def main():
    wake=[]
    for rows in [((0,1),),((0,1,2),(2,0,1)),((0,1,2),(0,1,2)),((2,0),(1,0),(2,1))]:
        a,b,c=(transfer(rows,*m)for m in [(True,True),(False,True),(True,False)])
        assert a['terminal'] and not a['can_repeat'] and not a['missing_payload']
        assert b['can_repeat'] and c['missing_payload']
        wake.extend([a,b,c])
    fifo=[ring(parts,cap,consumers,sync) for parts,cap in [((2,2,1),2),((1,2,3),4),((1,2,3),3)]
          for consumers in (1,2,3) for sync in (True,False)]
    for r in fifo:
        assert bool(r['release'])==(not r['missing_payload'])
        assert (r['consumers']>1)==bool(r['late_return'])
    assert sum(r['rejected_range']for r in fifo)
    data=dict(wake=wake,queue=fifo,retire=stop(),cursor=cursors())
    for key,rows in data.items():
        print('order',key,len(rows),'cases',sum(r.get('states',r.get('models',r.get('orders',0))) for r in rows))
        if '--selftest' not in sys.argv:write('consumer_'+key,rows)

if __name__=='__main__':main()
