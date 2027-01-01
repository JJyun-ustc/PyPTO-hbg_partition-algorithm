"""Deterministic figures from paired receipts only. Zero external graphic dependencies."""
import argparse
import math

from evidence import ROOT, SHAPES, csvin, insist
from ink import Sheet, INK, MUTED, TEAL, TEAL_L, ORANGE, ORANGE_L, BLUE, GRID, GRAY, WHITE
from phase_axes import axes, AXES

FAMILIES=[
    ("qwen","W1","Qwen3-14B","qwen"),
    ("stack","W2A","Attention stack","stack"),
    ("local","W2B","Local experts","local"),
    ("attention","W3","PagedAttention","attention_graph"),
    ("bgemm","W4","BGEMM","bgemm_graph")]


def shade(ratio):
    return TEAL if ratio>=1.005 else ORANGE if ratio<=.995 else MUTED


def number(x):
    return f"{float(x):,.2f}"


def pct(ratio):
    value=100*(ratio-1)
    return "0.00%" if abs(value)<.005 else f"{value:+.2f}%"


def ticks(low,high,target=5):
    """Rounded linear axis in percentage points. Always include zero."""
    low,high=min(-.25,low),max(.25,high)
    base=10**math.floor(math.log10((high-low)/target))
    step=next(base*x for x in (1,2,2.5,5,10,20) if base*x>=(high-low)/target)
    return [i*step for i in range(math.floor(low/step),math.ceil(high/step)+1)]


def pp_ticks(ratios,target=5):
    return ticks(100*(min(ratios)-1),100*(max(ratios)-1),target)


def linear(a,b,c,d):
    insist(b>a and c!=d,"degenerate axis")
    return lambda x:c+(x-a)*(d-c)/(b-a)


def median(rows):
    return [r for r in rows if r["metric"]=="wall_median_ns"]


def interval(row,prefix=""):
    value,lo,hi=(float(row[prefix+k]) for k in ("ratio","lo","hi"))
    insist(0<lo<=hi and lo-1e-12<=value<=hi+1e-12,row.get("shape"),prefix,"ratio interval")
    return value,lo,hi


def header(fig,title,subtitle,caption):
    fig.text(42,49,title,31,INK,700)
    fig.text(fig.width-42,48,caption,18,TEAL,700,"end")
    fig.text(42,84,subtitle,18,MUTED)
    fig.line(42,108,fig.width-42,108)


def foot(fig,*lines):
    y=fig.height-(len(lines)-1)*26-24
    fig.line(42,y-31,fig.width-42,y-31)
    for i,line in enumerate(lines):
        fig.text(42,y+26*i,line,16,MUTED)


def whisker(fig,x,low,high,color):
    fig.line(x,low,x,high,color,2)
    for y in (low,high):
        fig.line(x-4,y,x+4,y,color,1.7)


def letter(fig,x,y,text):
    fig.rect(x,y-21,27,27,INK,radius=4)
    fig.text(x+13.5,y-1,text,17,WHITE,700,"middle")


