"""Separate single-process binding/copy clocks from the paired V3 ranks."""
from common import *
import grain,launch_prefix,probe
def run():
    fields='bind prefix overhead wait lookup copy moved'.split()
    cache=matrix(read('cache_inv'),['tag','arm','step'])
    out=defaultdict(list)
    tag='i2cau'
    data=list(ct.records(RAW,tag))
    cells='ZKA2 ZKL ZWK ZWH ZWHL ZWKL'.split()
    assert [a for _,a,_ in data]==[a+w for w in '46' for a in cells]
    reports={};seen=Counter()
    for info,a,p in data:
        raw=(p/'full.log').read_text(errors='replace')
        assert info['mode']=='audit' and info['n']==5
        obs=grain.extract_calls(raw,info)
        run=launch_prefix.decode(raw,len(obs))
        panel=[]
        for h,v in zip(obs,run):
            i=h['i']
            assert round(1000*h['wall'])==v['wall'] and round(1000*h['device'])==v['device']
            r=cache.get((tag,a,str(i)))
            assert bool(r)==bool(probe.flags(a)['CACHE'])
            if r:
                assert [int(r[k]) for k in ['bytes','phases','hit','miss','save','reject']]==[
                    266040,3,3*int(i>1),3*int(i==1),3*int(i==1),0]
                assert float(r['bind'])==h['bind']
                seen.update({k:int(r[k]) for k in ['hit','miss','save','reject']})
            def ns(k):return int(r[k+'_ns']) if r else 0
            row=dict(tag=tag,arm=a,i=i,bind=round(h['bind']*1000),prefix=v['prefix'],overhead=v['remainder'],
                wait=ns('wait'),lookup=ns('lookup'),copy=ns('copy'),moved=int(r['bytes']) if r else 0)
            assert sum(row[k] for k in ['wait','lookup','copy'])<=row['bind']
            panel.append(row)
        out['ns']+=panel
        for phase,items in [('first',panel[:1]),('later',panel[1:])]:
            row=dict(tag=tag,arm=a,phase=phase,n=len(items))
            for k in fields:row[k]=sum(r[k] for r in items)/len(items)/(1 if k=='moved' else 1000)
            reports[a,phase]=row
            out['bind'].append(row)
    assert seen==Counter(hit=48,miss=12,save=12)
    index=groups(read('launch_wave'),['tag','arm'])
    for i in '123':
        t='i2cp'+i
        for base,alt in [('ZKA2','ZKL'),('ZWK','ZWKL'),('ZWH','ZWHL')]:
            cell=dict(tag=t,base=base+'6',alt=alt+'6')
            for k in ['duration','skew','band_diff']:
                def column(a):
                    slots=index[t,a+'6']
                    assert [int(r['layer']) for r in slots]==list(range(40))
                    return [round(float(r[k])*100) for r in slots]
                delta=[a-b for a,b in zip(column(base),column(alt))]
                cell[k]=sum(delta)/100
                cell[k+'_steady']=sum(delta[1:])/3900
            out['wave'].append(cell)
    for k,v in out.items():write('audit_'+k,v)
    print('Diagnostic only',len(out['ns']),'calls',dict(seen),'archive events')
if __name__=='__main__':run()
