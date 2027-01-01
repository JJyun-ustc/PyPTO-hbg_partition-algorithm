"""Make the full device/bind/wall tables for the camera-ready report."""
import argparse
from statistics import median
from pathlib import Path
from evidence import ROOT, csvin

BASE=ROOT/"results/v41"
LEVELS=("O0","O1","O2","O3","O4")
LABELS={"qwen":"W1　Qwen3-14B","stack":"W2A　DeepSeek 43 层栈","local":"W2B　DeepSeek 单卡 Local",
        "attention_graph":"W3　PagedAttention-Unroll","bgemm_graph":"W4　BGEMM",
        "bgemm_burst":"W4　BGEMM 连续 8 步","attention_burst":"W3　PA 连续 8 步",
        "local_burst":"W2B　Local 连续 8 步"}


def md(head,body,first=1):
    data=[head,["---" if i<first else "---:" for i in range(len(head))],*body]
    assert all(len(row)==len(head) for row in data)
    return "\n".join("| "+" | ".join(str(x) for x in r)+" |" for r in data)


def pct(r,f):
    return f'{float(r[f+"_reduction_pct"]):+.2f}%'


def build():
    cells=csvin(BASE/"cells.csv")
    cross=csvin(BASE/"comparisons.csv")
    mech=csvin(BASE/"mechanisms.csv")
    schemes={}
    indices={}
    for r in cells:
        name=r["suite"].replace("_flat","_graph")
        scene=(name,r["shape"])
        if r["shape"] not in schemes.setdefault(name,[]):
            schemes[name].append(r["shape"])
        key=scene+(r["arm"],int(r["threads"]))
        assert key not in indices
        indices[key]=r
    text=["# 全部配对主表　·　HBG-Unified v4.1",
          "[报告正文](../../03_Official_Workloads_910B2_Evaluation.md) · [交互浏览器](index.html) · [全精度主表](cells.csv) · [分块值](blocks.csv) · [原始调用](calls.csv.gz)",
          "每项时间单位为 ms，取 B1 和 B2 各 25 个稳态样本合并后的中位数。列中数字均为整次启动。K8 吞吐另列，每次含 8 个独立请求。正降幅代表耗时缩短。空格表示未设计该档。O 为历史基线，O0–O4 属于 U 同一个二进制。M 列为 6T 条件下确实由 M 物化过壳的稳态调用次数。"]
    emitted=0
    for suite,heading in LABELS.items():
        text.append("## "+heading)
        body=[]
        for shape in schemes[suite]:
            for arm in ("O","F","ZW2","Flat",*LEVELS):
                vals=[indices.get((suite,shape,arm,t)) for t in (4,6)]
                if not any(vals):
                    continue
                emitted+=sum(v is not None for v in vals)
                row=[shape,arm]
                for v in vals:
                    row.extend([f'{float(v[k+"_ms"]):.5f}' if v else "—" for k in ("device","bind","wall")])
                a,b=vals
                row.append(f'{100*(1-float(b["wall_ms"])/float(a["wall_ms"])):+.2f}%' if a and b else "—")
                row.append(b["m_nonzero"]+"/50" if b and arm=="O4" else "—")
                body.append(row)
        text.append(md(["档位","臂","4T device","4T bind","4T wall","6T device","6T bind","6T wall","6T 墙钟降幅","M 参与"],body,2))
    assert emitted==len(cells)==209
    text.append("## 连续 8 步的摊销与吞吐")
    text.append("每请求墙钟为整次墙钟除以 8，吞吐为 8,000 除以整次墙钟毫秒。摊销速度比的分子是同一形状、同一级别及同一预算的单步同步墙钟。")
    body=[]
    for r in cross:
        if r["kind"]!="packet_per_step":continue
        c=indices[r["suite"],r["shape"],r["b"],int(r["b_threads"])]
        body.append([r["suite"].split("_")[0],r["shape"],r["b"],r["b_threads"],
                     f'{float(c["device_per_step_ms"]):.6f}',f'{float(c["wall_per_step_ms"]):.6f}',
                     f'{float(c["requests_s"]):,.1f}',f'{float(r["wall_speedup"]):.3f}×',
                     f'{float(c["runner_gap_ms"]):.5f}',str(c["gap_over_5ms"])+"/50"])
    assert len(body)==24
    text.append(md(["套件","档位","级别","T","device / 请求","wall / 请求","请求 / s","摊销比","runner 差额","差额 >5 ms"],body,3))
    text.append("## 各增量的同线程耗时降幅")
    text.append("每格依次为固件 / 绑定 / 墙钟。每项独立计算为 100 × (1 − 新 / 旧)。W1 s、d、w 未采集 O1，故相邻比较保留空缺。")
    contrasts={(r["suite"],r["shape"],int(r["b_threads"]),r["b"]):r for r in cross if r["kind"]=="incremental"}
    body=[]
    for suite in LABELS:
        for shape in schemes[suite]:
            for t in (4,6):
                row=[suite,shape,t]
                for l in LEVELS[1:]:
                    x=contrasts.get((suite,shape,t,l))
                    row.append(" / ".join(pct(x,k) for k in ("device","bind","wall")) if x else "—")
                body.append(row)
    text.append(md(["套件","档位","T","O0→1","O1→2","O2→3","O3→4"],body,2))
    text.append("## 跨壳实际边和提前交付")
    text.append("来自独立审计调用，未混进计时。CSR 以最终展开后的源结点和目标组去重。提前交付统计相邻 Graph 在前壳进入 join 之前的成员发布。模变换在这些录制上未生效，故提前交付差值只归给 O3 整组。")
    text.append(md(["套件","档位","T","壳数","CSR O2","CSR O3","提前 O2","提前 O3","提前差值","模消边","模字节","O4 M 壳","O4 M 轮询"],
                   [[r[k] for k in ("suite","shape","threads","graphs","csr2","csr3","early2","early3","early_delta",
                                    "rename_removed","renamed_bytes","m4","polls4")] for r in mech],2))
    return "\n\n".join(text)+"\n"


if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("--check",action="store_true")
    options=ap.parse_args()
    target=BASE/"tables.md"
    data=build()
    if options.check:
        assert target.read_text()==data
        print("Full table matches all 209 paired cells")
    else:target.write_text(data)