def scaling(folder):
    """No winner selection or chip-wide pooling across shapes."""
    stats=median(csvin(folder/"paired.csv"))
    selected={(r["family"],r["shape"]):r for r in stats if r["contrast"]=="scaling_U-O3"}
    cells={(r["family"],r["shape"],r["threads"]):r for r in csvin(folder/"cells.csv")
           if r["label"]=="U" and r["level"]=="3"}
    controls={(r["family"],r["shape"]):r for r in csvin(folder/"controller.csv")}
    expect={(family,shape) for family,_,_,suite in FAMILIES for shape in SHAPES[suite]}
    insist(expect==selected.keys()==controls.keys() and len(cells)==2*len(expect),"scaling population")
    step=32
    height=295+step*len(expect)+42*len(FAMILIES)
    title="Thread scaling at every input"
    fig=Sheet(1450,height,title,"U-O3, every shape. Whiskers are descriptive intervals from resampled "
              "reverse pairs. Center values compare four and six threads. All times are microseconds.")
    header(fig,title,"4T / 6T   |   Paired median wall ratio   |   Values above 1 favor 6T",
           f"U-O3    /    {len(expect)} inputs")
    axis=pp_ticks([v for r in selected.values() for v in interval(r)],6)
    pos=linear(axis[0],axis[-1],560,1020)
    for x,label in [(346,"4T (us)"),(477,"6T (us)"),(1140,"Ratio"),(1245,"Wins"),(1398,"M active")]:
        fig.text(x,145,label,17,MUTED,700,"end")
    fig.text(44,145,"Shape",17,MUTED,700)
    for mark in axis:
        fig.text(pos(mark),145,f"{mark:g}%",16,MUTED,400,"middle")
    y=163
    for family,code,title,suite in FAMILIES:
        fig.rect(36,y,1378,33,GRAY,radius=5)
        fig.text(48,y+22,code,16,TEAL,700)
        fig.text(111,y+22,title,17,INK,700)
        if family=="bgemm":
            fig.text(1391,y+22,"Tile  x  K steps  x  groups  x  loop",16,MUTED,400,"end")
        elif family=="local":
            fig.text(1391,y+22,"Native route and controlled variations in active experts",16,MUTED,400,"end")
        y+=39
        bottom=y+step*len(SHAPES[suite])
        for mark in axis:
            fig.line(pos(mark),y,pos(mark),bottom-1,INK if mark==0 else GRID,1.4 if mark==0 else .75)
        for shape in SHAPES[suite]:
            r=selected[family,shape]
            at=y+step/2
            display="43 layers" if family=="stack" else shape
            fig.text(49,at+6,display,17,INK)
            for t,x in (("4",346),("6",477)):
                value=float(cells[family,shape,t]["wall_median_ns"])/1000
                fig.text(x,at+6,number(value),17,INK,400,"end")
            ratio,lo,hi=interval(r)
            x,a,b=[pos(100*(z-1)) for z in (ratio,lo,hi)]
            color=shade(ratio)
            fig.line(a,at,b,at,color,2.2)
            for edge in (a,b):
                fig.line(edge,at-4,edge,at+4,color,1.6)
            fig.dot(x,at,5.5,color,WHITE,1.1)
            fig.text(1140,at+6,f"{ratio:.4f}",17,color,700,"end")
            fig.text(1245,at+6,f'{r["wins"]} / {r["blocks"]}',16,MUTED,400,"end")
            active=float(controls[family,shape]["active_fraction"])
            fig.text(1398,at+6,f"{100*active:.1f}%",17,INK,400,"end")
            y+=step
        y+=3
    foot(fig,"Dots show paired ratios on an axis of 100 x (ratio - 1). Whiskers show descriptive 95% reverse-pair intervals.",
         "Times are pooled steady medians. Ratios use per-block medians. M active counts 6T calls with at least one shell prepared by M.",
         "Wins count blocks. Teal and rust indicate point estimates at least 0.5% from parity. Gray marks the intervening region.")
    fig.save(folder/"scaling.svg")


def ablation(folder):
    effects={(r["family"],r["contrast"]):r for r in median(csvin(folder/"by-family.csv"))}
    title="What each optimization level changed"
    fig=Sheet(1430,866,title,"Same-budget, equal-shape geometric means by family for the three adjacent "
              "level differences and the complete stack. Intervals resample reverse pairs.")
    header(fig,title,"Paired steady wall ratios   |   Equal weight per shape within each family   |   Above 1 favors the higher level",
           "U-O0 through U-O3")
    for x,label in zip((405,680,955,1230),("O0 to O1","O1 to O2","O2 to O3","O0 to O3")):
        fig.text(x,151,label,19,INK,700,"middle")
    fig.text(46,151,"Workload",18,MUTED,700)
    fig.text(237,151,"CPU",17,MUTED,700,"middle")
    for i,(family,code,label,suite) in enumerate(FAMILIES):
        y=172+i*118
        fig.line(42,y-5,1388,y-5,GRID)
        fig.text(48,y+32,code,16,TEAL,700)
        fig.text(48,y+59,label,18,INK,700)
        fig.text(48,y+83,f"{len(SHAPES[suite])} shape"+("s" if len(SHAPES[suite])>1 else ""),15,MUTED)
        for j,budget in enumerate((4,6)):
            top=y+j*54
            fig.text(237,top+32,f"{budget}T",18,MUTED,700,"middle")
            for x,(a,b) in zip((405,680,955,1230),((0,1),(1,2),(2,3),(0,3))):
                e=effects[family,f"O{a}_to_O{b}_{budget}T"]
                ratio,lo,hi=interval(e)
                insist(len(SHAPES[suite])==int(e["shapes"]),family,"family weight")
                color=shade(ratio)
                bg=TEAL_L if color==TEAL else ORANGE_L if color==ORANGE else GRAY
                fig.rect(x-131,top,262,49,bg,radius=5)
                fig.text(x,top+21,f"{ratio:.4f}",19,color,700,"middle")
                fig.text(x,top+41,f"[{lo:.4f}, {hi:.4f}]",15,INK,400,"middle")
    foot(fig,"Brackets show descriptive 95% reverse-pair intervals. Each stage changes a bundle of mechanisms.",
         "The 4T O2 to O3 contrast has no spare M slot on this placement. O0 includes shared host infrastructure.")
    fig.save(folder/"ablation.svg")


