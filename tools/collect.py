"""Verify archived workers against their schedule and recover every individual call."""
import argparse
from collections import Counter
from datetime import datetime
import json
from pathlib import Path
import re

from design import BLOCKS
from evidence import ROOT, csvout, insist, rows, sha
from run_study import disk_plan, manifests, validate_job, verify_receipt


def stage(index, warmup):
    return "initial" if not index else "warmup" if index <= warmup else "steady"


def recover(name, blocks):
    insist(re.fullmatch(r"[a-z][a-z0-9_-]*",name), name)
    root = ROOT/"raw"/name
    presentation = ROOT/"results"/name
    plan = [r for r in disk_plan() if r["block"]<=blocks]
    design = root/"design.json"
    prev = sha(design)
    identity = json.loads(design.read_text())
    insist(identity["study"]==name and identity["source_sha"]==sha(ROOT/"tools/run_study.py"),
           "incorrect study or driver")
    if name=="study1":
        platform=json.loads((ROOT/"audit/platform.json").read_text())
        insist(identity["machine"]==platform["hostname_sha256"],"host differed from qualification")
    for entry,digest in identity["installed"].items():
        if entry.startswith("delivery/") and entry.endswith(".py"):
            insist(sha(ROOT/entry.removeprefix("delivery/"))==digest,"modified oracle or package",entry)
    seal = identity["seal"]
    for name, digest in seal.items():
        if not name.startswith("build/"):
            insist(sha(ROOT/name) == digest,"changed input",name)
    workers, raw, checks = [], [], []
    last_end = None
    for job in plan:
        path = root / f"{job['job']:04d}"
        record, prev = verify_receipt(path, job, prev)
        prefix="delivery/simpler/" if job["label"]=="U" else "work/"+job["label"]+"/"
        for suffix in manifests(job):
            for line in rows(path/suffix):
                digest, relative=line.split()
                insist(identity["installed"][prefix+relative]==digest,path,"unrecorded executable",relative)
        data, results = validate_job(path, job, seal)
        insist(len(data)==record["invocations"] and len(results)==record["checks"],path,"counter mismatch")
        begin, end = (datetime.fromisoformat(record[t]) for t in ("utc_start","utc_end"))
        insist((last_end is None or begin>=last_end) and end>=begin, path, "worker overlap or UTC reversal")
        last_end = end
        workers.append(dict(**job,utc_start=record["utc_start"],utc_end=record["utc_end"],
                            elapsed_s=record["elapsed_s"],attempt=record["attempt"],invocations=len(data),
                            checks=len(results),procid=data[0]["pid"],ledger_sha256=prev))
        meta = {k:job[k] for k in ("job","block","pair","reverse","order","stratum","family","arm")}
        for r in data:
            phase = stage(r["index"],job["warmup"])
            current = dict(**meta,phase=phase,**r)
            current["process_first"] = int(r["inv"]==1)
            current["initial_for_shape"] = int(phase=="initial")
            if r["level"]:
                insist(r["graphs"]>0 and r["observed_owners"]>0,path,"unexpected fallback")
            raw.append(current)
        for r in results:
            checks.append(dict(**meta,**r))
        if job["job"] % 50 == 0:
            print("verified",len(workers),"workers",len(raw),"calls",flush=True)
    exp = Counter()
    for job in plan:
        for shape in job["shapes"].split(","):
            for phase,n in (("initial",1),("warmup",job["warmup"]),("steady",job["steady"])):
                exp[job["block"],job["family"],shape,job["arm"],phase] += n
    obs = Counter((c["block"],c["family"],c["shape"],c["arm"],c["phase"]) for c in raw)
    insist(obs==exp,"plan coverage error")
    csvout(presentation/"workers.csv",workers)
    csvout(presentation/"checks.csv.gz",checks)
    csvout(presentation/"calls.csv.gz",raw)
    print("complete",len(raw),"calls",len(checks),"oracle results",len(workers),"workers",prev[:16])
    return raw


if __name__ == "__main__":
    p=argparse.ArgumentParser()
    p.add_argument("name")
    p.add_argument("--blocks",type=int,choices=range(2,BLOCKS+1,2),default=BLOCKS)
    args = p.parse_args()
    recover(args.name,args.blocks)
