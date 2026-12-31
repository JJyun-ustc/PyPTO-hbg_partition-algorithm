"""Host-only time audit of the frozen lazy-entry x prelinked-definition design."""
from common import *
from trial_stats import williams
import bind_detail
from fractions import Fraction
from itertools import product
NAMES=['ZHB','ZHCL','ZHCA','ZHCS']
PARENTS=['ZB','ZCL','ZCA','ZCLA']
LABELS=['base','lazy','seed','both']
STEPS=dict(entries=['orchestrator'],callback=['record'],join=['record_join'],
    definition='definitions staging frame publish rebase_graph'.split(),
    arenas=['static_arena','leases'],image='run_staging image_copy image_compact'.split())
strict=[k for v in STEPS.values() for k in v]
assert len(strict)==len(set(strict)) and set(strict)<=set(bind_detail.sequence)
STEPS['other']=[s for s in bind_detail.sequence if s not in strict]
FIELDS='wall cpu faults vol preempt bytes'.split()
def layout():
    left=williams([n+'4' for n in NAMES])
    right=williams([n+'6' for n in NAMES])
    rows=[]
    for i in range(4):
        a,b=left[i],right[(i+2)%4]
        rows.append(a+b if not i%2 else b+a)
    src=(ROOT/'review/iterations/host_bind.md').read_text(encoding='utf8')
    assert re.findall(r'^\| cold[A-D] \| (.+?) \|$',src,re.M)==[' '.join(x) for x in rows]
    return {'cold'+ch:r for ch,r in zip('ABCD',rows)}
def source(require_images):
    images=matrix(read('build_images'),['arm']) if require_images else {}
    kernel=matrix(read('build_incore'),['arm','id']) if require_images else {}
    common=set();overlays=set()
    def get(label):
        return json.loads((ROOT/'code/v3/arms'/(label+'.json')).read_bytes())
    for i,(p,a) in enumerate(zip(PARENTS,NAMES)):
        x=get(p);y=get(a)
        assert y['flags']['PASS']==4*i and x['flags']['CACHE']==1
        assert y['parent']==p and y['flags']==dict(x['flags'],DIAG=3)
        f=one(k for k in set(x['overlays'])|set(y['overlays']) if x['overlays'].get(k)!=y['overlays'].get(k))
        assert f=='src/a2a3/runtime/host_build_graph/host/runtime_maker.cpp'
        overlays.add(y['overlays'][f]['sha256'])
        if require_images:
            assert images[a,]['host']!=images[p,]['host']
            for field in ['pin','units','flags_diff','ids']:
                assert images[a,][field]==images[p,][field]
            for j in map(str,range(37)):
                for name in ('binary','sig','directions','n'):
                    assert kernel[a,j][name]==kernel[p,j][name]
                common.add((j,kernel[a,j]['binary']))
    assert len(overlays)==1
    if require_images:assert len(common)==37

def metrics(bind,steps,cache):
    phase=matrix(steps,['stage'])
    assert len(phase)==31
    def val(stage,name):return Fraction(phase[stage,][name])
    gross=Fraction(bind['bind_us']);pre=Fraction(bind['before_print_us'])
    assert gross==pre+Fraction(bind['rest_us'])
    sums={}
    for col in FIELDS:
        suffix='' if col=='wall' else '_'+col
        for k,ids in STEPS.items():
            sums[k+suffix]=sum(val(z,col) for z in ids)
        sums['all'+suffix]=sum(sums[k+suffix] for k in STEPS)
    assert pre==sums['all'] and sums['all_cpu']==Fraction(bind['cpu_us'])
    for col,other in [('faults','faults'),('vol','voluntary'),('preempt','preempt')]:
        assert sums['all_'+col]==int(bind[other])
    assert Fraction(cache['bind'])==gross and int(cache['phases'])==1
    cache_inner=Fraction(sum(int(cache[k]) for k in ('wait_ns','lookup_ns','copy_ns')),1000)
    recorded=sums['callback']+sums['join']
    assert recorded>=cache_inner
    sums.update(measured=gross,unmeasured=gross-pre,recorded=recorded,
        check=cache_inner,record_other=recorded-cache_inner,
        floor=pre-sums['entries']-recorded,
        wall_minus_cpu=pre-sums['all_cpu'])
    return sums
