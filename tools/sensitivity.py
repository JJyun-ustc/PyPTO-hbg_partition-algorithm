"""Preregistered sensitivity diagnostics. No trimming, model fitting or timing decisions."""
import argparse
import csv
import itertools
import math
from collections import Counter
from statistics import fmean

from design import STEADY, WARM
from estimate import geometric, paired, rank
from evidence import ROOT, SHAPES, csvin, csvout, insist, rows

SCALING="scaling_U-O3"
METRICS=("wall_median_ns","wall_mean_ns","wall_p99_ns","device_median_ns")
DOSES={"O0_to_O3_4T","O0_to_O3_6T",SCALING,"flat_to_O3_4T","flat_to_O3_6T","O_to_O3_4T"}
FAMILIES=("qwen","stack","local","attention","bgemm")
EXPECTED={(s.split("_")[0],t) for s,shapes in SHAPES.items() for t in shapes}
LENGTH=1+WARM+STEADY
MARKS=(1,1+WARM,2+WARM,16,32,64,LENGTH)


def key(row):
    return row["family"],row["shape"]


def vector(row):
    return [float(row[f"b{i+1}"]) for i in range(int(row["blocks"]))]


def check(x,y,*label):
    insist(math.isclose(x,float(y),rel_tol=1e-11),label,x,y)


def population(cells,metric,family):
    """Use the exact same two-block draws across all shapes, including the minimum."""
    g=[r for r in cells if r["contrast"]==SCALING and r["metric"]==metric and
       (family=="all" or r["family"]==family)]
    g.sort(key=key)
    expected={i for i in EXPECTED if family in (i[0],"all")}
    insist(g and len(g)==len(expected) and {key(r) for r in g}==expected,"incomplete scope",metric,family)
    ratios=[float(x["ratio"]) for x in g]
    units=[]
    for x in g:
        logs=list(map(math.log,vector(x)))
        points=[fmean(pair) for pair in zip(logs[::2],logs[1::2],strict=True)]
        units.append(points)
        check(math.exp(fmean(points)),x["ratio"],"pair mean",key(x))
    n=len(units[0])
    insist(all(len(u)==n for u in units),"pair census")
    draws=itertools.product(range(n),repeat=n)
    points=list(range(n))
    def outcome(method,choice):
        scores=[math.exp(fmean(series[i] for i in choice)) for series in units]
        low=min(scores)
        worst=g[scores.index(low)]
        return dict(family=family,metric=metric,kind=method,draw=" ".join(str(i+1) for i in choice),
                    shapes=len(g),minimum=low,weakest_family=worst["family"],weakest_shape=worst["shape"],
                    tied_minima=sum(x==low for x in scores),below_one=sum(x<1 for x in scores),
                    adverse=sum(x<=.995 for x in scores),improved=sum(x>=1.005 for x in scores))
    point=outcome("all",points)
    trials=[outcome("resample",t) for t in draws]
    omitted=([outcome("omit",points[:i]+points[i+1:]) for i in points] if n>1 else [])
    lows=[v["minimum"] for v in trials]
    deletion=[v["minimum"] for v in omitted]
    check(point["minimum"],min(ratios),metric,family)
    summary=dict(family=family,metric=metric,shapes=len(g),pairs=n,resamples=len(lows),
                 gm=geometric(ratios),worst=point["minimum"],worst_family=point["weakest_family"],
                 worst_shape=point["weakest_shape"],best=max(ratios),below_one=point["below_one"],
                 adverse=point["adverse"],improved=point["improved"],
                 interval_below_one=sum(float(r["hi"])<1 for r in g),
                 interval_above_one=sum(float(r["lo"])>1 for r in g),
                 near_one=sum(abs(x-1)<.005 for x in ratios),
                 minimum_lo=rank(lows,.025),minimum_hi=rank(lows,.975),
                 all_nonnegative_draws=sum(x>=1 for x in lows),
                 deletion_low=min(deletion,default=""),deletion_high=max(deletion,default=""))
    return summary,[point,*trials,*omitted]


def sequence(folder):
    """Only materialize cumulative wall durations and selected immutable worker keys."""
    stream=csv.DictReader(rows(folder/"calls.csv.gz"))
    runs={}
    cold=Counter()
    for (job,shape),items in itertools.groupby(stream,lambda x:(int(x["job"]),x["shape"])):
        group=list(items)
        a=group[0]
        k=(*key(a),a["arm"],int(a["block"]))
        idx=int(a["position"])
        insist(len(group)==LENGTH and k not in runs and bool(int(a["process_first"]))==(idx==0)
               and all(int(r["index"])==i and int(r["wall_ns"])>0 for i,r in enumerate(group)),
               "missing or reordered calls",job,shape)
        costs=list(itertools.accumulate(int(r["wall_ns"]) for r in group))
        runs[k]=(job,idx,costs)
        cold[k[:-1]]+=int(idx==0)
    for cell in csvin(folder/"cells.csv"):
        k=(*key(cell),cell["arm"])
        insist(cold[k]==int(cell["n_cold"]),k,"cold denominator")
    return runs


