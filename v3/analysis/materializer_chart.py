"""Measured positive-work intervals in two unranked observations of W2 plus K1."""
from common import *
import probe,stages,phase_parallelism as phase
from figures import scene,FIG
from xml.etree import ElementTree
SCALE=50
STEP=50*SCALE
BINS=140
LABELS=['S0','S1','S2','P','M0','M1']
COLOR={'S':'#265684','M':'#007a68','P':'#ad5718'}
INK='#152e47';MID='#496179';DIM='#e6edf3'
RUN='mgAp3'
def shade(h,v):
    assert 0<=v<=STEP
    if v==0:return '#edf2f5'
    k=3*STEP+7*v
    return '#' + ''.join(f'{(z*k+249*(10*STEP-k))//(10*STEP):02x}' for z in bytes.fromhex(h[1:]))

def analyze(label):
    a=one((RAW/RUN).glob('[0-9]*_'+label))
    q=tracefile(a)
    f=probe.flags(label)
    assert f['DIAG']==7 and f['PREP'] in (3,5)
    starts={};fin={}
    for s in q['scheduler_records']['streams']:
        if s['scheduler_id'] in (3,4):
            for r in s['records']:
                g=r['task_id'];b=r['start_cycles']
                assert r['kind']==phase.BUILD
                starts[g]=min(starts.get(g,b),b)
    for v in stages.decode(q,f).values():
        fin[v.g]=max(v.finished,fin.get(v.g,v.finished))
    assert len(starts)==41 and starts.keys()==fin.keys()
    first=min(starts.values())
    lanes={tag:[0]*BINS for tag in LABELS}
    end=first
    for s in q['scheduler_records']['streams']:
        tag=['S0','S1','S2','M0','M1','P'][s['scheduler_id']]
        for r in s['records']:
            if r['kind'] not in phase.ISSUE|{phase.BUILD,phase.POLL} or not r['tasks_processed']:continue
            b=r['start_cycles']-first;e=r['end_cycles']-first
            if tag.startswith('M'):
                assert 0<=b<=e<=BINS*STEP
                end=max(end,e+first)
            for j in range(max(0,b//STEP),min(BINS,(e+STEP-1)//STEP)):
                length=min(e,(j+1)*STEP)-max(b,j*STEP)
                lanes[tag][j]+=length
                assert length>=0 and lanes[tag][j]<=STEP
    events=Counter()
    for g in starts:
        assert starts[g]<fin[g]
        events[starts[g]-first]+=1
        events[fin[g]-first]-=1
    points=[];live=0
    for t,y in sorted(events.items()):
        live+=y
        assert 0<=live<=41
        points.append((t,live))
    assert live==0 and max(events)<=35000*SCALE
    def receipt(table):
        return one(v for v in read(table) if v['tag']==RUN and v['arm']==label)
    peak=max(y for t,y in points)
    z=receipt('materializer_span')
    assert peak==int(receipt('prefetch_summary')['unthrottled'])
    busy=sum(sum(lanes[t]) for t in ('M0','M1'))
    assert busy/SCALE==float(z['busy']) and (end-first)/SCALE==float(z['span'])
    return lanes,points,peak,(end-first)/(1000*SCALE)

def chart():
    line,rect,txt,save=scene(1120,825)
    txt(35,43,'双线程更早结束准备，也让更多图提前在途',26,INK,700)
    txt(35,74,'910C   /   W2 + K1   /   6T   /   L3 正序诊断。各自从第一次准备开始，使用同一调用内的 AI CPU 时钟。',15,MID)
    txt(35,113,'前 7 ms 的有效工作',19,INK,700)
    txt(305,113,'每格 50 µs，颜色深浅表示有任务的记录覆盖比例。',15,MID)
    for j,(tag,caption) in enumerate([('S','派发与回收'),('P','解析'),('M','图准备')]):
        pos=[702,846,958][j]
        rect(pos,100,15,15,COLOR[tag]);txt(pos+22,113,caption,14)
    x0=137
    def x(t):return x0+t*132
    def px(t):return x0+t*26.4
    def py(h):return 740-4.55*h
    for j in range(8):
        line(x(j),147,x(j),479,DIM)
        txt(x(j),144,str(j)+' ms',13,MID,anchor='middle')
    txt(35,530,'已经开始准备、尚未收到本图末次 FIN 的图数',19,INK,700)
    for i in range(0,36,5):
        line(px(i),558,px(i),742,DIM)
        txt(px(i),766,str(i)+' ms',13,MID,anchor='middle')
    for i in range(0,41,10):
        line(px(0),py(i),px(35),py(i),DIM)
        txt(121,py(i)+4,str(i),13,MID,anchor='end')
    for panel,m in enumerate([1,2]):
        a='ZMG'+str(m)+'6'; data,steps,peak,t=analyze(a)
        top=156+panel*172
        txt(30,top+48,'单 M' if m==1 else '双 M',16,INK,700)
        txt(30,top+72,'%.3f ms'%t,13,MID)
        for i,name in enumerate(LABELS):
            y=top+25*i
            txt(121,y+14,name,14,INK,500,'end')
            for j,v in enumerate(data[name]):
                rect(x(j/20)+.2,y,6.15,18,shade(COLOR[name[0]],v))
            if name=='M1' and m==1:txt(x0+12,y+14,'未启用',13,MID,500)
        line(x(t),top+95,x(t),top+149,INK,'stroke-dasharray="3 3"')
        c=('#28578c','#bf4d1c')[panel]
        left=731+166*panel
        line(left,525,left+28,525,c,'style="stroke-width:3"')
        txt(left+36,530,('单 M' if m==1 else '双 M')+' 峰值 '+str(peak),14,c,600)
        tick,prev=0,0
        for stamp,now in steps:
            a,b=px(tick/50000),px(stamp/50000)
            draw='style="stroke-width:2.2"'
            line(a,py(prev),b,py(prev),c,draw)
            line(b,py(prev),b,py(now),c,draw)
            tick,prev=stamp,now
    txt(35,805,'选用相同的原绑定路径与首片 12、后续 32 策略。图数表示活动区间，不能直接换算为实际显存占用或计算加速。',14,MID)
    save('materializer_window.svg')
    ElementTree.parse(FIG/'materializer_window.svg')
    print('Measured AI CPU heatmaps and in-flight traces')
if __name__=='__main__':chart()