def mix(a,b,c,d):
    return dict(lazy=a-b,seed=a-c,lazy_given_seed=c-d,seed_given_lazy=b-d,both=a-d,
                interaction=b+c-a-d)
def reduce_arm(samples):
    n=len(samples)
    assert n in (1,5)
    return {k:sum(v[k] for v in samples)/n for k in samples[0]}
def pretty(values):
    return {k:round(float(v),6) for k,v in values.items()}
def verify(v):
    assert v['all']==sum(v[n] for n in STEPS)
    assert v['measured']==v['all']+v['unmeasured']
    assert v['floor']==v['all']-v['entries']-v['recorded']
    assert v['recorded']==v['check']+v['record_other']==v['join']+v['callback']

def evaluate(table,configuration):
    results=defaultdict(list)
    for (tag,width,temp),data in table.items():
        assert set(data)==set(NAMES)
        key=dict(tag=tag,width=width,temperature=temp)
        for a in NAMES:
            verify(data[a])
            results['arm'].append(dict(**key,arm=a+width,**pretty(data[a])))
        effects=defaultdict(dict)
        for field in data[NAMES[0]]:
            for name,v in mix(*(data[n][field] for n in NAMES)).items():effects[name][field]=v
        for name,v in effects.items():
            verify(v)
            results['effect'].append(dict(**key,contrast=name,**pretty(v)))
    for name,group in [('effect','contrast'),('arm','arm')]:
        for key,items in groups(results[name],['width','temperature',group]).items():
            assert len(items)==configuration
            cols=[k for k in items[0] if k not in ('tag','width','temperature',group)]
            for f in cols:
                values=[v[f] for v in items]
                results[name+'_summary'].append(dict(width=key[0],temperature=key[1],label=key[2],field=f,
                    n=len(items),mid=median(values),avg=mean(values),lo=min(values),hi=max(values),
                    positive=sum(v>0 for v in values)))
    return results

def load_table(historical=False):
    plan=layout()
    source(not historical)
    select=['cdA','cdB'] if historical else list(plan)
    def source_rows(name):
        return [v for v in read(name) if v['tag'] in select and (not historical or v['arm'][:-1]=='ZHB')]
    keys=['tag','arm','step']
    bind=matrix(source_rows('host_time_bind'),keys)
    stages=groups(source_rows('host_time_phase'),keys)
    cache=matrix(source_rows('cache_inv'),keys)
    assert set(bind)==set(cache)==set(stages)
    objs=defaultdict(dict)
    for tag in select:
        if not historical:
            items=list(ct.records(RAW,tag))
            assert len(items)==8 and [a for _,a,_ in items]==plan[tag]
            assert all(info['n']==6 and info['mode']=='audit' for info,_,_ in items)
        for width,temp in product('46',['cold','hot']):
            for a in (['ZHB'] if historical else NAMES):
                arm=a+width;rs=[]
                for step in (range(1,2) if temp=='cold' else range(2,7)):
                    t=tag,arm,str(step)
                    assert bind[t]['phase']==temp
                    coldmiss=int(step==1 and a in NAMES[:2])
                    assert [int(cache[t][k]) for k in ('hit','miss','save','reject')]==[1-coldmiss,coldmiss,coldmiss,0]
                    rs.append(metrics(bind[t],stages[t],cache[t]))
                objs[tag,width,temp][a]=reduce_arm(rs)
                verify(objs[tag,width,temp][a])
    assert len(bind)==(24 if historical else 192)
    return objs

def run():
    assert mix(11,9,7,4)['interaction']==1
    if '--selftest' in sys.argv:
        layout()
        source(False)
        if '--history' in sys.argv:
            table=load_table(True)
            for record in table.values():
                for a in NAMES[1:]:record[a]=record['ZHB']
            out=evaluate(table,2)
            assert all(v['measured']==0 for v in out['effect'])
        print('Host initialization diagnostics and contrasts checked')
        return
    out=evaluate(load_table(),4)
    for k,rows in out.items():write('cold_cross_'+k,rows)
    print('Host clock four-cell replay, 32 processes, 192 bindings, 5952 samples')

if __name__=='__main__':run()
