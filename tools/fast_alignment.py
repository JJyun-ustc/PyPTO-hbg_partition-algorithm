"""Bound unobserved host and device clock offsets using complete runner enclosures.

Secondary description only. One affine mapping per process, unknown positive
rate and unknown origin. Infeasibility must be reported rather than repaired.
"""
from collections import defaultdict, Counter
import sys
from pathlib import Path
import statistics as st

from evidence import ROOT, rows, pairs, csvout, csvin, insist


def observations(path):
    traces=defaultdict(dict)
    for line in rows(path/"stderr.log"):
        if "[STRACE]" not in line:continue
        d=pairs(line)
        if "inv" not in d:continue
        if not d.get("name","").startswith("chip.run.runner_run"):continue
        k=int(d["inv"])
        r=traces[k]
        if d["name"]=="chip.run.runner_run":
            r.update(h0=int(d["ts"]),h1=int(d["ts"])+int(d["dur"]))
        if d["name"]=="chip.run.runner_run.device_wall":
            r.update(t0=int(d["dev_start_cycle"]),t1=int(d["dev_end_cycle"]),hz=int(d["dev_cnt_hz"]))
        if d["name"]=="chip.run.runner_run.aicpu_launch":
            r.update(launch=int(d["ts"]))
        if d["name"]=="chip.run.runner_run.device_boundaries":
            if d["aic_rc"]=="0":r.update(aic=int(d["aic_start"]),aic_hz=int(d["ts_hz"]))
            r["whole_recorded"]=int(d["wo_rc"]=="0")
    assert set(traces)==set(range(1,len(traces)+1))
    ordered=[traces[k] for k in range(1,len(traces)+1)]
    assert all(x["h0"]<=x["launch"]<=x["h1"] and x["t0"]<x["t1"] for x in ordered)
    assert all(a["t1"]<b["t0"] and a["h1"]<b["h0"] for a,b in zip(ordered,ordered[1:]))
    return ordered


def slopes(xs):
    # Every pair enforces a*(t1_j - t0_i) <= h1_j - h0_i.
    # Keep exact integer numerator/denominator tuples, without clock priors.
    lo,hi=(0,1),(xs[0]["h1"]-xs[0]["h0"],xs[0]["t1"]-xs[0]["t0"])
    anchor0=anchor1=(0,0)
    ends=[(x["h1"],x["t1"]) for x in xs]
    for i,r in enumerate(xs):
        h,t=r["h0"],r["t0"]
        for j,(u,v) in enumerate(ends):
            y,x=u-h,v-t
            if x<0:
                if lo[0]*x>lo[1]*y:
                    lo=(-y,-x)
                    anchor0=(i,j)
            elif x>0:
                if hi[0]*x>hi[1]*y:
                    hi=(y,x)
                    anchor1=(i,j)
            else:
                assert y>=0
    return lo,hi,anchor0,anchor1


