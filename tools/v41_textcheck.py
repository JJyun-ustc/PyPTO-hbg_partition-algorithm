"""Verify the quantitative report sections directly against paired estimates."""
import json
from evidence import ROOT,csvin
from v41_tables import md, BASE

cells=csvin(BASE/"cells.csv")
block=csvin(BASE/"blocks.csv")
mechanisms=csvin(BASE/"mechanisms.csv")
runs=csvin(BASE/"processes.csv")
all_scores=csvin(BASE/"output_checks.csv")
groups={(r["suite"],r["shape"],r["arm"],int(r["threads"])):r for r in cells}
blocks={(r["suite"],r["shape"],r["arm"],int(r["threads"]),r["block"]):r for r in block}
windows=[("qwen","m","Qwen m"),("stack","all","Stack"),("local","0","Local 0"),("local","4","Local 4"),
         ("local","32","Local 32"),("local","native","Local native"),
         *[("attention_graph",x,"PA "+x) for x in ("short","wide","ragged","many")],
         *[("bgemm_graph",x,"BGEMM "+x) for x in ("128x2x250x1","128x2x250x2","128x2x250x4","128x2x32x32")]]
packets=[("bgemm_burst","128x2x250x1","BGEMM 细"),("bgemm_burst","128x2x32x32","BGEMM 粗"),
         ("attention_burst","wide","PA wide"),("local_burst","32","Local 32")]
other=[("qwen",x,"Qwen "+x) for x in ("s","d","w")]


def ms(row,k,dec=4):
    return f'{float(row[k+"_ms"]):.{dec}f}'


def reduction(a,b,k):
    return f'{100*(1-float(b[k+"_ms"])/float(a[k+"_ms"])):+.2f}%'


def both(a,b):
    return " / ".join(reduction(a,b,k) for k in ("device","wall"))


def main_rows():
    rows=[]
    for suite,x,title in windows+other:
        a,b=groups[suite,x,"O4",4],groups[suite,x,"O4",6]
        rows.append([title,*[ms(r,k,5) for r in [a,b] for k in ("device","bind","wall")],
                     reduction(a,b,"device"),reduction(a,b,"wall"),b["m_nonzero"]+"/50"])
    return md(["单步","4T 设备","4T 绑定","4T 墙钟","6T 设备","6T 绑定","6T 墙钟","设备降幅","墙钟降幅","M 参与"],rows)


def ladder():
    rows=[]
    for s,x,title in [windows[0],windows[1],windows[4],windows[7],windows[10],windows[-1]]:
        for t in (4,6):
            l=[groups[s,x,"O"+str(i),t] for i in range(5)]
            rows.append([title,t,*[both(a,b) for a,b in zip(l,l[1:])],both(l[0],l[-1])])
    return md(["负载","T","O0→1","O1→2","O2→3","O3→4","O0→4"],rows)


def qwen():
    rows=[]
    for arm in ["O","F","ZW2","O0","O1","O2","O3","O4"]:
        for t in (4,6):
            if (arm,t)==("O",6):continue
            r=groups["qwen","m",arm,t]
            rows.append([arm,t,*[ms(r,k,5) for k in ("device","bind","wall","wall_p95","wall_cold")],
                         *[ms(blocks["qwen","m",arm,t,str(b)],"wall") for b in (1,2)]])
    return md(["臂","T","固件","绑定","墙钟","墙钟 P95","冷墙钟","B1 墙钟","B2 墙钟"],rows)


def burst():
    rows=[]
    for s,x,title in packets:
        for l in ("O2","O3","O4"):
            a,b=groups[s,x,l,4],groups[s,x,l,6]
            rows.append([title,l,*[ms(r,k,5) for r in (a,b) for k in ("device_per_step","wall_per_step")],
                         *[f'{float(r["requests_s"]):,.1f}' for r in (a,b)],reduction(a,b,"device"),
                         reduction(a,b,"wall"),f'{100*(float(b["requests_s"])/float(a["requests_s"])-1):+.2f}%'])
    return md(["包内负载","臂","4T 设备","4T 墙钟","6T 设备","6T 墙钟","4T 请求/s","6T 请求/s","设备降幅","墙钟降幅","吞吐增幅"],rows,2)


