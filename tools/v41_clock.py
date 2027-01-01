"""Secondary timing localization using the v4.0 interval method on disjoint scenes.

Neither registration, inclusion nor any primary estimate depends on this model.
No host/device clock offset or nominal slope is substituted into the bounds.
"""
from collections import defaultdict
import argparse
import json
from statistics import median
from pathlib import Path
import tempfile

from evidence import ROOT,csvout,csvin,sha,rows
from fast_alignment import observations,slopes,envelope

RAW=ROOT/"raw/v41/study_v41"
OUT=ROOT/"results/v41"


def local(job):
    folder=RAW/f"{job:03d}"
    spec=json.loads((folder/"receipt.json").read_text())["job"]
    assert spec["label"]=="U" and spec["mode"]=="timing"
    xs=observations(folder)
    conditions=[]
    for segment in spec["segments"]:
        for shape in segment["shapes"]:
            for level,t in segment["sequence"]:
                for i in range(spec["rounds"]):
                    conditions.append((segment["suite"],shape,level,t,i))
    assert len(xs)==len(conditions)
    samples=defaultdict(list)
    for inv,((suite,shape,l,t,i),obs) in enumerate(zip(conditions,xs,strict=True),1):
        samples[suite,shape].append((inv,l,t,i,obs))
    bounds=[]
    fits=[]
    for (suite,shape),items in samples.items():
        group=[x[4] for x in items]
        lo,hi,pa,pb=slopes(group)
        good=0<lo[0]*hi[1]<=lo[1]*hi[0]
        fits.append(dict(job=job,suite=suite,shape=shape,windows=len(group),feasible=int(good),
                         low_ns_per_tick=lo[0]/lo[1],high_ns_per_tick=hi[0]/hi[1],
                         first=items[0][0],last=items[-1][0],whole=sum(x["whole_recorded"] for x in group)))
        if not good:
            continue
        for (inv,l,t,i,x),b in zip(items,envelope(group,lo,hi),strict=True):
            b.pop("inv")
            elapsed=(x["t1"]-x["t0"])*1000000000
            ns=elapsed//x["hz"]
            bounds.append(dict(job=job,inv=inv,suite=suite,shape=shape,level=l,threads=t,index=i,
                               runner_ns=x["h1"]-x["h0"],device_ns=ns,**b))
    return fits,bounds


def summarize(bounds):
    groups=defaultdict(list)
    for b in bounds:
        if b["index"]>=4:
            groups[b["suite"],b["shape"],b["level"],b["threads"]].append(b)
    for (suite,shape,l,t),calls in groups.items():
        assert len(calls) in (25,50)
        row=dict(suite=suite,shape=shape,level=l,threads=t,steady=len(calls))
        for k in ("lower_before","upper_before","lower_after","upper_after","launch_offset",
                  "lower_after_launch_before_firmware","upper_after_launch_before_firmware"):
            row[k+"_ms"]=median(c[k+"_ns"] for c in calls)/1e6
        slow=[c for c in calls if c["runner_ns"]-c["device_ns"]>5000000]
        row.update(over5=len(slow),pre5=sum(c["lower_before_ns"]>5000000 for c in slow),
                   post5=sum(c["lower_after_ns"]>5000000 for c in slow),
                   after_launch5=sum(c["lower_after_launch_before_firmware_ns"]>5000000 for c in slow))
        yield row


def build(path):
    fits,bounds=[],[]
    for job in [4,5]:
        f,b=local(job)
        fits.extend(f)
        bounds.extend(b)
    actual={(int(x["job"]),int(x["inv"])):x for x in csvin(OUT/"calls.csv.gz") if x["label"]=="U"}
    assert sum(f["windows"] for f in fits)==len(actual)==11832
    for obs in bounds:
        match=actual.pop((obs["job"],obs["inv"]))
        # The runner converts cycles through a floating-point duration and
        # truncates to integer ns. Preserve its exact value and both clocks.
        obs["cycle_interval_ns"]=obs["device_ns"]
        assert abs(obs["cycle_interval_ns"]-int(match["device_ns"]))<=1
        obs["device_ns"]=int(match["device_ns"])
        for k in ("suite","shape","level","threads","index","runner_ns"):
            assert str(obs[k])==match[k],(k,obs[k],match[k])
    assert len(actual)==sum(f["windows"] for f in fits if not f["feasible"])
    csvout(path/"clock_fits.csv",fits)
    csvout(path/"clock_windows.csv.gz",bounds)
    csvout(path/"clock_summary.csv",list(summarize(bounds)))
    print("Clock fit",sum(f["feasible"] for f in fits),"/",len(fits),"scenes,",len(bounds),"windows")


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--check",action="store_true")
    opt=parser.parse_args()
    if opt.check:
        with tempfile.TemporaryDirectory() as tmp:
            build(Path(tmp))
            for f in Path(tmp).iterdir():
                assert list(rows(f))==list(rows(OUT/f.name))
    else:
        build(OUT)
