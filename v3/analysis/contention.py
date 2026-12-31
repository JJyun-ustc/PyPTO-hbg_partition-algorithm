"""What is identifiable from the instrumented CPU operations and ABI residues.
64/128 are assumed coherence widths. No PMU event or serialized cost is inferred.
"""
from common import *
from itertools import combinations
import probe

DIMS=['tag','arm','parent']
def lines(addresses,who,L):
    by_line=defaultdict(list)
    for index,at in enumerate(addresses):
        assert at%4==0
        by_line[at//L].append(who[index])
    pairs=sum(x!=y for keys in by_line.values() for x,y in combinations(keys,2))
    return len(by_line),sum(len(set(keys))>1 for keys in by_line.values()),pairs

def run():
    totals=matrix(read('meter_count'),DIMS)
    abi=groups(read('meter_abi'),DIMS)
    stride=groups(read('meter_stride'),DIMS)
    delays=groups(read('meter_delay'),DIMS)
    roles=groups(read('meter_worker'),DIMS)
    risk=[];ops=[];sum_q=[]
    for k,t in totals.items():
        key=dict(zip(DIMS,k))
        tag,a,parent=k
        ni=int(a[-1]);w=roles[k]
        owner_count=sum(r['role']=='S' for r in w)
        assert owner_count in (3,5)
        z=one(d for _,label,d in ct.records(RAW,tag) if label==a)
        q=tracefile(z)
        who=q['metadata']['core_to_thread']
        assert len(who)==72 and set(who)==set(range(owner_count))
        assert all(len(s)==ni for s in (abi[k],stride[k]))
        def consistent(group,fields):
            values={tuple(int(r[v]) for v in fields.split()) for r in group}
            assert len(values)==1,(key,values)
            return next(iter(values))
        ack,am,ticket,tm,queue,qm=consistent(stride[k],'ack ackmod ticket ticketmod queue qmod')
        assert ticket in (16,128) and ack in (8,128) and queue==192 and qm in (0,64)
        assert am%8==tm%8==0
        p=probe.flags(a)
        assert (ticket==128)==(ack==128)==bool(p.get('ISOLATE'))
        assert all(0<=int(x['addr'])<128 for x in abi[k])
        fields='ctl lock rem ret pub pos mat'.split()
        for L in (64,128):
            addr=[tm+ticket*c+8 for c in range(72)]
            nl,multi,pairs=lines(addr,who,L)
            n0,mul0,p0=lines(addr,sorted(who),L)
            assert n0==nl
            nA,mA,pA=lines([am+ack*s for s in range(owner_count)],range(owner_count),L)
            order=[];writers=[]
            for s in range(owner_count):
                order.extend([qm+queue*s+64,qm+queue*s+128])
                writers.extend([owner_count,s])
            nQ,mQ,pQ=lines(order,writers,L)
            footprints=[len({(int(r['addr'])+int(r[j]))//L for j in fields}) for r in abi[k]]
            risk.append(dict(**key,L=L,owners=owner_count,ticket_size=ticket,tm=tm,ticket_lines=nl,
                    ticket_multi=multi,ticket_cross=pairs,grouped_multi=mul0,grouped_cross=p0,
                    ack_size=ack,am=am,ack_lines=nA,ack_cross=pA,
                    queue_size=queue,qm=qm,cursor_lines=nQ,cursor_cross=pQ,
                    control_min=min(footprints),control_max=max(footprints),
                    mix_uses_table=int((p.get('PASS',0)&3)!=2)))
        v=lambda k:int(t[k])
        for kind,attempt,miss in [('chain','qCas','qLost'),('launch','tryRing','casMiss'),
                                  ('wake','wakeCas','wakeLost'),('late','lateTry','lateLost')]:
            z1=v(attempt);lost=v(miss)
            if kind=='launch':
                # Entry includes exits due to unsatisfied masks or data readiness.
                assert v('won')+lost<=z1
                z1=v('won')+lost
            assert 0<=lost<=z1
            ops.append(dict(**key,kind=kind,entries=v(attempt),calls=z1,lost=lost,
                            fraction=lost/z1 if z1 else ''))
        if k in delays:
            rs=delays[k]
            workers={r['tid']:r['role'] for r in w}
            for name,group in [('all',rs)]+[(role,[s for s in rs if workers[s['tid']]==role]) for role in sorted(set(workers.values()))]:
                def total(j):return sum(int(v[j]) for v in group)
                def mx(j):return max(int(v[j]) for v in group)
                attempt=total('pushTry'); n=total('appOk'); got=total('got')
                assert attempt>=n and len(group)
                if name=='all':
                    assert got==v('qDone') and total('busy')==v('blocked')
                    assert n>=got and total('appFull')==0 and total('app')==n
                sum_q.append(dict(**key,role=name,N=len(group),push=n,put_retry=attempt-n,
                    write_cpu=total('writeCost')/50,write_mean=total('writeCost')/50/n if n else '',
                    write_max=mx('writeMax')/50,got=got,delay_total=total('stampCost')/50,
                    delay_mean=total('stampCost')/50/got if got else '',delay_max=mx('qMax')/50,
                    ge_20_48=total('qOver'),share=total('qOver')/got if got else '',
                    hole_sample=total('busy'),intervals=total('intervals'),incomplete=total('outstanding'),
                    observed_span=total('holeCost')/50,max_span=mx('holeMax')/50))
    write('contention_layout',risk)
    write('contention_attempts',ops)
    write('contention_chain',sum_q)
    print('Coherence scenarios',len(risk),'and observed roles',len(sum_q))
if __name__=='__main__':run()
