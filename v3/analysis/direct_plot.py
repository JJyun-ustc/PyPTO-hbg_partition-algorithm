"""Paired differences for locked candidates. Draw the small contrasts on a separate, labeled scale."""
from common import *
from figures import scene
from trial_stats import boot_median

INK='#11324b';MUTED='#4b667a';STK='#116a62';CTL='#205895';AXIS='#cbd9e1'
GROUPS=[
    ('与原有基线对比','O4:ZW24 O4:ZW26 O4:ZKO4 O4:ZFD36 F4:ZW24 F4:ZW26 F4:ZKO4 F4:ZFD36 F6:ZW26 F6:ZFD36',
        range(-500,3501,500)),
    ('候选之间对比，横轴放大','ZW24:ZW26 ZFD34:ZFD36 ZKO4:ZFD36 ZFD34:ZKO4',range(-300,301,100))]
def chart():
    cases=groups([r for r in read('trial_diff') if r['batch']=='direct' and r['metric']=='device'],['base','candidate'])
    table=matrix([r for r in read('trial_pair') if r['batch']=='direct' and r['metric']=='device'],['base','candidate'])
    line,rect,txt,save=scene(1210,1044)
    txt(29,42,'与 F4、F6 和原生 4T 同场时，哪些改动经得住复验？',27,INK,700)
    txt(30,78,'十二臂均衡对照  /  热设备中位用时节省量（微秒）  /  正值表示右侧候选更快',17,MUTED)
    rect(32,101,17,14,CTL);txt(60,114,'保持计算核不变',15,INK)
    rect(241,101,17,14,STK);txt(268,114,'包含计算核改动',15,INK)
    rect(483,104,5,7,MUTED);txt(500,114,'单行配对差',15,INK)
    rect(667,106,46,4,MUTED);rect(685,102,10,12,INK);txt(725,114,'配对中位与 95% 经验重采样区间',15,INK)
    y=142
    for title,duos,ticks in GROUPS:
        pairs=[tuple(r.split(':')) for r in duos.split()]
        left=262;right=947
        def scale(x):return left+(x-min(ticks))*(right-left)/(max(ticks)-min(ticks))
        line(30,y,1178,y,AXIS)
        txt(31,y+32,title,16,INK,600)
        txt(1073,y+32,'节省量',16,MUTED,600,'end')
        txt(1172,y+32,'胜次',16,MUTED,600,'end')
        for x in ticks:
            u=scale(x)
            txt(u,y+32,format(x,','),14,MUTED,500,'middle')
            line(u,y+44,u,y+44+len(pairs)*47,'#667b8b' if x==0 else '#deeaef')
        y+=44
        for j,(a,b) in enumerate(pairs):
            r=cases[a,b]
            assert len(r)==len({p['tag']for p in r})==12
            data=[float(p['delta'])for p in r]
            s=table[a,b];lo,hi=boot_median(data);v=median(data);wins=sum(q>0 for q in data)
            assert wins==int(s['wins']) and all(abs(float(s[k])-q)<1e-6 for k,q in
                [('delta',v),('ci_lo',lo),('ci_hi',hi)])
            assert min(ticks)<min(data)<=max(data)<max(ticks)
            color=CTL if b.startswith('ZW2') else STK
            txt(31,y+29,a+' → '+b,17,INK,600)
            if j and pairs[j-1][0]!=a and len(pairs)>5:
                line(30,y,1178,y,'#dfebf0')
            for i,x in enumerate(data):
                rect(scale(x)-1.75,y+3+i%3*3,3.5,5,'#8298a8')
            rect(scale(lo),y+24,max(scale(hi)-scale(lo),1),5,color)
            rect(scale(lo)-1,y+20,2,13,color);rect(scale(hi)-1,y+20,2,13,color)
            rect(scale(v)-5,y+19,10,15,color)
            txt(1073,y+30,format(v,'+,.2f') if v else '0',17,color,650,'end')
            txt(1172,y+30,str(wins)+' / 12',16,INK,550,'end')
            y+=47
        y+=15
    line(30,y,1178,y,AXIS)
    txt(32,y+32,'每个进程先取第 6–105 次中位数。在同次分配内用左侧版本减右侧版本，再跨分配汇总。',16,INK)
    txt(32,y+65,'两组横轴范围不同。灰点上下错开以显示重复。区间按整行重采样，不把连续调用视为独立样本。',15,MUTED)
    assert y+65<1034
    save('direct.svg')
if __name__=='__main__':chart()
