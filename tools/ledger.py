"""Independent time-order and device-witness checks. No effect-size selection."""
from collections import defaultdict, Counter
from datetime import datetime
import argparse
import contextlib
import json
import re

from evidence import ROOT, LAB, csvin, csvout, rows, insist, sha


def boot_time(directory):
    trips=[]
    pending=None
    for r in rows(directory/"initialization.log"):
        if "TsdOpen " not in r:
            continue
        stamp=re.search(r"\d{4}-\d\d-\d\d-\d\d:\d\d:\d\d\.\d{3}\.\d{3}",r)
        if not stamp:
            continue
        t=datetime.strptime(stamp[0][:-4]+stamp[0][-3:],"%Y-%m-%d-%H:%M:%S.%f")
        if "TsdOpen devId=" in r:
            pending=t
        elif "TsdOpen success" in r and pending:
            trips.append((t-pending).total_seconds())
            pending=None
    return sum(trips) if trips else ""


def npu(folder):
    text="".join(rows(folder/"card.log"))
    mark=re.findall(r"\|\s*(\d+)\s+(910B2)\s*\|\s*OK\s*\|\s*([\d.]+)\s+(\d+)",text)
    idle=re.findall(r"No running processes found in NPU\s+(\d+)",text)
    insist(len(mark)==1 and idle==[mark[0][0]],folder,"idle card identity")
    chip,model,power,temperature=mark[0]
    return dict(physical=chip,model=model,idle_w=float(power),idle_c=int(temperature))


def derive(jobs, folder):
    last=None
    for i,w in enumerate(jobs,1):
        path=folder/f"{i:04d}"
        log=json.loads((path/"receipt.json").read_text())
        job=log["job"]
        insist(str(job["job"])==w["job"]==str(i),path,"ordinal mismatch")
        insist(all(w[k]==str(v) for k,v in job.items()),path,"schedule mismatch")
        t0=datetime.fromisoformat(log["utc_start"])
        t1=datetime.fromisoformat(log["utc_end"])
        signed=datetime.fromisoformat(log["signed"])
        interval=(t1-t0).total_seconds()
        start,end=log["monotonic_start_ns"],log["monotonic_end_ns"]
        lead,tail,chip,gaps=(int(w[k+"_ns"]) for k in ("lead","tail","chip","gaps"))
        insist(min(lead,tail,chip,gaps)>=0 and end-start==lead+tail+chip+gaps and
               start==int(w["monotonic_start_ns"]) and end==int(w["monotonic_end_ns"]),
               path, "worker lead, chip and tail accounting")
        gap=(t0-last).total_seconds() if last else 0.
        insist(t0<=t1<=signed and gap>=0,path,"clock order")
        last=signed
        argv=log["argv"]
        insist(argv[:5]==["bash","tools/onboard.sh","bash","tools/arm.sh",job["label"]] and
               argv[5:10]==[job["shapes"],str(job["threads"]),str(job["level"]),"timing",str(job["rounds"])] and
               argv[10].split("/")[-1]==log["attempt"] and argv[11:]==[job["suite"]],path,"incorrect launch")
        yield dict(job=i,block=int(w["block"]),pair=int(w["pair"]),reverse=int(w["reverse"]),
                   stratum=w["stratum"],arm=w["arm"],attempt=log["attempt"],start=log["utc_start"],
                   end=log["utc_end"],elapsed_s=float(w["elapsed_s"]),between_s=round(gap,3),
                   lead_s=lead/1e9,tail_s=tail/1e9,gaps_s=gaps/1e9,chip_s=chip/1e9,
                   clock_delta_s=round(interval-float(w["elapsed_s"]),3),tsdopen_s=boot_time(path),
                   **npu(path))


def audit(data):
    by_block=defaultdict(list)
    for row in data:
        by_block[row["block"]].append(row)
    for b in range(1,len(by_block)+1,2):
        a,c=by_block[b],by_block[b+1]
        count=2*len(a)
        for r,s in zip(a,reversed(c),strict=True):
            insist((r["stratum"],r["arm"])==(s["stratum"],s["arm"]) and
                   r["reverse"]==0 and s["reverse"]==1 and r["pair"]==s["pair"] and
                   (r["job"]-a[0]["job"])+(s["job"]-a[0]["job"])==count-1,
                   b,r["job"],"broken mirror")
            both=r["tsdopen_s"]!="" and s["tsdopen_s"]!=""
            yield dict(pair=r["pair"],stratum=r["stratum"],arm=r["arm"],
                       first=r["job"],second=s["job"],gap=s["job"]-r["job"],odd_gap=int((s["job"]-r["job"])%2),
                       open_first=r["tsdopen_s"],open_second=s["tsdopen_s"],
                       startup_gap_s=round(abs(r["tsdopen_s"]-s["tsdopen_s"]),6) if both else "",
                       lead_first_s=r["lead_s"],lead_second_s=s["lead_s"],
                       lead_diff_s=s["lead_s"]-r["lead_s"],
                       temperature_diff_c=s["idle_c"]-r["idle_c"])


def process(name):
    destination=ROOT/"results"/name
    data=list(derive(csvin(destination/"workers.csv"), ROOT/"raw"/name))
    mirror=list(audit(data))
    insist(len(mirror)*2==len(data) and len({r["physical"] for r in data})==1,"device identity")
    csvout(destination/"processes.csv",data)
    csvout(destination/"mirror.csv",mirror)
    print(len(data),"workers",len(mirror),"mirrored pairs",sum(bool(r["tsdopen_s"]) for r in data),"initialization spans")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("name")
    process(p.parse_args().name)
