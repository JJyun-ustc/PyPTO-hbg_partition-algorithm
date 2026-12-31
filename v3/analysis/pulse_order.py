"""Adversarial interleavings for single-word distributed doorbell handoff.
The model treats a range as an indivisible contiguous or interleaved ownership
class. It does not assume that device MMIO transactions themselves are atomic
as a group. See the separate range and stop assertions.
"""
from common import *
from collections import deque

# Box = (word, logical owner). The ghost owner is never communicated to the helper.
# Empty E, Offered Q/O/M (24 or 72), Active A, Taking back B, Done D.
# Producers = i idle, s sent, u unserved, b taking back,
#             w waiting for result, f retired.
# Helper = i polling, 24/72 stale hint, a acquired, m emitted, x stopped.
def put(seq,i,x):return seq[:i]+(x,)+seq[i+1:]

def walk(names,mode):
    n=len(names)
    initial=('E',-1,'i'*n,'i',-1,(0,)*n,False)
    graph=defaultdict(list);indegree=Counter()
    todo=deque([initial]);before={initial:None};events=Counter()
    violation=Counter();witness=''
    def bad(kind,state,action):
        nonlocal witness
        violation[kind]+=1
        if not witness:
            path=[action]
            while before[state] is not None:
                state,step=before[state];path.append(step)
            witness=' '.join(reversed(path))
    while todo:
        state=todo.popleft()
        word,owner,ps,helper,hint,rung,stopped=state
        transitions=[]
        def step(name,w=word,o=owner,p=ps,h=helper,g=hint,r=rung,s=stopped):
            if max(r)>1:
                bad('duplicate',state,name);return
            if any(r[i]!=1 for i in range(n)if p[i]=='f'):
                bad('retire_before_write',state,name);return
            transitions.append((name,(w,o,p,h,g,r,s)))
        if not stopped:step('stop',s=True)
        for i,z in enumerate(ps):
            def own(a):return ps[:i]+a+ps[i+1:]
            def emit():return put(rung,i,rung[i]+1)
            if z=='i':
                # Reuse the same abstract producer after a prior release.
                if i>=2 and ps[i-2]!='f':continue
                if word=='E':step('post'+str(i),w=names[i],o=i,p=own('s'))
                else:step('busy'+str(i),p=own('u'))
            elif z=='s':
                assert mode=='stale' or owner==i
                if word==names[i] and owner==i:
                    if mode!='no_recall':
                        step('recall'+str(i),w='B',p=own('b'))
                elif word in ('A','D'):
                    if mode=='no_join' and word=='A':
                        step('ignore_ack'+str(i),w='E',o=-1,p=own('f'))
                    else:step('wait'+str(i),p=own('w'))
                else:assert mode=='stale'
            elif z=='w' and word=='D':
                assert owner==i
                step('join'+str(i),w='E',o=-1,p=own('f'))
            elif z=='b':
                assert owner==i and word=='B'
                step('local'+str(i),w='E',o=-1,p=own('f'),r=emit())
            elif z=='u':
                step('fallback'+str(i),p=own('f'),r=emit())
        if helper=='i':
            if stopped:step('depart',h='x')
            if word in ('24','72'):step('poll'+str(owner),h=word,g=owner)
        elif helper in ('24','72'):
            if mode=='stale' and (word!=helper or owner!=hint):
                # A polling hint alone never owns a ticket.
                if rung[hint]:bad('duplicate',state,'reuse'+str(hint))
                else:bad('lost_owner',state,'reuse'+str(hint))
            elif word==helper:
                # CAS success uses the current release sequence irrespective of any stale poll.
                step('claim'+str(owner),w='A',h='a',g=owner)
                if hint!=owner:events['aba']+=1
            else:step('miss',h='i',g=-1)
        elif helper=='a':
            assert word=='A' and owner==hint
            step('remote'+str(owner),h='m',r=put(rung,owner,rung[owner]+1))
            if stopped and mode=='abandon':step('abandon',h='x',g=-1)
        elif helper=='m':
            if word=='A':
                step('ack'+str(owner),w='D',h='i',g=-1)
            else:assert mode=='no_join'
        if not transitions:
            if ps=='f'*n and word=='E' and helper=='x':
                assert min(rung)==max(rung)==1
                events['good']+=1
            else:bad('no_progress',state,'blocked')
        for action,target in transitions:
            graph[state].append(target);indegree[target]+=1
            events['edges']+=1
            if target not in before:
                before[target]=(state,action)
                todo.append(target)
    frontier=deque(s for s in before if not indegree[s])
    count=0;depth=Counter()
    while frontier:
        s=frontier.popleft();count+=1
        for w in graph[s]:
            depth[w]=max(depth[w],depth[s]+1)
            indegree[w]-=1
            if indegree[w]==0:frontier.append(w)
    assert count==len(before)
    if mode=='normal':
        assert not violation and events['good']
        if len(set(names))<n:assert events['aba']>0
    else:assert violation
    return dict(packets=' '.join(names),mode=mode,states=len(before),edges=events['edges'],longest=max(depth.values()),
            aba=events['aba'],finished=events['good'],bad=sum(violation.values()),
            symptoms=' '.join(sorted(violation)),short_trace=witness)

def verify_shapes():
    out=[]
    for n in (24,72):
        for p in (1,2,3):
            for kind in ['runs','round']:
                for roles in range(3**(p-1)):
                    writers=defaultdict(list);local=[];remote=[]
                    for r in range(p):
                        worker=0 if not r else roles//(3**(r-1))%3
                        # 0 busy, 1 successfully reclaimed and 2 helper committed.
                        ids=list(range(r*n//p,(r+1)*n//p)) if kind=='runs'else list(range(r,n,p))
                        assert len(ids)==n//p and len(set(ids))==len(ids)
                        writers[r if worker==2 else 0].extend(ids)
                        (remote if worker==2 else local).extend(ids)
                    assert sorted(remote+local)==list(range(n))
                    def lines(seq,offset):return {(i*16+offset+8)//64 for i in seq}
                    shared=[len(lines(remote,u)&lines(local,u))for u in range(0,64,8)]
                    multi=[sum(nwr>1 for nwr in Counter(z for xs in writers.values() for z in lines(xs,u)).values())for u in range(0,64,8)]
                    out.append(dict(n=n,p=p,kind=kind,roles=roles,local=len(local),remote=len(remote),
                            lower=min(shared),upper=max(shared),busy_min=min(multi),busy_max=max(multi)))
    return out
def run():
    from itertools import product
    out=[walk(u,mode) for n in range(1,4) for u in product(('24','72'),repeat=n)
        for mode in ('normal','stale','no_join','no_recall','abandon')]
    shape=verify_shapes()
    print('Word handoff',len(out),'graphs',len(shape),'placements')
    if '--selftest' not in sys.argv:
        write('pulse_order',out)
        write('pulse_partitions',shape)
if __name__=='__main__':run()
