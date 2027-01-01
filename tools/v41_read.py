"""Reconstruct every condition from Python, firmware, host STRACE and interposers."""
from collections import Counter, defaultdict
from pathlib import Path
import hashlib
import json
import math
import re
import statistics
import sys
from evidence import CHECKS, ROOT, rows, sha, host, positive, csvin, csvout, device_evidence
from qualification import validate_card, origins
from transfer_audit import device
from v41_protocol import plan, manifests, conditions

if not __debug__:
    raise SystemExit("Run with assertions enabled")
OUT = ROOT/"results/v41"
RAW = ROOT/"raw/v41"
K = 8


def logs(path,j):
    calls, checks = [], []
    seq=iter(conditions(j))
    events=[json.loads(s[7:]) for s in rows(path/"stdout.log") if s.startswith("RESULT ")]
    cases=[(s["suite"],x) for s in j["segments"] for x in s["shapes"]]
    expected=[j["label"] if s["suite"]=="qwen" else s["suite"] for s in j["segments"]]
    assert [e["manifest"] for e in events if e["event"]=="callable"]==expected
    collected=[]
    for f in ["graph.csv","short.csv","flat.csv"]:
        collected.extend(csvin(ROOT/"raw/operators"/f))
    materials={(r["suite"],r["shape"]):(r["inputs"],r["golden"]) for r in collected}
    phase=j["mode"]
    labels=[]
    actual=[]
    seg=None
    shape=None
    condition=None
    segments=iter(j["segments"])
    for event in events:
        typ=event["event"]
        if typ=="callable":
            name=event["manifest"]
            suffix=".qwen" if name==j["label"] else ""
            assert "/"+event["key"]+"/callable.bin" in (path/(name+suffix+".sha256")).read_text()
        elif typ=="start_segment":
            seg=next(segments)
            assert shape is None and all(event[k]==v for k,v in seg.items())
            suite=seg["suite"]
            base=suite.split("_")[0]
            steps=K if suite.endswith("_burst") else 1
        elif typ=="end_segment":
            assert seg and not shape and suite==event["suite"]
            seg=None
        elif typ=="materials":
            key=(event["suite"],event["shape"])
            assert materials[key]==(event["inputs"],event["golden"]),key
            labels.append((suite,event["shape"]))
        elif typ=="case":
            assert seg and not shape and event["workload"]==base and event["rounds"]==j["rounds"]
            assert event["mode"]==phase and event["label"]==j["label"] and event.get("steps",1)==steps
            shape=event["shape"]
            actual.append((suite,shape))
            inactive=0
        elif typ=="routing":
            dist=event["distribution"]
            assert sum(dist)==event["size"] and sum(n>0 for n in dist)==event["active"]
            inactive=dist.count(0)
        elif typ=="condition":
            assert shape and (not condition or index==j["rounds"])
            level,threads=event["level"],event["threads"]
            condition=event["label"],suite,shape,level,threads
            assert next(seq)==condition and event["registration"]=="fresh"
            assert event["order_check"]==(phase=="matrix" and level>=2)
            index=0
        elif typ=="run":
            assert condition and 0<=index==event["index"]<j["rounds"] and event["wall_ns"]>0
            current=dict(block=j["block"],label=j["label"],suite=suite,shape=shape,steps=steps,
                         level=level,threads=threads,index=index,wall_ns=event["wall_ns"],
                         checks=0,state_checks=0,skips_checked=0,inactive=inactive)
            calls.append(current)
            index+=1
            step=0
            seen=set()
        elif typ=="step":
            step=event["step"]
            assert 0<=step<steps and event["index"]==current["index"]
        elif typ=="skip_check":
            assert event["checked"]==current["index"] and event["active"]+event["skipped"]>0
            assert event["skipped"]==inactive and (not inactive or event["n_unchanged"]>0)
            current["skips_checked"]+=1
        elif typ=="state_match":
            assert event["matched"]
            current["state_checks"]+=1
        elif typ=="check":
            name=event["name"]
            t=event.get("step",step)
            assert 0<=t<steps and (name,t) not in seen and name in CHECKS[base]
            assert event["index"]==current["index"] and event.get("shape",shape)==shape
            assert event["passed"] and math.isfinite(event["maximum"]) and event["maximum"]>=0
            if base in ("stack","local"):
                assert event["maximum"]==0 and event["exact"]==event["n"]
            seen.add((name,t))
            current["checks"]+=1
            checks.append(dict(block=j["block"],label=j["label"],call=len(calls),suite=suite,
                               shape=shape,level=level,threads=threads,index=current["index"],name=name,step=t,
                               n=event["n"],maximum=event["maximum"],preserved=event.get("preserved",0)))
        elif typ=="pass":
            assert shape==event["shape"] and condition and index==j["rounds"]
            condition=shape=None
    assert next(seq,None) is None and next(segments,None) is None and not seg and not shape and actual==cases
    if phase!="alloc":
        assert labels==[(s,x) for s,x in cases if s.startswith(("attention","bgemm"))]
    assert len(calls)==len(conditions(j))*j["rounds"]
    spans, links = host(path)
    lines=list(rows(path/"stderr.log"))
    schema=iter(positive(s.split("[PRG-schema]",1)[1]) for s in lines if "[PRG-schema]" in s)
    modulo=iter(positive(s.split("[PRG-modulo]",1)[1]) for s in lines if "[PRG-modulo]" in s)
    audit=iter(positive(s.split("[PRG-audit]",1)[1]) for s in lines if "[PRG-audit]" in s)
    for c,s in zip(calls,spans,strict=True):
        c.update(s)
        level=c["level"]
        assert c["wall_ns"]>=s["chip_ns"] and s["bind_ns"]>0 and s["device_ns"]>0
        assert s.get("observed_threads",c["threads"])==c["threads"]
        if c["label"]=="U":
            assert s["observed_threads"]==c["threads"] and "observed_prepared_m" in s
        base=c["suite"].split("_")[0]
        checked=phase=="matrix" or c["index"]+1==j["rounds"]
        if phase!="alloc":
            assert c["checks"]==checked*c["steps"]*len(CHECKS[base]),c
        if base=="local" and phase!="alloc":
            assert c["skips_checked"]==checked*c["steps"]
        if base in ("stack","local") and phase=="matrix":
            assert c["state_checks"]==7*c["steps"]
        if not level:
            continue
        link=next(links)
        c.update(next(schema))
        assert link["level"]==level and link["audited"]==(phase=="matrix")
        assert c["handles"]==1 and link["graphs"]>0
        if phase!="alloc":
            assert link["hit"]==int(c["index"]>0),(path,c["inv"],link)
        c.update(link)
        if level==1:
            assert not any(c[k] for k in ("owners","nodes","groups","work","templates","cross"))
        else:
            assert c["nodes"]>=c["stored_nodes"]>0 and c["observed_owners"]==c["owners"]>0
            assert c["observed_prepared_m"]<=c["graphs"]
            if base=="local":
                predicates=(ROOT/"workloads/local.cpp").read_text().count(".set_predicate(")
                assert c["observed_skipped"]==predicates*c["inactive"]*c["steps"]
            if phase=="matrix" and not c["hit"]:
                a=next(audit)
                c.update(actual_cross=a["cross_csr"],elided=a["redundant"],lanes=a["lanes"])
                assert a["encoded"]==c["edges"] and 0<=c["cross"]-c["actual_cross"]<=a["redundant"]
                if c["templates"]:
                    assert c["cross"]==c["actual_cross"]
            if phase=="matrix" and c["templates"] and not c["hit"]:
                m=next(modulo)
                assert m["after"]==c["cross"]
                c.update({"mod_"+k:v for k,v in m.items()})
                assert not m["components"] and m["before"]==m["after"] and not m["patches"] and not m["bytes"]
        if level<4 or c["threads"]<=c["owners"]+1:
            assert not c["observed_prepared_m"] and not c["observed_changes"]
    assert next(links,None) is None and next(schema,None) is None and next(modulo,None) is None
    if any("[HBG-image-rings]" in s for s in lines):
        rings=[positive(s.split("[HBG-image-rings]",1)[1]) for s in lines if "[HBG-image-rings]" in s]
        images=[c for c in calls if c["level"]==1]
        for c,r in zip(images,rings,strict=True):
            assert r["schedulers"]==c["threads"]-1 and r["bytes"]>0
            c["ring_bytes"]=r["bytes"]
            c["ring_schedulers"]=r["schedulers"]
        if phase=="matrix":
            attach=[positive(s.split("[HBG-image-attach]",1)[1]) for s in rows(path/"events.log")
                    if "[HBG-image-attach]" in s]
            assert Counter((r["schedulers"],r["bytes"]) for r in rings)==Counter(
                (r["schedulers"],r["schedulers"]*r["slots"]*8) for r in attach)
    if path.parent.name in ("check2","probe2","study_v41"):
        assert all(c.get("ring_bytes") for c in calls if c["level"]==1)
    if phase=="matrix":
        assert next(audit,None) is None
        device_evidence(path,calls,adaptive_level=4)
        owners=[]
        batched=[]
        stamp=re.compile(r"\d{4}-\d\d-\d\d-\d\d:\d\d:\d\d\.\d+\.\d+")
        for line in sorted(rows(path/"events.log"),key=lambda x:stamp.search(x)[0] if stamp.search(x) else ""):
            for tag,bucket in (("local",owners),("batch",batched)):
                marker=f"[PRG-{tag}]"
                if marker in line:
                    bucket.append(positive(line.split(marker)[1]))
        cursor=0
        for c in calls:
            if c["level"]<2:
                continue
            n=c["threads"]
            group=owners[cursor:cursor+n]
            pubs=batched[cursor:cursor+n]
            cursor+=n
            for g in (group,pubs):
                assert sorted(r["tid"] for r in g)==list(range(n))
            for col in ("direct","remote","admitted","sync_blocks","complete","groups"):
                total=sum(r[col] for r in group)
                if col in c:
                    assert total==c[col]
                c[col]=total
            assert c["complete"]==c["nodes"] and c["direct"]+c["remote"]==c["admitted"]
            c["single_arrivals"]=sum(r["single"] for r in pubs)
            c["publishes"]=sum(r["publishes"] for r in pubs)
            assert c["single_arrivals"]<=c["groups"] and c["publishes"]<=c["remote"]
        assert cursor==len(owners)==len(batched)
    if phase=="alloc":
        for c,h,d in zip(calls,origins(path),device(path),strict=True):
            assert c["index"]==h["index"]==d["index"]
            c.update(h)
            c.update(d)
            if c["index"]:
                assert not any(c[k] for k in ("hbg_count","dropped","rtMalloc","rtFree")),c
    return calls,checks

