"""Build a dependency-free, local-only browser for all four workloads."""
import argparse
from collections import Counter, defaultdict
from html import escape
from html.parser import HTMLParser
import json
import math

from evidence import ROOT, SHAPES, csvin, insist
from figures import FAMILIES
from sensitivity import METRICS, SCALING
from estimate import contrasts

TOOLS=ROOT/"tools"
METRIC_LABELS={
    "wall_median_ns":"稳态 Wall 中位数",
    "wall_mean_ns":"稳态 Wall 均值",
    "wall_p99_ns":"稳态 Wall P99",
    "device_median_ns":"设备时长中位数",
}
PRIORITY=(SCALING,"scaling_U-O2","O0_to_O3_6T","O1_to_O2_6T","O2_to_O3_6T",
          "O0_to_O3_4T","flat_to_O3_6T","ZW2_to_O3_6T")
NAMES=dict(qwen="Qwen3-14B",stack="异构注意力栈",local="本地专家",attention="PagedAttention",bgemm="BGEMM")


def formatted(value):
    return f"{float(value)/1000:,.2f}" if value!="" else "—"


def color(v):
    return "good" if v>=1.005 else "bad" if v<=.995 else "neutral"


def field(label,name,options):
    items="".join(f'<option value="{escape(k)}">{escape(v)}</option>' for k,v in options)
    return f'<label>{label}<select id="{name}">{items}</select></label>'


def actions(choices):
    controls=[
        field("负载","family",[("","全部负载"),*((f,c+" "+NAMES[f]) for f,c,_,_ in FAMILIES)]),
        field("参照 → 候选","contrast",choices),
        field("配对指标","metric",METRIC_LABELS.items()),
        field("判据","filter",[("all","全部点估计"),("negative","点估计 < 1"),("adverse","点估计 ≤ 0.995"),
                              ("down","区间全低于 1"),("up","区间全高于 1"),("inside","距 1 小于 0.5%")]),
        field("顺序","sorting",[("design","负载与配置"),("low","比值升序"),("high","比值降序")]),
        '<label>查找配置<input type="search" id="search" placeholder="例如 128x2x32" autocomplete="off"></label>']
    return ('<form id="options" hidden>'+"".join(controls)+'</form>'+
            '<div id="actions" class="controls" hidden><output id="summary" aria-live="polite"></output>'+
            '<button id="reset" type="button">恢复默认</button><button id="open" type="button">展开可见项</button>'+
            '<button id="close" type="button">全部折叠</button></div>')


def grid(titles,records,label):
    head="".join(f'<th scope="col">{escape(x)}</th>' for x in titles)
    return ('<div class="wrap" tabindex="0" role="region" aria-label="'+escape(label)+'"><table><thead><tr>'+
            head+'</tr></thead><tbody>'+"\n".join(records)+'</tbody></table></div>')


def condition(data,workers):
    budget=int(data["threads"])
    arm=escape(data["arm"])
    values=[formatted(data[k]) for k in ("wall_median_ns","wall_mean_ns","wall_p99_ns","device_median_ns",
                                        "cold_bind_ns","initial_bind_ns","bind_median_ns")]
    values.extend((data["n_cold"],data["n"],data["n_verified"]))
    links=[]
    for w in sorted(workers,key=lambda v:int(v["block"])):
        worker=int(w["job"])
        links.append(f'<a href="{w["href"]}" title="进程 {worker} 的原始回执">{w["block"]}</a>')
    insist(sum(int(w["n_cold"]) for w in workers)==int(data["n_cold"]) and
           len(workers)==int(data["n_workers"]) and arm.endswith(f"{budget}T"),arm,"table denominator")
    return ('<tr><th scope="row">'+arm+'</th>'+"".join(f"<td>{v}</td>" for v in values)+
            '<td>'+"".join(links)+'</td></tr>')


def encode(data):
    return [float(data[k]) for k in ("ratio","lo","hi")]+[int(data["wins"])]+[
        float(data["b"+str(i+1)]) for i in range(int(data["blocks"]))]


def effect(label,allstats):
    row=allstats["wall_median_ns"]
    text=escape(row["reference"]+" → "+row["candidate"])
    meta=" ".join(f'data-{k}="{json.dumps(encode(allstats[k]),separators=(",",":"))}"' for k in METRICS)
    ratio,lo,hi,wins,*blocks=encode(row)
    serial=" · ".join(f"{x:.4f}" for x in blocks)
    kind="selected" if label==SCALING else ""
    return (f'<tr data-effect="{escape(label)}" class="{kind}" {meta}><th scope="row">{text}</th>'
            f'<td class="estimate {color(ratio)}">{ratio:.4f}</td><td class="band">[{lo:.4f}, {hi:.4f}]</td>'
            f'<td class="wins">{wins} / {len(blocks)}</td><td class="ser">{serial}</td></tr>')


