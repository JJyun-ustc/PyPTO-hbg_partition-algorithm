"""Relate the two placements without pooling admission data or replacing any receipts."""
import argparse
import collections
from datetime import datetime
import hashlib
import json
import re
import shutil
import socket
import subprocess

from collect import python_identity
from evidence import ROOT, LAB, csvin, csvout, insist, rows, sha
from ledger import npu
from run_study import FIXED, disk_plan, frozen, installed, timestamp, write

AUDIT = ROOT / "audit"
RAW = ROOT / "raw"
SNAPSHOT = AUDIT / "placement-b.json"
PRIOR = AUDIT / "placement-a"
A_GROUPS = ("inputs", "gate2_initial", "verified", "transfer", "precision", "profile_a", "engineering")
B_GROUPS = ("placement_b", "transfers_b", "precision_b", "profile_b")
EXCLUDED = ("engineering/primary3", "engineering/interleaved-stack", "engineering/placement-a-small")


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()


def chip(text):
    device, = re.findall(r"\|\s*(\d+)\s+910B2\s*\|\s*OK\s*\|", text)
    idle, = re.findall(r"No running processes found in NPU\s+(\d+)", text)
    link, = re.findall(r"\|\s*\d+\s*\|\s*(\w{4}:\w\w:\w\w\.\d)\s*\|", text)
    capacity, = re.findall(r"\|\s*\d+\s*\|\s*\S+:\S+:\S+\s*\|\s*\d+\s+\d+\s*/\s*\d+\s+\d+\s*/\s*(\d+)\s*\|", text)
    insist(device==idle,"contradictory idle witness")
    return dict(physical=device,bus=link,hbm_mib=int(capacity))


def platform(folder):
    host=json.loads((folder/"platform.json").read_text())
    acl=(folder/"topology.txt").read_text()
    hardware=host["hardware"]
    cubes,vectors=re.findall(r"stream.cube=(\d+) stream.vector=(\d+)",acl)[0]
    soc,=re.findall(r"device=\d+ soc=(\w+)",acl)
    attributes=dict(re.findall(r"attribute\.(\w+) rc=0 value=(\d+)",acl))
    spec=hardware["SoCInfo"]
    board=chip(acl)
    insist(soc==hardware["version"]["SoC_version"] and host["alias"]=="jin_ver" and
           cubes==attributes["cube"]==spec["cube_core_cnt"] and
           vectors==attributes["vector"]==spec["vector_core_cnt"] and
           attributes["aicpu"]==spec["ai_cpu_cnt"] and
           board["hbm_mib"]*(1<<20)==int(spec["memory_size"]),folder,"platform disagreement")
    return host,board


def record(folder):
    """Run once before formal timing, after collecting the new platform and topology."""
    before,board=platform(AUDIT)
    after,other=platform(folder)
    changed={k for k in before.keys()|after.keys() if before.get(k)!=after.get(k)}
    insist(changed=={"time_utc","hostname_sha256"} and board!=other and
           after["hostname_sha256"]==hashlib.sha256(socket.gethostname().encode()).hexdigest() and
           sha(AUDIT/"qwen-traffic.csv")==sha(folder/"qwen-traffic.csv"),"unexpected environment transition")
    plan=disk_plan()
    active=installed(plan)
    project_sources=python_identity(active)
    source=git("log","-1","--format=%H","--","simpler/src")
    approved=git("rev-parse","5358b95")
    unchanged=["simpler","workloads",*(str(p.relative_to(ROOT)) for p in FIXED)]
    insist(not git("diff","--name-only",approved,"--",*unchanged),"production or frozen protocol drift")
    seal=frozen(plan)
    seal["raw/inputs/inputs.sha256"]=sha(RAW/"inputs/inputs.sha256")
    inputs=[row.split() for row in rows(RAW/"inputs/inputs.sha256")]
    insist(all(sha(LAB/name)==expected for expected,name in inputs),"fixture changed")
    snapshot=dict(machine=after["hostname_sha256"],utc=timestamp(),seal=seal,installed=active,
                  input_files=len(inputs),activation_sha256=sha("/data/hbg/activate.sh"),
                  production=source,protocol=approved,project_sources=project_sources,
                  status="pre-timing",prior_board=board,board=other)
    for name in ("platform.json","topology.txt"):
        insist(not (PRIOR/name).exists(),PRIOR,"preserved baseline exists")
    PRIOR.mkdir()
    for name in ("platform.json","topology.txt"):
        shutil.copyfile(AUDIT/name,PRIOR/name)
        shutil.copyfile(folder/name,AUDIT/name)
    write(SNAPSHOT,snapshot)
    print("archived both placements, matched",len(inputs),"inputs and",len(active),"installed paths")


def proof(board,group,folder,placement):
    path=folder/"card.log"
    rel=str(folder.relative_to(RAW))
    text=path.read_text()
    actual=chip(text)
    states=npu(folder)
    good=sum(row.startswith("SUCCESS ") for row in text.splitlines())
    times=re.findall(r"^20\d\d-\d\d-\d\dT\d\d:\d\d:\d\dZ$",text,re.MULTILINE)
    insist(actual==board and actual["physical"]==states["physical"] and times and
           good==int(rel not in ("engineering/primary3","engineering/placement-a-small")),rel,"board/exit")
    return dict(placement=placement,group=group,worker=rel,start=times[0],**actual,
                idle_w=states["idle_w"],idle_c=states["idle_c"],status=good,excluded=int(rel in EXCLUDED),
                card_sha256=sha(path))


