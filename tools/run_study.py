"""Fresh sequential on-card arms, proof receipts and deterministic recovery.

Run from delivery. Never resume a partially completed worker or replace a
receipt. A failed attempt remains in LAB/trials and must be acknowledged on
a rerun. Recheck each previous receipt and the frozen inputs before restart.
"""
import argparse
import ast
import csv
import datetime as dt
import fcntl
import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import socket
import subprocess
import time
import traceback

from design import BLOCKS, plan, validate
from evidence import LAB, ROOT, csvin, insist, parse, rows, sha
from qualification import validate_card

PARTS = ["stdout.log", "stderr.log", "events.log"]
DRIVERS = "arm.sh env.sh onboard.sh cases.py qwen.py trial.py operators.py deepseek.py ds_run.py"
FIXED = [ROOT/"tools"/k for k in DRIVERS.split()]
FIXED.append(ROOT/"audit/lineage.csv")
FIXED.extend([ROOT/"tools/operator_bytes.py",ROOT/"raw/operators/graph.csv",ROOT/"raw/operators/flat.csv"])
FIXED += [ROOT/"study"/n for n in ("plan.csv","suite.json","preregistration.md")]
FIXED += [ROOT/"workloads/local.cpp", ROOT/"tools/layered.py"]
FIXED += [ROOT/"tools"/file for file in ("design.py","run_study.py","evidence.py","qualification.py")]
FIXED += [ROOT/"workloads"/(unit+".cpp") for unit in ("stack","attention_graph","bgemm_graph","routing")]
FIXED += [ROOT/"workloads"/(unit+".json") for unit in ("stack","local","routing")]
# This extracted block has one tile per expert. Verify dynamic skips against
# its submitted tasks, not a compiler-internal assumed number of children.
GUARDED = (ROOT/"workloads/local.cpp").read_text().count(".set_predicate(")


def timestamp():
    return dt.datetime.now(dt.timezone.utc).isoformat(timespec="milliseconds")


def write(path, data):
    text = json.dumps(data, sort_keys=True, ensure_ascii=False, indent=2) + "\n"
    with open(path, "x") as fp:
        fp.write(text)
        fp.flush()
        os.fsync(fp.fileno())


def disk_plan():
    data = list(plan())
    validate(data)
    insist(csvin(ROOT/"study/plan.csv") == [{k:str(v) for k,v in x.items()} for x in data],
           "plan does not match fixed generator")
    return data


def frozen(data):
    files = {str(f.relative_to(ROOT)):sha(f) for f in FIXED}
    for row in data:
        for suffix in manifests(row):
            f = LAB / "logs" / suffix
            files["build/" + suffix] = sha(f)
    return files


def import_paths(home, binding):
    site=binding.parent
    loader=site/"_simpler_editable.py"
    directive=ast.parse(loader.read_text()).body[-1].value
    insist(isinstance(directive,ast.Call) and isinstance(directive.func,ast.Name)
           and directive.func.id=="install",home,"editable installer")
    sources,assets=(ast.literal_eval(x) for x in directive.args[:2])
    declared={p for root in ("python","simpler_setup") for p in (home/root).rglob("*.py") if p.is_file()}
    local={p for p in (site/"simpler_setup").rglob("*.py") if p.is_file()}
    insist({Path(v) for v in sources.values() if v.endswith(".py")}==declared
           and {site/v for v in assets.values() if v.endswith(".py")}==local
           and site/assets["_task_interface"]==binding,home,"unexpected editable targets")
    insist((site/"_simpler_editable.pth").read_text().splitlines()==
           ["import _simpler_editable",str(home),str(home/"python")],home,"unexpected import precedence")
    entry=home/"examples/a2a3/tensormap_and_ringbuffer/qwen3_14b_decode/main.py"
    insist(entry.is_file() and all(what in sources for what in
           ("simpler_setup","simpler.worker","simpler.task_interface","simpler_setup.goldens.qwen3_14b_decode")),
           home,"missing reference entry")
    return {home/".venv/bin/activate",home/".venv/bin/python",home/".venv/pyvenv.cfg",
            site/"hbg.pth",loader,*site.glob("*.pth"),*local}


