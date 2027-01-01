"""Render paper tables and verify the numbers embedded in the published report."""
import argparse
import math
import re

from design import arms, name, HISTORY, STEADY, WARM
from evidence import ROOT, SHAPES, csvin, insist
from estimate import contrasts, geometric
from figures import FAMILIES, interval

DOCUMENT=ROOT/"03_Official_Workloads_910B2_Evaluation.md"
WALL="wall_median_ns"


def table(headers,values,text=1):
    def line(row):
        insist(len(row)==len(headers),"column mismatch",row)
        return "|"+"|".join(str(x) for x in row)+"|"
    body=[line(headers),line(["---"]*text+["---:"]*(len(headers)-text))]
    body.extend(line(r) for r in values)
    insist(len(body)>2,"empty table",headers)
    return "\n".join(body)


def axis(what):
    return SHAPES[next(s for f,_,_,s in FAMILIES if f==what)]


def us(ns,precision=2):
    return "—" if ns=="" else f"{float(ns)*1e-3:,.{precision}f}"


def ms(ns):
    return f"{float(ns)*1e-6:.3f}"


def percent(n):
    return f"{100*float(n):.2f}%"


def med(r):
    return f'{float(r["ratio"]):.4f}'


def ratio(r,prefix=""):
    q,a,b=interval(r,prefix)
    return f"{q:.4f} [{a:.4f}, {b:.4f}]"


def labels(family):
    return [name(label,l,b,s) for s,label,l,b in arms(family)]


def index(directory,filename,columns):
    vals=csvin(directory/(filename+".csv"))
    x={tuple(r[k] for k in columns.split()):r for r in vals}
    insist(len(vals)==len(x),filename,"repeated report cell")
    return x


