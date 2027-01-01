"""Render all measured strata, including missed absolute and scaling constraints."""
import argparse
import collections
import json
import math
from html import escape
from pathlib import Path

from evidence import ROOT, csvin, csvout, insist
from fast_protocol import SHORT
from ink import Sheet, INK, MUTED, TEAL, TEAL_L, BLUE, BLUE_L, ORANGE, ORANGE_L, GRAY, WHITE, GRID

OUT=ROOT/"results/fast"
LABELS={"qwen":"W1 Qwen","stack":"W2A Stack","local":"W2B Local",
        "attention_graph":"W3 PA","bgemm_graph":"W4 BGEMM"}
RULES={"W1_absolute":"W1 37.2","W1_cold":"W1 首调","W1_bind":"W1 绑定",
       "W1_F_reference":"W1 36.89","W1_F_paired":"W1 本轮 F","W1_O_paired":"W1 本轮 O",
       "W1_compatibility":"W1 同预算","W1_6T":"W1 扩展","W2B_compatibility":"W2B 同预算",
       "W2B_absolute":"W2B 绝对限","W2B_6T":"W2B 扩展","others_compatibility":"W2A/W3/W4 同预算",
       "fine_positive":"细图收益"}
ARMS=[(l,t) for l in range(4) for t in [4,6]]
SCENES=[(s,x) for s,shapes in SHORT.items() for x in shapes]


def name(s,x):
    return LABELS[s]+" "+("loop "+x.split("x")[-1] if s=="bgemm_graph" else x)


def label(r):
    return (("O"+str(r["level"])) if r["label"]=="U" else r["label"])+"-"+str(r["threads"])+"T"


def md(head, items, left=1):
    def row(fields):
        assert len(fields)==len(head)
        return "|"+("|".join(map(str,fields)))+"|"
    return "\n".join([row(head),row(["---"]*left+["---:"]*(len(head)-left))]+[row(v) for v in items])


def tables(tag):
    base=OUT/tag
    data=csvin(base/"cells.csv")
    rules=csvin(base/"thresholds.csv")
    clocks=csvin(base/"spans.csv")
    idx={(r["suite"],r["shape"],r["label"],int(r["level"]),int(r["threads"])):r for r in data}
    assert len(idx)==len(data)==66 and len(rules)==82
    def cell(s,x,l,t):
        return idx[s,x,"U",l,t]
    def v(r,f="wall_ms"):
        return float(r[f])
    def num(r,f):
        return f"{v(r,f):.4f}"
    cols=["U-O"+str(l)+" "+str(t)+"T" for l,t in ARMS]
    result={}
    for table,f in (("wall","wall_ms"),("device","device_ms"),("bind","bind_ms"),
                    ("first","cold_ms"),("mean","wall_mean_ms"),("p99","wall_p99_ms")):
        result[table]=md(["输入"]+cols,[[name(s,x)]+[num(cell(s,x,l,t),f) for l,t in ARMS] for s,x in SCENES])
    timing=[idx["qwen","m",arm,0,4] for arm in ("O","F")]
    timing+=[cell("qwen","m",l,t) for l,t in ARMS]
    result["w1"]=md(["m","首次 wall","首次 bind","热 bind","稳态中位数","均值","P99","设备中位数"],
                    [[label(r)]+[num(r,k) for k in ("cold_ms","cold_bind_ms","bind_ms","wall_ms",
                                                           "wall_mean_ms","wall_p99_ms","device_ms")] for r in timing])
    comparisons=[]
    for s,x in SCENES:
        for level in range(4):
            for threads in (4,6):
                r=cell(s,x,level,threads)
                ref=cell(s,x,0,threads)
                prev=cell(s,x,max(0,level-1),threads)
                four=cell(s,x,level,4)
                comparisons.append(dict(suite=s,shape=x,level=level,threads=threads,
                    wall_ms=v(r),same_budget=v(ref)/v(r),previous_level=v(prev)/v(r),
                    wall_4_over_6=v(four)/v(r) if threads==6 else "",
                    device_4_over_6=v(four,"device_ms")/v(r,"device_ms") if threads==6 else "",
                    prepared_m=v(r,"observed_prepared_m"),changes=v(r,"observed_changes"),
                    invocations=v(r,"steady"),job=r["job"],first_inv=r["first_inv"]))
    csvout(base/"ratios.csv",comparisons)
    def ratio(a,b,f="wall_ms"):
        return f"{v(a,f)/v(b,f):.4f}"
    scales=[]
    steps=[]
    for s,x in SCENES:
        scales.append([name(s,x)]+[ratio(cell(s,x,l,4),cell(s,x,l,6)) for l in range(4)]+[
                       ratio(cell(s,x,3,4),cell(s,x,3,6),"device_ms"),
                       f'{v(cell(s,x,3,6),"observed_prepared_m"):.2f}'])
        steps.append([name(s,x)]+[ratio(cell(s,x,l-1,t),cell(s,x,l,t)) for t in (4,6) for l in (1,2,3)]+
                     [ratio(cell(s,x,0,t),cell(s,x,3,t)) for t in (4,6)])
    result["scale"]=md(["输入","O0","O1","O2","O3","O3 设备","O3 每次 M 图数"],scales)
    result["step"]=md(["输入","4T 0→1","4T 1→2","4T 2→3","6T 0→1","6T 1→2","6T 2→3",
                       "4T 0→3","6T 0→3"],steps)
    misses=[]
    for r in rules:
        if int(r["passed"]):continue
        measured=r.get("value_ms") or r.get("value_ratio")
        bound=r.get("bound_ms") or r.get("bound_ratio")
        misses.append([RULES[r["test"]],name(r["suite"],r["shape"]),
                       f'O{r["level"]}-{r["threads"]}T' if r["threads"] else "组合",
                       f'{float(measured):.5f}',r["op"].replace("<","&lt;")+f' {float(bound):.5f}'])
    result["misses"]=md(["判据","输入","条件","实测","要求"],misses,3) if misses else "全部 82 项通过。"
    result["detail"]=md(["输入","条件","首个调用号","首次 wall","首次 bind","热 bind","中位数","均值",
                         "P99","设备","runner−设备","差值 >1 ms 次数"],
        [[name(r["suite"],r["shape"]),label(r),r["first_inv"]]+
         [num(r,k) for k in ("cold_ms","cold_bind_ms","bind_ms","wall_ms","wall_mean_ms","wall_p99_ms","device_ms")]+
         [f'{v(c,"runner_gap_us")/1000:.4f}',c["gap_above_ms"]] for r,c in zip(data,clocks,strict=True)],2)
    explanatory={"wall":"稳态 wall 中位数","device":"设备中位数","mean":"稳态 wall 均值","p99":"稳态 wall P99",
                  "bind":"稳态 bind 中位数","first":"首次 wall","w1":"Qwen 与两套历史参照","step":"相邻级加速比",
                  "scale":"4T 除以 6T","misses":"未通过项","detail":"逐格完整记录"}
    doc=["# "+tag+"　快速性能准入全表","时长单位为 ms。稳态每臂 25 次，最近秩 P99 即最大值。比值均为参照耗时除以候选耗时。"
         "首次调用计入该配置的第一次链接，进程首个调用另见 cells.csv。每行第一调用号均在各自进程内编号。"
         "本表没有独立配对重复，不能据此声称统计显著。"]
    for k,tab in result.items():
        doc.extend(["## "+explanatory[k],tab])
    (base/"tables.md").write_text("\n\n".join(doc)+"\n")
    return result,idx,clocks,rules