def envelope(xs,lo,hi):
    # For every possible slope use the fastest and slowest admissible
    # conversion for each anchor. Taking their intersection gives outer
    # bounds. All subtractions are made on integers before scaling.
    slow,fast=lo[0]/lo[1],hi[0]/hi[1]
    assert 0<slow<=fast
    # Monotonically ordered, non-overlapping windows put the sign switch
    # for both queries at this row. The envelopes below are exact extrema
    # of the per-anchor relaxations, with outward rounding in integer ns.
    for i,x in enumerate(xs):
        t0,t1=x["t0"],x["t1"]
        h0,h1=x["h0"],x["h1"]
        earliest=h0
        latest=h1
        earliest_end=h0
        latest_start=h1
        for j,r in enumerate(xs):
            low,high=(lo,hi) if j<i else (hi,lo)
            a,b=low
            c,d=high
            lower=r["h0"]+(t0-r["t0"])*a//b
            upper=r["h1"]-((r["t1"]-t1)*c//d)
            earliest=max(earliest,lower)
            latest=min(latest,upper)
            a,b=lo if j<=i else hi
            lower_end=r["h0"]+(t1-r["t0"])*a//b
            upper_start=r["h1"]-((r["t1"]-t0)*c//d)
            earliest_end=max(earliest_end,lower_end)
            latest_start=min(latest_start,upper_start)
        # An inconsistent interval would mean these observations do not
        # support the imposed enclosure constraints.
        assert h0<=earliest<=latest_start<=h1 and h0<=earliest_end<=latest<=h1
        yield dict(inv=i+1,lower_before_ns=earliest-h0,upper_before_ns=latest_start-h0,
                   lower_after_ns=h1-latest,upper_after_ns=h1-earliest_end,
                   launch_offset_ns=x["launch"]-h0,
                   lower_after_launch_before_firmware_ns=earliest-x["launch"],
                   upper_after_launch_before_firmware_ns=latest_start-x["launch"],
                   whole_recorded=x["whole_recorded"])


def table(tag):
    location=ROOT/"results/fast"/tag
    principal=csvin(location/"calls.csv")
    output=[]
    decisions=[]
    units=defaultdict(list)
    for r in principal:units[int(r["job"])].append(r)
    for job,data in sorted(units.items()):
        xs=observations(ROOT/"raw/fast"/tag/f"{job:03d}")
        lo,hi,a,b=slopes(xs)
        ok=hi[0]*lo[1]>=lo[0]*hi[1]>0
        decisions.append(dict(job=job,label=data[0]["label"],count=len(xs),clock_hz=xs[0]["hz"],
                              feasible=int(ok),minimum_ns_per_tick=lo[0]/lo[1],maximum_ns_per_tick=hi[0]/hi[1],
                              minimum_pair=str(tuple(i+1 for i in a)),maximum_pair=str(tuple(i+1 for i in b))))
        if not ok:continue
        for obs,interval,r in zip(xs,envelope(xs,lo,hi),data,strict=True):
            assert obs["h1"]-obs["h0"]==int(r["runner_ns"]) and int(r["inv"])==interval["inv"]
            assert (obs["t1"]-obs["t0"])==int(r["device_cycles"]) and obs["hz"]==int(r["clock_hz"])
            row={k:r[k] for k in ("job","suite","shape","label","level","threads","index")}
            output.append(dict(**row,**interval,gap_ns=int(r["runner_ns"])-int(r["device_ns"])))
    assert len(output)==len(principal)
    csvout(location/"clock-ranges.csv",decisions)
    csvout(location/"clock-bounds.csv.gz",output)
    series=defaultdict(list)
    for r in output:
        if int(r["index"])>=4:
            series[(r["suite"],r["shape"],r["label"],r["level"],r["threads"])].append(r)
    summary=[]
    for key,group in series.items():
        assert len(group)==25
        row=dict(zip(["suite","shape","label","level","threads"],key))
        for k in ["lower_before_ns","upper_before_ns","lower_after_ns","upper_after_ns","launch_offset_ns",
                  "lower_after_launch_before_firmware_ns","upper_after_launch_before_firmware_ns"]:
            row[k.removesuffix("_ns")+"_ms"]=st.median(r[k] for r in group)/1e6
        for k in ("gap_ns","lower_before_ns","lower_after_ns","lower_after_launch_before_firmware_ns"):
            row[k.removesuffix("_ns")+"_over_5ms"]=sum(r[k]>5000000 for r in group)
        summary.append(row)
    csvout(location/"clock-localization.csv",summary)
    print(tag,len(output),"call enclosures",sum(r["gap_over_5ms"] for r in summary),
          "steady gaps above 5ms of which",sum(r["lower_before_over_5ms"] for r in summary),
          "have more than 5ms before firmware and",
          sum(r["lower_after_over_5ms"] for r in summary),"more than 5ms after firmware")


def local_bounds(tag):
    base=ROOT/"results/fast"/tag
    grouped=defaultdict(list)
    data=csvin(base/"calls.csv")
    obs={}
    for x in data:
        if x["label"]!="U":continue
        if x["job"] not in obs:
            obs[x["job"]]=observations(ROOT/"raw/fast"/tag/f'{int(x["job"]):03d}')
        sample=obs[x["job"]][int(x["inv"])-1]
        grouped[x["suite"],x["shape"],x["job"]].append((x,sample))
    report=[]
    for (suite,shape,job),group in grouped.items():
        xs=[record for _,record in group]
        lo,hi,_,_=slopes(xs)
        assert 0<lo[0]*hi[1]<=hi[0]*lo[1]
        subsets=defaultdict(list)
        for (x,record),b in zip(group,envelope(xs,lo,hi),strict=True):
            if int(x["index"])<4:continue
            subsets[x["level"],x["threads"]].append(b)
        for (level,t),intervals in sorted(subsets.items()):
            assert len(intervals)==25
            low=[e['lower_after_launch_before_firmware_ns'] for e in intervals]
            high=[e['upper_after_launch_before_firmware_ns'] for e in intervals]
            report.append(dict(suite=suite,shape=shape,level=level,threads=t,job=job,
                               scope_calls=len(xs),ns_per_tick_low=lo[0]/lo[1],ns_per_tick_high=hi[0]/hi[1],
                               low_ms=st.median(low)/1e6,high_ms=st.median(high)/1e6,over5=sum(k>5000000 for k in low)))
    csvout(base/"clock-local.csv",report)


if __name__=="__main__":
    for tag in sys.argv[1:]:
        table(tag)
        local_bounds(tag)