def installed(data):
    """Also pin the runner, AICore executor and dispatch stubs outside the child payloads."""
    paths=set()
    for job in data:
        label=job["label"]
        home=ROOT/"simpler" if label=="U" else LAB/"work"/label
        for suffix in manifests(job):
            for line in rows(LAB/"logs"/suffix):
                _, rel=line.split()
                paths.add(home/rel)
        paths.add(home/"build/lib/a2a3/onboard/host_build_graph/aicore_kernel.o")
        paths.add(home/"build/lib/a2a3/dispatcher/libsimpler_aicpu_dispatcher.so")
        paths.add(home/"build/lib/a2a3/sdma_warmup/sdma_warmup_kernel.o")
    # Also pin the official oracle implementations, import helpers and the
    # per-baseline host-side Python packages loaded by the editable installs.
    for label in {job["label"] for job in data}:
        home=ROOT/"simpler" if label=="U" else LAB/"work"/label
        bindings=list((home/".venv/lib").glob("python*/site-packages/_task_interface*.so"))
        insist(len(bindings)==1,label,"binding installation")
        paths.add(bindings[0])
        paths.update(import_paths(home,bindings[0]))
        for sub in ("python","simpler_setup","examples/a2a3"):
            paths.update(p for p in (home/sub).rglob("*.py") if p.is_file())
    return {str(path.relative_to(LAB)):sha(path) for path in sorted(paths)}


def manifests(job):
    version = job["label"]
    name = version+".qwen" if job["suite"] == "qwen" else job["suite"]
    return version+".runtime.sha256", name+".sha256"


def confirmed_inputs(folder,job):
    if job["family"] not in ("attention","bgemm"):
        return
    expected=csvin(ROOT/"raw/operators/graph.csv")
    insist(expected==csvin(ROOT/"raw/operators/flat.csv"),"independent CPU generations disagree")
    table={(r["suite"],r["shape"]):(r["inputs"],r["golden"]) for r in expected}
    events=(json.loads(s[7:]) for s in rows(folder/"stdout.log") if s.startswith("RESULT "))
    entries=[report for report in events if report["event"]=="materials"]
    insist([r["shape"] for r in entries]==job["shapes"].split(","),folder,"material census")
    for x in entries:
        key=x["suite"],x["shape"]
        insist(x["suite"]==job["family"] and (x["inputs"],x["golden"])==table[key],
               folder,key,"input or oracle bytes differ")


def validate_job(folder, job, seal, phase="timing"):
    validate_card(folder)
    if phase=="timing":
        confirmed_inputs(folder,job)
    for suffix in manifests(job):
        insist(sha(folder/suffix) == seal["build/"+suffix], folder, "changed binary list", suffix)
    success = "SUCCESS {} {} {} {} {} {} {}".format(job["suite"],job["shapes"],job["label"],job["threads"],
                                                     job["level"],phase,job["rounds"])
    insist([r.strip() for r in rows(folder/"card.log") if r.startswith("SUCCESS ")] == [success],
           folder,"status mismatch")
    calls, checks = parse(folder,job["suite"],job["label"],job["level"],job["threads"],
                          phase,job["rounds"],job["shapes"].split(","))
    manifest = list(rows(folder/manifests(job)[1]))
    insist(len(manifest)==1 and all("/"+c["key"]+"/callable.bin" in manifest[0] for c in calls),folder,"callable key")
    insist(len(set(c["pid"] for c in calls)) == 1, folder, "multiple workers")
    for prev, current in zip(calls, calls[1:]):
        insist(prev["begin_ns"]+prev["chip_ns"] <= current["begin_ns"],folder,"overlap inside worker")
    for c in calls:
        if c["level"]:
            insist(c["graphs"]>0 and c["observed_owners"]>0 and c["owners"]==c["observed_owners"],
                   folder,"unexpected downgrade")
        if c["suite"] == "local" and c["level"]:
            insist(GUARDED and c["observed_skipped"] == c["inactive_experts"] * GUARDED,
                   folder, "unexpected predicate count")
    insist(len([v for v in calls if v["verified"]])==len(job["shapes"].split(",")),
           folder,"expected one complete final oracle per shape")
    return calls, checks


