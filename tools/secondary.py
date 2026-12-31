"""Descriptive statistics supplementing, but never selecting, formal estimates."""
import argparse
from collections import defaultdict
import csv
import itertools
import math
import statistics as st

from design import STEADY
from estimate import paired, geometric, rank, grouped, project
from evidence import ROOT, csvin, csvout, rows, insist


def indices(records, keys):
    return {key: v for key,v in grouped(records,keys).items()}


def observations(folder):
    # Calls have already been checked against per-process clocks by collect.py.
    # Each shape occurs once in each worker. Compute trends before pooling.
    stream=csv.DictReader(rows(folder/"calls.csv.gz"))
    cells=defaultdict(list)
    strips=[]
    for (uid,shape), group in itertools.groupby(stream,lambda r:(int(r["job"]),r["shape"])):
        selected=[r for r in group if r["phase"]=="steady"]
        insist(len(selected)==STEADY and all(int(y["index"])==int(x["index"])+1
               for x,y in zip(selected,selected[1:])),uid,shape,"nonconsecutive sample")
        first=selected[0]
        family,arm=first["family"],first["arm"]
        flags=project(first,("family","shape","arm","block","job"))
        numeric=[tuple(int(r[k]) for k in ("wall_ns","device_ns","bind_ns","runner_ns")) for r in selected]
        wall=[r[0] for r in numeric]
        central=st.median(wall)
        half=len(wall)//2
        a,b=st.median(wall[:half]),st.median(wall[-half:])
        strips.append(dict(**flags,n=len(wall),median_ns=central,max_ns=max(wall),
                           beyond_twice=sum(v>central*2 for v in wall),
                           first50_ns=a,last50_ns=b,late_over_early=b/a))
        cells[family,shape,arm].extend(numeric)
    pooled=[]
    for (family,shape,arm),parts in sorted(cells.items()):
        selected=[r for r in strips if (family,shape,arm)==(r["family"],r["shape"],r["arm"])]
        wall,device,bind,runner=map(sum,zip(*parts))
        residual=[a-b for a,b,_,_ in parts]
        pooled.append(dict(family=family,shape=shape,arm=arm,n=len(parts),workers=len(selected),
                           total_wall_ns=wall,device_ns=device,bind_ns=bind,runner_ns=runner,
                           device_fraction=device/wall,bind_fraction=bind/wall,runner_fraction=runner/wall,
                           mean_residual_ns=st.fmean(residual),median_residual_ns=st.median(residual),
                           residual_p99_ns=rank(residual,.99),negative_residual=sum(v<0 for v in residual),
                           beyond_twice=sum(r["beyond_twice"] for r in selected),
                           late_over_early=geometric(r["late_over_early"] for r in selected),
                           slow_late_workers=sum(r["late_over_early"]>1 for r in selected)))
    csvout(folder/"series.csv",strips)
    csvout(folder/"windows.csv",pooled)
    return pooled


def interaction(folder, cells):
    # Log-scale ratio of ratios with shared block ids. Compute both ways.
    inputs=csvin(folder/"per-block.csv")
    by_shape=indices(inputs,("family","shape"))
    result=[]
    for (family,shape),members in sorted(by_shape.items()):
        blocks=indices(members,("block",))
        insist(sorted(map(lambda t:int(t[0]),blocks))==list(range(1,len(blocks)+1)),"missing block")
        for measure in ("wall_median_ns","device_median_ns"):
            ratios=[]
            for i in range(1,len(blocks)+1):
                lookup={x["arm"]:float(x[measure]) for x in blocks[(str(i),)]}
                a,b,c,d=[lookup[k] for k in ["U-O2-4T","U-O2-6T","U-O3-4T","U-O3-6T"]]
                ratio=(c/d)/(a/b)
                insist(math.isclose(ratio,(b/d)/(a/c)),"interaction identity")
                ratios.append(ratio)
            result.append(dict(family=family,shape=shape,metric=measure,**paired(ratios)))
    csvout(folder/"interaction.csv",result)
    summary=[]
    for (family,metric),terms in sorted(indices(result,("family","metric")).items()):
        by_block=[geometric(x["b"+str(k+1)] for x in terms) for k in range(terms[0]["blocks"])]
        summary.append(dict(family=family,metric=metric,shapes=len(terms),
                            positive=sum(t["ratio"]>1 for t in terms),**paired(by_block)))
    csvout(folder/"interaction-family.csv",summary)
    controllers=[]
    for x in cells:
        if x["arm"]!="U-O3-6T":
            continue
        n=int(x["n"])
        graphs=float(x["graphs_avg"])
        m=float(x["observed_prepared_m_avg"])
        count=int(x["observed_prepared_m_positive"])
        changes=float(x["observed_changes_avg"])
        insist(0<=m<=graphs and 0<=count<=n and m<=count*graphs/n+1e-9, x["shape"], "M accounting")
        controllers.append(dict(family=x["family"],shape=x["shape"],samples=n,graphs=graphs,avg_m=m,
                                active_calls=count,active_fraction=count/n,shell_fraction=m/graphs,
                                average_changes=changes,max_changes=int(x["observed_changes_max"]),
                                mean_skipped=float(x["observed_skipped_avg"]),owners=float(x["observed_owners_avg"])))
    insist(len(controllers)*2==len(result),"missing controllers")
    csvout(folder/"controller.csv",controllers)

