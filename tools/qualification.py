"""Assemble the pre-timing correctness and allocation records from primary logs."""
import collections
import json
from pathlib import Path
import re
import sys

from evidence import ROOT, LAB, SHAPES, csvin, csvout, insist, rows, positive, parse, device_evidence


def opportunities(folder, calls, allowed):
    current, ids, coverage = None, [], []
    it = iter(r for r in calls if r["level"])
    for line in rows(folder / "stderr.log"):
        if "[PRG-audit]" in line:
            insist(current is None, folder, "unclosed audit")
            current = positive(line.split("[PRG-audit]",1)[1])
        if "[PRG-kernel]" in line:
            ids.append(positive(line.split("[PRG-kernel]",1)[1]))
        if "[PRG-link]" not in line:
            continue
        call = next(it)
        if call["hit"]:
            insist(current is None and not ids, folder, "audit emission on hit")
            continue
        insist(current and ids and sum(x["lanes"] for x in ids) == current["lanes"], folder, "incomplete inventory")
        insist(current["encoded"] == call["edges"], folder, "count error")
        call.update(current, distinct_kernel_ids=len(ids))
        for item in ids:
            insist(item["id"] in allowed, folder, item["id"], "undeclared child")
            coverage.append(dict(suite=call["suite"], shape=call["shape"], inv=call["inv"],
                                 level=call["level"], threads=call["threads"], **item))
        current, ids = None, []
    insist(not current and not ids and next(it,None) is None, folder, "missing audit")
    return coverage


def matrix(directories, output, complete=True):
    calls, checks, coverage = [], [], []
    declared = collections.defaultdict(set)
    for k in csvin(ROOT / "audit/core-callables.csv"):
        declared[k["manifest"]].add(int(k["id"]))
    visited = set()
    for folder in directories:
        key = folder.name
        suite = key if key in SHAPES else "qwen"
        label = "U" if suite != "qwen" else key
        insist(key not in visited, "duplicate workload", key)
        visited.add(key)
        validate_card(folder)
        data, cases = parse(folder, suite, label, 0,4, "matrix", 2, SHAPES[suite])
        device_evidence(folder,data)
        coverage.extend(opportunities(folder,data,declared[key]))
        calls.extend(data)
        checks.extend(cases)
        print(key, "verified",len(data),"calls",len(cases),"checks",flush=True)
    if complete:
        insist(visited == (set(SHAPES)-{"qwen"}) | {"O","F","C","D2","ZW2","U"}, "matrix incomplete", visited)
    csvout(output / "validation.csv", calls)
    csvout(output / "checks.csv", checks)
    csvout(output / "kernel-coverage.csv",coverage)


def validate_card(path):
    text = "".join(rows(path / "card.log"))
    insist("910B2" in text and "No running processes found" in text and "SUCCESS " in text,
           path, "missing idle / success witness")


def allocation_file(path):
    # Before the split writer, allocator and framework spans shared stderr.
    if (path/"heap.log").exists() or (path/"heap.log.gz").exists():
        return path/"heap.log"
    return path/"stderr.log"


def probe_files(path):
    return ["sites.txt","heap.log"] if (path/"heap.log").is_file() else ["sites.txt"]


def origins(path):
    allocation = collections.Counter()
    volume = collections.Counter()
    for line in rows(allocation_file(path)):
        if line.startswith("HEAP "):
            _, index, count, size, *trace = line.split()
            stack = (frame.rsplit("@",1)[0] for frame in trace)
            library = next((lib for lib in stack if not lib.startswith(
                ("alloc_watch", "libstdc++", "libgcc_s", "libc.so"))), "unknown")
            if library.startswith(("libhost_runtime.so","orch_so_")):
                module = "hbg"
            elif library.startswith(("_task_interface","libpython")):
                module = "binding"
            elif library.startswith(("libruntime","libascend","libacl","libdrv","libprof","liberror_manager")):
                module = "driver"
            else:
                module = "other"
            allocation[module] += int(count)
            volume[module] += int(size)
        elif line.startswith("HEAP_TOTAL"):
            _, index, count, lost = line.split()
            insist(not int(lost) and int(count)==sum(allocation.values()), path, "incomplete sample")
            yield {"index":int(index), "total":int(count), "dropped":int(lost),
                   **{k+"_count":allocation[k] for k in ("hbg","binding","driver","other")},
                   **{k+"_bytes":volume[k] for k in ("hbg","binding","driver","other")}}
            allocation.clear()
            volume.clear()
    insist(not allocation, path, "missing allocation trailer")


def allocations(folders, output):
    stats = []
    for path in folders:
        validate_card(path)
        key = path.name.split("-")
        suite = key[0]
        threads, level = map(int,key[1:]) if len(key)>1 else (6,3)
        cases = [json.loads(t[7:]) for t in rows(path/"stdout.log")
                 if t.startswith("RESULT ") and '"event": "case"' in t]
        data, _ = parse(path, suite, "U",level,threads,"alloc",cases[0]["rounds"],[c["shape"] for c in cases])
        results = list(origins(path))
        insist(len(data)==len(results),path,"incomplete heap evidence")
        visited=set()
        for d, result in zip(data,results):
            insist(d["index"]==result["index"],path,"out of order")
            if d["index"]:
                stance="repeat" if d["hit"] else "relink"
            elif d["shape"] in visited:
                stance="revisit"
            elif d["hit"]:
                stance="new_payload"
            else:
                stance="first"
            visited.add(d["shape"])
            row = {k:d[k] for k in ("suite","shape","threads","level","inv","index","hit","change",
                                     "defs","graphs","image","work","scratch")}
            stats.append(dict(**row, phase=stance, process_first=int(d["inv"]==1), **{k:v for k,v in result.items() if k!="index"}))
    csvout(output / "allocations.csv", stats)
    return stats
