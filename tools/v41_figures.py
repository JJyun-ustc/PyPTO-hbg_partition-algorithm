"""Deterministic publication figures. Every number is read from the checked tables."""
import argparse
from statistics import median
from pathlib import Path
import tempfile

from evidence import ROOT, csvin, sha, positive
from ink import Sheet,INK,MUTED,TEAL,TEAL_L,BLUE,BLUE_L,ORANGE,ORANGE_L,WHITE,GRAY,GRID,VIOLET

BASE=ROOT/"results/v41"


def intro(height, title, sub):
    s=Sheet(1420,height,title,sub)
    s.rect(0,0,1420,9,TEAL)
    s.text(44,54,"HBG-UNIFIED   /   v4.1     +     ASCEND 910B2",16,TEAL,700)
    s.text(44,99,title,33,INK,700)
    s.text(44,135,sub,18,MUTED)
    return s


def proof(output):
    log=(ROOT/"raw/tests/v41/unit2.log").read_text()
    witness=[positive(x) for x in log.splitlines() if x.startswith("modulo_D2 ")]
    assert len(witness)==2 and witness[0]==witness[1]
    w=witness[0]
    evidence={(r["suite"],r["shape"]):r for r in csvin(BASE/"mechanisms.csv") if r["threads"]=="6"}
    s=intro(916,"先证明字节可以改名，再重建物理依赖","上半部来自 C++ 三壳见证。下半部来自同一二进制的官方负载资格检查。")
    s.rect(42,161,1336,354,GRAY,radius=16)
    s.text(70,201,"01   /   手动纯写严格先于累加和末读",21,INK,700)
    for i,x in enumerate((72,540,1008)):
        s.rect(x,234,336,116,WHITE,TEAL if i!=1 else BLUE,10,2)
        s.text(x+18,266,f"壳 {i}      ·      颜色 {i%2}",18,TEAL if i!=1 else BLUE,700)
        for j,t in enumerate(("纯写","累加","末读")):
            a=x+18+j*111
            s.badge(a,288,75,40,t,TEAL_L if i!=1 else BLUE_L,TEAL if i!=1 else BLUE)
            if j<2:s.arrow([(a+81,308),(a+104,308)],MUTED,2,7)
        if i<2:
            s.line(x+342,300,x+462,300,ORANGE,2,"5 5")
            s.text(x+402,278,"异色消边",15,ORANGE,600,"middle")
            s.line(x+396,293,x+408,307,ORANGE,2)
            s.line(x+396,307,x+408,293,ORANGE,2)
    s.arrow([(312,350),(312,395),(1059,395),(1059,350)],TEAL,2.5)
    s.text(685,386,"同色复用仍须等待上一次访问完成",17,TEAL,700,"middle")
    s.text(70,461,f'单测    跨壳边 {w["baseline"]} → {w["renamed"]} 条      /      重命名 {w["bytes"]} B      /      备用 {w["backing"]} B      /      完整平移 {w["patches"]} 个描述符',20,INK,700)
    s.text(70,491,"备用分配保留全部视图的起始偏移和缓冲区大小，未迁移的相邻状态仍留在原位。",16,MUTED)
    s.text(44,560,"02   /   真实模型 · 6T · 结构审计",22,INK,700)
    cols=[(64,"负载"),(431,"活入 / 重复闭包"),(736,"O2 → O3 跨壳边"),(1024,"O2 → O3 提前交付"),(1344,"仅模变换消边")]
    for x,label in cols:s.text(x,609,label,17,MUTED,600,"start" if x==64 else "end")
    for i,(suite,shape,title) in enumerate([("qwen","m","Qwen m"),("stack","all","Stack 43 层"),("local","32","Local 32")]):
        r=evidence[suite,shape]
        y=654+i*55
        s.line(44,y-32,1375,y-32)
        s.text(64,y,title,19,INK,700)
        values=[r["live"]+" / "+r["closures"] if r["closures"] else "谓词路径",
                r["csr2"]+" → "+r["csr3"],r["early2"]+" → "+r["early3"],r["rename_removed"]]
        for j,val in enumerate(values):s.text(cols[j+1][0],y,val,19,INK if j<3 else ORANGE,600,"end")
    s.rect(42,804,1336,80,ORANGE_L,radius=10)
    s.text(63,838,"官方图没有可证明的重复纯写闭包。跨壳提前交付的增加只能归属 O3 组合。",20,ORANGE,700)
    s.text(63,865,"提前交付计到前一 Graph 进入 join 之前。它描述队列行为，不能换算成硬件重叠时间。",16,MUTED)
    s.save(output/"modulo.svg")

