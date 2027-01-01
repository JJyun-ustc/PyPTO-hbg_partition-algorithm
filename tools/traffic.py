"""Report hardware coverage and traffic bounds separately from the paired estimates."""
import argparse
import math
import statistics as st

from counters import CASES
from evidence import ROOT, csvin, csvout, insist
from ink import Sheet, INK, MUTED, TEAL, BLUE, GRAY


def one(rows,field,value):
    found,=[r for r in rows if r[field]==value]
    return found


def audit(folder,gate):
    caps=csvin(folder/"bounds.csv")
    coverage=csvin(folder/"coverage.csv")
    calibration=csvin(folder/"clocks.csv")
    detail=csvin(folder/"channels.csv.gz")
    windows=csvin(folder/"windows.csv")
    routes=csvin(ROOT/"results"/gate/"axes.csv")
    decode=csvin(ROOT/"audit/qwen-traffic.csv")
    for c in calibration:
        point=c["point"]
        suite,shape,t,l=CASES[point]
        samples=[r for r in detail if r["point"]==point]
        steady=[r for r in windows if r["point"]==point and int(r["steady"])]
        contained=[r for r in coverage if r["point"]==point]
        bins=[r for r in caps if r["point"]==point]
        series=one(contained,"method","series")
        main=one(contained,"method","inside")
        n=len(steady)
        periods=[int(x["ns"]) for x in samples]
        insist(len(periods)==int(c["timestamps"])-1 and n==int(bins[0]["calls"]) and n>0,
               point,"capture sizes")
        full=int(steady[-1]["end_ns"])-int(steady[0]["begin_ns"])
        running=sum(int(r["end_ns"])-int(r["begin_ns"]) for r in steady)
        insist(full==int(series["span_ns"]) and running==int(main["inside_ns"]),point,"time base")
        demand=distinct=logical=""
        if suite=="qwen":
            geom=one(decode,"shape",shape)
            logical=int(geom["weight_bytes"])+int(geom["prior_kv_bytes"])
            demand=max(0,logical-int(geom["l2_bytes"]))
        else:
            geom=one(routes,"shape",shape)
            logical=int(geom["logical_bytes"])
            distinct=int(geom["distinct_tensor_bytes"])
        key=dict(point=point,suite=suite,shape=shape,level=l,threads=t,
                 train_calls=n,train_ns=full,worker_ns=running,run_fraction=running/full,
                 offsets_drift_ns=c["offset_drift_ns"],profiled_wall_ns=st.median(int(x["wall_ns"]) for x in steady),
                 nominal_period_ns=1e9/float(c["recorded_rate_hz"]),median_period_ns=st.median(periods),
                 complete_bins=int(main["samples"]),calls_with_complete_bins=int(main["calls"]),
                 inside_coverage=main["covered_fraction"],inside_GBs=main["total_GBs"],
                 train_complete_bins=series["samples"],train_coverage=series["covered_fraction"],
                 train_observed_GBs=series["total_GBs"],logical_bytes=logical,
                 distinct_tensor_bytes=distinct,conditional_min_read_bytes=demand)
        prior=None
        for r in sorted(bins,key=lambda r:int(r["margin_ns"])):
            low=int(r["min_read"])+int(r["min_write"])
            high=int(r["max_read"])+int(r["max_write"])
            insist(0<=low<=high and math.isclose(low/n,float(r["min_bytes_per_call"])) and
                   math.isclose(high/n,float(r["max_bytes_per_call"])),point,"byte bound")
            if prior:
                insist(low<=prior[0] and high>=prior[1],point,"unstable interval inclusion")
            else:
                insist(int(r["margin_ns"])==0 and low==int(series["read_bytes"])+int(series["write_bytes"]),
                       point,"whole bins differ")
            prior=(low,high)
            a,b=int(r["min_read"])/n,int(r["max_read"])/n
            yield dict(**key,alignment_margin_ns=int(r["margin_ns"]),
                       read_lower_B=a,read_upper_B=b,
                       total_lower_B=low/n,total_upper_B=high/n,
                       train_lower_GBs=low/full,train_upper_GBs=high/full,
                       read_over_conditional_min_low=a/demand if demand else "",
                       read_over_conditional_min_high=b/demand if demand else "",
                       incompatible_with_read_min=int(b<demand) if demand else "")