def panel(order,family,code,shape,cells,effects,controller,by_arm):
    lead=effects[SCALING]["wall_median_ns"]
    q,lo,hi,wins,*blocks=encode(lead)
    marker=escape(" ".join((family,code,NAMES[family],shape)).lower())
    name=escape("43 层" if family=="stack" else shape)
    head=(f'<summary><span>{code}　{escape(NAMES[family])}</span><span>{name}</span>'+
          f'<span class="ratio {color(q)}">{q:.4f}</span><span class="band">[{lo:.4f}, {hi:.4f}]</span>'+
          f'<span class="wins">{wins} / {len(blocks)}</span><span>{100*float(controller["active_fraction"]):.1f}%</span></summary>')
    body=grid(("版本","中位数","均值","P99","设备中位数","冷 bind","首次 bind","稳态 bind",
               "冷样本","稳态数","已核验调用","各块回执"),
              [condition(c,by_arm[c["arm"]]) for c in cells],"各臂实测时长和原始回执")
    table=grid(("参照 → 候选","几何比","双块 95% 区间","胜块","按块排列的原始比值"),
               [effect(label,effects[label]) for label,_,_ in contrasts(family)],"同块配对的各项比较")
    info=(f'U-O3 6T 共 {int(controller["samples"]):,} 次稳态，'
          f'{int(controller["active_calls"]):,} 次有 M 完成物化，'
          f'全部壳的 {100*float(controller["shell_fraction"]):.2f}% 由 M 完成。')
    return (f'<details data-family="{family}" data-key="{marker}" data-pos="{order}" data-score="{q}">'+head+
            '<div class="detail"><h3>各臂实测时长　μs</h3>'+
            '<p class="note">同格合并稳态。三种 bind 均取中位数。冷 bind 只含进程首配，首次 bind 含配置首次出现。横向滚动可见原始回执。</p>'+
            body+f'<p class="note">{info}</p><h3>逐块比较</h3>'+
            '<p class="note">本表随顶部指标切换。版本时长表始终显示同一批原值。胜块按严格大于 1 计。</p>'+
            table+'</div></details>')


def order_arm(row):
    text=row["arm"].split("-")[0]
    codes=["O","F","C","D2","ZW2","Flat","U"]
    return codes.index(text),int(row["level"]),int(row["threads"])


