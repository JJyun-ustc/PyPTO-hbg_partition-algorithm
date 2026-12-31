"""Draw sorted within-layer starts and ends, without assigning ranks to logical blocks."""
from common import *
from design_costs import slots
from figures import scene
PEN='#172f49'
MID='#546b82'
TEAL='#007c79'
ORANGE='#b34419'
SLATE='#577bb2'
def ranks(tag,a):
    q=tracefile(one((RAW/tag).glob('*_'+a)))
    assert q['chip_swimlane_level']==1
    d=defaultdict(list);origin={}
    for c,g,t,j,b,e in slots(q):
        if t in (4,7,8):origin[g]=max(e,origin.get(g,0))
        if t==9:d[g].append((b,e))
    assert len(d)==40 and all(len(v)==72 for v in d.values())
    parent=range(7,46)
    series=[]
    for col in [0,1]:
        samples=[[x[col]-origin[g] for x in sorted(d[g],key=lambda z:z[col])] for g in parent]
        values=[median(row[i] for row in samples)/50 for i in range(72)]
        assert min(values)>0
        series.append(values)
    return series

def mix():
    line,rect,txt,save=scene(1160,528)
    txt(34,43,'同一组 MIX 的 72 个槽怎样开工、完工',26,PEN,700)
    txt(34,74,'以本层 Q、K、V 最晚完工为零点。每层各自排序，再取 39 层同一名次的中位数。',16,MID)
    for i,(name,c) in enumerate([('F4',TEAL),('ZFX4',ORANGE)]):
        y=38+i*27
        line(993,y-4,1028,y-4,c,'style="stroke-width:3"')
        txt(1041,y,name,16,c,650)
    data={a:ranks('fxp1',a) for a in ('F4','ZFX4')}
    for col,(left,label,low,top,step) in enumerate([(94,'开工时间',0,20,5),(665,'完工时间',240,310,10)]):
        x=lambda i:left+426*(i-1)/71
        y=lambda v:407-253*(v-low)/(top-low)
        txt(left,121,label+' / µs',18,PEN,700)
        for k in range(low,top+1,step):
            line(left,y(k),x(72),y(k))
            txt(left-14,y(k)+5,str(k),14,MID,anchor='end')
        for j in [1,12,24,36,48,60,72]:
            txt(x(j),431,str(j),13,MID,anchor='middle')
        if col:
            line(x(48.5),y(low),x(48.5),y(top),'#6a7785','stroke-dasharray="4 5"')
            txt(x(48.5)-10,y(302),'第 48 与 49 名之间',14,MID,550,'end')
        for a,c in [('F4',TEAL),('ZFX4',ORANGE)]:
            series=data[a][col]
            assert min(series)>=low and max(series)<=top,series
            for j,(u,v) in enumerate(zip(series,series[1:]),1):
                line(round(x(j),2),round(y(u),2),round(x(j+1),2),round(y(v),2),c,
                     'style="stroke-width:3.1;stroke-linecap:round"')
        txt(left+213,459,'从早到晚的名次',14,MID,anchor='middle')
    txt(34,503,'来源为 fxp1 的 L1 泳道。左右图分别排位，横坐标不能识别同一个物理核。',15,MID)
    save('mix_control.svg')
if __name__=='__main__':mix()