def sampled_calls(folder):
    """Show which steady calls contribute complete intervals, including long-tail selection."""
    intervals=csvin(folder/"channels.csv.gz")
    windows=csvin(folder/"windows.csv")
    summary=csvin(folder/"coverage.csv")
    for row in summary:
        if row["method"]!="inside":
            continue
        point=row["point"]
        population=[w for w in windows if w["point"]==point and int(w["steady"])]
        selected=[x for x in intervals if x["point"]==point and int(x["steady"])]
        totals=[]
        wall=[int(w["wall_ns"]) for w in population]
        for w in population:
            i=w["index"]
            samples=[s for s in selected if s["call"]==i]
            begin,end=int(w["begin_ns"]),int(w["end_ns"])
            for s in samples:
                insist(begin<=int(s["begin_ns"])<int(s["end_ns"])<=end,point,i,"sample outside individual call")
            total=sum(int(s["ns"]) for s in samples)
            totals.append(total)
            insist(total<=end-begin,point,i,"implausible coverage")
            yield dict(point=point,index=i,wall_ns=w["wall_ns"],device_ns=w["device_ns"],
                       descending_wall_rank=1+sum(v>int(w["wall_ns"]) for v in wall),
                       wall_over_median=int(w["wall_ns"])/st.median(wall),
                       bins=len(samples),covered_ns=total,covered_fraction=total/(end-begin),
                       bins_2ms=sum(int(s["margin_ns"])>=2000000 for s in samples))
        insist(len(population)==101 and sum(t>0 for t in totals)==int(row["calls"]) and
               sum(totals)==int(row["sample_ns"]),point,"call selection totals")


def figures(folder):
    data=list(csvin(folder/"traffic.csv"))
    cases=[x["point"] for x in data if not int(x["alignment_margin_ns"])]
    height=255+95*len(cases)
    title="What the HBM counter can resolve"
    fig=Sheet(1320,height,title,"Two distinct denominators. The first fraction is the observed run time "
              "in the 101-call train. The second is the fraction of run time covered by complete hardware intervals.")
    fig.text(40,49,title,31,INK,700)
    fig.text(40,83,"Independent profiles    /    complete intervals only    /    100 Hz requested    /    101 calls after warmup",18,MUTED)
    fig.line(40,104,1280,104)
    fig.text(42,139,"Workload and budget",17,MUTED,700)
    for x,label in [(402,"Run / train"),(754,"Inside / run")]:
        fig.text(x,139,label,17,MUTED,700)
    fig.text(1266,139,"Calls covered",17,MUTED,700,"end")
    for i,point in enumerate(cases):
        y=163+i*95
        sample=one([x for x in data if int(x["alignment_margin_ns"])==0],"point",point)
        family="Qwen m" if sample["suite"]=="qwen" else "BGEMM loop "+sample["shape"].split("x")[-1]
        title=f'{family}   /   O{sample["level"]} {sample["threads"]}T'
        fig.text(42,y+23,title,19,INK,700)
        fig.text(42,y+52,f'{float(sample["profiled_wall_ns"])/1e6:.3f} ms median profiled wall',16,MUTED)
        for x,ratio,color in [(402,float(sample["run_fraction"]),BLUE),(754,float(sample["inside_coverage"]),TEAL)]:
            fig.rect(x,y+12,220,17,GRAY,radius=3)
            if ratio:
                fig.rect(x,y+12,220*ratio,17,color,radius=3)
            fig.text(x+302,y+27,f"{ratio*100:.1f}%",18,color,700,"end")
        fig.text(1266,y+25,f'{sample["calls_with_complete_bins"]} / {sample["train_calls"]}',21,INK,700,"end")
        label=f'{int(sample["complete_bins"])} intervals' if int(sample["complete_bins"]) else "No inside rate"
        fig.text(1266,y+53,label,16,MUTED,400,"end")
        fig.line(40,y+73,1280,y+73)
    fig.text(40,height-55,"Run / train includes synchronization in each run. The train also includes reset copies and gaps between runs.",17,MUTED)
    fig.text(40,height-26,"Inside / run excludes every bin crossing a call boundary. Coverage cannot identify a peak or a sustained bandwidth limit.",17,MUTED)
    fig.save(folder/"coverage.svg")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("tag")
    p.add_argument("--gate",default="verified")
    args=p.parse_args()
    folder=ROOT/"results"/args.tag
    evidence=list(audit(folder,args.gate))
    csvout(folder/"traffic.csv",evidence)
    csvout(folder/"coverage-calls.csv",list(sampled_calls(folder)))
    figures(folder)
    print(len(evidence),"profile volume bounds cross-checked")