def overview(tag,index):
    description="Median steady milliseconds in each registration. Percent signs compare U-O3 to U-O0 at the same budget."
    sheet=Sheet(1440,795,"Short admission screen  /  "+tag,description)
    sheet.text(44,54,"Latency by workload and budget",33,INK,700)
    sheet.text(44,89,"910B2   /   "+tag+"   /   synchronous wall   /   25 steady calls per cell   /   milliseconds",18,MUTED)
    sheet.badge(1115,35,125,37,"Faster",TEAL_L,TEAL)
    sheet.badge(1254,35,138,37,"Slower",ORANGE_L,ORANGE)
    for j,b in enumerate((4,6)):
        left=292+j*566
        sheet.text(left+1,139,f"{b} threads",21,INK,700)
        sheet.line(left,152,left+535,152,BLUE,2)
        for i,value in enumerate(("O0","O1","O2","O3","O3 time Δ")):
            sheet.text(left+54+i*107,180,value,16,MUTED,700,"middle")
    for pos,(s,x) in enumerate(SCENES):
        y=199+pos*62
        sheet.line(44,y-2,1392,y-2)
        sheet.text(44,y+34,name(s,x),19,INK,700)
        for j,t in enumerate((4,6)):
            left=292+j*566
            cells=[float(index[s,x,"U",l,t]["wall_ms"]) for l in range(4)]
            for i,value in enumerate(cells):
                delta=value/cells[0]-1
                color=(TEAL if delta<0 else ORANGE) if i else INK
                fill=(TEAL_L if delta<0 else ORANGE_L) if i else GRAY
                sheet.rect(left+i*107+3,y+6,101,45,fill,radius=6)
                sheet.text(left+54+i*107,y+35,f"{value:.3f}",19,color,700,"middle")
            sheet.text(left+54+4*107,y+35,f"{(cells[-1]/cells[0]-1)*100:+.1f}%",18,
                       TEAL if cells[-1]<cells[0] else ORANGE,700,"middle")
    sheet.line(44,699,1392,699)
    sheet.text(44,734,"Each cell is compared with O0 in its own row and budget. Negative time changes are improvements.",17,MUTED)
    sheet.text(44,765,"This screen is not a replicated study. A faster cell may still miss an absolute target or a 6-thread constraint.",17,MUTED)
    sheet.save(OUT/tag/"overview.svg")


def embed(tag,name,content):
    return "<!-- fast "+tag+" "+name+" -->\n"+content+"\n<!-- end fast "+tag+" "+name+" -->"


def main(tags,verify=False):
    report=(ROOT/"03_Official_Workloads_910B2_Evaluation.md").read_text()
    recovered={}
    for tag in tags:
        values,index,_,rules=tables(tag)
        overview(tag,index)
        for key,tab in values.items():
            recovered[tag+" "+key]=embed(tag,key,tab)
        summary=json.loads((OUT/tag/"decision.json").read_text())
        assert summary["failed"]==sum(int(r["passed"])==0 for r in rules)
    if verify:
        import re
        requests=re.findall(r"<!-- fast ([^\n]+?) -->",report)
        assert len(requests)==len(set(requests)) and requests
        for tag in tags:
            assert any(k.startswith(tag+" ") for k in requests),tag
        for k in requests:
            assert report.count(recovered[k])==1,k
        print("verified",len(requests),"embedded screening tables")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("tags",nargs="+")
    p.add_argument("--verify",action="store_true")
    args=p.parse_args()
    main(args.tags,args.verify)
