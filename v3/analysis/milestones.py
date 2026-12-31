"""Signed last-finish differences from physical commands. Never score a probe.
A negative offset to the next QKV start is overlap, not negative service.
"""
from common import *
from stages import decode
from probe import flags
from role_census import SUITE
from bridge import cols
from trial_stats import check_balance
from itertools import combinations
RANGES='mix to_o to_gu to_down to_exit to_qkv qkv to_mix'.split()
ALL=['prefix',*RANGES,'suffix']
HB=['hb'+k+u for k in 'MWKY'for u in 'AB']

def durations(path,key,source):
    q=tracefile(path)
    assert q['metadata']['clock_freq_hz']==50_000_000
    assert int(q['chip_swimlane_level'])==key['level']
    tasks=list(decode(q,flags(key['arm'])).values())
    events=q['aicore_tasks']
    assert len(events)==19208
    lo=min(x[3] for x in events);hi=max(x[4] for x in events)
    by=defaultdict(list)
    for r in tasks:by[r.layer,r.kind].append(r)
    def e(i,k):return max(x.end for x in by[i,k])
    def m(i):return min(x.start for x in by[i,'Mix'])
    prefix=m(0)-lo;suffix=hi-m(39)
    assert min(prefix,suffix)>0
    out=[]
    for i in range(39):
        proj=[x for k in 'QKV'for x in by[i+1,k]]
        assert len(proj)==70
        times=[m(i),*(e(i,k)for k in ['Mix','O','GU','Down','Exit']),
               min(x.start for x in proj),max(x.end for x in proj),m(i+1)]
        item=dict(zip(RANGES,[v-u for u,v in zip(times,times[1:])]))
        assert len(item)==8 and sum(item.values())==m(i+1)-m(i)
        assert all(v>=0 for k,v in item.items()if k!='to_qkv')
        exit_t=times[5]
        before=sum(x.start<exit_t for x in proj)
        assert (before>0)==(item['to_qkv']<0)
        out.append(dict(**key,layer=i,**item,started_before_exit=before,
            finished_before_exit=sum(x.end<exit_t for x in proj),
            exit_to_mix=m(i+1)-exit_t,period=m(i+1)-m(i)))
    total=dict(prefix=prefix,**{k:sum(x[k]for x in out)for k in RANGES},suffix=suffix)
    assert sum(total.values())==hi-lo
    # The column names are signed gains in microseconds only in *difference* tables.
    exposure=sum(float(source[k])for k in cols)
    assert abs(exposure-(hi-lo)/50)<1e-5 and abs(float(source['first'])*50-prefix)<1e-6
    assert abs(float(source['end'])*50-suffix)<1e-6
    summary=dict(**key,**{k:v/50 for k,v in total.items()},envelope=(hi-lo)/50,
           early_waves=sum(x['started_before_exit']>0 for x in out),
           early_blocks=sum(x['started_before_exit'] for x in out),
           finished_blocks=sum(x['finished_before_exit']for x in out),
           exit_to_mix=sum(x['exit_to_mix']for x in out)/50)
    return out,summary

def contrasts(rows,hb):
    by=groups(rows,['tag','arm'])
    out=[]
    sets=groups(rows,['tag'])
    for (tag,),rs in sets.items():
        arms=sorted(set(x['arm']for x in rs))
        key=dict(tag=tag,level=rs[0]['level'])
        for a,b in combinations(arms,2):
            left=by[tag,a];right=by[tag,b]
            assert len(left)==len(right)==(4 if tag in hb else 1)
            assert [x['i']for x in left]==[x['i']for x in right]
            fields=['envelope',*ALL,'early_waves','early_blocks','finished_blocks','exit_to_mix']
            if tag in hb:fields+=['plain','observed','premium','edge']
            diff={k:mean(u[k]-v[k]for u,v in zip(left,right))for k in fields}
            assert abs(diff['envelope']-sum(diff[k]for k in ALL))<1e-5
            assert abs(diff['exit_to_mix']-sum(diff[k]for k in RANGES[-3:]))<1e-5
            if tag in hb:
                assert abs(diff['envelope']+diff['edge']-diff['observed'])<1e-5
                assert abs(diff['observed']-diff['premium']-diff['plain'])<1e-5
                diff.update(flips=int(diff['plain']*diff['observed']<0),
                    larger=int(abs(diff['premium'])>abs(diff['plain'])))
            out.append(dict(**key,base=a,candidate=b,inserts=len(left),**diff))
    return out

def process(tags,bridges,ts=OUT,strict=True):
    normal=matrix(read('probe_rollup',ts),['tag','arm'])
    hot=matrix(read('sandwich_observed',ts),['tag','arm','i'])
    rows=[];windows=[];orders=[]
    for t in list(tags)+list(bridges):
        order=[]
        for info,a,p in ct.records(RAW,t):
            bridge=t in bridges
            if not bridge and a not in SUITE[t[:-1]]:continue
            order.append(a)
            if bridge:
                assert info['mode']=='bridge'and info['n']==29
            else:
                assert info['mode']=='trace'+t[-1]and info['n']==1
            for i in ([8,14,20,26]if bridge else [1]):
                source=hot[t,a,str(i)]if bridge else normal[t,a]
                item,summary=durations(p/('probe'+str(i))if bridge else p,
                    dict(tag=t,arm=a,i=i,level=1 if bridge else int(t[-1])),source)
                windows.extend(item)
                if bridge:
                    for f in ['plain','observed','premium','edge']:summary[f]=float(source[f])
                rows.append(summary)
        if t in bridges:orders.append(order)
        if strict and not bridge:assert set(order)==set(SUITE[t[:-1]])
    if strict:
        assert len(orders)==8 and all(l==r[::-1]for l,r in zip(orders[::2],orders[1::2]))
        assert len(rows)==201 and len(windows)==39*len(rows)
        receipts=matrix(read('run_receipts',ts),['tag','arm'])
        primary=[r for r in receipts.values()if r['mode']=='guard']
        artifacts={a:{x['binary_receipt']for x in primary if x['arm']==a}for a in {x['arm']for x in rows}}
        for x in rows:
            r=receipts[x['tag'],x['arm']]
            assert artifacts[x['arm']]=={r['binary_receipt']}
            assert r['shape']=='m'
    pairs=contrasts(rows,bridges)
    return dict(ticks=windows,us=rows,difference=pairs)
def run():
    tags=[t+i for t in SUITE for i in '123']
    tabs=process(tags,HB)
    for k,v in tabs.items():write('milestone_'+k,v)
    print('Signed frontier differences',[(k,len(v))for k,v in tabs.items()])
if __name__=='__main__':run()
