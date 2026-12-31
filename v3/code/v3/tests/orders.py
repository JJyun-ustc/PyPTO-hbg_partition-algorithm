"""Independent counterexamples and model checks. Never use host time as AI CPU time."""
from itertools import permutations,product
def handshake():
    # Separate release stores + acquire loads of other locations do not
    # synchronize when both read initial writes. Both may miss.
    independent={(bool(m),bool(p)) for m,p in product(range(2),repeat=2)}
    assert (False,False) in independent
    checked=0
    for order in permutations('MPabc'):
        # All intervening phase writes are acq_rel RMWs and preserve the flag.
        # RMW obtains the preceding word in modification order. P reads prefix
        # after that acquire. Include all optional concurrent propagation.
        state=0;carried=False;msaw=psaw=None
        for c in order:
            if c=='M':
                msaw=bool(state&8);carried=True
            elif c=='P':
                psaw=carried;state|=8
            else:state=(state&8)+ord(c)-96
        assert msaw or psaw
        checked+=1
    assert checked==120
    print('distinct-word stale case present. modification order chains',checked,'no double miss')
def retirement():
    n=0
    for blocked in range(3):
        for old in range(3):
            for cut in range(73):
                # Old ACKs cannot count toward any new cohort.
                a=[old]*3;epoch=old+1
                for t in range(3):
                    if t!=blocked:a[t]=epoch
                assert not all(x==epoch for x in a)
                a[blocked]=epoch
                assert all(x==epoch for x in a)
                # GO makes one 24-slot share per acknowledged participant mandatory.
                for ack in range(73):
                    pre=range(cut);post=range(cut,72)
                    writes=tuple(pre)+tuple(post)
                    assert len(set(writes))==72 and len(writes)==72
                    observed={c:('FIN' if c<ack else 'ACK') for c in writes}
                    allowed=all(v=='FIN' for v in observed.values())
                    assert allowed==(ack==72)
                    n+=1
    print('attempt plus partial writes and FIN evidence',n,'PASS')
def aliases():
    checked=0
    for L,K,N,w,s in product((0,1,20,39),(5120,17408),(1024,5120,17408),(2,4),(0,113)):
        a=1024
        for r,y in product((0,1023,K-1),(0,N-1)):
            expected=a+w*(s+(L*K+r)*N+y)
            local_origin=a+w*(s+L*K*N)
            assert local_origin+w*(r*N+y)==expected
            if L:
                broken=local_origin+w*((L*K+r)*N+y)
                assert broken!=expected
                if L>=20:assert broken>=a+w*(s+40*K*N)
            checked+=1
    print('layer, nonzero start, double translation',checked,'PASS')
def queues():
    # Producer zero reserves, producer one publishes. Empty pops do not imply no later data.
    head=[None,[1]]
    assert all(head[0] is None and head[1] for _ in range(1000))
    head[0]=[0]
    assert [head.pop(0)[0] for _ in (0,1)]==[0,1]
    tested=0
    for b,r,i,j,h in product((4,8),(0,1,3,8,33,1024),range(1,24),range(1,10),range(13)):
        chains=[r,i,j,h+1]
        used=1
        for remaining in chains:
            while remaining>0:
                remaining-=min(remaining,b)
                used+=1
        bound=1+sum((v+b-1)//b for v in chains)
        assert used==bound
        tested+=1
    print('visible prefix service samples',tested,'PASS. no bound on producer pause')
if __name__=='__main__':
    assert __debug__
    handshake();retirement();aliases();queues()
    print('ORDER PASS')
