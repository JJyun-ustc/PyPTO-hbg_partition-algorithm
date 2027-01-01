"""Serial study runner. One registration group per idle witness, no partial retries."""
import argparse
import datetime
import fcntl
import hashlib
import json
import os
from pathlib import Path
import re
import resource
import socket
import subprocess
import time

from evidence import ROOT, LAB, insist, rows, sha
from fast_protocol import DRIVERS, calls, manifests, plan, validate
from run_study import installed, package, timestamp, write
from qualification import validate_card


def git(*args):
    return subprocess.check_output(["git", *args],cwd=ROOT,text=True).strip()


def inventory():
    jobs=[dict(label=j["label"],suite=s["suite"]) for j in plan("formal") for s in j["segments"]]
    mapping=installed(jobs)
    files=[ROOT/"tools"/f for f in DRIVERS]
    files.extend([ROOT/"study"/"suite.json",ROOT/"audit"/"core-callables.csv",ROOT/"raw/inputs/inputs.sha256"])
    files.extend(sorted((ROOT/"workloads").glob("*.*")))
    tables=set()
    for job in plan("formal"):
        tables.update(manifests(job))
        tables.add(job["label"]+".runtime.sha256")
    records={k:sha(LAB/"logs"/k) for k in sorted(tables)}
    return dict(machine=hashlib.sha256(socket.gethostname().encode()).hexdigest(),
                activation=sha("/data/hbg/activate.sh"),installed=mapping,
                source=git("rev-parse","HEAD:simpler/src"),
                official=git("rev-parse","HEAD:simpler/examples"),
                scripts={str(p.relative_to(ROOT)):sha(p) for p in files},build=records)


def check_inputs():
    files=[r.split() for r in rows(ROOT/"raw/inputs/inputs.sha256")]
    for digest,name in files:insist(sha(LAB/name)==digest,"changed input",name)
    return {n:[(LAB/n).stat().st_size,(LAB/n).stat().st_mtime_ns,(LAB/n).stat().st_ctime_ns] for _,n in files}


def execute(folder,raw,index,job,previous,identity):
    key=f"{index:03d}"
    source=folder/key
    source.mkdir()
    write(source/"job.json",job)
    args=["bash","tools/onboard.sh","bash","tools/fast_arm.sh",str(source),job["label"],job["mode"],*manifests(job)]
    print("BEGIN",key,job["label"],job["mode"],calls(job),timestamp(),flush=True)
    start=time.monotonic_ns()
    record=dict(parent=previous,utc_start=timestamp(),index=index,job=job,argv=args,start=start)
    write(source/"start.json",record)
    with open(source/"card.log","x") as fp:
        rc=subprocess.run(args,cwd=ROOT,stdout=fp,stderr=subprocess.STDOUT).returncode
    stop=time.monotonic_ns()
    record.update(rc=rc,end=stop,utc_end=timestamp(),elapsed_s=(stop-start)/1e9)
    write(source/"end.json",record)
    insist(rc==0,key,"worker failure",rc)
    validate_card(source)
    for name in [job["label"]+".runtime.sha256",*manifests(job)]:
        insist(sha(source/name)==identity["build"][name],key,"different build",name)
    results=[json.loads(r[7:]) for r in rows(source/"stdout.log") if r.startswith("RESULT ")]
    count=sum(x["event"]=="run" for x in results)
    checks=sum(x["event"]=="check" for x in results)
    insist(count==calls(job) and checks and len(job["segments"])==sum(x["event"]=="end_segment" for x in results),
           key,"missing invocations",count,calls(job),checks)
    dest=raw/key
    files=package(source,dest,["heap.log"] if job["mode"]=="alloc" else [])
    record.update(files=files,invocations=count,checks=checks)
    write(dest/"receipt.json",record)
    print("PASS",key,count,checks,round(record["elapsed_s"],3),"s",flush=True)
    return sha(dest/"receipt.json")


def launch(tag,phase,admission,approval):
    validate()
    insist(re.fullmatch(r"[a-z][a-z0-9_-]*",tag),tag)
    resource.setrlimit(resource.RLIMIT_CORE,(0,0))
    jobs=plan(phase)
    folder=LAB/"fast"/tag
    folder.mkdir(parents=True)
    lock=open(LAB/"fast"/"exclusive.lock","a")
    fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
    identity=inventory()
    before=json.loads((ROOT/"audit/placement-b.json").read_text())
    insist(identity["machine"]==before["machine"] and identity["activation"]==before["activation_sha256"],
           "deployment changed")
    insist(not git("diff","HEAD","--name-only","--","simpler/src","simpler/examples","workloads",*[str(ROOT/"tools"/k) for k in DRIVERS]),"unfrozen production or driver")
    insist(not git("ls-files","--others","--exclude-standard","--","simpler/src","simpler/examples","workloads"),
           "unrecorded production file")
    parent=None
    if phase in ("gate","expand","formal"):
        insist(admission and re.fullmatch(r"[a-z][a-z0-9_-]*",admission),"need completed admission")
        summary=ROOT/"results/fast"/admission/"decision.json"
        data=json.loads(summary.read_text())
        source=ROOT/"raw/fast"/admission/"design.json"
        gate=json.loads(source.read_text())
        expect="check" if phase=="gate" else "gate"
        insist(data["passed"] and data["phase"]==expect and gate["identity"]==identity and
               data["design"]==sha(source),"admission not met")
        parent=dict(name=admission,sha256=sha(summary))
        if phase=="formal":
            reviewer=ROOT/"reviews/fast"/"code.md"
            insist(approval and sha(reviewer)==approval,"missing reviewed revision")
            parent["review"]=approval
    print("Verifying input and binary identity",flush=True)
    inputs=check_inputs()
    raw=ROOT/"raw/fast"/tag
    raw.mkdir(parents=True)
    head=raw/"design.json"
    header=dict(tag=tag,phase=phase,identity=identity,inputs=inputs,plan=jobs,
                base=git("rev-parse","HEAD"),previous=parent,created=timestamp())
    write(head,header)
    previous=sha(head)
    for i,job in enumerate(jobs,1):
        for path,(size,mtime,ctime) in inputs.items():
            attr=(LAB/path).stat()
            insist((size,mtime,ctime)==(attr.st_size,attr.st_mtime_ns,attr.st_ctime_ns),"changed input",path)
        previous=execute(folder,raw,i,job,previous,identity)
    insist(inventory()==identity,"source, scripts, deployment or binaries changed")
    write(raw/"closed.json",dict(parent=previous,finished=timestamp(),count=len(jobs)))
    print("COMPLETE",tag,timestamp(),flush=True)


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("tag")
    p.add_argument("phase",choices=("check","gate","probe","expand","formal"))
    p.add_argument("--admission")
    p.add_argument("--approval")
    opts=p.parse_args()
    launch(opts.tag,opts.phase,opts.admission,opts.approval)
