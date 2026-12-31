"""Reproducible paired estimators. Pure Python, durations in ns in all primary tables."""
import argparse
from collections import defaultdict
import csv
import itertools
import math
from pathlib import Path
import statistics as st

from design import BLOCKS, HISTORY, WARM, STEADY
from evidence import ROOT, SHAPES, csvout, insist, rows

METRICS = ("wall_ns","chip_ns","bind_ns","publish_ns","input_ns","prepare_ns",
           "runner_ns","device_ns","release_ns")
CONTROL = ("observed_threads","observed_owners","observed_prepared_m","observed_skipped",
           "observed_changes","owners","nodes","groups","defs","graphs","formulas","edges",
           "cross","strong","repairs","fragments","image","work","scratch")


def rank(data,p):
    return sorted(data)[max(0, math.ceil(len(data)*p)-1)]


def geometric(ratios):
    return math.exp(st.fmean(math.log(x) for x in ratios))


def grouped(data, keys):
    groups = defaultdict(list)
    for row in data:
        groups[tuple(row[key] for key in keys)].append(row)
    return groups


def values(rows, key):
    return [float(r[key]) for r in rows if r.get(key,"")!=""]


def project(src, keys):
    return {k:src[k] for k in keys}


def nonempty(key, records):
    data = values(records,key)
    return st.median(data) if data else ""


def summarize(records):
    initial = [r for r in records if r["phase"]=="initial"]
    warm = [r for r in records if r["phase"]=="warmup"]
    steady = [r for r in records if r["phase"]=="steady"]
    first = [r for r in initial if int(r["process_first"])]
    insist(len(initial)*WARM==len(warm) and len(initial)*STEADY==len(steady) and steady, "phase accounting")
    hit = values(steady,"hit")
    w0 = steady[0]
    stats = project(w0, ("family","suite","shape","arm","label","level","threads"))
    stats.update(n_workers=len(initial),n_cold=len(first),n_warm=len(warm),n=len(steady),
                 n_verified=sum(int(r["verified"]) for r in records),
                 initial_bind_ns=nonempty("bind_ns",initial),initial_wall_ns=nonempty("wall_ns",initial),
                 cold_bind_ns=nonempty("bind_ns",first),cold_wall_ns=nonempty("wall_ns",first),
                 warm_wall_ns=nonempty("wall_ns",warm),max_wall_ns=max(values(steady,"wall_ns")),
                 peak_sample_bytes=int(max(values(records,"peak_sample_bytes"))),
                 n_hits=int(sum(hit)) if hit else "",n_lookups=len(hit),max_error=max(values(records,"max_error")))
    for key in METRICS:
        samples = values(steady,key)
        name = key.removesuffix("_ns")
        stats[name+"_median_ns"] = st.median(samples)
        stats[name+"_mean_ns"] = st.fmean(samples)
        stats[name+"_p99_ns"] = rank(samples,.99)
    for key in CONTROL:
        data = values(steady,key)
        if data:
            stats[key+"_avg"] = st.fmean(data)
            if key in ("observed_changes","observed_prepared_m","observed_skipped"):
                stats[key+"_max"] = int(max(data))
                stats[key+"_positive"] = sum(x>0 for x in data)
    for key in ("active","route_count","inactive_experts","untouched"):
        data = values(records,key)
        if data:
            insist(min(data)==max(data),key,"inconsistent route")
            stats[key]=int(data[0])
    return stats

def paired(samples):
    n = len(samples)
    insist(n>=2 and n%2==0, "not a complete pair sequence")
    log_values = [math.log(r) for r in samples]
    units = [st.fmean(log_values[i:i+2]) for i in range(0,n,2)]
    # Exhaustive uniform resampling of the adjacent, reverse-order units.
    sampled = [math.exp(st.fmean(u)) for u in itertools.product(units,repeat=len(units))]
    deleted = ([math.exp(st.fmean(units[:k]+units[k+1:])) for k in range(len(units))]
               if n>2 else [])
    ratio = math.exp(st.fmean(log_values))
    lo, hi = rank(sampled,.025), rank(sampled,.975)
    return dict(blocks=n,reverse_pairs=len(units),ratio=ratio,percent=100*(ratio-1),
                reduction_pct=100*(1-1/ratio),lo=lo,hi=hi,wins=sum(x>1 for x in samples),
                minimum=min(samples),maximum=max(samples),loo_min=min(deleted,default=""),
                loo_max=max(deleted,default=""),negative=int(ratio < 1),
                outside_band=int(abs(ratio - 1) >= .005),interval_below_one=int(hi<1),
                **{"b"+str(i+1):v for i,v in enumerate(samples)})


def contrasts(family):
    for threads in (4,6):
        suffix = "-"+str(threads)+"T"
        for a,b in ((0,1),(1,2),(2,3),(0,3)):
            yield "O%d_to_O%d_%dT"%(a,b,threads),"U-O"+str(a)+suffix,"U-O"+str(b)+suffix
        if family in ("attention","bgemm"):
            for level in (0,3):
                yield f"flat_to_O{level}_{threads}T","Flat"+suffix,"U-O"+str(level)+suffix
        if family=="qwen":
            for label in HISTORY:
                if label=="O" and threads!=4:
                    continue
                yield f"{label}_to_O3_{threads}T",label+suffix,"U-O3"+suffix
            if threads==4:
                yield "compatibility_4T","O-4T","U-O0-4T"
    prefixes = [f"U-O{i}" for i in range(4)]
    if family=="qwen":
        prefixes.extend(HISTORY[1:])
    if family in ("attention","bgemm"):
        prefixes.append("Flat")
    for prefix in prefixes:
        yield "scaling_"+prefix,prefix+"-4T",prefix+"-6T"

