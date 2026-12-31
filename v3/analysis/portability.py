"""Descriptive matched exposure across inputs. No reused rows in a larger nominal sample.
All comparisons use co-resident workers within an allocation. Use the locked primary
and direct designs for m and the cross/transfer squares for the other inputs.
"""
from common import *
from trial_stats import stats
from figures import scene

CORE='F4:ZFD36 F6:ZFD36 ZFD34:ZFD36 F4:ZFD34 F6:F4 C4:ZFD36 C6:ZFD36 D4:ZFD36 D6:ZFD36'
WIDE='F4:ZW24 F4:ZW26 ZW24:ZW26 F4:ZKO4 ZKO4:ZFD36 O4:ZFD36 O4:ZKO4 O4:ZW24 O4:ZW26 ZW24:ZKO4 ZW26:ZFD36'
DESIGNS=[('core',CORE,'final','cross',8),('wide',WIDE,'direct','transfer',6)]
SHAPES=('m','s')
def compress(rows):
    n=len(rows)
    assert n in (65,105)
    assert [int(r['i']) for r in rows]==list(range(1,n+1))
    first=rows[:65];hot=first[5:]
    # Twice the time in ns is an integer even for a median of 60 samples.
    def duration(k):
        x=sorted(int(r[k]) for r in hot)
        assert len(x)==60
        return x[29]+x[30]
    assert sum(int(x['wall'])for x in first)==int(first[-1]['cum'])
    return dict(device=duration('device'),wall=duration('wall'),bind1=2*int(first[0]['bind']),
                wall1=2*int(first[0]['wall']),total=2*int(first[-1]['cum']),
                device_p95=2*quantile([int(r['device'])for r in hot]))
def consistency(d,check):
    # Same first 65 as the full result for s/d/w. The sign depends on pair orientation.
    a,b,k=d['base'],d['candidate'],d['metric']
    z=d['batch']
    if (z,a,b,k) in check:r=check[z,a,b,k];sgn=1
    else:r=check[z,b,a,k];sgn=-1
    assert abs(d['delta']-sgn*float(r['delta']))<1e-6,d
    assert d['wins']==int(r['wins' if sgn==1 else 'loss'])
def compare(calls,refs,checked=True):
    out=defaultdict(list)
    for name,pairs,initial,tail,w in DESIGNS:
        for shape in SHAPES:
            batch=initial if shape=='m' else tail+shape
            if batch not in calls and not checked:continue
            cells=calls[batch]
            n=105 if shape=='m' else 65
            m=(8 if name=='core' else 12) if shape=='m' else w
            assert len(cells)==m*m*n
            assert {r['shape'] for r in cells}=={shape}
            blocks=groups(cells,['tag','arm'])
            assert len(blocks)==m*m and all(len(g)==n for g in blocks.values())
            tags=list(dict.fromkeys(q[0] for q in blocks))
            assert len(tags)==m
            v={k:compress(g)for k,g in blocks.items()}
            for duo in pairs.split():
                a,b=duo.split(':')
                for metric in v[tags[0],a]:
                    stamp=dict(design=name,batch=batch,shape=shape,base=a,candidate=b,metric=metric)
                    xs=[];ys=[];diff=[];pct=[]
                    for t in tags:
                        x=v[t,a][metric];y=v[t,b][metric]
                        assert x>0 and y>0
                        xs.append(x/2000);ys.append(y/2000)
                        diff.append((x-y)/2000);pct.append(100*(x-y)/x)
                        out['rows'].append(dict(**stamp,tag=t,control=xs[-1],test=ys[-1],delta=diff[-1],pct=pct[-1]))
                    row=dict(**stamp,control=median(xs),test=median(ys),pct=median(pct),**stats(diff))
                    if n==65 or metric in ('wall1','bind1'):consistency(row,refs)
                    out['paired'].append(row)
    for (name,a,b,k),rs in groups(out['paired'],['design','base','candidate','metric']).items():
        if not checked and len(rs)!=len(SHAPES):continue
        assert [r['shape']for r in rs]==list(SHAPES)
        worst=min(rs,key=lambda q:q['delta'])
        best=max(rs,key=lambda q:q['delta'])
        out['range'].append(dict(design=name,base=a,candidate=b,metric=k,
            min_shape=worst['shape'],min_delta=worst['delta'],max_shape=best['shape'],max_delta=best['delta'],
            positive=sum(r['delta']>0 for r in rs),majorities=sum(2*r['wins']>r['rows']for r in rs),
            wins_all=sum(r['wins']==r['rows']for r in rs),min_single=min(r['worst']for r in rs)))
    return out

