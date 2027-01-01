"""Summarize nested STRACE windows without dropping long launches or conditioning on wins."""
import argparse
from collections import defaultdict
from pathlib import Path
import statistics as st
from evidence import ROOT, csvin, csvout, rows, insist, pairs


def markers(path):
    out = defaultdict(dict)
    for text in rows(path/"stderr.log"):
        if "[STRACE]" not in text:
            continue
        d = pairs(text)
        if "inv" not in d:
            continue
        i = int(d["inv"])
        name = d.get("name","")
        if name == "chip.run.runner_run":
            out[i]["start"] = int(d["ts"])
            out[i]["end"] = int(d["ts"])+int(d["dur"])
        if name == "chip.run.runner_run.aicpu_launch":
            out[i]["launch"] = int(d["ts"])
        if name == "chip.run.runner_run.device_boundaries" and d.get("aic_rc") == "0":
            out[i]["start_us"] = int(d["aic_start"])
            out[i]["boundary_hz"] = int(d["ts_hz"])
        if name == "chip.run.runner_run.device_wall" and "dev_start_cycle" in d:
            out[i]["first_tick"] = int(d["dev_start_cycle"])
            out[i]["dev_hz"] = int(d["dev_cnt_hz"])
    return out


def contrast(tag):
    out = ROOT/"results/fast"/tag
    by_job = {}
    groups = defaultdict(list)
    for x in csvin(out/"calls.csv"):
        job,inv = int(x["job"]),int(x["inv"])
        if job not in by_job:
            by_job[job] = markers(ROOT/"raw/fast"/tag/f"{job:03d}")
        trace = by_job[job][inv]
        x.update({f:int(x[f+"_ns"]) for f in ["wall","runner","bind","device","chip","publish","prepare"]})
        insist(trace["end"]-trace["start"]==x["runner"],job,inv,"runner mismatch")
        x["shell"] = x["wall"]-x["chip"]
        x["runner_gap"] = x["runner"]-x["device"]
        x["outside_runner"] = x["chip"]-x["runner"]-x["bind"]-x["publish"]
        if "launch" in trace:
            x["prelaunch"] = trace["launch"]-trace["start"]
            insist(0 <= x["prelaunch"] <= x["runner"],job,inv,"station outside run")
        if "start_us" in trace and "first_tick" in trace:
            x["start_spacing"] = round(trace["first_tick"]*1e9/trace["dev_hz"] -
                                       trace["start_us"]*1e9/trace["boundary_hz"])
        groups[job,x["suite"],x["shape"],x["label"],int(x["level"]),int(x["threads"])].append(x)
    output = []
    for key,all_calls in groups.items():
        j,suite,shape,label,level,threads = key
        count = {29:25,37:31}[len(all_calls)]
        data = all_calls[-count:]
        stats = dict(job=j,suite=suite,shape=shape,label=label,level=level,threads=threads,n=count)
        for field in ["wall","chip","runner","device","bind","publish","prepare","shell","runner_gap",
                      "outside_runner","prelaunch","start_spacing"]:
            values = [t[field] for t in data if field in t]
            if not values:
                continue
            insist(len(values)==count,field,"partial sample",key)
            stats[field+"_us"] = st.median(values)/1e3
            stats[field+"_max_us"] = max(values)/1e3
        stats["gap_above_ms"] = sum(x["runner_gap"]>1e6 for x in data)
        stats["gap_above_5ms"] = sum(x["runner_gap"]>5e6 for x in data)
        stats["negative_gaps"] = sum(x["runner_gap"]<0 for x in data)
        stats["hot_hits"] = sum(int(x.get("hit") or 0) for x in data)
        output.append(stats)
    csvout(out/"spans.csv",output)
    print(tag,len(output),"arms",sum(x["n"] for x in output),"steady",
          sum(x["gap_above_ms"] for x in output),"runner minus firmware >1 ms,",
          sum(x["gap_above_5ms"] for x in output),">5 ms")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("tag")
    args=p.parse_args()
    contrast(args.tag)
