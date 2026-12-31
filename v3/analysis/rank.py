"""Recover the S-private/A and shared/Y order from a separately compiled witness.
S clocks and Core timings are never subtracted from each other.
Ties in a hardware tick or a two-item acquisition are reported as intervals.
"""
from common import *
from collections import namedtuple
import bisect,stages,probe
from clocks import chiptime,SHIFT

def diagnostic(events,label,n):
    raw=[]
    for line in events.splitlines():
        if '['+label+'] ' not in line:continue
        values=line.split('['+label+'] ',1)[1].split()
        v=[int(re.match(r'\d+',x)[0]) for x in values[:n]]
        assert len(v)==n
        raw.append(v)
    return raw

def calculate_one(key,path,out):
    conf=probe.flags(key['arm'])
    if not conf or not conf['DIAG'] or not (conf['STATIC'] and conf['YIELD']):return
    assert conf['SPLIT'] and conf['CHOICE']==0 and not conf['CUT']
    y=read('elastic_program')
    lut={(int(r['row']),int(r['j'])):{k:int(v) for k,v in r.items()} for r in y if r['choice']=='0'}
    ev=(path/'events.log').read_text(errors='replace')
    open_t={}
    shift=SHIFT if (ROOT/'evidence/PUBLIC.json').exists() else 0
    for g,i,x,h in diagnostic(ev,'V3-opening',4):
        assert (g,i) not in open_t and x>0 and h>0
        open_t[g,i]=(x-shift,h-shift)
    assert len(open_t)==40*22
    claims={}
    for g,k,*items in diagnostic(ev,'V3-claim',7):
        assert k%5==0
        for offset,pair in enumerate(items):
            r=k+offset
            if r<170:i,j=divmod(r,34)
            else:i,j=divmod(r-170,5);i+=5
            assert 0<=g<40 and 0<=r<255 and (g,i,j) not in claims and pair
            claims[g,i,j]=((pair>>3)-shift,pair&3,(pair>>2)&1)
    assert len(claims)==40*255
    q=tracefile(path)
    cores=q['metadata']['core_to_thread']
    work=stages.decode(q,conf)
    obs={(x.layer,x.row,x.col):x for x in work.values() if x.kind in ['GU','Down']}
    assert obs.keys()==claims.keys()
    # Program counters for each owner with no reads from a different thread's clock.
    native=[sorted(x.posted for x in work.values() if x.c<24 and x.kind not in ['GU','Down','Mix']
               and cores[x.c]==s) for s in range(3)]
    bycomplete=defaultdict(list)
    bystart=defaultdict(list)
    taken=defaultdict(list)
    rows=defaultdict(list)
    for (g,i,j),(t,s,pending) in claims.items():
        z=lut[i,j]
        w=obs[g,i,j]
        assert s==cores[w.c] and (z['elastic'] or z['owner']==s)
        op=max(open_t[g,i])
        assert op<=t<=w.posted,(g,i,j,op,t,w)
        kind=(g,w.kind)
        bycomplete[kind].append(w.end)
        bystart[kind].append(w.start)
        bucket=2*int(i>=5)+z['elastic']
        for k in range(bucket,4):taken[s,k].append(t)
        rows[g,i].append((j,s,t,w))
    for values in [bycomplete,bystart,taken]:
        for arr in values.values():arr.sort()
    # Conservative lack-of-space witness on the *observed* schedule. Each
    # AIC may contain one running command and one pending command. Only count
    # slots whose scheduler timings straddle t strictly. A missing witness
    # does not imply that the other S was able to post (reservations, ties).
    owner_cores=[[c for c in range(24) if cores[c]==s] for s in range(3)]
    assert all(len(v)==8 for v in owner_cores)
    issued=[sorted((w.posted,w.finished) for w in work.values() if w.c==c) for c in range(24)]
    for q_ in issued:
        for k in range(len(q_)-2):
            assert q_[k][1]<=q_[k+2][0]
    def debt(s,t):
        earliest=[]
        for c in owner_cores[s]:
            seq=issued[c]
            j=bisect.bisect_left(seq,(t,))
            if j<2:return 0
            left=min(seq[j-1][1],seq[j-2][1])-t
            if left<=0:return 0
            earliest.append(left)
        return min(earliest)/50
    slots=Counter()
    shares=Counter()
    details=[]
    def lower(xs,t):return bisect.bisect_left(xs,t)
    def upper(xs,t):return bisect.bisect_right(xs,t)
    for (g,i),seq in sorted(rows.items()):
        for j,s,t,w in sorted(seq):
            z=lut[i,j]
            opening,visible=open_t[g,i]
            op=max(opening,visible)
            bucket=2*int(i>=5)+z['elastic']
            local=taken[s,bucket]
            lo=lower(local,t)-lower(local,op)
            hi=upper(local,t)-lower(local,op)
            # Native stamps are publication stamps, so report overlap separately from claims.
            bypass=lower(native[s],t)-lower(native[s],op)
            prev=work.get((w.c,w.j-1))
            pending=claims[g,i,j][-1]
            preposted=int(bool(prev and w.posted<prev.finished))
            shares[s,z['elastic']]+=1
            slots[s]+=pending
            aa=bystart[g,w.kind]
            zz=bycomplete[g,w.kind]
            last=int(w.end==zz[-1])
            r=dict(**key,layer=g,row=i,col=j,kind=w.kind,elastic=z['elastic'],index=z['index'],owner=s,core=w.c,
                nominal=z['owner'],other_full=debt(z['owner'],t) if z['owner']!=s else 0,
                stolen=int(z['owner']!=s),score=z['train'],pending=pending,preposted=preposted,
                ready_minus_high=(opening-visible)/50,wait=(t-op)/50,dispatch=(w.posted-t)/50,
                visible_min=lo+1,visible_max=hi,native_between=bypass,
                claim_row_min=1+sum(ts<t for _,_,ts,_ in seq),
                claim_row_max=sum(ts<=t for _,_,ts,_ in seq),
                start_min=1+lower(aa,w.start),start_max=upper(aa,w.start),
                end_min=1+lower(zz,w.end),end_max=upper(zz,w.end),
                duration=w.duration(),last=last,last_margin=(zz[-1]-zz[-2])/50 if last else '',
                row_last=int(w.end==max(d.end for _,_,_,d in seq)))
            details.append(r)
    out['items']+=details
    for d in probe.parse_lines(ev,'V3-program'):
        s=d['s']
        assert (d['a'],d['y'],d['pending'])==(shares[s,0],shares[s,1],slots[s]),(s,d,shares)
    assert sum(shares[s,1] for s in range(3))==2760
    for (kind,elastic),arr in groups(details,['kind','elastic']).items():
        out['summary'].append(dict(**key,kind=kind,elastic=elastic,n=len(arr),dynamic_other=sum(x['stolen'] for x in arr),
                busy_other=sum(x['other_full']>0 for x in arr),
                busy_us=sum(x['other_full'] for x in arr),busy_max=max(x['other_full'] for x in arr),
                last=sum(x['last'] for x in arr),last_pending=sum(x['pending']*x['last'] for x in arr),
                row_last=sum(x['row_last'] for x in arr),pending=sum(x['pending'] for x in arr),
                preposted=sum(x['preposted'] for x in arr),overlap_native=sum(x['native_between']>0 for x in arr),
                **{f+'_'+k:fn([x[f] for x in arr]) for f in ('wait','dispatch','visible_min','visible_max','start_min','end_max')
                   for k,fn in [('med',median),('p95',quantile),('max',max)]}))
    for (g,i),arr in groups(details,['layer','row']).items():
        private=[x for x in arr if not x['elastic']]
        dyn=[x for x in arr if x['elastic']]
        local=[min((x['visible_min'] for x in dyn if x['owner']==s),default=None) for s in range(3)]
        out['rows'].append(dict(**key,layer=g,row=i,slots=len(arr),r=len(dyn),private=len(private),
            earliest_y=min(x['wait'] for x in dyn),nominal_rank=len(private)//3+1,
            earliest_local=min(x for x in local if x is not None),s0=local[0],s1=local[1],s2=local[2],
            latest=max(x['wait'] for x in arr),interfered=sum(x['native_between'] for x in arr),
            end_y=sum(x['row_last'] for x in dyn),saw_other=sum(x['stolen'] for x in dyn)))
def calculate(tags=None):
    out=defaultdict(list)
    if tags is None:
        tags=[j['tag'] for j in json.loads((ROOT/'logs/queue.json').read_bytes())
              if j.get('status')=='completed (exit=0)' and ' V3 trace3 ' in j['lex']]
    for tag in tags:
        for info,a,path in ct.records(RAW,tag):
            calculate_one(dict(tag=tag,arm=a),path,out)
    for k,v in out.items():
        if v:write('ranks_'+k,v)
    return out
if __name__=='__main__':
    print({k:len(v) for k,v in calculate(sys.argv[1:] or None).items()})