class Paper:
    def __init__(self,study):
        self.path=ROOT/"results"/study
        self.cells=index(self.path,"cells","family shape arm")
        self.pairs=index(self.path,"paired","family shape contrast metric")
        self.families=index(self.path,"by-family","family contrast metric")
        self.ctrl=index(self.path,"controller","family shape")
        self.weak=index(self.path,"weakest","family metric")
        self.interaction=index(self.path,"interaction","family shape metric")
        self.ia_f=index(self.path,"interaction-family","family metric")
        self.steps=csvin(self.path/"transition.csv")
        self.workers=csvin(self.path/"workers.csv")
        self.checks=csvin(self.path/"checks.csv.gz")
        self.blocks,={int(x["n_workers"]) for x in self.cells.values()}
        self.n=self.blocks*STEADY
        insist(all(int(x["n"])==self.n and int(x["n_verified"])==self.blocks for x in self.cells.values()),
               "dose mismatch")
        insist(set(self.cells)=={(f,s,a) for f,c,l,g in FAMILIES for s in axis(f) for a in labels(f)},
               "conditions differ from design")

    def activity(self):
        data=[]
        for family,code,_,_ in FAMILIES:
            members=[r for (f,s,a),r in self.cells.items() if f==family]
            work=[r for r in self.workers if r["family"]==family]
            checks=[r for r in self.checks if r["family"]==family]
            size=sum(int(w["invocations"]) for w in work)
            verified=sum(int(v["n_verified"]) for v in members)
            insist(len(checks)==sum(int(w["checks"]) for w in work) and
                   all(r["passed"]=="True" for r in checks),"different oracle count",code)
            insist(size==len(members)*self.blocks*(1+WARM+STEADY) and
                   len(work)==sum(int(x["n_cold"]) for x in members),"invocation count",family)
            data.append([code,len(members),len(work),f"{size:,}",f"{len(members)*self.n:,}",
                         f"{verified:,}",f"{len(checks):,}",f'{sum(int(x["n"]) for x in checks):,}',
                         f'{max(float(x["maximum"]) for x in checks):.6g}',
                         f'{max(int(x["peak_sample_bytes"]) for x in members)/(1<<30):.2f}'])
        return table(["负载","条件格","进程","调用","稳态","末次校验","输出比较","元素","最大绝对差","占用 GiB"],data)

    def times(self,family,shape,full=False):
        stats=[]
        columns=("中位数","均值","P99","设备中位数")
        for arm in labels(family):
            cell=self.cells[family,shape,arm]
            values=[us(cell[k]) for k in (WALL,"wall_mean_ns","wall_p99_ns","device_median_ns")]
            row=[arm,cell["n_cold"],us(cell["cold_bind_ns"]),us(cell["initial_bind_ns"]),
                 us(cell["bind_median_ns"]),*values]
            if full:
                row.extend([us(cell["max_wall_ns"]),f'{float(cell["max_error"]):.5g}'])
            stats.append(row)
        more=["最长稳态","最大绝对差"] if full else []
        return table(["版本","冷 n","冷 bind","首次 bind","热 bind",*columns,*more],stats)

    def qwen(self):
        data=[]
        for a in labels("qwen"):
            cells=[self.cells["qwen",shape,a] for shape in axis("qwen")]
            cfg=a.split("-")[0]
            t=a.split("-")[-1]
            if cfg=="U":
                n=a.split("-")[1][-1]
                key=f"O{n}_to_O3_{t}"
                if int(n)==1:
                    # Use the product within the same block, never multiply interval endpoints.
                    rows=[]
                    for u,v in ((1,2),(2,3)):
                        rows.append(self.families["qwen",f"O{u}_to_O{v}_{t}",WALL])
                    comparison=geometric([float(rows[0]["b"+str(i)])*float(rows[1]["b"+str(i)])
                                          for i in range(1,self.blocks+1)])
                elif int(n)==3:
                    comparison=1
                else:
                    comparison=float(self.families["qwen",key,WALL]["ratio"])
            else:
                comparison=float(self.families["qwen",f"{cfg}_to_O3_{t}",WALL]["ratio"])
            data.append([a,*[ms(r[WALL]) for r in cells],f"{comparison:.4f}"])
        return table(["版本",*axis("qwen"),"相对同预算 O3 的时长比"],data)

    def historical(self):
        data=[]
        for a in HISTORY:
            group=[]
            for t in (4,6):
                key=("qwen",a+"_to_O3_"+str(t)+"T",WALL)
                group.append(ratio(self.families[key]) if key in self.families else "—")
            scale="—" if a=="O" else ratio(self.families["qwen","scaling_"+a,WALL])
            data.append([a,*group,scale])
        return table(["历史参照","4T 参照 / U-O3","6T 参照 / U-O3","历史版自身 4T / 6T"],data)

    def summary(self,family):
        rows=[]
        flat=family in ("attention","bgemm")
        for shape in axis(family):
            row=[shape]
            if flat:
                row+=[us(self.cells[family,shape,f"Flat-{t}T"][WALL]) for t in (4,6)]
            for arm in ("U-O0-4T","U-O0-6T","U-O3-4T","U-O3-6T"):
                row.append(us(self.cells[family,shape,arm][WALL]))
            row+=[us(self.cells[family,shape,"U-O3-6T"]["wall_p99_ns"]),
                  ratio(self.pairs[family,shape,"scaling_U-O3",WALL])]
            rows.append(row)
        extra=["Flat 4T","Flat 6T"] if flat else []
        return table(["配置",*extra,"O0 4T","O0 6T","O3 4T","O3 6T","O3 6T P99","O3 扩展比"],rows)

    def ablation(self):
        content=[]
        for f,code,_,_ in FAMILIES:
            for t in (4,6):
                terms=[self.families[f,f"O{a}_to_O{b}_{t}T",WALL] for a,b in ((0,1),(1,2),(2,3),(0,3))]
                check=math.prod(float(x["ratio"]) for x in terms[:3])
                insist(math.isclose(check,float(terms[-1]["ratio"])),f,t,"non-telescoping ablation")
                content.append([f"{code} {t}T",*[ratio(r) for r in terms]])
        return table(["负载与预算","O0 → O1","O1 → O2","O2 → O3","O0 → O3"],content)

    def scaling(self):
        result=[]
        for f,code,_,_ in FAMILIES:
            changes=[self.families[f,f"scaling_U-O{i}",WALL] for i in (2,3)]
            interaction=self.ia_f[f,WALL]
            insist(math.isclose(float(interaction["ratio"]),float(changes[1]["ratio"])/float(changes[0]["ratio"])),
                   f,"interaction mismatch")
            m=[self.ctrl[f,s] for s in axis(f)]
            active=f'{sum(int(r["active_calls"]) for r in m):,} / {sum(int(r["samples"]) for r in m):,}'
            # Aggregate all the shell instances, preserving the different number of shells per call.
            total=sum(int(r["samples"])*float(r["graphs"]) for r in m)
            actual=sum(round(int(r["samples"])*float(r["avg_m"])) for r in m)
            insist(0<=actual<=total,f,"shell fraction")
            result.append([code,*[ratio(r) for r in changes],ratio(interaction),active,percent(actual/total)])
        return table(["负载","O2 扩展比","O3 扩展比","O3 / O2 扩展比","M 有活跃工作 / 调用","M 物化壳占比"],result)

    def minima(self):
        result=[]
        for f,code in [(f,t) for f,t,_,_ in FAMILIES]+[("all","全部")]:
            r=self.weak[f,WALL]
            result.append([code,r["shapes"],r["below_one"],r["adverse"],r["interval_below_one"],
                           r["interval_above_one"],r["worst_shape"],f'{float(r["worst"]):.4f}',
                           f'[{float(r["minimum_lo"]):.4f}, {float(r["minimum_hi"]):.4f}]'])
        return table(["负载","配置","比值 < 1","比值 ≤ 0.995","上端 < 1","下端 > 1","最弱配置","最小比","最小量区间"],result)

    def transition(self,main):
        content=[]
        for row in self.steps:
            focus="incore_loop" in row["axes"].split()
            if main!=focus:
                continue
            ident=row["incore_loop"] if main else row["shape"]
            content.append([ident,row["shells"],f'{float(row["step_flops"])/1e6:.4f}',
                            us(row["wall4_per_shell_ns"],3),us(row["wall6_per_shell_ns"],3),
                            ratio(row,"scaling_U-O3_"),
                            f'{float(row["scaling_U-O2_ratio"]):.4f}',f'{float(row["interaction_ratio"]):.4f}',
                            percent(row["active_fraction"]),percent(row["shell_fraction"])])
        return table(["loop" if main else "配置","壳","MFLOP / 壳","4T μs / 壳","6T μs / 壳",
                      "O3 扩展比","O2 扩展比","双重比","M 活跃","M 壳占比"],content)

    def binding(self):
        data=[]
        timeline=index(self.path,"temporal","family shape arm")
        for f,code,_,_ in FAMILIES:
            for budget in (4,6):
                arm=f"U-O3-{budget}T"
                selected=[self.cells[f,x,arm] for x in axis(f)]
                trace=[timeline[f,x,arm] for x in axis(f)]
                def span(label):
                    values=[float(r[label])/1e3 for r in selected if r[label]!=""]
                    return "—" if not values else f"{min(values):,.2f}" if len(values)==1 else (
                        f"{min(values):,.2f}–{max(values):,.2f}")
                total=sum(int(r["n"]) for r in selected)
                hits=sum(int(r["n_hits"]) for r in selected)
                flagged=sum(int(r["tail_observations"]) for r in trace)
                missed=sum(int(r["tail_misses"]) for r in trace)
                data.append([f"{code} {budget}T",sum(int(r["n_cold"]) for r in selected),
                             span("cold_bind_ns"),span("initial_bind_ns"),span("bind_median_ns"),span("bind_p99_ns"),
                             f"{hits:,} / {total:,}",f"{missed:,} / {flagged:,}"])
        return table(["O3 负载","冷样本","冷 bind","首次 bind","热 bind","热 bind P99","命中 / 总稳态","尾部 miss / 尾部"],data)

    def all(self):
        return dict(population=self.activity(),qwen=self.qwen(),history=self.historical(),
                    stack=self.times("stack","all"),local=self.summary("local"),
                    attention=self.summary("attention"),default=self.times("bgemm","128x2x250x4"),
                    ablation=self.ablation(),scaling=self.scaling(),weakest=self.minima(),
                    loop=self.transition(True),rest=self.transition(False),binding=self.binding())

    def detail(self):
        text=["# 全部实测条件与同块比较",
              f"共 {len(self.cells)} 格。每行合并 {self.blocks} 个独立进程中的 {self.n} 次稳态调用。"
              f"每配置每进程只在序列末次进行完整数值核对，共 {self.blocks} 次。各表时间单位都是 μs。",
              "冷 n 是该配置位于进程首位的次数。冷 bind 只取这些样本，首次 bind 包括该配置本进程内首次出现。"
              "两者和热 bind 都报告中位数。主时钟为同步 Wall，设备时长只列中位数。"
              "最大绝对差仅覆盖实际检查的输出，分级按原比较器判定。",
              "比值为同一块内参照和候选的稳态统计量相除，再对块取几何均值。"
              "主指标区间为反向双块描述性 95% 区间。均值比和 P99 比都先分块，不能用两个合并单元直接相除。"
              "原 O 没有 6T。缺失的冷样本以长横线标出。",
              "[交互定位](index.html) · [逐调用](calls.csv.gz) · [逐格](cells.csv) · [逐块](per-block.csv) · [配对](paired.csv)"]
        n_times=0
        n_effects=0
        for f,code,label,suite in FAMILIES:
            text.append(f"## {code}　{label}")
            for shape in SHAPES[suite]:
                text.append(f"### {code}　{shape}")
                text.append(self.times(f,shape,True))
                n_times+=len(labels(f))
                parts=[]
                for contrast,ref,new in contrasts(f):
                    wall,average,p99,device=[self.pairs[f,shape,contrast,k] for k in
                                              (WALL,"wall_mean_ns","wall_p99_ns","device_median_ns")]
                    parts.append([ref+" → "+new,ratio(wall),wall["wins"],med(average),med(p99),med(device)])
                    n_effects+=1
                text.append(table(["参照 → 候选","中位数比","胜块","均值比","P99 比","设备中位数比"],parts))
        insist(n_times==len(self.cells) and n_effects==len([r for r in self.pairs if r[-1]==WALL]),
               "incorrect detail count")
        (self.path/"detail.md").write_text("\n\n".join(text)+"\n",encoding="utf-8")
        print(n_times,"conditions",n_effects,"comparisons in detail.md")


def marker(key,data):
    return f"<!-- measured {key} -->\n\n{data}\n\n<!-- end measured {key} -->"


def main(args):
    insist(args.study.isidentifier(),"invalid study")
    report=Paper(args.study)
    tables=report.all()
    if args.show:
        for k in args.show:
            print(marker(k,tables[k]))
    elif args.verify:
        insist(args.study=="study1","verify applies to the published study")
        text=DOCUMENT.read_text()
        found=re.findall(r"<!-- measured (\w+) -->",text)
        insist(len(found)==len(tables) and set(found)==set(tables),"missing or duplicate tables",found)
        for k,v in tables.items():
            insist(text.count(marker(k,v))==1,"different from published cells",k)
        print("verified",len(found),"measured tables in report 03")
    else:
        report.detail()
        (report.path/"paper-tables.md").write_text("\n\n".join(marker(k,v) for k,v in tables.items())+"\n")


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("study")
    tools=parser.add_mutually_exclusive_group()
    tools.add_argument("--verify",action="store_true")
    tools.add_argument("--show",nargs="+")
    main(parser.parse_args())
