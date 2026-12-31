"""Expose every attribution bucket, including unresolved allocation stack heads."""
import argparse
from collections import Counter
from qualification import allocation_file
from evidence import ROOT, csvin, csvout, rows, insist


def extract(folder, data):
    inv = 0
    modules = Counter()
    volume = Counter()
    for text in rows(allocation_file(folder)):
        if text.startswith("HEAP "):
            _,index,count,size,*frames = text.split()
            prefix = ("alloc_watch","libc.so","libgcc_s","libstdc++")
            first = next((f.rsplit("@",1)[0] for f in frames if not f.startswith(prefix)), "unknown")
            modules[first] += int(count)
            volume[first] += int(size)
        elif text.startswith("HEAP_TOTAL "):
            _,index,total,dropped=text.split()
            current=data[inv]
            inv+=1
            insist(int(current["inv"])==inv and index==current["index"] and
                   int(total)==sum(modules.values()) and not int(dropped),folder,inv)
            for module in sorted(modules):
                yield dict(**{k:current[k] for k in ("suite","shape","threads","level","inv","index","phase")},
                           module=module,count=modules[module],bytes=volume[module])
            modules.clear()
            volume.clear()
    insist(inv==len(data) and not modules,folder,"missing samples")


def report(name):
    root=ROOT/"results"/name
    totals=csvin(root/"allocations.csv")
    all_samples=[]
    for folder in sorted((ROOT/"raw"/name/"heap").iterdir()):
        parts=folder.name.split("-")
        budget,level=parts[1:] if len(parts)>1 else ("6","3")
        current=[r for r in totals if (r["suite"],r["threads"],r["level"])==(parts[0],budget,level)]
        all_samples.extend(extract(folder,current))
    insist(sum(int(r["total"]) for r in totals)==sum(r["count"] for r in all_samples),"traces")
    csvout(root/"modules.csv",all_samples)
    n=Counter()
    for row in all_samples:
        if row["phase"]!="first":
            n[row["module"]]+=row["count"]
    print("hot allocation owners",dict(n))


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("name")
    report(p.parse_args().name)