def read_trial(name,phase):
    directory=RAW/name
    design=json.loads((directory/"design.json").read_text())
    assert design["phase"]==phase and design["jobs"]==plan(phase)
    stamp=design["identity"]
    assert stamp["inputs"]==sha(ROOT/"raw/inputs/inputs.sha256")
    previous=sha(directory/"design.json")
    data,checks,process=[],[],[]
    stop=0
    for idx,j in enumerate(design["jobs"],1):
        if phase=="study_v41" and j["label"]=="U" and idx==4 and (directory/"amendment.json").is_file():
            amendment=directory/"amendment.json"
            fixed=json.loads(amendment.read_text())
            assert fixed["parent"]==previous and fixed["after"]==idx-1
            assert all(x["label"]!="U" for x in design["jobs"][:idx-1])
            assert fixed["gate"]==sha(ROOT/"reviews/v41/rings.md")
            assert {k for k in fixed["builds"] if stamp["builds"][k]!=fixed["builds"][k]}=={"U.runtime.sha256"}
            stamp=stamp|{k:fixed[k] for k in ("builds","src","head")}
            previous=sha(amendment)
        path=directory/f"{idx:03d}"
        file=path/"receipt.json"
        receipt=json.loads(file.read_text())
        assert receipt["job"]==j and receipt["rc"]==0 and receipt["parent"]==previous
        assert receipt["end"]>receipt["start"]>=stop
        assert receipt["elapsed_s"]==(receipt["end"]-receipt["start"])/1e9
        stop=receipt["end"]
        assert {p.name for p in path.iterdir()}==set(receipt["files"])|{"receipt.json"}
        for f,digest in receipt["files"].items():
            assert sha(path/f)==digest,(path,f)
        for f in manifests(j)+[j["label"]+".runtime.sha256"]:
            assert receipt["files"][f]==stamp["builds"][f]
        validate_card(path)
        batch,checked=logs(path,j)
        assert len(batch)==receipt["invocations"] and len(checked)==receipt["checks"]
        for r in batch+checked:
            r.update(trial=name,job=idx)
        data.extend(batch)
        checks.extend(checked)
        previous=sha(file)
        process.append(dict(trial=name,job=idx,label=j["label"],block=j["block"],seconds=receipt["elapsed_s"],
                            calls=len(batch),checks=len(checked),receipt=previous))
    done=json.loads((directory/"complete.json").read_text())
    assert done["parent"]==previous
    if phase=="study_v41":
        assert stamp["gate"]==sha(ROOT/"reviews/v41/gate-a.md")
        occupied=sum(x["seconds"] for x in process)
        # This is the card budget. Keep the original full elapsed check as
        # a separate disclosed result when an external interruption occurred.
        assert occupied<=3000 and occupied<=done["elapsed_s"]
        if not (directory/"amendment.json").exists():
            assert done["elapsed_s"]<=3000
        print("Formal processes / gross including interruption",round(occupied,3),
              round(done["elapsed_s"],3),"seconds. Gross within 50 min:",done["elapsed_s"]<=3000)
    print("VERIFIED",phase,len(data),"calls",len(checks),"output checks",round(done["elapsed_s"],2),"s",flush=True)
    return data,checks,process,stamp


if __name__=="__main__":
    read_trial(*sys.argv[1:])
