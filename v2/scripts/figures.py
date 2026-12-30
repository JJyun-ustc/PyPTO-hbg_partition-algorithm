"""Render comparison panels from the tabular receipts. No smoothing or fitted samples."""
from common import *
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib import font_manager
from matplotlib.patches import Patch
from matplotlib.ticker import MultipleLocator
from matplotlib.lines import Line2D
import numpy as np
FIG=Path(os.environ.get('HBG_FIGURES',BASE/'figures'))
FIG.mkdir(exist_ok=True)
font=next((s for s in ('Microsoft YaHei','Noto Sans CJK SC','SimHei') if s in {f.name for f in font_manager.fontManager.ttflist}),None)
def t(zh,en):return zh if font else en
INK='#112f44'
INK2='#426074'
BLUE='#2f69a2'
TEAL='#007565'
BRICK='#bc492c'
GOLD='#cc8814'
MUTED='#e0eaf0'
plt.rcParams.update({'font.family':font or 'DejaVu Sans','font.size':10.5,'text.color':INK,
    'axes.spines.top':False,'axes.spines.right':False,'axes.spines.left':False,'axes.spines.bottom':False,
    'axes.unicode_minus':False,'xtick.color':INK2,'ytick.color':INK,'axes.labelcolor':INK2,
    'legend.frameon':False,'savefig.facecolor':'white','axes.facecolor':'white'})
def view(a):
    a.set_axisbelow(True)
    a.grid(True,axis='x',color=MUTED,linewidth=.7)
    a.tick_params(length=0,pad=7)
def title(fig,x,y,main,sub):
    fig.text(x,y,main,size=19,weight='bold',va='top')
    fig.text(x,y-.068,sub,size=11,color=INK2,va='top')
def finish(fig,name):
    fig.savefig(FIG/(name+'.png'),dpi=175,facecolor='white')
    plt.close(fig)
def sel(data,**q):
    return [r for r in data if all(r[k]==v for k,v in q.items())]
def one(data,**q):
    r,=sel(data,**q)
    return r

def effect(a,data,y,idx,key):
    vals=[float(r[key]) for r in data]
    m=median(vals)
    col=TEAL if m>0 else BRICK
    a.plot([min(vals),max(vals)],[y,y],color='#bfd0db',lw=1.5,zorder=2)
    a.scatter(vals,[y+u for u in np.linspace(-.185,.185,len(vals))],facecolor='white',edgecolors=col,s=37,lw=1.3,zorder=3)
    a.scatter([m],[y],marker='D',c=col,s=41,edgecolors='white',lw=.7,zorder=4)
    a.text(1.015,y,f'{m:+.3f}%',transform=a.get_yaxis_transform(),va='center',ha='left',color=col,
        weight='bold',size=10)
    if idx==0 and len(vals)==6:a.scatter([.5],[y],marker='|',s=600,c=GOLD,lw=1.8,zorder=2)
def paired():
    data=rows('pairs')
    groups=sorted({x['family'] for x in data if x['family'].startswith('p')})
    assert groups
    show=['C6/D6','F6/D6','D4/D6','C4/D4']
    h=len(groups)*4
    fig=plt.figure(figsize=(13.5,6.6+1.3*(len(groups)-1)))
    title(fig,.046,.96,t('逐轮对照  /  6T 的收益能否复现','Paired effects across releases'),
        t('每个空心点是一轮同卡分配，菱形为配对中位数。向右为节省，向左为回退。','One circle per allocation. Diamond = paired median. Right is faster.'))
    labels=[]
    for col,k in enumerate(['dev_p50_pct','wall_p50_pct']):
        a=fig.add_axes([.16+.433*col,.154,.337,.62])
        view(a)
        a.axvline(0,color=INK2,lw=1.25)
        a.set_title(t('设备时延节省  %','Device savings  %') if col==0 else t('完整 chip.run 节省  %','Full chip.run savings  %'),loc='left',pad=13,fontsize=12.5,weight='bold')
        a.set_ylim(h-.4,-.6)
        vals=[]
        for j,g in enumerate(groups):
            if j:a.axhline(j*4-.5,color='#b4c7d2',lw=1)
            for i,c in enumerate(show):
                left,right=c.split('/')
                if not col:labels.append('D'+g[-1]+'     '+left+' → '+right)
                samples=sel(data,family=g,base=left,candidate=right)
                assert len(samples)==6
                vals.extend(float(x[k]) for x in samples)
                effect(a,samples,j*4+i,i if col==0 else -1,k)
        a.set_xlim(math.floor(min(0,min(vals))-.12),max(1,math.ceil(max(vals)+.15)))
        a.xaxis.set_major_locator(MultipleLocator(1))
        a.set_yticks(range(h),labels if col==0 else ['']*h)
        for y,row in enumerate(a.get_yticklabels()):
            if y%4==0:row.set_weight('bold')
    fig.text(.046,.05,t('行内箭头从参考版本指向候选版本。橙色短线表示 C6 → D6 的 0.5% 设备门槛，另需至少 5 胜及其他条件。','Arrows point to the candidate. Orange mark = 0.5% device threshold vs C6. Win count and other gates also apply.'),size=10,color=INK2)
    finish(fig,'paired')