def check_exclusion():
    d=RAW/"engineering/placement-a-small"
    excl=json.loads((d/"exclusion.json").read_text())
    events=collections.Counter(json.loads(r[7:])["event"] for r in rows(d/"stdout.log") if r.startswith("RESULT "))
    actual={k.name:sha(k) for k in d.iterdir() if k.name!="exclusion.json"}
    insist(not excl["accepted"] and excl["events"]==events and excl["files"]==actual,"missing exclusion proof")


def compare_gates():
    """Cross-check published checkpoints without substituting any A records into the B matrix."""
    a,b=(ROOT/"results"/z for z in ("verified","placement_b"))
    tables=("axes","device-allocations","geometry","kernel-coverage","proofs","routes","structure","checks")
    dynamic={k+"_"+end for k in ("m_graphs","before_join","changes","exposed_ticks","prep_ticks")
             for end in ("min","max")}
    for kind in tables:
        x,y=a/(kind+".csv"),b/(kind+".csv")
        old,new=csvin(x),csvin(y)
        insist(old and len(old)==len(new) and list(old[0])==list(new[0]),kind,"population or schema changed")
        mutable={"structure":dynamic,"checks":{"maximum","mean"}}.get(kind,set())
        stable=set(old[0])-mutable
        diff=collections.Counter(f for l,r in zip(old,new,strict=True) for f in l if l[f]!=r[f])
        insist(mutable<=set(old[0]) and stable.isdisjoint(diff),kind,"unexplained cross-placement mismatch")
        same=sum(l==r for l,r in zip(old,new,strict=True))
        if not mutable:
            insist(sha(x)==sha(y),kind,"published tables differ")
        yield dict(table=kind,rows=len(old),stable_columns=len(stable),stable_rows=len(old),
                   all_fields_equal_rows=same,differing_fields=" ".join(sorted(diff)),
                   unchanged_bytes=int(sha(x)==sha(y)),a_sha256=sha(x),b_sha256=sha(y))


def evidence(timed=None):
    a,old=platform(PRIOR)
    b,new=platform(AUDIT)
    check_exclusion()
    saved=json.loads(SNAPSHOT.read_text())
    insist(saved["prior_board"]==old and saved["board"]==new and
           saved["machine"]==b["hostname_sha256"]!=a["hostname_sha256"] and
           {k for k in a.keys()|b.keys() if a.get(k)!=b.get(k)}=={"time_utc","hostname_sha256"},
           "placement identity changed")
    insist(saved["project_sources"]==python_identity(saved["installed"]),"changed project source set")
    for name,expected in saved["seal"].items():
        if not name.startswith("build/"):
            insist(sha(ROOT/name)==expected,name,"source drift")
    matrices=[]
    manifests=[]
    for tag,board,groups in (("A",old,A_GROUPS),("B",new,B_GROUPS)):
        for group in groups:
            logs=sorted((RAW/group).rglob("card.log"))
            insist(logs,group,"missing placement evidence")
            for path in logs:
                folder=path.parent
                matrices.append(proof(board,group,folder,tag))
                if group not in ("verified","placement_b","precision","precision_b","profile_a",
                                 "profile_b","transfers_b") and folder!=RAW/"transfer/final":
                    continue
                for f in sorted(folder.glob("*.sha256")):
                    key="build/"+f.name
                    value=sha(f)
                    insist(saved["seal"][key]==value,f,"admission manifest changed")
                    manifests.append(dict(placement=tag,source=str(f.relative_to(RAW)),manifest=f.name,sha256=value))
    for tag in ("A","B"):
        names={r["manifest"] for r in manifests if r["placement"]==tag}
        insist(names=={k[6:] for k in saved["seal"] if k.startswith("build/")},tag,"manifest coverage")
    start_b=min(r["start"] for r in matrices if r["placement"]=="B")
    insist(max(r["start"] for r in matrices if r["placement"]=="A")<start_b,"placement epochs mixed")
    if timed:
        live=json.loads((RAW/timed/"design.json").read_text())
        for key in ("machine","installed","activation_sha256","seal"):
            insist(saved[key]==live[key],key,"campaign differed from preflight")
        insist(datetime.fromisoformat(saved["utc"])<datetime.fromisoformat(live["utc"]) and
               all(datetime.fromisoformat(r["start"])<datetime.fromisoformat(live["utc"]) for r in matrices),
               "admission not completed before study")
        receipts=csvin(ROOT/"results"/timed/"workers.csv")
        for w in receipts:
            matrices.append(proof(new,timed,RAW/timed/f"{int(w['job']):04d}","B"))
    destination=ROOT/"results"/"identity"
    csvout(destination/"replication.csv",list(compare_gates()))
    csvout(destination/"admissions.csv",manifests)
    csvout(destination/"placements.csv",matrices)
    print("card records by bundle (including shared receipts and exclusions)",
          collections.Counter(r["group"] for r in matrices))
    print("all",len(manifests),"final admission manifest references match preflight")


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    group=parser.add_mutually_exclusive_group()
    group.add_argument("--record",action="store_true")
    group.add_argument("--timed",choices=["study1"])
    args=parser.parse_args()
    if args.record:
        record(LAB/"tmp/environment-postrestart")
    else:
        evidence(args.timed)