def compare(workers, blocks):
    by_arm = defaultdict(dict)
    for w in workers:
        key = (w["family"],w["shape"],w["arm"])
        assert w["block"] not in by_arm[key]
        by_arm[key][w["block"]] = w
    individual=[]
    ids = list(range(1,blocks+1))
    for family,shape in dict.fromkeys((f,s) for f,s,arm in by_arm):
        for label, ref, new in contrasts(family):
            before, after = by_arm[family,shape,ref], by_arm[family,shape,new]
            insist(sorted(before)==ids and sorted(after)==ids,"unpaired arm",family,shape,label)
            metadata = dict(family=family,shape=shape,contrast=label,reference=ref,candidate=new)
            for metric in ("wall_median_ns","wall_mean_ns","wall_p99_ns",
                           "device_median_ns","bind_median_ns","initial_bind_ns"):
                ratios = [before[b][metric] / after[b][metric] for b in ids]
                individual.append(dict(**metadata,metric=metric,**paired(ratios)))
    by_family=[]
    for (family,label,metric),cells in grouped(individual,("family","contrast","metric")).items():
        per_block = [geometric([cell["b"+str(b)] for cell in cells]) for b in ids]
        by_family.append(dict(family=family,contrast=label,metric=metric,shapes=len(cells),
                              positive=sum(c["ratio"]>1 for c in cells),worst=min(c["ratio"] for c in cells),
                              best=max(c["ratio"] for c in cells),**paired(per_block)))
    return individual,by_family


def phase_table(cells, paired_rows):
    table = {(r["shape"],r["arm"]):r for r in cells if r["family"]=="bgemm"}
    effects = {(r["shape"],r["contrast"]):r for r in paired_rows if r["family"]=="bgemm" and
               r["metric"]=="wall_median_ns"}
    for shape in SHAPES["bgemm_graph"]:
        t, k, groups, loop = map(int,shape.split("x"))
        fact = dict(shape=shape,tile=t,grid_k=k,groups=groups,incore_loop=loop,shells=k*groups,
                    flops_per_shell=loop*(2*t**3+t*t),
                    primary_sweep=int(t==128 and k==2 and groups==32))
        for prefix in ("Flat","U-O0","U-O1","U-O2","U-O3"):
            four=table[shape,prefix+"-4T"]
            six=table[shape,prefix+"-6T"]
            c=effects[shape,"scaling_"+prefix]
            if int(six["level"]):
                insist(int(six["graphs_avg"])==k*groups,shape,"wrong k-step shell count")
            yield dict(**fact,implementation=prefix,
                       wall4_ns=four["wall_median_ns"],wall6_ns=six["wall_median_ns"],
                       device4_ns=four["device_median_ns"],device6_ns=six["device_median_ns"],
                       wall4_per_shell_ns=four["wall_median_ns"]/(k*groups),
                       wall6_per_shell_ns=six["wall_median_ns"]/(k*groups),
                       prepared_m_avg=six.get("observed_prepared_m_avg",""),
                       changes_avg=six.get("observed_changes_avg",""),**project(c,("ratio","lo","hi","percent","wins")))


def estimate(name):
    assert name.isidentifier()
    p=ROOT/"results"/name
    records=defaultdict(list)
    # Retain only the columns used in per-configuration and per-worker estimates.
    # All invocations remain in the primary table, including every outlier.
    headers=set(("family","shape","suite","level","threads","label","arm","block","job","pair",
                 "peak_sample_bytes","process_first","phase","verified","max_error","position","order",
                 "hit","active","inactive_experts","route_count","untouched",*METRICS,*CONTROL))
    cells=[]
    job_stats=[]
    blocks = 0
    for r in csv.DictReader(rows(p/"calls.csv.gz")):
        blocks = max(blocks,int(r["block"]))
        reduced = {k:v for k,v in r.items() if k in headers and v!=""}
        records[r["family"],r["shape"],r["arm"]].append(reduced)
    insist(blocks in range(2,BLOCKS+1,2),"incomplete double block")
    for key in sorted(records):
        series = records[key]
        stats=summarize(series)
        insist(stats["n_workers"]==blocks,"missing worker",key)
        by_job=[]
        for (job,),invocations in grouped(series,("job",)).items():
            w = invocations[0]
            block = int(w["block"])
            by_job.append(dict(job=int(job),block=block,pair=int(w["pair"]),order=int(w["order"]),
                               position=int(w["position"]),**summarize(invocations)))
        job_stats.extend(by_job)
        stats.update(min_block_ns=min(x["wall_median_ns"] for x in by_job),
                     max_block_ns=max(x["wall_median_ns"] for x in by_job),
                     p99_over_median=stats["wall_p99_ns"]/stats["wall_median_ns"])
        cells.append(stats)
    contrasts, effects = compare(job_stats, blocks)
    csvout(p/"per-block.csv",sorted(job_stats,key=lambda r:(r["job"],r["position"])))
    csvout(p/"cells.csv",cells)
    csvout(p/"paired.csv",contrasts)
    csvout(p/"by-family.csv",effects)
    csvout(p/"phase.csv",list(phase_table(cells,contrasts)))
    print("paired estimates",len(cells),"cells",blocks,"blocks",len(contrasts),"comparisons across all metrics")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("name")
    estimate(p.parse_args().name)