def diagnosis():
    logs=rows('layers_mean')
    names=sorted({r['tag'] for r in logs if r['tag'].startswith('l1core')})
    def seq(src,prefix):
        return [('D'+(x[-1] if x[-1].isdigit() else '0')+'   '+lab,
                 one(src,tag=x.replace('l1core',prefix),label=lab)) for x in names for lab in ('C4','D4','C6','D6')]
    base=seq(logs,'l1core')
    n=len(base)
    fig=plt.figure(figsize=(13.5,7.5+1.1*(len(names)-2)))
    title(fig,.048,.956,t('按层还原  /  松弛量与局部空闲','Layer accounting and idle decomposition'),
        t('L1 单次诊断，每项平均 39 个稳态层。左右两图的窗口与分母不同。','L1 diagnostic run, 39 steady layers per row. Different windows and denominators.'))
    for col in [0,1]:
        a=fig.add_axes([.13+.46*col,.185,.345,.535])
        view(a)
        a.set_ylim(n-.45,-.55)
        a.set_yticks(range(n),[b[0] for b in base] if col==0 else ['']*n)
        for j in range(4,n,4):a.axhline(j-.5,color='#c0cfda',lw=1)
        for y,row in enumerate(a.get_yticklabels()):
            if y%2:row.set_weight('bold')
        if col==0:
            categories=[('lead',GOLD,t('首核前','Lead')),('win_idle',BLUE,t('窗口内','Window')),
                        ('after',BRICK,t('最后核后','After')),('gap',TEAL,t('换壳','Gap'))]
        else:
            categories=[('win_match',BLUE,t('可匹配','Matchable')),('win_partial',GOLD,t('部分不足','Partial')),
                        ('win_none',INK2,t('无就绪','No ready'))]
        a.set_title(t('Iobs 与 Lobs 之差  µs','Period over lower bound  µs') if col==0 else
                    t('Cube 空闲核时 / 24  µs','Cube idle time / 24  µs'),loc='left',pad=39,weight='bold',size=12.3)
        left=np.zeros(n)
        for field,color,title_ in categories:
            val=np.array([float(r[field]) for _,r in base])
            a.barh(range(n),val,height=.58,left=left,color=color,label=title_,linewidth=0)
            left+=val
        for i,(_,r) in enumerate(base):
            val=float(r['win_idle' if col else 'slack'])
            assert abs(val-left[i])<1e-6
            note=(f"{val:.1f}   {float(r['bubble_pooled']):.2f}%" if col else f'{val:.1f}')
            a.text(val+max(left)*.022,i,note,ha='left',va='center',size=9.6,weight='bold' if i%2 else 'normal')
        a.set_xlim(0,max(left)*(1.18 if col==0 else 1.32))
        a.legend(ncol=len(categories),loc='lower left',bbox_to_anchor=(-.025,1.002),handlelength=.92,
            handletextpad=.4,columnspacing=1.3,borderaxespad=0,fontsize=9.6)
    fig.text(.048,.056,t('右图百分数为窗口气泡率。可匹配只要求前驱核结束，未断言参数绑定、发布与物理槽都已就绪。','Percentages show window idle fractions. Matchability assumes predecessor completion, without binding or issue constraints.'),size=10,color=INK2)
    finish(fig,'gaps')
if __name__=='__main__':
    paired()
    diagnosis()
    print('Rendered paired and gaps')
