"""Check the autonomous dispatch build against the actual installation and its ARM sites."""
import argparse
import json
import collections
from pathlib import Path
import subprocess

import arm_order
import device_static
from evidence import ROOT, csvout, insist, rows, sha

PAIRS = [
    ("visibility",("prepare","&published.visible"),("observe","&m.visible")),
    ("retire",("finish","&space_.done[sid]"),("observe","&space_.done[p.retired]")),
    ("budget",("observe","grants_.store("),("materialize","grants_.load(")),
    ("assist",("observe","grants_.store("),("schedule","grants_.load(")),
    ("window",("observe","limit_.store("),("prepare","limit_.load(")),
    ("request",("advance","request_.store("),("schedule","request_.load(")),
    ("ready",("schedule","&reservation.ready"),("advance","&ack.ready")),
    ("grant",("advance","go_.store("),("schedule","go_.load(")),
    ("sent",("schedule","&reservation.sent"),("advance","&ack.sent")),
    ("stop_S",("resolve","completed_.store("),("schedule","completed_.load(")),
    ("stop_M",("resolve","completed_.store("),("materialize","completed_.load(")),
]


def check(tag,record,output=None):
    base=ROOT/"raw/fast-elf"/tag
    out=output if output is not None else ROOT/"results/fast-elf"/tag
    newer = tag.startswith("v41-")
    trial = (ROOT/"raw/v41"/tag[4:]) if newer else (ROOT/"raw/fast"/tag)
    location=trial/"001/U.runtime.sha256"
    expected,=[s.split()[0] for s in rows(location) if s.split()[1]==arm_order.KERNEL]
    if record:
        insist(expected==sha(ROOT/"simpler"/arm_order.KERNEL),"installation changed")
        arm_order.capture(base)
        device_static.audit(base)
    design=json.loads((trial/"design.json").read_text())
    revision=design["identity"]["head"] if newer else design["base"]
    tree=subprocess.check_output(["git","rev-parse",revision+":simpler/src"],cwd=ROOT,text=True).strip()
    insist(tree==design["identity"]["src" if newer else "source"],"source revision mismatch")
    version=subprocess.check_output(["git","show",revision+":simpler/src/common/host_build_graph/prg/image.h"],
                                    cwd=ROOT,text=True)
    collective="VERSION = 4;" in version or "VERSION = 5;" in version
    obligations=PAIRS
    if collective:
        obligations=[(k,("schedule","go_.store(") if k=="grant" else u,v) for k,u,v in PAIRS]
        obligations.append(("observe_grant",("schedule","go_.store("),("advance","go_.load(")))
    if newer:
        obligations=[v for v in obligations if v[0]!="retire"]+[
            ("join",("finish","uint8_t{1}"),("issue","&space_.done[")),
            ("retire",("finish","uint8_t{2}"),("observe","&space_.done[p.retired]")),
            ("standby_exit",("observe","covered_.store("),("materialize","covered_.load(")),
        ]
    sites=arm_order.derive(base,out,False,pairs=obligations,reference=expected,source_rev=revision)
    checks=[]
    required=[
        ("wake","__atomic_fetch_sub(&debt",("ldaxr","stlxr")),
        ("issue","__atomic_compare_exchange_n(&head",("ldaxr","stlxr")),
        ("wake","__atomic_compare_exchange_n(&head",("ldaxr","stlxr")),
        ("schedule","__atomic_exchange_n(&head",("ldaxr","stxr")),
        ("advance","__atomic_exchange_n(&head",("ldaxr","stxr")),
        ("observe","__atomic_exchange_n(&head",("ldaxr","stxr")),
        ("prepare","claim_.compare_exchange_weak(",("ldxr","stxr")),
    ]
    if any(s["method"]=="credit" for s in sites):
        required.extend([("flush","__atomic_compare_exchange_n(&head",("ldaxr","stlxr")),
                         ("credit","completed_subtasks.fetch_add(",("ldaxrh","stlxrh"))])
    if collective:
        required.append(("schedule","arrivals.fetch_add(",("ldaxr","stlxr")))
    for method,source,ops in required:
        results=[s for s in sites if s["method"]==method and source in s["source"]]
        seq=collections.Counter(s["mnemonic"] for s in results)
        insist(set(seq)==set(ops) and len(set(seq.values()))==1,"missing RMW pair",method,source,dict(seq))
        checks.append(dict(function=method,operation=source,load=ops[0],store=ops[1],pairs=seq[ops[0]],
                           pc=" ".join(r["pc"] for r in results)))
    csvout(out/"arm-rmw.csv",checks)
    print(len(obligations),"handoffs and",sum(r["pairs"] for r in checks),"RMW instruction pairs")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("tag")
    p.add_argument("--record",action="store_true")
    args=p.parse_args()
    check(args.tag,args.record)
