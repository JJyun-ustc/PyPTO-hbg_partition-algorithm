"""Cross-check device chronology. Report gaps and tail co-occurrences separately from speed."""
import argparse
import csv
from itertools import groupby
import statistics as st

from design import STEADY
from estimate import grouped, project
from evidence import ROOT, rows, csvin, csvout, positive, insist

KEY = ("family","shape","arm")
DURATIONS = ("wall_ns","chip_ns","bind_ns","runner_ns","device_ns")


def chronology(raw, records):
    # Device counter epochs need only be ordered within the same live context.
    markers=(positive(line) for line in rows(raw/"stderr.log")
             if "[STRACE]" in line and "name=chip.run.runner_run.device_wall " in line)
    previous=0
    hz=None
    for n,(r,d) in enumerate(zip(records,markers,strict=True),1):
        f,start,end=d["dev_cnt_hz"],d["dev_start_cycle"],d["dev_end_cycle"]
        if hz is None:
            hz=f
        insist(n==int(r["inv"])==d["inv"] and int(r["pid"])==d["pid"] and
               hz==f==int(r["clock_hz"]) and previous<=start<end and
               int(r["device_cycles"])==end-start and d["dur"]==int(r["device_ns"]),
               raw,n,"device chronology")
        previous=end
        r["device_start_cycle"],r["device_end_cycle"]=start,end
        yield r


def window(steady):
    info=project(steady[0],(*KEY,"job","block"))
    insist(len(steady)==STEADY and all(int(b["index"])==int(a["index"])+1
           for a,b in zip(steady,steady[1:])),info,"incomplete steady series")
    hz=int(steady[0]["clock_hz"])
    elapsed=steady[-1]["device_end_cycle"]-steady[0]["device_start_cycle"]
    work=sum(int(r["device_cycles"]) for r in steady)
    gaps=[b["device_start_cycle"]-a["device_end_cycle"] for a,b in zip(steady,steady[1:])]
    insist(sum(gaps)+work==elapsed and min(gaps)>=0,info,"interval partition")
    host=int(steady[-1]["begin_ns"])-int(steady[0]["begin_ns"])
    device=steady[-1]["device_start_cycle"]-steady[0]["device_start_cycle"]
    size=len(gaps)
    return dict(**info,clock_hz=hz,samples=len(steady),gaps=size,
                first_cycle=steady[0]["device_start_cycle"],last_cycle=steady[-1]["device_end_cycle"],
                interval_cycles=elapsed,execution_cycles=work,execution_fraction=work/elapsed,
                mean_gap_ns=sum(gaps)*1e9/hz/size,median_gap_ns=st.median(gaps)*1e9/hz,
                max_gap_ns=max(gaps)*1e9/hz,host_start_period_ns=host/size,
                device_start_period_ns=device*1e9/hz/size)


def sample_tail(steady, threshold):
    # Retain every tie at the pooled nearest rank. Baselines are local to the
    # same process and shape. Deltas have overlapping clocks and are not additive.
    reference={k:st.median(int(r[k]) for r in steady) for k in DURATIONS}
    for r in steady:
        if int(r["wall_ns"])<threshold:
            continue
        trace=project(r,(*KEY,"job","block","position","inv","index","verified","hit",
                         "observed_prepared_m","observed_changes","device_start_cycle","device_end_cycle"))
        for k,m in reference.items():
            trace[k]=int(r[k])
            trace[k+"_delta"]=int(r[k])-m
        yield dict(**trace,p99_ns=threshold,wall_multiple=trace["wall_ns"]/reference["wall_ns"])


def temporal(name):
    raw=ROOT/"raw"/name
    root=ROOT/"results"/name
    index={tuple(x[k] for k in KEY):x for x in csvin(root/"cells.csv")}
    table=csv.DictReader(rows(root/"calls.csv.gz"))
    periods=[]
    flagged=[]
    count=0
    for job,worker in groupby(table,key=lambda x:int(x["job"])):
        probes=chronology(raw/f"{job:04d}",worker)
        for shape,records in groupby(probes,key=lambda r:r["shape"]):
            data=list(records)
            steady=[r for r in data if r["phase"]=="steady"]
            count+=len(data)
            periods.append(window(steady))
            key=tuple(steady[0][k] for k in KEY)
            threshold=int(float(index[key]["wall_p99_ns"]))
            flagged.extend(sample_tail(steady,threshold))
    out=[]
    by_key=grouped(periods,KEY)
    tail=grouped(flagged,KEY)
    insist(index.keys()==by_key.keys()==tail.keys(),"incomplete time series")
    for key,stats in index.items():
        timelines=by_key[key]
        samples=tail[key]
        velocities=[x["execution_fraction"] for x in timelines]
        n=int(stats["n"])
        limit=int(float(stats["wall_p99_ns"]))
        insist(len(timelines)==int(stats["n_workers"]) and
               len(samples)>=n-((99*n+99)//100)+1 and
               min(r["wall_ns"] for r in samples)==limit and
               max(r["wall_ns"] for r in samples)==int(float(stats["max_wall_ns"])),key,"tail coverage")
        tail_fields={k+"_delta_median":st.median(r[k+"_delta"] for r in samples) for k in DURATIONS}
        out.append(dict(**project(stats,KEY),windows=len(timelines),samples=n,p99_ns=limit,
                        tail_observations=len(samples),tail_workers=len(set(r["job"] for r in samples)),
                        max_multiple=max(r["wall_multiple"] for r in samples),
                        tail_verified=sum(int(r["verified"]) for r in samples),
                        tail_misses=sum(r["hit"]=="0" for r in samples),**tail_fields,
                        fraction_min=min(velocities),fraction_median=st.median(velocities),
                        fraction_max=max(velocities),median_gap_ns=st.median(r["median_gap_ns"] for r in timelines),
                        host_period_ns=st.median(r["host_start_period_ns"] for r in timelines),
                        device_period_ns=st.median(r["device_start_period_ns"] for r in timelines)))
    csvout(root/"periods.csv",periods)
    csvout(root/"tail.csv",flagged)
    csvout(root/"temporal.csv",out)
    print(count,"raw firmware intervals",len(periods),"series",len(flagged),"observations at or above p99")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("name")
    temporal(p.parse_args().name)