def compact(infile, outfile):
    with open(infile,"rb") as source, open(outfile,"xb") as raw:
        with gzip.GzipFile(filename="", mode="wb", fileobj=raw, mtime=0, compresslevel=4) as dest:
            shutil.copyfileobj(source,dest,1 << 20)


def package(origin, dest, extra=()):
    dest.mkdir(parents=True)
    for file in origin.glob("*.sha256"):
        shutil.copyfile(file,dest/file.name)
    for k in PARTS + list(extra):
        compact(origin/k, dest/(k+".gz"))
    shutil.copyfile(origin/"card.log", dest/"card.log")
    with open(dest/"initialization.log", "x") as out:
        for f in sorted((origin/"ascend").glob("debug/plog/*.log")):
            for row in rows(f):
                if "TsdOpen " in row or "TsdClose " in row:
                    out.write(row)
    result = {p.name:sha(p) for p in sorted(dest.iterdir()) if p.is_file()}
    return result


def verify_receipt(folder, job, prev):
    receipt = folder/"receipt.json"
    record = json.loads(receipt.read_text())
    required=set(manifests(job))|{"initialization.log","card.log",*(p+".gz" for p in PARTS)}
    insist(set(record["files"])==required and set(x.name for x in folder.iterdir())==required|{"receipt.json"},
           folder,"incomplete worker evidence")
    insist(record["job"] == job and record["parent"] == prev and record["rc"]==0,folder,"broken chain")
    for name,key in record["files"].items():
        insist(sha(folder/name)==key,folder,name,"hash mismatch")
    return record, sha(receipt)


def execute(job, base, dest, prev, seal, retry):
    idx = f"{job['job']:04d}"
    out = dest/idx
    attempts = [p for p in base.glob(idx+"-*") if p.name.split("-")[-1].isdigit()]
    if attempts and not retry:
        raise RuntimeError(f"Previous incomplete worker {idx}. Inspect evidence before --retry")
    attempt = base/f"{idx}-{len(attempts)+1}"
    attempt.mkdir()
    args = ["bash","tools/onboard.sh","bash","tools/arm.sh",job["label"],job["shapes"],str(job["threads"]),
            str(job["level"]),"timing",str(job["rounds"]),str(attempt),job["suite"]]
    start = time.monotonic_ns()
    record = dict(job=job,parent=prev,attempt=attempt.name,utc_start=timestamp(),argv=args,
                  monotonic_start_ns=start)
    write(attempt/"start.json",record)
    print("BEGIN",idx,job["block"],job["stratum"],job["arm"],record["utc_start"],flush=True)
    try:
        with open(attempt/"card.log","x") as fp:
            rc = subprocess.run(args,cwd=ROOT,stdout=fp,stderr=subprocess.STDOUT).returncode
        end = time.monotonic_ns()
        record.update(rc=rc, utc_end=timestamp(), elapsed_s=round((end-start)/1e9,3), monotonic_end_ns=end)
        insist(rc==0,idx,rc,"driver failed")
        stage = base/(attempt.name+"-evidence")
        record["files"] = package(attempt, stage)
        calls, checks = validate_job(stage,job,seal)
        # STRACE ts uses CLOCK_MONOTONIC in all six runtimes. Bound every
        # chip.run even if the CANN log level suppresses TsdOpen spans.
        insist(start <= calls[0]["begin_ns"] and calls[-1]["begin_ns"]+calls[-1]["chip_ns"] <= end,
               idx,"invocation outside the worker clock")
        record.update(invocations=len(calls),checks=len(checks),signed=timestamp())
        write(stage/"receipt.json", record)
        stage.rename(out)
    except BaseException:
        record.update(trace=traceback.format_exc())
        write(attempt/"failure.json",record)
        raise
    print("PASS",idx,record["invocations"],record["checks"],record["elapsed_s"],"s",flush=True)
    return sha(out/"receipt.json")


