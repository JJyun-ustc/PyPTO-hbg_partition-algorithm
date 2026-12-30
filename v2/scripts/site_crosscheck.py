"""Reconcile the two on-site CPU analyses with the local raw-file reconstruction."""
from common import *
from itertools import zip_longest

def index(tag):
    recorded=RAW/tag/'tables.sha256'
    assert 'PASS archived campaign reconstruction on CPU' in read(RAW/tag/'recheck.log')
    pairs=[l.split() for l in read(recorded).splitlines()]
    for h,name in pairs:
        assert re.fullmatch(r'[a-zA-Z0-9_]+\.csv',name) and re.fullmatch(r'[0-9a-f]{64}',h)
    assert len(pairs)==len(set(name for _,name in pairs))
    return {name:h for h,name in pairs}

def main():
    old=index('checkData')
    exact=index('checkExact')
    assert old.keys()==exact.keys() and len(old)==70
    aux=BASE/'evidence/crosscheck'
    affected={p.name for p in aux.glob('*.csv')}
    assert affected=={'roles_l1.csv','roles_l1_mean.csv','per_call_budget.csv','s_aggregate.csv'}
    stats=[]
    counts=Counter()
    for name in sorted(exact):
        now=OUT/name
        h=sha(now)
        if name in affected:
            remote=aux/name
            local=aux/'original_local'/name
            assert sha(remote)==old[name] and sha(local)!=old[name]
        else:
            assert old[name]==exact[name],name
            local=now
        n=0
        peak=0.0
        ulp=0.0
        fields=set()
        if name in affected:
            with local.open(encoding='utf-8',newline='') as a, remote.open(encoding='utf-8',newline='') as b, now.open(encoding='utf-8',newline='') as c:
                ra,rb,rc=csv.DictReader(a),csv.DictReader(b),csv.DictReader(c)
                assert ra.fieldnames==rb.fieldnames==rc.fieldnames
                for u,v,w in zip_longest(ra,rb,rc):
                    assert u and v and w
                    for k in u:
                        if u[k]==v[k]==w[k]:continue
                        allowed=k in ('cpu_compile_sum_us','total','active','union','unknown') or k.endswith(('_us','_pct'))
                        assert allowed,(name,k)
                        x,y,z=map(float,(u[k],v[k],w[k]))
                        assert all(math.isfinite(t) for t in (x,y,z))
                        # Bound the diagnostic discrepancy. The updated campaign must match exactly.
                        assert max(x,y,z)-min(x,y,z)<1e-9
                        if u[k]!=v[k]:
                            fields.add(k)
                            n+=1
                            peak=max(peak,abs(x-y))
                            ulp=max(ulp,abs(x-y)/max(math.ulp(x),math.ulp(y)))
        record=dict(table=name,before_site=old[name],before_local=sha(local),before_different_cells=n,
                   columns=' '.join(sorted(fields)),max_difference=peak,max_ulp=ulp,after_site=exact[name],after_local=h,
                   match=int(h==exact[name]))
        counts['match']+=record['match']
        counts['cells']+=n
        counts['before']+=int(not n)
        stats.append(record)
    write('recomputed',stats)
    print('Site vs local',len(stats),dict(counts))
    assert counts['match']==len(stats),[r['table'] for r in stats if not r['match']]
if __name__=='__main__':main()