def plot(data,shapes=SHAPES):
    sets=[('八臂同卡对照','F4:ZFD36 F6:ZFD36 F4:ZFD34 ZFD34:ZFD36'),
          ('保持计算核不变','F4:ZW24 F4:ZW26 ZW24:ZW26'),
          ('全栈与官方原生','F4:ZKO4 ZKO4:ZFD36 O4:ZFD36 O4:ZKO4 ZW24:ZKO4 ZW26:ZFD36')]
    matched=matrix([r for r in data if r['metric']=='device'],['base','candidate','shape'])
    line,rect,txt,save=scene(1152,1026)
    txt(34,43,'主输入与短上下文，收益能否复现？',28,'#122e47',700)
    txt(34,76,'每格给出配对设备用时的中位节省量（微秒）和胜次。所有进程仅取第 6–65 次。',17,'#44566b')
    txt(34,125,'对照 → 候选',17,'#244058',600)
    for i,label in enumerate(['m · 3500','s · 2049']):txt(457+i*421,125,label,17,'#244058',600,'middle')
    y=145
    for title,pairs in sets:
        line(34,y,1117,y,'#a4b7c5')
        txt(34,y+26,title,17,'#344f64',600)
        y+=39
        for duo in pairs.split():
            a,b=duo.split(':')
            txt(34,y+29,a+' → '+b,17,'#1a344f',600)
            for i,shape in enumerate(shapes):
                d=matched[a,b,shape]
                v=d['delta']
                positive=v>0
                bg,fg=('#d4efe6','#005640')if positive else ('#fae0d5','#8c3417') if v<0 else ('#f1f4f8','#304253')
                n=d['rows'];w=d['wins']
                if 2*w<=n and 2*d['loss']<=n:bg='#edf1f5'
                x=457+i*421
                rect(x-203,y,406,42,bg)
                txt(x-18,y+28,format(v,'+,.1f') if v else '0',19,fg,600,'end')
                txt(x+107,y+27,f'{w}/{n}',16,'#30485e',400,'end')
            y+=48
        y+=8
    assert y<930
    line(34,y+1,1117,y+1,'#a4b7c5')
    txt(34,y+32,'正值为候选更快，负值为更慢。灰底表示双方均未过半。计数单位为一次同卡分配。',16,'#344f64')
    txt(34,y+61,'上组两列均为八臂。下两组在 m 取十二臂，s 取六臂。仅使用完整方阵。',16,'#344f64')
    txt(34,y+90,'长度和种子同时变化。d 只完成一个次序，w 未启动长测，两者均未纳入此图。',15,'#536b7e')
    save('transfer.svg')
def calculate(checked=True):
    active={b for name,pairs,i,end,w in DESIGNS for b in [i]+[end+k for k in SHAPES[1:]]}
    calls={k[0]:v for k,v in groups(read('trial_calls_ns'),['batch']).items() if k[0] in active}
    refs=matrix(read('trial_pair'),['batch','base','candidate','metric'])
    d=compare(calls,refs,checked)
    for k,v in d.items():
        if v:write('transfer65_'+k,v)
    if checked:plot(d['paired'])
    return d
if __name__=='__main__':print({k:len(v) for k,v in calculate().items()})