def launch(args):
    data = disk_plan()
    base, dest = LAB/"trials"/args.name, ROOT/"raw"/args.name
    base.mkdir(exist_ok=True,parents=True)
    dest.mkdir(exist_ok=True,parents=True)
    lock = open(base/"run.lock","a")
    fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
    initial = dest/"design.json"
    seal = frozen(data)
    host = hashlib.sha256(socket.gethostname().encode()).hexdigest()
    witness = ROOT/"raw"/("replay_inputs" if args.name=="replay" else "inputs")/"inputs.sha256"
    seal[str(witness.relative_to(ROOT))] = sha(witness)
    prior = {}
    for line in rows(witness):
        expected, name = line.split()
        path = LAB/name
        insist(sha(path)==expected,"input bytes changed",name)
        info = path.stat()
        prior[path] = (info.st_ino, info.st_size, info.st_mtime_ns, info.st_ctime_ns)
    binaries=installed(data)
    n_source=sum(k.endswith(".py") for k in binaries)
    print("verified",len(prior),"input files,",len(binaries)-n_source,"build and environment files and",
          n_source,"Python sources",flush=True)
    for name in binaries:
        path=LAB/name
        info=path.stat()
        prior[path]=(info.st_ino,info.st_size,info.st_mtime_ns,info.st_ctime_ns)
    activation=Path("/data/hbg/activate.sh")
    activation_digest=sha(activation)
    if initial.exists():
        identity = json.loads(initial.read_text())
        insist(identity["seal"]==seal and identity["machine"]==host and identity["installed"]==binaries and
               identity["activation_sha256"]==activation_digest,
               "inputs, binary list or machine changed")
    else:
        identity = dict(seal=seal,machine=host,installed=binaries,utc=timestamp(),study=args.name,
                        activation_sha256=activation_digest,
                        build=subprocess.check_output(["git","rev-parse","HEAD"],cwd=ROOT,text=True).strip(),
                        source_sha=sha(Path(__file__)))
        write(initial, identity)
    prev = sha(initial)
    for job in data:
        if job["block"] > args.blocks:
            break
        out = dest/f"{job['job']:04d}"
        if out.exists():
            _, prev = verify_receipt(out,job,prev)
        else:
            insist(sha(activation)==activation_digest,"activation script changed")
            insist(all(sha(f)==seal[str(f.relative_to(ROOT))] for f in FIXED),"driver changed")
            for path, version in prior.items():
                info = path.stat()
                insist((info.st_ino,info.st_size,info.st_mtime_ns,info.st_ctime_ns)==version,
                       path,"input file identity changed during campaign")
            prev = execute(job,base,dest,prev,seal,args.retry)
        if args.through == job["job"]:
            break
    for line in rows(witness):
        expected, name = line.split()
        insist(sha(LAB/name)==expected,"input changed at close",name)
    insist(installed(data)==binaries and sha(activation)==activation_digest,"changed installation at close")
    print("COMPLETE",args.name,args.blocks,prev[:12],timestamp(),flush=True)


if __name__=="__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("name")
    parser.add_argument("--blocks", type=int, default=BLOCKS, choices=range(2,BLOCKS+1,2))
    parser.add_argument("--through", type=int, help="pause after the given global ordinal")
    parser.add_argument("--retry", action="store_true",help="start a fresh attempt for an interrupted job")
    options = parser.parse_args()
    insist(re.fullmatch(r"[a-z][a-z0-9_-]*",options.name),"invalid name")
    launch(options)
