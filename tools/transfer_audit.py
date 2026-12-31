"""Archive the Gate 2 counterexample, intermediate failure and transfer proof."""
from collections import Counter
import argparse
import json
import re
import shutil

from evidence import ROOT, LAB, rows, csvin, csvout, sha, host, insist
from qualification import origins, validate_card, allocation_file, probe_files
from run_study import package

ORIGINAL = {"before":"hostBefore","intermediate":"hostAfter1","final":"hostAfter3"}


def device(path):
    for line in rows(allocation_file(path)):
        if line.startswith("HEAP_DEVICE "):
            _,idx,count,amount,releases=line.split()
            yield dict(index=int(idx),rtMalloc=int(count),rtMalloc_bytes=int(amount),rtFree=int(releases))


def preserve(base, sources):
    receipts=[]
    for key,directory in sources.items():
        source=LAB/"scratch"/directory
        output=base/key
        copied=package(source,output,probe_files(source))
        if key=="final":
            for k in ("U.runtime.sha256","attention_graph.sha256"):
                insist(copied[k]==sha(LAB/"logs"/k),key,k,"different binary")
        receipts.extend(dict(stage=key,source=directory,file=k,sha256=v) for k,v in copied.items())
    csvout(base/"receipts.csv",receipts)


def read(path):
    out=[]
    validate_card(path)
    serial,links=host(path)
    links=list(links)
    heaps=list(origins(path))
    dev=list(device(path))
    fixed=path.name=="final"
    observations=[]
    seen=set()
    cases=Counter()
    for text in rows(path/"stdout.log"):
        if not text.startswith("RESULT "):
            continue
        r=json.loads(text[7:])
        kind=r["event"]
        if kind=="case":
            case=r
            p=r["params"]
            insist(not p["child_memory"] and r["threads"] in (4,6) and r["rounds"]==6,path,r)
            policy=case["shape"]
            level=int(case["level"])
            budget=int(case["threads"])
            cases[policy,level,budget]+=1
        elif kind=="check":
            i=len(out)
            h=heaps[i]
            s=serial[i]
            link=links[i]
            initial=int(policy not in seen)
            seen.add(policy)
            insist(r["passed"] and r["index"]==h["index"]==i%6 and r["shape"]==policy and
                   link["level"]==level and s["observed_threads"]==budget and
                   s["observed_owners"]==link["owners"] and s["inv"]==i+1,path,"observation",i)
            row=dict(stage=path.name,inv=i+1,policy=policy,initial=initial,level=level,threads=budget,
                     hit=link["hit"],reason=link["change"],max_abs=r["maximum"],elements=r["n"],
                     staging_address=r.get("address",""),seed=r.get("seed",1234),**h)
            if fixed:
                insist(dev[i]["index"]==r["index"],"device ordinal")
                row.update(dev[i])
                if not initial:
                    insist(not h["hbg_count"] and not dev[i]["rtMalloc"] and not dev[i]["rtFree"],
                           "hot allocation",i,h,dev[i])
            out.append(row)
        elif kind in ("physical","delayed"):
            observations.append(r)
    if fixed:
        insist(len(dev)==len(heaps)==len(out)==144 and len(serial)==len(links)==146,"transfer counts")
        insist(len(cases)==18 and all(n==(2 if k[0]=="HostStaged" else 1) for k,n in cases.items()),
               "wrong transfer matrix")
        insist(len({r["staging_address"] for r in out})==1 and out[0]["staging_address"] and
               dev[0]["rtMalloc"]>0 and sum(r["initial"] for r in out)==3,"invalid staging test")
        insist([r["event"] for r in observations]==["physical","physical","delayed","delayed"],
               "missing delayed copy backs")
        first,second,b,a=observations
        insist(first["address"] and second["address"] and first["address"]!=second["address"] and
               first["seed"]!=second["seed"] and first["undelivered"] and second["undelivered"],
               "pending generation was not isolated")
        for p,q in ((first,a),(second,b)):
            insist(q["passed"] and p["address"]==q["address"] and p["seed"]==q["seed"],
                   "wrong output for delayed reader")
    else:
        insist(len(out)==len(heaps)==len(links)==len(serial)==18 and not dev,"initial probe census")
        if path.name=="before":
            insist(all(r["hbg_count"]==8 and r["hbg_bytes"]==608 for r in out[1:]),"counterexample")
        else:
            insist(out[1]["hbg_count"]==1 and out[1]["hbg_bytes"]==128,"pool watermark")
    return out,observations


def derive(tag):
    base=ROOT/"raw"/tag
    result=ROOT/"results"/tag
    counts=[]
    stages={}
    for r in csvin(base/"receipts.csv"):
        folder=base/r["stage"]
        insist(sha(folder/r["file"])==r["sha256"],folder,"changed transfer receipt")
        stages[r["stage"]]=folder
    for key,folder in stages.items():
        items,obs=read(folder)
        counts.extend(items)
        hot=[v for v in items if not v["initial"]]
        print(key,len(items),"windows",len(hot),"warm",sum(r["hit"] for r in hot),"warm hits",
              sum(r["hbg_count"] for r in hot),"HBG allocations in warm cases")
        if obs:
            csvout(result/"delayed.csv",obs)
    csvout(result/"transfers.csv",counts)


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("tag")
    p.add_argument("--archive",action="store_true")
    p.add_argument("--current",help="only preserve this new transfer probe (for a clean replay)")
    a=p.parse_args()
    insist(a.tag.isidentifier(),a.tag)
    if a.archive or a.current:
        preserve(ROOT/"raw"/a.tag,{"final":a.current} if a.current else ORIGINAL)
    derive(a.tag)
