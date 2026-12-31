"""Join independent interval sweeps, per command deadlines and fixed-order models.
The observer is an instrumented build. No substitution into uninstrumented scores.
"""
from common import *
import materializer

def run():
    tags=['mgAp3','mgB2p3']
    def table(name):
        data=[r for r in read(name) if r['tag'] in tags]
        assert len(data)==16
        z=groups(data,['tag','arm'])
        assert len(z)==16
        return {k:v[0] for k,v in z.items()}
    cuts=table('cut_prep_summary')
    span=table('materializer_span')
    board=table('parallel_summary')
    release=table('cut_prep_deadlines')
    model=table('prep_replay_total')
    gates=table('prefetch_summary')
    items=[]
    for tid in tags:
        for label in materializer.ARMS:
            k=tid,label
            a,b,c,d,e,f=cuts[k],span[k],board[k],release[k],model[k],gates[k]
            work=float(b['busy'])
            n=int(b['workers'])
            assert work==float(c['prep_M']) and float(c['prep_S'])==0
            assert abs(work-float(a['work']))<1e-6
            assert abs(float(a['inside'])-float(c['prep_with_mix']))<1e-6
            assert n==int(c['observed'])==int(a['workers'])
            wall=float(c['M_any'])
            both=float(c['M_both'])
            assert abs(work-wall-both)<1e-6
            assert wall<=float(b['span']) and both<=float(b['overlap'])
            assert float(c['width_6'])<=both<=wall
            assert int(d['n'])==15000 and int(a['n'])==12348
            assert int(f['needed'])<=int(f['sufficient'])<=41
            items.append(dict(tag=tid,arm=label,parent=b['parent'],M=n,
                wall=wall,both=both,span=float(b['span']),busy=work,concurrency=float(b['concurrency']),
                width5=float(c['width_5']),width6=float(c['width_6']),both_first=float(b['first_pair_overlap']),
                with_mix=100*float(c['prep_with_mix'])/work,with_S=100*float(c['prep_with_S'])/work,
                no_S_or_P=100*float(c['prep_with_none'])/work,min_later=float(a['later_min']),
                first_lead=float(a['first_lead']),initial_lead=float(a['initial_lead']),later_count=int(a['after_2']),
                earlier=int(d['early_mat']),possible=float(e['possible_model']),certain=float(e['definite_model']),
                remaining=float(e['more']),in_flight=int(f['unthrottled']),need=int(f['needed']),
                sufficient=int(f['sufficient']),delay2=float(f['end_allow_k2'])))
    means=summarize(items,['arm','parent','M'],[k for k in items[0] if k not in ('tag','arm','parent','M')])
    pairs=[]
    for t in tags:
        sub=[p for p in items if p['tag']==t]
        for x,y in zip(sub[:4],sub[4:]):
            assert x['M']==1 and y['M']==2 and x['arm'][0:3]==y['arm'][0:3]
            pairs.append(dict(tag=t,one=x['parent'],two=y['parent'],span_saved=x['span']-y['span'],
                    work_saved=x['busy']-y['busy'],changed_later_lead=y['min_later']-x['min_later'],
                    changed_first_lead=y['first_lead']-x['first_lead'],
                    changed_possible=y['possible']-x['possible']))
    for name,data in [('joins',items),('means',means),('paired',pairs)]:write('materializer_'+name,data)
    print('M instrumentation matched',len(items),'processes',len(pairs),'within-allocation contrasts')
if __name__=='__main__':run()
