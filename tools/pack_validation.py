"""Retain reproducible validation and heap evidence separate from timed trials."""
import argparse
import json
from pathlib import Path

from evidence import ROOT, LAB, SHAPES, csvin, csvout, insist, sha, rows
from qualification import allocations, matrix, probe_files
from run_study import manifests, package, write

HISTORY = ["O","F","C","D2","ZW2"]
WRAPPED = ["stack","local","attention_graph","attention_flat","bgemm_graph","bgemm_flat"]
PROBES = ["qwen","stack","local","attention_graph","bgemm_graph","attention_graph-4-1","stack-4-2"]


def confirm(out, key):
    if key == "qwen":
        key = "U"
    suite = key if key in SHAPES else "qwen"
    label = "U" if suite != "qwen" else key
    for suffix in manifests(dict(suite=suite,label=label)):
        insist(sha(out/suffix) == sha(LAB/"logs"/suffix), out, "version mismatch", suffix)
    name = key + ".artifact"
    target = (LAB/"logs"/name).read_text().strip()
    seen = [json.loads(s[7:])["key"] for s in rows(out/"stdout.log")
            if s.startswith("RESULT ") and '"event": "callable"' in s]
    insist(seen==[target],out,"callable mismatch")


def collect(root, output):
    matrix([root/"matrix"/key for key in HISTORY+["U"]+WRAPPED], output)
    assignments = {}
    for r in csvin(output/"validation.csv"):
        if not r["cpu_list"]:
            continue
        slots = list(map(int,r["cpu_list"].split()))
        k = int(r["owners"])
        key = (r["cubes"],r["vectors"],k)
        owners = tuple(slots[:k]+slots[-1:])
        insist(assignments.setdefault(key,owners) == owners,"role migration",key,owners)
    print("stationary dispatchers and resolver",assignments)
    records = allocations([root/"heap"/key for key in PROBES], output)
    insist(all(x["hbg_count"]==0 for x in records if x["phase"]!="first"),"nonzero hot heap activity")
    for phase in ("first","repeat","relink","revisit","new_payload"):
        subset = [r for r in records if r["phase"]==phase]
        print(phase,len(subset),"HBG allocations",sum(r["hbg_count"] for r in subset),
              "bytes",sum(r["hbg_bytes"] for r in subset))


def retain(root, folders, destinations):
    receipt = []
    for kind, dirs in folders.items():
        for key in dirs:
            source = LAB/"qualification"/destinations.get(key,kind)/key
            out = root/kind/key
            files = package(source,out,probe_files(source) if kind=="heap" else [])
            confirm(out, key.split("-")[0])
            receipt.extend(dict(suite=key,kind=kind,source=str(source.relative_to(LAB)),
                                file=name,sha256=hexid) for name,hexid in files.items())
    return receipt


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("tag")
    parser.add_argument("--references")
    parser.add_argument("--qwen")
    parser.add_argument("--others")
    parser.add_argument("--heap")
    parser.add_argument("--heap-4t",help="Separate complete 4T probes after a failed stack trace")
    parser.add_argument("--reparse",action="store_true")
    args = parser.parse_args()
    assert args.tag.isidentifier()
    root = ROOT/"raw"/args.tag
    output = ROOT/"results"/args.tag
    if not args.reparse:
        insist(not root.exists(),root,"existing evidence")
        options = dict(zip(HISTORY,[args.references]*len(HISTORY)))
        options.update({k:args.others for k in WRAPPED})
        options.update(U=args.qwen)
        receipts = retain(root,{"matrix":HISTORY+["U"]+WRAPPED},options)
        locations={k:(args.heap_4t if args.heap_4t and "-4-" in k else args.heap) for k in PROBES}
        receipts.extend(retain(root,{"heap":PROBES},locations))
        csvout(root/"receipts.csv",receipts)
    receipts = csvin(root/"receipts.csv")
    for record in receipts:
        file = root/record["kind"]/record["suite"]/record["file"]
        insist(sha(file)==record["sha256"],file,"changed admission evidence")
    collect(root,output)