def scaling(output):
    comparisons=csvin(BASE/"comparisons.csv")
    cases=[r for r in comparisons if r["kind"]=="threads" and r["b"]=="O4"]
    assert len(cases)==21
    names={"qwen":"W1   Qwen","stack":"W2A  Stack","local":"W2B  Local","attention_graph":"W3   PA",
           "bgemm_graph":"W4   BGEMM","attention_burst":"K8   PA","bgemm_burst":"K8   BGEMM","local_burst":"K8   Local"}
    cases.sort(key=lambda x:list(names).index(x["suite"]))
    s=intro(1282,"6T 的收益落在哪个窗口？","U-O4    /    每个点比较 50 次稳态中位数，向右代表 6T 耗时更短。圆点为合并值，线段连接两个配对块的估计。")
    cols=[(358,"device","固件窗口",BLUE),(880,"wall","同步墙钟",TEAL)]
    ratios=[]
    def extent(r,m):
        return [float(r[m+"_reduction_pct"])]+[100*(1-1/float(r[m+"_block"+str(i)])) for i in [1,2]]
    for r in cases:
        for x,m,_,c in cols:ratios+=extent(r,m)
    lo=min(-5,math.floor(min(ratios)/5)*5)
    hi=max(5,math.ceil(max(ratios)/5)*5)
    def xy(base,n):return base+353*(n-lo)/(hi-lo)
    for x,m,t,c in cols:
        s.text(x,186,t+"   ·   耗时降幅",19,c,700)
        for v in sorted(set((lo,0,hi))):
            p=xy(x,v)
            s.text(p,220,str(v)+"%",14,MUTED,500,"middle")
            s.line(p,231,p,1167,INK if v==0 else GRID,1.4 if v==0 else 1)
    s.text(52,186,"场景与档位",19,INK,700)
    for i,r in enumerate(cases):
        y=258+44*i
        if not i or r["suite"]!=cases[i-1]["suite"]:
            s.line(44,y-26,1372,y-26,GRID,1.3)
        s.text(52,y,names[r["suite"]],16,INK,650)
        s.text(199,y,r["shape"],15,MUTED,500)
        for x,m,t,c in cols:
            v,a,b=extent(r,m)
            s.line(xy(x,a),y-6,xy(x,b),y-6,c,2)
            for n in (a,b):s.dot(xy(x,n),y-6,3.3,WHITE,c,1.5)
            s.dot(xy(x,v),y-6,5.7,c,WHITE,1)
            s.text(x+461,y,f"{v:+.2f}%",17,ORANGE if v<-.5 else MUTED if abs(v)<.5 else c,650,"end")
    s.line(44,1175,1372,1175,GRID,1)
    s.text(50,1215,"定义为 100 × (1 − T6 / T4)。同一横轴适用于两列。小于 0.5% 的变化落入预设描述带。",17,INK,600)
    s.text(50,1247,"K8 每次启动处理 8 个独立请求。块间跨度表示顺序敏感性，不是置信区间。",16,MUTED)
    s.save(output/"scaling.svg")

def ladder(output):
    rows=csvin(BASE/"cells.csv")
    terms=[("qwen","m","Qwen m"),("stack","all","Stack"),("local","32","Local 32"),("attention_graph","wide","PA wide"),
           ("bgemm_graph","128x2x250x1","BGEMM fine"),("bgemm_graph","128x2x32x32","BGEMM coarse")]
    s=intro(980,"五级开关如何改变一次调用？","固定 6T    /    每行分别按自身 O0 中位数归一化。每个格子显示耗时相对变化，正值为节省。")
    index={(r["suite"],r["shape"],int(r["level"])):r for r in rows if r["label"]=="U" and r["threads"]=="6"}
    xs=[256,466,676,886,1096]
    for i,title in enumerate(["O0  兼容","O1  镜像","O2  自治","O3  释放","O4  自适应"]):
        s.text(xs[i]+96,197,title,19,INK,700,"middle")
    for i,(suite,shape,title) in enumerate(terms):
        top=222+i*104
        s.text(50,top+35,title,18,INK,700)
        s.text(50,top+65,shape,15,MUTED)
        zero=index[suite,shape,0]
        for j,x in enumerate(xs):
            row=index[suite,shape,j]
            for m,name,f,h in [("device_ms","设备",BLUE,0),("wall_ms","墙钟",TEAL,1)]:
                actual=float(row[m])
                pct=100*(1-actual/float(zero[m]))
                color=(ORANGE if pct<-.5 else MUTED if abs(pct)<.5 else f) if j else INK
                fill=(ORANGE_L if pct<-.5 else GRAY if abs(pct)<.5 else BLUE_L if not h else TEAL_L) if j else GRAY
                label=f"{pct:+.2f}%" if j else f"{actual:.3f} ms"
                y=top+h*45
                s.rect(x,y,192,40,fill,radius=6)
                s.text(x+10,y+26,name,14,MUTED,500)
                s.text(x+181,y+27,label,18,color,700,"end")
    s.line(44,863,1375,863)
    s.text(48,902,"蓝色与绿色表示节省，橙色为耗时增加。灰色包括基线和小于 0.5% 的差异。",17,INK,650)
    s.text(48,935,"每级对应一组机制。O3 的变化包括合并和释放粒度，官方负载中的单独模重命名消边数为零。",16,MUTED)
    s.save(output/"ladder.svg")


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--check",action="store_true")
    args=parser.parse_args()
    with tempfile.TemporaryDirectory() as directory:
        dest=Path(directory) if args.check else BASE
        for fn in (proof,scaling,ladder):
            fn(dest)
        if args.check:
            for f in dest.iterdir():
                assert sha(f)==sha(BASE/f.name)


if __name__=="__main__":
    main()
