"""One immutable receipt per process, no timing-based exclusions or resampling."""
import fcntl
import json
import resource
import subprocess
import sys
import time

from evidence import ROOT, LAB, sha, rows, insist
from fast_run import git, check_inputs
from run_study import package, timestamp, write
from qualification import validate_card
from v41_protocol import plan, manifests, conditions


def launch(phase, name):
    resource.setrlimit(resource.RLIMIT_CORE,(0,0))
    jobs=plan(phase)
    assert name.replace("_","").isalnum() and name.isascii()
    folder=LAB/"v41"/name
    raw=ROOT/"raw/v41"/name
    folder.mkdir(parents=True)
    raw.mkdir(parents=True)
    lock=open(LAB/"v41/exclusive.lock","a")
    fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
    assert not git("status","--porcelain","--","simpler/src","simpler/examples","workloads","tools","tests")
    assert not git("diff","v4.0-60339ea-verified","--name-only","--","simpler/examples","workloads")
    builds={file:sha(LAB/"logs"/file) for j in jobs for file in [j["label"]+".runtime.sha256",*manifests(j)]}
    gate=None
    if phase=="study_v41":
        gate=sha(ROOT/"reviews/v41/gate-a.md")
        assert "APPROVED" in (ROOT/"reviews/v41/gate-a.md").read_text()
        print("Checking all fixture hashes",flush=True)
        check_inputs()
    identity=dict(head=git("rev-parse","HEAD"),src=git("rev-parse","HEAD:simpler/src"),
                  examples=git("rev-parse","HEAD:simpler/examples"),workloads=git("rev-parse","HEAD:workloads"),
                  builds=builds,inputs=sha(ROOT/"raw/inputs/inputs.sha256"),gate=gate)
    write(raw/"design.json",dict(phase=phase,identity=identity,jobs=jobs,utc=timestamp()))
    previous=sha(raw/"design.json")
    first=time.monotonic()
    for index,j in enumerate(jobs,1):
        key=f"{index:03d}"
        path=folder/key
        path.mkdir()
        write(path/"job.json",j)
        argv=["bash","tools/onboard.sh","bash","tools/fast_arm.sh",str(path),j["label"],j["mode"],*manifests(j)]
        print("BEGIN",key,j["label"],len(conditions(j)),timestamp(),flush=True)
        rec=dict(job=j,utc_start=timestamp(),parent=previous,argv=argv,start=time.monotonic_ns())
        write(path/"start.json",rec)
        with open(path/"card.log","x") as log:
            rc=subprocess.run(argv,cwd=ROOT,stdout=log,stderr=subprocess.STDOUT).returncode
        rec.update(rc=rc,end=time.monotonic_ns(),utc_end=timestamp())
        rec["elapsed_s"]=(rec["end"]-rec["start"])/1e9
        write(path/"end.json",rec)
        assert rc==0,(name,index,rc)
        validate_card(path)
        for file in [j["label"]+".runtime.sha256",*manifests(j)]:
            insist(sha(path/file)==builds[file],key,file)
        runs=[json.loads(r[7:]) for r in rows(path/"stdout.log") if r.startswith("RESULT ")]
        count=sum(x["event"]=="run" for x in runs)
        assert count==len(conditions(j))*j["rounds"] and all(x.get("passed",True) for x in runs)
        assert sum(x["event"]=="end_segment" for x in runs)==len(j["segments"])
        files=package(path,raw/key,["heap.log"] if j["mode"]=="alloc" else [])
        rec.update(files=files,invocations=count,checks=sum(x["event"]=="check" for x in runs))
        write(raw/key/"receipt.json",rec)
        previous=sha(raw/key/"receipt.json")
        print("PASS",key,count,rec["checks"],rec["elapsed_s"],timestamp(),flush=True)
    write(raw/"complete.json",dict(parent=previous,utc=timestamp(),elapsed_s=time.monotonic()-first))


if __name__=="__main__":
    launch(*sys.argv[1:])