def compare(row,runs):
    name=key(row)
    pairs=vector(row)
    a,b=row["reference"],row["candidate"]
    meta=dict(family=name[0],shape=name[1],reference=a,candidate=b,contrast=row["contrast"])
    order=[]
    matched=[]
    for i in range(1,len(pairs)+1):
        left,pos,cost0=runs[(*name,a,i)]
        right,other,cost1=runs[(*name,b,i)]
        insist(pos==other and left!=right,name,a,b,i,"positions or pairing")
        order.append(right<left)
        matched.append((pos,cost0,cost1))
    first,later=[],[]
    for i in range(0,len(pairs),2):
        insist(order[i]!=order[i+1],name,a,b,"order not reversed")
        first.append(pairs[i] if order[i] else pairs[i+1])
        later.append(pairs[i+1] if order[i] else pairs[i])
    front,back=geometric(first),geometric(later)
    check(math.sqrt(front*back),row["ratio"],name,a,b,"balanced geometric mean")
    order_info=dict(**meta,metric=row["metric"],pairs=len(first),ratio=float(row["ratio"]),
                    candidate_first=front,candidate_later=back,order_ratio=front/back,
                    opposite=int((front-1)*(back-1)<0),
                    **{f"first_over_later_{i+1}":f/g for i,(f,g) in enumerate(zip(first,later,strict=True))})
    if row["metric"]!="wall_median_ns" or row["contrast"] not in DOSES:
        return order_info,[],None
    checkpoints=[]
    benefits=[]
    prefixes=[]
    for j in range(1,LENGTH+1):
        ratios=[x[j-1]/y[j-1] for pos,x,y in matched]
        estimate=geometric(ratios)
        prefixes.append(estimate)
        if estimate>1:
            benefits.append(j)
        if j in MARKS:
            cold=[x[j-1]/y[j-1] for pos,x,y in matched if pos==0]
            checkpoints.append(dict(**meta,through=j,process_first_blocks=len(cold),
                                    process_first_ratio=geometric(cold) if cold else "",
                                    **paired(ratios)))
    last_loss=max((j for j,r in enumerate(prefixes,1) if r<=1),default=0)
    horizon=last_loss+1 if last_loss<LENGTH else ""
    count=len(benefits)
    insist((horizon!="" and horizon in benefits) or (horizon=="" and LENGTH not in benefits),
           name,a,b,"payback mismatch")
    recovery=dict(**meta,first_ratio=prefixes[0],through_warmup=prefixes[WARM],
                  steady_paired_ratio=row["ratio"],total_calls=LENGTH,total_ratio=prefixes[-1],
                  winning_prefixes=count,first_win=min(benefits,default=""),sustained_from=horizon)
    return order_info,checkpoints,recovery


def derive(study):
    folder=ROOT/"results"/study
    effects=csvin(folder/"paired.csv")
    scopes=[]
    draws=[]
    for metric in METRICS:
        for family in (*FAMILIES,"all"):
            summary,details=population(effects,metric,family)
            scopes.append(summary)
            draws.extend(details)
    csvout(folder/"weakest.csv",scopes)
    csvout(folder/"weakest-draws.csv.gz",draws)
    runs=sequence(folder)
    order=[]
    doses=[]
    horizon=[]
    for row in effects:
        if row["metric"] not in ("wall_median_ns","device_median_ns"):
            continue
        info,marks,result=compare(row,runs)
        order.append(info)
        doses.extend(marks)
        if result:
            horizon.append(result)
    insist(len(horizon)==sum(3+2*int(f in ("attention","bgemm"))+int(f=="qwen")
                             for f,s in EXPECTED) and len(doses)==len(MARKS)*len(horizon),"comparison census")
    csvout(folder/"order.csv",order)
    csvout(folder/"prefixes.csv",doses)
    csvout(folder/"payback.csv",horizon)
    print("recovered",len(scopes),"scaling summaries,",len(order),"order contrasts,",
          len(horizon),"direct prefix comparisons")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("study")
    args=p.parse_args()
    insist(args.study.isidentifier(),"invalid study")
    derive(args.study)