def marginal():
    rows=[]
    for s,x,title in packets:
        for t in (4,6):
            a,b,c=[groups[s,x,l,t] for l in ("O2","O3","O4")]
            unit=groups[s.replace("_burst","_graph") if s!="local_burst" else "local",x,"O4",t]
            rows.append([title,t,both(a,b),both(b,c),f'{float(unit["wall_ms"])/float(c["wall_per_step_ms"]):.3f}×',
                         ms(unit,"runner_gap"),ms(c,"runner_gap"),str(unit["gap_over_5ms"])+" / "+str(c["gap_over_5ms"]),
                         c["m_nonzero"]+"/50"])
    return md(["场景","T","O2→O3","O3→O4","单步 / 摊销","单步差额","整包差额","差额 >5 ms 次数","M 参与"],rows)


def sensitivity():
    rows=[]
    for s,x,title in windows+other+packets:
        vals=[]
        for k in ("device","wall"):
            for b in ("1","2"):
                a,z=[blocks[s,x,"O4",t,b] for t in (4,6)]
                vals.append(reduction(a,z,k))
        from math import sqrt
        z=[blocks[s,x,"O4",t,b] for b in ("1","2") for t in (4,6)]
        byblock=[]
        for m in ("device_ms","wall_ms"):
            relative=sqrt(float(z[1][m])*float(z[3][m])/(float(z[0][m])*float(z[2][m])))
            byblock.append(f"{100*(1-relative):+.2f}%")
        rows.append([title+(" ×8" if s.endswith("_burst") else ""),*vals[:2],byblock[0],*vals[2:],byblock[1]])
    return md(["场景","B1 设备","B2 设备","等权设备","B1 墙钟","B2 墙钟","等权墙钟"],rows)


def structures():
    rows=[]
    for s,x,title in windows+packets:
        r=next(a for a in mechanisms if a["suite"]==s and a["shape"]==x and a["threads"]=="6")
        rows.append([title+(" ×8" if s.endswith("_burst") else ""),r["graphs"],r["nodes"],r["stored"],
                     r["groups2"]+" → "+r["groups3"],r["csr2"]+" → "+r["csr3"],
                     r["early2"]+" → "+r["early3"],r["early_delta"],r["m4"],r["polls4"]])
    return md(["场景","壳","逻辑节点","存储节点","释放组 O2→3","CSR O2→3","提前 O2→3","提前增量","O4 M 壳","M 轮询"],rows)


def flat_compare():
    rows=[]
    for s,x,title in windows:
        if not s.endswith("_graph"):continue
        for t in (4,6):
            a=groups[s.replace("_graph","_flat"),x,"Flat",t]
            b=groups[s,x,"O0",t]
            c=groups[s,x,"O4",t]
            rows.append([title,t,ms(a,"wall"),ms(b,"wall"),ms(c,"wall"),both(a,c),both(b,c)])
    return md(["负载","T","Flat 墙钟","Graph O0 墙钟","Graph O4 墙钟","Flat→O4","O0→O4"],rows)

def verify():
    report=next(ROOT.glob("03_*.md")).read_text()
    for builder in [main_rows, ladder, qwen, burst, marginal, flat_compare, structures, sensitivity]:
        table=builder()
        assert report.count(table)==1, builder.__name__
    gross=json.loads((ROOT/"raw/v41/study_v41/complete.json").read_text())["elapsed_s"]
    seconds=sum(float(r["seconds"]) for r in runs)
    assert f"{seconds:.2f} s" in report and f"{gross:.2f} s" in report
    assert f"{len(all_scores):,} 项" in report
    assert sum(int(x["calls"]) for x in runs)==12122
    for path in [ROOT/"README.md",*ROOT.glob("0[1234]_*.md")]:
        assert "@@" not in path.read_text()
    ratios=csvin(BASE/"comparisons.csv")
    fine=[r for r in ratios if r["suite"]=="bgemm_graph" and r["kind"]=="threads" and r["b"]=="O4"]
    grid=["128x2x250x1","128x2x250x2","128x2x250x4","128x2x32x32"]
    rates={r["shape"]:float(r["device_speedup"]) for r in fine}
    assert "、".join(f"{rates[x]:.3f}×" for x in grid) in report
    for r in ratios:
        if r["kind"]=="packet_per_step" and r["b"]=="O4" and r["b_threads"]=="6":
            assert f'{float(r["wall_speedup"]):.3f}×' in report
    print("Checked eight report tables, process totals and unrounded speed ratios")


if __name__=="__main__":
    verify()