def limits(folder,cells,pooled,gate):
    qwen={row["shape"]:row for row in csvin(ROOT/"audit/qwen-traffic.csv")}
    geom={row["shape"]:row for row in csvin(ROOT/"results"/gate/"geometry.csv") if row["suite"]=="bgemm"}
    detail={(w["family"],w["shape"],w["arm"]):w for w in pooled}
    decode,gemm=[],[]
    for c in cells:
        family,shape,arm=c["family"],c["shape"],c["arm"]
        work=detail[family,shape,arm]
        wall,device=float(c["wall_median_ns"]),float(c["device_median_ns"])
        insist(math.isclose(work["total_wall_ns"]/work["n"],float(c["wall_mean_ns"])),
               family,shape,arm,"different samples in primary and diagnostic statistics")
        base=dict(shape=shape,arm=arm,wall_ns=wall,device_ns=device)
        if family=="qwen":
            d={k:int(v) for k,v in qwen[shape].items() if v.isdecimal()}
            logical=d["weight_bytes"]+d["prior_kv_bytes"]
            external=max(0,logical-d["l2_bytes"])
            compute=d["projection_flops"]+d["attention_flops"]
            rate=1e9*d["batch"]*work["n"]/work["total_wall_ns"]
            row=dict(**base,batch=d["batch"],sequence=d["sequence"],tokens_s=rate,
                     logical_bytes=logical,conditional_min_bytes=external,partial_ops=compute,
                     arithmetic_intensity=compute/logical,conditional_wall_GBs=external/wall,
                     conditional_device_GBs=external/device,partial_device_TFLOPs=compute/device/1e3)
            for bandwidth in (1200,1600,2000):
                optimistic=external/bandwidth
                row.update({f"lower_{bandwidth}_ns":optimistic,
                            f"device_over_lower_{bandwidth}":device/optimistic,
                            f"wall_over_lower_{bandwidth}":wall/optimistic,
                            f"incompatible_{bandwidth}":int(device<optimistic)})
            decode.append(row)
        elif family=="bgemm":
            d={k:int(v) for k,v in geom[shape].items() if v.isdecimal()}
            f=d["flops"]
            shells=d["graphs"]
            gm=d["logical_bytes"]
            ab=d["distinct_tensor_bytes"]
            insist(shells==d["k"]*d["group_count"],shape,"BGEMM axis")
            gemm.append(dict(**base,tile=d["tile"],k=d["k"],groups=d["group_count"],loop=d["incore_loop"],
                             steps=shells,flops=f,gm_bytes=gm,distinct_bytes=ab,step_flops=f//shells,
                             wall_step_ns=wall/shells,device_step_ns=device/shells,
                             wall_TFLOPs=f/wall/1e3,device_TFLOPs=f/device/1e3,logical_device_GBs=gm/device,
                             distinct_bytes_GBs=ab/device,ops_per_interface_byte=f/gm))
    insist(len(detail)==len(cells) and decode and gemm,"missing physical work")
    csvout(folder/"decode.csv",decode)
    csvout(folder/"gemm.csv",gemm)


def main(name, gate):
    folder=ROOT/"results"/name
    cells=csvin(folder/"cells.csv")
    pooled=observations(folder)
    interaction(folder,cells)
    limits(folder,cells,pooled,gate)
    print("analyzed",len(cells),"conditions and",sum(r["n"] for r in pooled),
          "steady observations with",sum(r["negative_residual"] for r in pooled),"negative clock residuals")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("name")
    p.add_argument("--gate",default="verified")
    a=p.parse_args()
    main(a.name,a.gate)