def pair_lines(fig,data,origin,rect,legend=True,with_ticks=True):
    """Plot both scaling estimates with the same mapped y coordinate."""
    left,top,width,height=rect
    delta=7
    x=linear(math.log2(min(origin)),math.log2(max(origin)),left+12,left+width-12)
    items=[("scaling_U-O2_",BLUE,-delta),("scaling_U-O3_",TEAL,delta)]
    marks=pp_ticks([z for key,_,_ in items for r in data for z in interval(r,key)],4)
    y=linear(marks[0],marks[-1],top+height,top)
    for v in marks:
        fig.line(left,y(v),left+width,y(v),INK if v==0 else GRID,1.25)
        fig.text(left-12,y(v)+5,f"{v:g}%",15,MUTED,400,"end")
    for key,color,off in items:
        curve=[]
        for value,row in zip(origin,data,strict=True):
            mid,lo,hi=map(lambda v:y(100*(v-1)),interval(row,key))
            px=x(math.log2(value))+off
            curve.append((px,mid))
            whisker(fig,px,lo,hi,color)
        fig.path(curve,color,2.2,dash="6 5" if off<0 else "")
        for px,py in curve:
            if off<0:
                fig.rect(px-4.5,py-4.5,9,9,WHITE,color,1,2)
            else:
                fig.dot(px,py,5.5,color,WHITE,1)
    for value in origin:
        center=x(math.log2(value))
        fig.line(center,top+height,center,top+height+6,MUTED)
        if with_ticks:
            fig.text(center,top+height+25,f"{value:g}",15,INK,400,"middle")
    if legend:
        key_y=top-35
        for xpos,color,label in [(left+width-236,BLUE,"O2"),(left+width-112,TEAL,"O3")]:
            fig.line(xpos,key_y,xpos+36,key_y,color,2,dash="6 4" if color==BLUE else "")
            if color==BLUE:
                fig.rect(xpos+14,key_y-4,8,8,WHITE,color,1,2)
            else:
                fig.dot(xpos+18,key_y,5,color,WHITE,1)
            fig.text(xpos+47,key_y+5,label,16,color,700)
    return x


