"""Plot allocation-level distributions without pooling hot calls."""
from pathlib import Path
from statistics import median
import sys
import matplotlib
matplotlib.use('Agg')
from matplotlib import pyplot as plt, font_manager
from matplotlib.ticker import MultipleLocator
from summary import read

INK='#17394a'
SUB='#4e6874'
BASE='#385574'
TEAL='#08796d'
OCHRE='#ae481e'
GREY='#d8e5e5'
FONT=next((f for f in ('Microsoft YaHei','Noto Sans CJK SC','SimHei')
           if f in {x.name for x in font_manager.fontManager.ttflist}),None)
plt.rcParams.update({'font.family':FONT or 'DejaVu Sans','font.size':10.2,'text.color':INK,
                     'axes.edgecolor':GREY,'axes.unicode_minus':False,'xtick.color':SUB,
                     'ytick.color':INK,'axes.spines.left':False,'axes.spines.top':False,
                     'axes.spines.right':False,'xtick.major.size':0,'ytick.major.size':0})


def t(zh,en):
    return zh if FONT else en


def plot(src,out,fam,arms,metric,name):
    procs=[r for r in read(src/'processes.csv') if r['family']==fam]
    pairs=[r for r in read(src/'pairs.csv') if r['family']==fam]
    controls=fam=='main'
    label='O4' if controls else 'U4'
    amounts={arm:[float(r[metric]) for r in procs if r['arm']==arm] for arm in arms}
    assert all(len(v)==8 for v in amounts.values())
    gain={a:[float(r[metric+'_pct']) for r in pairs if r['base']==label and r['candidate']==a] for a in arms}
    fig=plt.figure(figsize=(12.5,6.35),facecolor='white')
    ax=fig.add_axes([.177,.157,.31,.62])
    bx=fig.add_axes([.599,.157,.293,.62])
    title=t('官方 4T 与 V2 的设备稳态时延','Steady device time against native 4T') if controls else t(
        '官方物化改造前后的完整调用时延','Total chip.run time across upstream versions')
    fig.text(.027,.923,title,fontsize=18,fontweight='bold')
    fig.text(.97,.925,'910C    /    QWEN3-14B    /    B16    /    SEQ 3500',ha='right',fontsize=10,color=SUB)
    fig.text(.029,.867,t('8 次分配，每进程 5 次预热、100 次热调用。每组按进程 P50 比较。','8 allocations, 5 warm-ups and 100 hot calls per process. Paired by allocation.'),fontsize=10.6,color=SUB)
    for sp,subtitle in [(ax,t('进程 P50（ms）','Process P50 (ms)')),(bx,t('相对 '+label+' 的配对节省（%）','Paired savings vs '+label+' (%)'))]:
        sp.set_title(subtitle,loc='left',fontweight='bold',fontsize=11,pad=12,color=INK)
        sp.set_ylim(len(arms)-.48,-.52)
        sp.set_yticks([])
        sp.grid(True,axis='x',color=GREY,lw=.65,zorder=0)
        sp.tick_params(axis='x',pad=9)
        for j in (1,3,5,7):
            sp.axhspan(j-.45,j+.45,color='#f3f8f8',zorder=-2)
    ax.xaxis.set_major_locator(MultipleLocator(.5))
    bx.xaxis.set_major_locator(MultipleLocator(1))
    lo=min(min(v) for v in amounts.values())
    hi=max(max(v) for v in amounts.values())
    ax.set_xlim(lo-.22,hi+.22)
    lo=min([0]+[min(v) for v in gain.values() if v])
    hi=max([0]+[max(v) for v in gain.values() if v])
    bx.set_xlim(lo-.38,hi+.38)
    bx.axvline(0,color=SUB,lw=.9)
    ax.axvline(median(amounts[label]),color=BASE,ls=(0,(4,3)),lw=1)
    for i,(a,desc) in enumerate(arms.items()):
        color=TEAL if a.startswith('D') else (OCHRE if a.startswith('F') else BASE)
        values=amounts[a]
        m=median(values)
        ax.text(-.477,i,a,va='center',transform=ax.get_yaxis_transform(),fontsize=11.2,fontweight='bold',color=color)
        ax.text(-.347,i,desc,va='center',transform=ax.get_yaxis_transform(),fontsize=10)
        ax.plot([min(values),max(values)],[i,i],color=color,lw=1.5,alpha=.75)
        ax.scatter(values,[i]*8,s=19,edgecolor=color,facecolor='white',zorder=4)
        ax.scatter([m],[i],s=55,marker='D',color=color,zorder=6)
        ax.text(1.035,i,f'{m:.3f}',transform=ax.get_yaxis_transform(),va='center',fontsize=10.4,color=color,fontweight='bold')
        if a==label:
            bx.text(0,i,t('  基准','  Reference'),color=SUB,va='center')
            continue
        values=gain[a]
        assert len(values)==8
        mid=median(values)
        bx.scatter(values,[i+j for j in [-.13,.03,.19,-.045,-.18,.12,.01,-.11]],
                   edgecolor=color,facecolor='white',s=24,zorder=4)
        bx.scatter([mid],[i],marker='D',color=color,s=50,zorder=6)
        bx.text(1.04,i,f'{mid:+.2f}%',va='center',transform=bx.get_yaxis_transform(),
                color=color,fontweight='bold',fontsize=10.4)
    fig.text(.028,.038,t('空心点为单次分配，菱形为中位数。节省先在同一次分配内计算，正值代表更快。','Hollow circles show allocations. Diamonds show medians. Positive savings mean lower latency.'),color=SUB,fontsize=10)
    out.mkdir(exist_ok=True,parents=True)
    fig.savefig(out/name,dpi=168)
    plt.close(fig)


def main(src,out,partial=False):
    plot(src,out,'main',dict(O4=t('官方同源','Native'),V4=t('扩容版','Extended'),C4='V1 C',C6='V1 C',
        F4=t('强基线','Prior best'),F6=t('强基线','Prior best'),D4='V2 D2',D6='V2 D2'),'device_p50','official.png')
    if not partial:
        plot(src,out,'upstream',dict(U4=t('物化前','Before'),R4=t('物化后','After'),R5=t('物化后','After'),
            L5=t('12 月主干','Dec main'),O4=t('官方同源','Native'),F4=t('强基线','Prior best'),D4='V2 D2',D6='V2 D2'),
            'wall_p50','versions.png')


if __name__=='__main__':main(Path(sys.argv[1]),Path(sys.argv[2]))