def derive(study):
    folder=ROOT/"results"/study
    cells=csvin(folder/"cells.csv")
    by_shape=defaultdict(list)
    runs=defaultdict(lambda:defaultdict(list))
    pairs=defaultdict(lambda:defaultdict(dict))
    options={}
    for row in cells:
        by_shape[row["family"],row["shape"]].append(row)
    for r in csvin(folder/"per-block.csv"):
        record=ROOT/"raw"/study/f"{int(r['job']):04d}"/"receipt.json"
        insist(record.exists(),record,"missing job")
        r["href"]="../../"+str(record.relative_to(ROOT))
        runs[r["family"],r["shape"]][r["arm"]].append(r)
    for r in csvin(folder/"paired.csv"):
        if r["metric"] not in METRICS:
            continue
        pairs[r["family"],r["shape"]][r["contrast"]][r["metric"]]=r
        label=r["reference"]+" → "+r["candidate"]
        insist(options.setdefault(r["contrast"],label)==label,"inconsistent label")
    choices=[(k,options[k]) for k in (*PRIORITY,*(k for k in sorted(options) if k not in PRIORITY))]
    controls={(c["family"],c["shape"]):c for c in csvin(folder/"controller.csv")}
    plan=[(family,code,shape) for family,code,_,suite in FAMILIES for shape in SHAPES[suite]]
    insist(len(plan)==len(by_shape)==len(controls) and set(METRIC_LABELS)==set(METRICS),"report set")
    pieces=[]
    for pos,(family,code,shape) in enumerate(plan):
        k=family,shape
        group=sorted(by_shape[k],key=order_arm)
        pieces.append(panel(pos,family,code,shape,group,pairs[k],controls[k],runs[k]))
    weakest,=[r for r in csvin(folder/"weakest.csv") if r["family"]=="all" and r["metric"]=="wall_median_ns"]
    negative=int(weakest["below_one"])
    worst=float(weakest["worst"])
    blocks,={int(r["n_workers"]) for r in cells}
    nsteady=sum(int(r["n"]) for r in cells)
    global_terms=[(f"{len(cells):,}","实测条件格"),(f"{nsteady:,}","稳态同步调用"),
                  (f"{negative} / {len(by_shape)}","O3 扩展比低于 1 的配置"),(f"{worst:.4f}","O3 最低扩展比")]
    totals="".join(f"<div><strong>{value}</strong><small>{label}</small></div>" for value,label in global_terms)
    css=(TOOLS/"report.css").read_text()
    client=(TOOLS/"report.js").read_text()
    contents="\n".join(pieces)
    page=f"""<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; base-uri 'none'; form-action 'none'">
<title>HBG-Unified · 单卡配对实测</title>
<style>{css}</style>
</head>
<body>
<header>
<p class="eyebrow">HBG-UNIFIED　/　ASCEND 910B2　/　{escape(study.upper())}</p>
<h1>逐配置核对调用时长与扩展比</h1>
<p class="note">所有比值均为参照时长除以候选时长。大于 1 表示候选更快。先在同块同配置配对，再取 {blocks} 个块的几何均值。
下方四项汇总固定展示全套样本。扩展比特指 U-O3 的 4T 除以 6T，主指标为稳态 Wall 中位数。</p>
<div class="summary">{totals}</div>
<nav aria-label="图与原始数据">
<a href="scaling.svg">全部扩展比</a><a href="ablation.svg">消融</a>
<a href="phase.svg">BGEMM 主曲线</a><a href="axes.svg">其余扫轴</a>
<a href="cells.csv">逐格 CSV</a><a href="paired.csv">配对 CSV</a>
<a href="workers.csv">进程表</a><a href="calls.csv.gz">逐调用记录</a>
<a href="../../study/preregistration.md">预登记</a></nav>
</header>
<main>
<h2>筛选配对结果</h2>
<p class="note">展开配置可查各臂冷绑定、稳态、P99、块内比值和原始回执。
选定的比较只显示同时有参照和候选的配置。M 活动列固定为 U-O3 6T 至少物化一壳的稳态调用占比。</p>
{actions(choices)}
<noscript><p>当前按预先安排的负载与配置顺序显示所有 U-O3 扩展结果，展开即可查看每个条件的时长与主比较。</p></noscript>
<h2 id="caption">U-O3-4T → U-O3-6T　·　稳态 Wall 中位数</h2>
<div class="columns"><span>负载</span><span>配置</span><span>配对比</span><span>双块 95% 区间</span><span>胜块数</span><span>M 活动</span></div>
<div class="details" id="results">
{contents}
</div>
<p id="empty" hidden>没有匹配配置。请检查负载和参照是否同时存在，也可恢复默认筛选。</p>
</main>
<footer>
<p>时间单位为 μs。区间来自对 {blocks//2} 个相邻反向双块的穷举重采样，只作描述。0.5% 以内按近似持平着色，筛选和计数仍使用未舍入值。未观测项以长横线显示。</p>
<p>BGEMM 配置依次为 tile、K 步、group 数、loop。W2 为单卡切片，按兼容执行路径核验。原 O 的最大活动预算为 4T。</p>
</footer>
<script>{client}</script>
</body>
</html>
"""
    dest=folder/"index.html"
    dest.write_text(page,encoding="utf-8")
    verify(dest,len(plan),len(cells),sum(len(d) for d in pairs.values()),blocks)


class Audit(HTMLParser):
    def __init__(self,folder):
        super().__init__()
        self.folder=folder
        self.tags=Counter()
        self.ids=set()
        self.metrics=0
        self.receipts=0
        self.stack=[]

    def handle_starttag(self,name,attrs):
        a=dict(attrs)
        insist(len(a)==len(attrs),"repeated attribute",name)
        if name!="meta":
            self.tags[name]+=1
        if name not in ("meta","input"):
            self.stack.append(name)
        if "id" in a:
            insist(a["id"] not in self.ids,"duplicate id",a["id"])
            self.ids.add(a["id"])
        if name=="a":
            path=(self.folder/a["href"]).resolve()
            insist(path.is_relative_to(ROOT) and path.is_file(),"broken reference",a["href"])
            self.receipts+=int(path.name=="receipt.json")
        if "data-effect" in a:
            self.metrics+=1
            for k in METRICS:
                value,lo,hi,wins,*blocks=json.loads(a["data-"+k])
                insist(0<lo<=hi and wins==sum(x>1 for x in blocks) and
                       math.isclose(value,math.prod(blocks)**(1/len(blocks))),"row differs from block values")

    def handle_endtag(self,name):
        insist(self.stack and self.stack.pop()==name,"unbalanced element",name)


def verify(path,shapes,cells,rows,nblocks):
    audit=Audit(path.parent)
    audit.feed(path.read_text())
    audit.close()
    insist(not audit.stack and audit.tags["details"]==audit.tags["summary"]==shapes and
           audit.tags["table"]==2*shapes and audit.tags["tbody"]==2*shapes and
           audit.tags["tr"]==cells+rows+2*shapes and audit.metrics==rows and audit.receipts==cells*nblocks,
           "incomplete browser",audit.tags,audit.receipts)
    print("verified report",shapes,"shapes",rows,"comparisons",audit.receipts,"links to paired receipts")


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("study")
    args=parser.parse_args()
    insist(args.study.isidentifier(),"invalid study")
    derive(args.study)
