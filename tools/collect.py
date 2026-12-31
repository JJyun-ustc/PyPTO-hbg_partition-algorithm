"""Verify archived workers against their schedule and recover every individual call."""
import argparse
from collections import Counter
from datetime import datetime
import json
from pathlib import Path
import re

from design import BLOCKS
from evidence import ROOT, csvin, csvout, insist, rows, sha
from run_study import disk_plan, manifests, validate_job, verify_receipt


def stage(index, warmup):
    return "initial" if not index else "warmup" if index <= warmup else "steady"


def python_identity(installed):
    # U imports from the distributed tree. The historical private installs
    # must correspond to the same independently recorded upstream source sets.
    source={name:value for name,value in installed.items() if name.endswith(".py") and "/.venv/" not in name}
    expected={}
    manifest=csvin(ROOT/"audit/lineage.csv")
    for folder in ("python","simpler_setup","examples/a2a3"):
        for path in (ROOT/"simpler"/folder).rglob("*.py"):
            if path.is_file():
                expected["delivery/"+str(path.relative_to(ROOT))]=sha(path)
        for row in manifest:
            name=row["file"]
            if name.startswith(folder+"/") and name.endswith(".py"):
                for label in ("O","F","C","D2","ZW2"):
                    if row[label]:
                        expected["work/"+label+"/"+name]=row[label]
    insist(expected and expected==source, "different package, comparison or input sources",
           sorted(n for n in source.keys()|expected.keys() if expected.get(n)!=source.get(n))[:5])
    for tree in ("delivery/simpler",*("work/"+s for s in ("O","F","C","D2","ZW2"))):
        hooks=[k for k in installed if k.startswith(tree+"/.venv/")]
        for suffix in ("/bin/activate","/bin/python","/pyvenv.cfg","/_simpler_editable.py",
                       "/_simpler_editable.pth","/hbg.pth"):
            insist(sum(k.endswith(suffix) for k in hooks)==1,tree,suffix,"missing import control")
        insist(tree+"/examples/a2a3/tensormap_and_ringbuffer/qwen3_14b_decode/main.py" in source,
               tree,"missing imported Qwen implementation")
    return len(source)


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
    print("matched Python source files",python_identity(identity["installed"]))
    seal = identity["seal"]
    for entry, digest in seal.items():
        if not entry.startswith("build/"):
            insist(sha(ROOT/entry) == digest,"changed input",entry)
    workers, raw, checks = [], [], []
    last_end = None
    previous_ns = 0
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
        t0,t1=record["monotonic_start_ns"],record["monotonic_end_ns"]
        first=data[0]["begin_ns"]
        last=data[-1]["begin_ns"]+data[-1]["chip_ns"]
        chip=sum(d["chip_ns"] for d in data)
        insist(previous_ns <= t0 <= first < last <= t1 and last-first>=chip and
               round((t1-t0)/1e9,3)==record["elapsed_s"],path,"inconsistent monotonic clock envelope")
        previous_ns=t1
        workers.append(dict(**job,utc_start=record["utc_start"],utc_end=record["utc_end"],
                            monotonic_start_ns=t0,monotonic_end_ns=t1,lead_ns=first-t0,tail_ns=t1-last,
                            span_ns=last-first,chip_ns=chip,gaps_ns=last-first-chip,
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
