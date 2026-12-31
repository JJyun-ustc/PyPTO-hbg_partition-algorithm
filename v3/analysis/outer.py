"""Cross-over audit of in-window layout logging. Inputs are non-ranking traces only."""
from common import *
import probe
from class_shares import separate
CLOCK='entry seedStart seedStop begin end released'.split()
FIELD='fresh reuse abi push scan direct wake early'.split()
COUNT='graphs full alias lines added arrivals hung immediate eligible queued'.split()
ORDER=[["ZGLO4","ZGLI4","ZGLI6","ZGLO6"],["ZGLI4","ZGLO6","ZGLO4","ZGLI6"],["ZGLO6","ZGLI6","ZGLI4","ZGLO4"],["ZGLI6","ZGLO4","ZGLO6","ZGLI4"],["ZGLW4","ZGLS4","ZGLW6","ZGLS6","ZGLD6"],["ZGLD6","ZGLS6","ZGLW6","ZGLS4","ZGLW4"]]

def read_log(key,content,q,rows):
    width=int(key['arm'][-1]);conf=probe.flags(key['arm'])
    assert conf['DIAG'] in (5,6)
    assert q['chip_swimlane_level']==3
    pp=conf['PREP']
    size=41 if conf['CUT']==5 else 40
    expected=2 if conf['DIAG']==6 else 0
    for kind in ['abi','stride']:
        printed=probe.parse_lines(content,'V3-measure-'+kind)
        assert sorted(t['tid'] for t in printed)==(list(range(width)) if expected else [])
    all_rows=[{} for _ in range(width)]
    for tail,names in [('time',CLOCK+['valid']),('op',FIELD),('n',COUNT)]:
        group=probe.parse_lines(content,'V3-outer-'+tail)
        assert sorted(t['tid'] for t in group)==list(range(width))
        for t in group:
            i=t['tid']
            assert set(t)=={'tid',*names}
            assert all(type(z)==int and z>=0 for z in t.values())
            all_rows[i].update(t)
    post=one(probe.parse_lines(content,'V3-outer-check'))
    assert post['tid']==width-1 and post['committed']==(size if pp in (1,2) else 0)
    assert post['hi']>=post['lo']+post['fifo']+post['print']
    assert min(r['entry'] for r in all_rows)==0
    assert sum(r['graphs'] for r in all_rows)==size
    assert sum(r['full'] for r in all_rows)==width+(2 if size==41 else 0)
    assert sum(r['added'] for r in all_rows)==(size if pp==0 else 0)
    lo=min(r['begin'] for r in all_rows)
    hi=max(r['end'] for r in all_rows)
    last=max(r['released'] for r in all_rows)
    assert post['lo']>=hi and min(r['released'] for r in all_rows)>=post['hi']
    grid=[];columns=['arrival',*FIELD,'unmarked']
    for r in all_rows:
        tid=r['tid']
        n=size+7
        blocks=range(n*tid//width,n*(tid+1)//width)
        assert r['graphs']==sum(6<=i<6+size for i in blocks)
        assert r['lines']==expected and r['valid']==1
        assert r['full']+r['alias']==r['graphs'] and r['hung']+r['immediate']==r['arrivals']
        assert r['queued']<=r['eligible']<=r['hung'] and r['graphs']<=r['arrivals']<=len(blocks)
        assert [r[v] for v in CLOCK]==sorted(r[v] for v in CLOCK)
        r['arrival']=r['begin']-lo
        r['unmarked']=r['end']-r['begin']-sum(r[k] for k in FIELD)
        assert r['unmarked']>=0
        d=[r[v] for v in columns]
        assert sum(d)==r['end']-lo
        grid.append(d)
        rows['readers'].append(dict(**key,tid=tid,**{v:r[v] for v in COUNT},
                    **{v:r[v]/50 for v in CLOCK+columns}))
    total,detail=separate(grid)
    assert total==hi-lo
    span=dict(**key,pre=lo/50,span=total/50,to_classified=hi/50,barrier=(post['lo']-hi)/50,
              ordered=post['fifo']/50,report=post['print']/50,
              chain=(post['hi']-post['lo']-post['fifo']-post['print'])/50,
              release=(last-post['hi'])/50,total=last/50)
    acc=sum(span[k] for k in 'pre span barrier ordered report chain release'.split())
    assert abs(acc-span['total'])<1.e-6
    for field,(portion,mini,maxi,delta) in zip(columns,detail):
        span[field]=float(portion/50)
        span['remove_'+field]=delta/50
        rows['shares'].append(dict(**key,field=field,allocated=float(portion/50),min=mini/50,max=maxi/50,
                                  saving=delta/50,retain=(total-delta)/50))
    span['without_inline']=span['span']-span['remove_abi']
    span['max_inline']=max(r['abi'] for r in all_rows)/50
    span['mean_inline']=mean(r['abi'] for r in all_rows)/50
    rows['span'].append(span)
def contrast(rows):
    by=matrix(rows['span'],['tag','arm'])
    fields=['pre','span','barrier','ordered','report','chain','release','total',
            'without_inline','max_inline','mean_inline',*FIELD,'arrival','unmarked']
    pair=[]
    for c in 'ABCD':
        tag='gl'+c+'p3'
        def data(i):return by[tag,'ZGL'+i]
        rec={}
        for k,a,b in (('lean_6_minus_4','O4','O6'),('logging_6_minus_4','I4','I6'),
                      ('logging_4','O4','I4'),('logging_6','O6','I6')):
            rec[k]={f:data(b)[f]-data(a)[f] for f in fields}
        rec['logging_width_interaction']={f:rec['logging_6'][f]-rec['logging_4'][f] for f in fields}
        for f in fields:
            assert abs(rec['logging_width_interaction'][f]-
                       (rec['logging_6_minus_4'][f]-rec['lean_6_minus_4'][f]))<1.e-6
        for k,v in rec.items():pair.append(dict(tag=tag,contrast=k,**v))
    for c in 'EF':
        tag='gl'+c+'p3'
        for a,b in [('W4','W6'),('S4','S6'),('W4','S4'),('W6','S6'),('W6','D6'),('S6','D6')]:
            p=by[tag,'ZGL'+a];q=by[tag,'ZGL'+b]
            pair.append(dict(tag=tag,contrast=b+'_minus_'+a,**{f:q[f]-p[f] for f in fields}))
    rows['paired']=pair
    rows['deltas']=summarize(pair,['contrast'],fields)
    rows['panels']=summarize(rows['span'],['arm'],fields)
def test():
    # A deterministic parser test, never written to the measurement directory.
    demo=defaultdict(list)
    for pos,arms in enumerate(ORDER):
        for j,a in enumerate(arms):
            c=probe.flags(a)
            cut=c['CUT']==5
            size=40+int(cut);n=size+7;w=int(a[-1]);log=[]
            inline=c['DIAG']==6
            def emit(kind,**kw):
                log.append('[V3-'+kind+'] '+' '.join(f'{k}={v}' for k,v in kw.items()))
            for tid in range(w):
                g=sum(6<=i<6+size for i in range(n*tid//w,n*(tid+1)//w))
                f=1+int(cut and tid in (0,w-1))
                if inline:
                    for label in ('abi','stride'):emit('measure-'+label,tid=tid)
                emit('outer-time',tid=tid,entry=tid,seedStart=7,seedStop=9,begin=12+tid,
                     end=50+tid+int(inline)*w,released=90+tid,valid=1)
                emit('outer-op',tid=tid,**{k:(int(inline)*w if k=='abi' else 2) for k in FIELD})
                emit('outer-n',tid=tid,graphs=g,full=f,alias=g-f,lines=int(inline)*2,
                     added=g if c['PREP']==0 else 0,arrivals=g,hung=g,immediate=0,eligible=0,queued=0)
            emit('outer-check',tid=w-1,lo=64,hi=79,fifo=4,print=1,
                 committed=size if c['PREP'] in (1,2) else 0)
            key=dict(tag='gl'+chr(65+pos)+'p3',arm=a,position=j+1)
            read_log(key,'\n'.join(log),dict(chip_swimlane_level=3),demo)
    assert len(demo['span'])==26 and len(demo['readers'])==132
    contrast(demo)
    t=one(z for z in demo['deltas'] if z['contrast']=='logging_width_interaction')
    assert abs(t['span']-.04)<1.e-8 and abs(t['without_inline'])<1.e-8
    for bad in [log+log,log[:-1],[s.replace('valid=1','valid=0') for s in log]]:
        try:read_log(key,'\n'.join(bad),dict(chip_swimlane_level=3),defaultdict(list))
        except (ValueError,AssertionError):continue
        raise AssertionError('invalid log accepted')
def call_sites():
    home=ROOT/'code/v3'
    def arm(name):return json.loads((home/'arms'/(name+'.json')).read_bytes())
    clean,active=arm('ZGLO'),arm('ZGLI')
    assert clean['overlays']==active['overlays'] and clean['flags']['DIAG']==5
    assert dict(clean['flags'],DIAG=6)==active['flags']
    assert clean['parent']==active['parent']=='ZKA2'
    lines=[]
    for name in ('ZGLI','ZGLO','ZQPH','ZQTP'):
        x=arm(name)
        path=one(p for p in x['overlays'] if p.endswith('/scheduler_cold_path.cpp'))
        q=x['overlays'][path]
        src=(home/'revisions'/q['revision']/path).read_bytes()
        assert sha(src)==q['sha256']
        first=b'LOG_INFO("[V3-measure-abi]'
        second=b'LOG_INFO("[V3-measure-stride]'
        assert src.count(first)==src.count(second)==1
        l=src.index(first);r=src.index(b');',src.index(second))+2
        if name.startswith('ZGL'):
            assert src.rindex(b'#if',0,l)==src.rindex(b'#if V3_DIAG == 6',0,l)
            assert src.rfind(b'#endif',0,l)<src.rindex(b'#if',0,l)
        lines.append(dict(arm=name,path=path,revision=q['revision'],line=src[:l].count(b'\n')+1,
                   nbytes=r-l,sha256=sha(src[l:r]),source=q['sha256']))
    assert len({r['sha256'] for r in lines})==1
    return lines
def run():
    test()
    sites=call_sites()
    if '--selftest' in sys.argv:return
    write('outer_calls',sites)
    rows=defaultdict(list)
    for k,order in zip('ABCDEF',ORDER):
        tag='gl'+k+'p3'
        block=list(ct.records(RAW,tag))
        assert [item[1] for item in block]==order
        for j,(info,a,p) in enumerate(block):
            read_log(dict(tag=tag,arm=a,position=j+1),(p/'events.log').read_text(errors='replace'),tracefile(p),rows)
    assert len(rows['span'])==26 and len(rows['readers'])==132
    contrast(rows)
    for k,v in rows.items():write('outer_'+k,v)
    print('Log crossover, jobs',len(ORDER),'processes',len(rows['span']),'readers',len(rows['readers']))
if __name__=='__main__':run()
