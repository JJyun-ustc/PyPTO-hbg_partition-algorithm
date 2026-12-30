"""Diagnostic figure from archived measurements, no fitted values."""
from pathlib import Path
from statistics import mean
from diagnose_v1 import rows
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib import font_manager
from matplotlib.patches import Patch
from matplotlib.ticker import MultipleLocator
PATH=Path(__file__).resolve().parents[1]/'figures'
PATH.mkdir(exist_ok=True)
fonts={f.name for f in font_manager.fontManager.ttflist}
family=next((s for s in ('Microsoft YaHei','Noto Sans CJK SC','SimHei') if s in fonts),None)
def t(c,en):return c if family else en
plt.rcParams.update({'font.family':family or 'DejaVu Sans','text.color':'#16334b','font.size':11,
'axes.spines.top':False,'axes.spines.right':False,'axes.spines.left':False,'axes.spines.bottom':False,
'axes.unicode_minus':False,'xtick.color':'#536477','ytick.color':'#18334a'})
def fmt(a):
    a.xaxis.grid(True,c='#d9e4ec',lw=.75)
    a.set_axisbelow(True)
    a.tick_params(length=0,pad=8)
    a.axvline(0,color='#a1b5c8',lw=1.0)
v1=rows('period')
fields=['mix','wait_first_cube','mean_work','head_idle','internal_idle','tail_idle','gap_to_next_mix']
y=t(['MIX 跨度','首个 Cube 启动前','每核块内时间','首块前空闲','同核块间空闲','末块后空闲','壳结束至下一 MIX'],
    ['MIX span','Before first Cube','Mean Cube work','First-block skew','Between blocks','Last-block skew','Until next MIX'])
def val(arm,k):return mean(float(r[k]) for r in v1 if r['arm']==arm)
delta=[val('C6',k)-val('C4',k) for k in fields]
assert abs(sum(delta)-(val('C6','period')-val('C4','period')))<1e-5
f,(a,b)=plt.subplots(1,2,figsize=(13.8,6.0),dpi=150)
f.subplots_adjust(left=.143,right=.952,bottom=.219,top=.758,wspace=.54)
f.text(.031,.909,t('V1 的 6T 周期慢在哪里','V1   /   Where 6T loses time'),fontsize=21,fontweight='bold')
f.text(.031,.845,t('每组一次带探针的 40 层调用，39 个相邻 MIX 起点间隔。图中均为周期平均值。','One traced 40-layer call per arm. Means over 39 successive MIX-to-MIX intervals.'),color='#546c80')
a.set_title(t('6T 减 4T 的时间差','6T minus 4T'),loc='left',pad=13,color='#15334c',fontweight='bold',fontsize=13)
fmt(a)
for i,v in enumerate(delta):
    c='#ca6326' if v>=0 else '#138879'
    a.barh(i,v,color=c,height=.56)
    a.text(v+(.25 if v>=0 else -.25),i,f'{v:+.2f}',va='center',ha='left' if v>=0 else 'right',color=c,fontsize=10.4)
a.set_yticks(range(len(y)),y)
a.invert_yaxis()
a.set_xlim(-5.9,12)
a.xaxis.set_major_locator(MultipleLocator(4))
a.set_xlabel(t('相邻 MIX 间隔增量（μs）','Change per interval (us)'),labelpad=9)
bs=[x for x in rows('stage_summary') if x['arm']=='C6']
b.set_title(t('6T 的空闲与数据就绪重叠','6T idle time vs. data readiness'),loc='left',pad=13,color='#15334c',fontweight='bold',fontsize=13)
fmt(b)
cs=['#114b77','#6aaccd','#e1e8ef']
names=t(['已就绪至少 8 μs','已就绪不足 8 μs','缺少已就绪工作'],['Ready ≥8 us','Ready <8 us','No match'])
for i,r in enumerate(bs):
    idle,ready,aged=map(float,[r['idle'],r['ready'],r['ready8']])
    left=0
    for v,c in zip([aged,ready-aged,idle-ready],cs):
        b.barh(i,v,left=left,height=.55,color=c)
        left+=v
    b.text(left+.45,i,f'{idle:.2f}',va='center',ha='left',color='#16334b',fontsize=10)
b.set_yticks(range(4),t(['MIX 后至 Gate/Up','至首个 Down','至首个 Q/K/V','至末个 Cube 完成'],['Until Gate/Up','Until Down','Until Q/K/V','Until last Cube']))
b.invert_yaxis()
b.set_xlim(0,26.4)
b.set_xlabel(t('全核空闲积分 ÷ 24（μs）','Idle core-time divided by 24 (us)'),labelpad=9)
b.legend(handles=[Patch(color=c,label=s) for c,s in zip(cs,names)],bbox_to_anchor=(.5,-.245),loc='upper center',ncol=3,frameon=False,fontsize=9.5,columnspacing=1.15,handlelength=1.3)
f.text(.031,.053,t('右图允许任意空闲核匹配已就绪块。重叠量不能直接换算成可节省时延。','Readiness disregards owner restrictions and pending slots. Overlap does not imply recoverable time.'),color='#586f83',fontsize=9.8)
f.savefig(PATH/'v1-period.png',facecolor='white',bbox_inches='tight',pad_inches=.22)
