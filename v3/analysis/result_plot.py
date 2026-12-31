"""Render all paired rows and unreduced cumulative prefixes, with no third-party plotting library."""
from common import *
from figures import scene
from series import ORDER
from xml.etree import ElementTree
import figures
INK='#142e48';MID='#4a6478';BLUE='#225e9e';TEAL='#007b73';RUST='#b24821';PALE='#eef3f7'
def num(v):return f'{v:+.2f}' if v else '0'
def color(v):return TEAL if v>0 else RUST if v<0 else MID
def graph(arms,base_list,ref,preview=False):
    x4,x6=arms
    a=matrix(read('trial_pair'),['batch','base','candidate','metric'])
    dif=groups(read('trial_diff'),['batch','base','candidate','metric'])
    height=176+68*len(base_list)+138
    line,rect,txt,save=scene(1256,height)
    txt(32,42,'同卡逐行对照     /     主输入 m',25,INK,700)
    txt(33,77,f'对照设备时间减 {x6} 的时间，单位 µs。每格是一次独立分配内的配对差，正值表示 6T 方案更快。',16,MID)
    line(32,98,1221,98,INK)
    txt(34,130,'对照臂',15,MID,600)
    txt(1174,130,'胜次',15,MID,600,'middle')
    txt(1033,130,'配对中位',15,MID,600,'middle')
    for j in range(8):txt(210+j*100,130,f'行 {j+1}',15,MID,600,'middle')
    for i,base in enumerate(base_list):
        k=ref,base,x6,'device'
        rs=dif[k];s=a[k]
        assert len(rs)==8 or preview
        y=151+i*68
        if base==x4:rect(26,y,1196,54,PALE)
        txt(35,y+34,base,18,INK,650)
        for j,r in enumerate(rs):
            v=float(r['delta']);u=164+100*j
            rect(u,y+6,92,42,'#e0f3ef' if v>0 else '#fbeadf' if v<0 else PALE)
            txt(u+46,y+32,f'{v:+.1f}',16,color(v),620,'middle')
        delta=float(s['delta'])
        assert abs(median(float(r['delta']) for r in rs)-delta)<1e-6
        txt(1033,y+34,num(delta),19,color(delta),700,'middle')
        txt(1174,y+34,s['wins']+' / '+str(len(rs)),18,INK,620,'middle')
    y=height-132
    line(32,y,1221,y,INK)
    txt(33,y+34,'三项预先指定的设备比较',17,INK,650)
    if not preview:
        for j,base in enumerate(['F4','F6',x4]):
            s=a[ref,base,x6,'device']
            u=34+390*j
            txt(u,y+69,base,16,INK,650)
            txt(u+119,y+69,'Holm p = '+f"{float(s['holm']):.5f}",16,MID)
    txt(33,y+106,'各臂取第 6–105 次的设备中位时间。逐行先作差，行间再取中位。颜色表示方向，不表示显著性。',15,MID)
    save('paired.svg')
def curve(arms,ref,preview=False):
    x4,x6=arms
    series=groups(read('trial_prefix'),['batch','base','candidate','tag'])
    curves=groups(read('trial_curve'),['batch','base','candidate'])
    line,rect,txt,save=scene(1256,667)
    txt(31,42,'逐次累计     /     首次调用也在内',25,INK,700)
    txt(32,75,'完整调用累计差，单位 ms。每条浅线为一行，深线为逐点配对中位。正值代表 '+x6+' 累计用时更少。',16,MID)
    for panel,base in enumerate(['F4','F6',x4]):
        k=ref,base,x6
        med=[float(r['delta'])/1000 for r in curves[k]]
        raw=[[float(t['delta'])/1000 for t in items] for key,items in series.items() if key[:3]==k]
        count=len(med)
        if not preview:assert count==105 and len(raw)==8
        assert all(abs(median(r[i] for r in raw)-m)<1e-6 for i,m in enumerate(med))
        vals=[v for r in raw for v in r]+[0]
        def up(value):
            if value<=0:return 0
            power=10**max(-1,math.floor(math.log10(value))-1)
            return math.ceil(value/power)*power
        high=up(max(vals));low=-up(-min(vals))
        if high==low:high=1
        dy=(high-low)*0.05
        u=32+409*panel
        left=u+52;right=u+364
        x=lambda i:left+(right-left)*i/(count-1)
        y=lambda v:440-260*(v-low+dy)/(high-low+2*dy)
        txt(u,131,'与 '+base+' 比较',19,INK,660)
        txt(u,155,'独立纵轴',13,MID)
        for v in sorted(set((high,low,0))):
            if v and abs(y(v)-y(0))<19:continue
            line(left,y(v),right,y(v),'#8298ab' if v==0 else '#e1e8ec')
            txt(left-8,y(v)+5,f'{v:g}',13,MID,500,'end')
        for i in (0,count//2,count-1):
            line(x(i),175,x(i),446,'#eef2f6')
            txt(x(i),466,str(i+1),14,MID,500,'middle')
        for seq,c,th in [(r,'#b9cddd',1.25) for r in raw]+[(med,BLUE,3.1)]:
            points=' '.join(f'{x(i):.2f},{y(z):.2f}' for i,z in enumerate(seq))
            save.polyline(points,c,th)
        line(u,489,u+369,489,INK)
        for j,i in enumerate((0,count-1)):
            txt(u,523+j*35,'第 '+str(i+1)+' 次',16,MID,500)
            txt(u+161,523+j*35,num(med[i])+' ms',17,color(med[i]),650,'middle')
            wins=sum(r[i]>0 for r in raw)
            txt(u+366,523+j*35,f'{wins} / {len(raw)} 胜',16,INK,550,'end')
    txt(32,617,'每一条线均由本行原始调用顺序的前缀和相减得到。绑定、设备启动和返回均在统计内。',16,MID)
    txt(32,643,'三图纵轴尺度不同，保留全部长尾。CPU 预编译、加载 callable 与输入上传时间另列。',15,MID)
    save('cumulative.svg')
def main(preview):
    if preview:
        figures.FIG=ROOT/'tmp/preview_forms'
        arms=['ZB4','ZB6'];labels=['ZB4','F4','F6'];ref='bb'
    else:
        spec=one(q for q in json.loads(ORDER.read_bytes()) if q['kind']=='formal')
        arms=spec['arms'][:2]
        labels=[arms[0],'F4','F6','C4','C6','D4','D6']
        ref=spec['id']
    graph(arms,labels,ref,preview)
    curve(arms,ref,preview)
    for f in ['paired.svg','cumulative.svg']:
        document=ElementTree.parse(figures.FIG/f)
        root=document.getroot()
        assert root.tag.endswith('svg') and len(root)>24
if __name__=='__main__':main('--preview' in sys.argv)