def main_sweep(folder,points):
    data=points["incore_loop"]
    loops=[int(r["incore_loop"]) for r in data]
    work=[int(r["step_flops"])/1e6 for r in data]
    insist(len({(r["tile"],r["grid_k"],r["groups"]) for r in data})==1 and
           all(math.isclose(x/loops[0],w/work[0]) for x,w in zip(loops,work,strict=True)),"main axis")
    title="BGEMM across the control and compute regimes"
    row=data[0]
    fig=Sheet(1360,1180,title,"The horizontal coordinate is log base two of the work per shell. "
              "The three panels compare amortized shell time, paired scaling, and real materialization activity.")
    header(fig,title,f'Tile {row["tile"]}    /    K steps {row["grid_k"]}    /    {row["groups"]} groups    /    '
           f'{row["shells"]} graph instances    /    2 tasks per graph instance',"W4    /    loop sweep")
    left,width=147,1141
    right=left+width
    x=linear(math.log2(min(work)),math.log2(max(work)),left+12,right-12)
    xvalues=[x(math.log2(w)) for w in work]
    scale=[float(r[f"wall{t}_per_shell_ns"])/1000 for r in data for t in (4,6)]
    low,high=math.log2(min(scale)),math.log2(max(scale))
    metric_ticks=list(range(math.floor(low),math.ceil(high)+1))
    if len(metric_ticks)<3:
        metric_ticks=list(range(math.floor(low)-1,math.ceil(high)+2))
    y=linear(metric_ticks[0],metric_ticks[-1],393,187)
    letter(fig,43,151,"A")
    fig.text(84,151,"U-O3 wall / shell (us)    /    pooled medians, log scale",21,INK,700)
    for v in metric_ticks[::max(1,math.ceil(len(metric_ticks)/7))]:
        fig.line(left,y(v),right,y(v),GRID)
        fig.text(left-12,y(v)+6,f"{2**v:g}",16,MUTED,400,"end")
    for xx in xvalues:
        fig.line(xx,187,xx,393,GRID,.7,"3 6")
    for budget,color,off in ((4,BLUE,0),(6,TEAL,140)):
        curve=[(xx,y(math.log2(float(r[f"wall{budget}_per_shell_ns"])/1000)))
               for xx,r in zip(xvalues,data,strict=True)]
        fig.path(curve,color,2.6,dash="6 6" if budget==4 else "")
        for xx,yy in curve:
            if budget==4:
                fig.rect(xx-6,yy-6,12,12,WHITE,color,1,2.2)
            else:
                fig.dot(xx,yy,4.8,color,WHITE,1)
        lx=1054+off
        fig.line(lx,145,lx+36,145,color,2.6,dash="6 6" if budget==4 else "")
        fig.text(lx+46,150,f"{budget}T",17,color,700)
    for xx,r in zip(xvalues,data,strict=True):
        fig.text(xx,424,number(float(r["wall4_per_shell_ns"])/1000),16,BLUE,700,"middle")
        fig.text(xx,446,number(float(r["wall6_per_shell_ns"])/1000),16,TEAL,700,"middle")
    fig.text(94,424,"4T",16,BLUE,700,"end")
    fig.text(94,446,"6T",16,TEAL,700,"end")
    letter(fig,43,495,"B")
    fig.text(84,495,"Paired 4T / 6T    /    percent above or below parity",21,INK,700)
    pair_lines(fig,data,work,(left,525,width,194),with_ticks=False)
    fig.text(94,751,"O3",16,TEAL,700,"end")
    for xx,r in zip(xvalues,data,strict=True):
        ratio=float(r["scaling_U-O3_ratio"])
        fig.text(xx,751,pct(ratio),16,shade(ratio),700,"middle")
    letter(fig,43,799,"C")
    fig.text(84,799,"Actual M activity    /    U-O3 with 6T",21,INK,700)
    for xx,color,label in [(791,BLUE,"Calls with M work"),(1039,TEAL,"Shells prepared by M")]:
        fig.rect(xx,784,16,16,color,radius=2)
        fig.text(xx+24,798,label,17,color,700)
    y=linear(0,1,974,841)
    for level in (0,.25,.50,.75,1):
        fig.line(left,y(level),right,y(level),GRID)
        fig.text(left-12,y(level)+5,f"{100*level:g}%",15,MUTED,400,"end")
    for xx,r,w,ll in zip(xvalues,data,work,loops,strict=True):
        for k,off,color in (("active_fraction",-31,BLUE),("shell_fraction",2,TEAL)):
            v=float(r[k])
            insist(0<=v<=1,r["shape"],k)
            fig.rect(xx+off,y(v),29,y(0)-y(v),color,radius=2)
        fig.text(xx,1009,ll,18,INK,700,"middle")
        fig.text(xx,1038,f"{w:.2f}",16,MUTED,400,"middle")
    fig.text(94,1009,"Loop",16,INK,700,"end")
    fig.text(94,1038,"MFLOP",15,MUTED,400,"end")
    foot(fig,"The x axis shows work per shell in millions of operations on a log scale. One multiply-add counts as two operations.",
         "Wall / shell includes overlap, binding and synchronization. Whiskers show 95% reverse-pair intervals. Markers are offset for legibility.",
         "M activity is observed device-side work. It does not identify the isolated cost of speculative preparation.")
    fig.save(folder/"phase.svg")


def sweeps(folder,points):
    title="How 4T / 6T changes along each BGEMM axis"
    fig=Sheet(1440,990,title,"One axis varies at a time at the common reference point. "
              "Control and adaptive scaling are paired within each point, using the complete predeclared set.")
    header(fig,title,"The shared point has tile 128, K steps 2, groups 32, loop 1. Each panel uses its own y axis.",
           "W4    /    four sweeps")
    for i,(key,label) in enumerate((("tile","Tile size"),("grid_k","K steps"),
                                    ("groups","Group count"),("incore_loop","Tiles per kernel"))):
        col,row=i%2,i//2
        left,top=40+col*703,165+row*350
        letter(fig,left,top,"ABCD"[i])
        fig.text(left+42,top,label,21,INK,700)
        data=points[key]
        axis=[int(x[key]) for x in data]
        pair_lines(fig,data,axis,(left+84,top+39,553,221))
    foot(fig,"Vertical values give 100 x (paired median ratio - 1). Positive means 6T was faster. Whiskers give descriptive 95% reverse-pair intervals.",
         "Horizontal axes are logarithmic. Two extra configurations vary more than one input and appear in the full scaling table.")
    fig.save(folder/"axes.svg")


def charts(folder):
    points=axes(csvin(folder/"transition.csv"))
    assert all(points[key] for key in AXES)
    main_sweep(folder,points)
    sweeps(folder,points)
    scaling(folder)
    ablation(folder)
    print("four figures recovered from paired measurements")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("study")
    args=p.parse_args()
    insist(args.study.isidentifier(),"study path")
    charts(ROOT/"results"/args.study)
