"""Paired rows and their reverse permutations. Three different scales, all including zero."""
from common import *
from figures import scene

def ticks(v):
    lo=min([0,*v]);hi=max([0,*v])
    if lo==hi:return [-1,0,1]
    b=10**math.floor(math.log10((hi-lo)/4))
    step=next(h*b for h in (1,2,2.5,5,10)if h*b>=(hi-lo)/4)
    return [j*step for j in range(math.floor(lo/step),math.ceil(hi/step)+1)]
def plot(pairs,details,tag='reversals.svg'):
    panels=[('device','G4',1,'F4 → V6','热设备节省量（µs）'),
            ('device','V',1,'V4 → V6','热设备节省量（µs）'),
            ('total','V',1000,'V4 → V6','105 次累计节省量（ms）')]
    view=matrix(details,['metric','term','tag'])
    keys=lambda a,b:[(r['tag'],r['opposite'])for r in pairs if (r['metric'],r['term'])==(a,b)]
    trials=keys('device','G4')
    assert len(trials)==12 and len(set(sum(trials,())))==24
    line,rect,txt,save=scene(1192,868)
    txt(34,43,'把每个执行次序与它的倒序放在一起',27,'#132d42',700)
    txt(34,77,'每行对应两次分配，每次各自用同一卡求差。方块为左侧所写顺序，短竖线为完全倒序。正值表示候选更快。',16,'#395267')
    txt(34,135,'方阵与行内执行次序',16,'#365570',600)
    for i,(t,u)in enumerate(trials):
        y=192+i*43
        a=view['device','G4',t];b=view['device','G4',u]
        assert a['square']==b['square'] and a['order'].split()==b['order'].split()[::-1]
        line(34,y-21,1158,y-21,'#b8cbd4' if i%2==0 else '#edf0f2')
        txt(36,y+6,str(a['square']),16,'#577288')
        txt(65,y+6,'  '.join(a['order'].split()),16,'#153c59',600)
    for i,(metric,k,scale,title,unit) in enumerate(panels):
        assert keys(metric,k)==trials
        x0=250+i*317;w=266
        txt(x0+w/2,111,title,18,'#173958',700,'middle')
        txt(x0+w/2,136,unit,16,'#395267',400,'middle')
        ys=[(float(view[metric,k,t]['delta'])/scale,float(view[metric,k,u]['delta'])/scale)for t,u in trials]
        ticks0=ticks([v for a in ys for v in a])
        xpos=lambda v:x0+w*(v-ticks0[0])/(ticks0[-1]-ticks0[0])
        for q in ticks0:
            x=xpos(q)
            rect(x-0.8,170,1.6 if q==0 else 1.,516,'#516c83'if q==0 else '#dfe7ec')
            txt(x,161,f'{q:g}',14,'#264763',500,'middle')
        for j,(a,b) in enumerate(ys):
            y=192+j*43;x=xpos(a);z=xpos(b)
            save.polyline(f'{x:.2f},{y-3} {z:.2f},{y+3}','#879aa7',2.2)
            rect(x-5,y-8,10,10,'#1e608d')
            rect(z-1.8,y-3,3.6,13,'#b3460a')
        wins=sum(min(a,b)>0 for a,b in ys)
        flips=sum(a*b<0 for a,b in ys)
        txt(x0+w/2,719,f'两次都赢 {wins}/12    正负相反 {flips}/12',16,'#24445f',600,'middle')
    line(34,744,1158,744,'#b8cbd4')
    rect(35,766,10,10,'#1e608d')
    txt(55,778,'顺序如左列',16,'#264763')
    rect(167,764,3.6,15,'#b3460a')
    txt(180,778,'执行顺序颠倒',16,'#264763')
    txt(322,778,'例如 F4 F6 V6 V4 的倒序为 V4 V6 F6 F4。三列横轴刻度不同，各自标出零点。',16,'#425f78')
    txt(34,810,'V4、V6 分别为 ZFD34 和 ZFD36。前两列使用第 6–105 次设备中位数，末列累加全部 105 次完整调用。',16,'#395267')
    txt(34,841,'同一行的两个点对应两次分配，时间和设备都可能改变。两点距离不能单独归因于顺序。',16,'#395267')
    save(tag)
if __name__=='__main__':plot(read('permutation_reverse'),read('permutation_row'))
