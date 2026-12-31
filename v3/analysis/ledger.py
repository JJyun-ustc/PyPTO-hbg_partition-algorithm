"""Exactly additive central-observation accounting and independent V2 factorial contrasts."""
from common import *
def center(data,key):
    ordered=sorted(data,key=lambda a:a[key])
    n=len(ordered)
    return ordered[(n-1)//2:n//2+1]
def mid(data,key,fields):
    picked=center(data,key)
    return {k:mean(x[k] for x in picked) for k in fields}
def history():
    rows=[]
    for r in read('time',V2):
        v={k:int(x) for k,x in r.items() if k not in ('tag','arm')}
        assert abs(v['device']-20*v['cycles'])<=1
        d={k:x/1000 for k,x in v.items() if k not in ('cycles','i')}
        d['outside']=d['wall']-sum(d[k] for k in ('bind','prepare','image','runner'))
        d['runner_excess']=d['runner']-d['device']
        assert d['outside']>=-1e-9
        rows.append(dict(tag=r['tag'],arm=r['arm'],i=v['i'],**d))
    metrics=['bind','image','prepare','device','runner_excess','outside','wall']
    bundles=defaultdict(list)
    observations=[]
    proc={}
    sums={}
    for (tag,arm),data in groups(rows,['tag','arm']).items():
        assert len(data)==(105 if tag.startswith('p') else 65)
        hot=data[5:]
        proc[tag,arm]=median(x['device'] for x in hot)
        if tag.startswith('a'):continue
        sums[tag,arm]=sum(x['wall'] for x in data)
        assert len(hot)==100
        for kind,key,items in [('cold','bind',data[:1]),('cold_wall','wall',data[:1]),('warm','device',hot),('warm_wall','wall',hot)]:
            v=mid(items,key,metrics)
            assert abs(sum(v.values())-2*v['wall'])<1e-6
            rec=dict(kind=kind,key=key,tag=tag,arm=arm,inv='+'.join(str(t['i']) for t in center(items,key)),**v)
            observations.append(rec)
            bundles[kind,key,arm].append(rec)
    write('p2_centers',observations)
    totals=[];table={}
    for (kind,key,arm),data in bundles.items():
        assert len(data)==6
        v=mid(data,key,metrics)
        v['us105_med']=median(sums[r['tag'],arm] for r in data)
        v['us105_wins_F4']=sum(sums[r['tag'],arm]<sums[r['tag'],'F4'] for r in data)
        assert abs(sum(v[k] for k in metrics)-2*v['wall'])<1.e-6
        totals.append(dict(kind=kind,key=key,arm=arm,tags='+'.join(x['tag'] for x in center(data,key)),**v))
        table[kind,arm]=v
    write('p2_ledger',totals)
    diffs=[]
    for kind in ['cold','cold_wall','warm','warm_wall']:
        for a,b in [('F4','C4'),('F4','D4'),('C4','D4'),('D4','D6'),('F6','D6'),('F4','F6')]:
            diffs.append(dict(kind=kind,base=a,candidate=b,**{k:table[kind,b][k]-table[kind,a][k] for k in metrics}))
    write('p2_delta',diffs)
    out=[]
    for tag in ('a2r1','a2r2'):
        g,m,a,d=(proc[tag,k+'6'] for k in 'GMAD')
        assert abs(((g-m)-(a-d))-((g-a)-(m-d)))<1e-6
        out.append(dict(tag=tag,G=g,M=m,A=a,D=d,
            G_M=g-m,G_A=g-a,A_D=a-d,M_D=m-d,loss_of_additivity=g-m-a+d))
    write('a2_interaction',out)
    print('V2',len(rows),'raw calls collapsed to',len(observations),'central witnesses')
    print('D4-F4',*(round(table[k,'D4'][m]-table[k,'F4'][m],5) for k,m in [('cold','bind'),('warm','device'),('warm_wall','wall')]))
    print('A2',*(round(x['loss_of_additivity'],4) for x in out))
if __name__=='__main__':history()
