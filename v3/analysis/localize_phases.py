"""Nested, per-reader, clock-domain safe ledger for structural admission and preparation."""
from common import *
from probe import parse_lines
FIELD={'attach':'whole fresh alias frame firstFrame storage firstStorage',
       'walk':'bind csr descriptors backwards roots paired pattern',
       'work':'prepare decode construct route counted marks samples calibration'}
def elapsed(worker,x):
    return round(float(worker[x])*50)
def run():
    workers=matrix(read('meter_worker'),['tag','arm','tid'])
    rows=defaultdict(list)
    for s in 'ABCD':
        tag='phase'+s+'p3'
        pairs=list(ct.records(RAW,tag))
        assert [entry[1] for entry in pairs]==(['ZQPH4','ZQPH6'] if s in 'AC' else ['ZQPH6','ZQPH4'])
        for slot,(info,a,p) in enumerate(pairs,1):
            k=dict(tag=tag,arm=a,position=slot)
            event=(p/'events.log').read_text(errors='replace')
            n=int(a[-1]);people=[dict(tid=i) for i in range(n)]
            for sub,fields in FIELD.items():
                vals=parse_lines(event,'V3-loc-'+sub)
                assert sorted(r['tid'] for r in vals)==list(range(n))
                for r in vals:
                    assert set(r)==set(['tid',*fields.split()])
                    people[r['tid']].update(r)
            spans=[]
            for c in people:
                w=workers[tag,a,str(c['tid'])]
                assert int(w['full'])==1 and int(w['graphs'])==int(w['reuse'])+1
                assert c['fresh']+c['alias']==c['whole']
                assert sum(c[x] for x in FIELD['walk'].split()[1:])==c['bind']
                assert c['prepare']==c['construct']+c['route'] and c['construct']>=c['decode']
                assert c['marks']==int(w['countUpper']) and c['counted']==int(w['tasksVisible'])
                assert c['samples']>=c['marks']
                t0,t1=map(lambda x:elapsed(w,x),['startClass','endClass'])
                total=t1-t0
                # All units are 50 MHz ticks up to the serialization step.
                c.update(fresh_extra=c['fresh']-c['bind']-c['firstFrame']-c['firstStorage'],
                         repeatFrame=c['frame']-c['firstFrame'],repeatStorage=c['storage']-c['firstStorage'],
                         aliasExtra=c['alias']-(c['frame']-c['firstFrame'])-(c['storage']-c['firstStorage']),
                         other=total-c['whole'],class_us=total,buildBody=c['construct']-c['decode'])
                assert min(c.values())>=0
                assert sum(c[x] for x in ('firstFrame','firstStorage','bind','fresh_extra','repeatFrame',
                                          'repeatStorage','aliasExtra','other'))==total
                name={**k,'tid':c['tid'],'role':w['role'],'graphs':int(w['graphs'])}
                spans.append((t0,t1))
                c['content']=c['descriptors']+c['backwards']+c['paired']+c['pattern']
                c['validation']=c['bind']-c['csr']-c['roots']
                c['validation_plus_reuse']=c['validation']+c['alias']
                c['headers']=c['frame']+c['storage']
                rows['threads'].append(dict(**name,**{q:t/50 for q,t in c.items() if q not in ('tid','counted','samples','marks','calibration')},
                    samples=c['samples'],marks=c['marks'],counted=c['counted'],back_to_back_ns=c['calibration']*20/512))
            start=min(t[0] for t in spans);finish,lead=max((t[1],i) for i,t in enumerate(spans))
            r=people[lead]
            assert sum(x['counted'] for x in people)==11080
            assert sum(x['marks'] for x in people)==2800
            for which in ('descriptors','backwards','paired','pattern','bind','content','validation',
                          'fresh','alias','whole','storage','frame','other','validation_plus_reuse','headers'):
                best,winner=max((t1-c[which],i) for i,((t0,t1),c) in enumerate(zip(spans,people)))
                assert start<=best<=finish and finish-best<=r[which]
                rows['margin'].append(dict(**k,remove=which,span=(finish-start)/50,lead=lead,retained=(best-start)/50,
                    saving=(finish-best)/50,individual=r[which]/50,new_lead=winner))
            aggregate={f+'_cpu':sum(z[f] for z in people)/50 for f in ('construct','decode','buildBody','route','prepare')}
            aggregate.update({x+'_lead':r[x]/50 for x in ('whole','fresh','alias','bind','other','storage','frame','csr',
                'descriptors','backwards','paired','pattern','roots')})
            rows['wave'].append(dict(**k,lead=lead,start_skew=(spans[lead][0]-start)/50,span=(finish-start)/50,**aggregate))
    assert len(rows['wave'])==8
    for field,items in rows.items():write('localize_'+field,items)
    write('localize_controls',summarize(rows['margin'],['arm','remove'],['span','individual','saving','retained'],median))
    print('Paired classifier windows',len(rows['wave']),'readers',len(rows['threads']))
if __name__=='__main__':run()
