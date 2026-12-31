"""Second read of originals. Uses no event parser or estimator from collect/estimate.

Match inputs against admission, include every steady wall sample and every
first-process bind, recover the ratio using products, and recompute all
primary interval endpoints by enumerating multinomial weights.
"""
from collections import Counter, defaultdict
import argparse
import csv
import gzip
from itertools import combinations_with_replacement
import json
import math
from pathlib import Path
import re

from evidence import ROOT, csvin, csvout, insist


def original(path):
    with gzip.open(path/"stdout.log.gz","rt",errors="replace") as f:
        for s in f:
            if s.startswith("RESULT "):
                yield json.loads(s[7:])


def driver_params(x):
    remove={"event","label","level","mode","rounds","threads","form"}
    return {k:v for k,v in x.items() if k not in remove}


def identity(path):
    configs={}
    slots={}
    for d in sorted((path/"matrix").iterdir()):
        for x in original(d):
            if x["event"]=="case":
                key=x["workload"],x["shape"]
                params=driver_params(x)
                insist(configs.setdefault(key,params)==params,"admission disagreement",key)
            if x["event"]=="routing":
                config=x["distribution"]
                insist(slots.setdefault(key,config)==config,"route disagreement",key)
    return configs,slots


def durations(folder, term):
    pattern=re.compile(r"\bname="+re.escape(term)+r"\s+ts=\d+\s+dur=(\d+)")
    with gzip.open(folder/"stderr.log.gz","rt",errors="replace") as f:
        for line in f:
            m=pattern.search(line)
            if m:
                yield int(m[1])


def middle(r):
    v=sorted(r)
    return (v[len(v)//2]+v[(len(v)-1)//2])/2


def p99(r):
    return sorted(r)[len(r)-len(r)//100-1]


def match(observed,expected,what):
    insist(math.isclose(float(observed),expected,rel_tol=1e-12,abs_tol=1e-12),
           what,observed,expected)


def read_workers(raw, output, configs, slots):
    samples=defaultdict(list)
    cold=defaultdict(list)
    central={}
    hardware={}
    records=[]
    for worker in csvin(output/"workers.csv"):
        job=int(worker["job"])
        folder=raw/f"{job:04d}"
        family=worker["family"]
        block=int(worker["block"])
        order=worker["shapes"].split(",")
        values={}
        actual=[]
        skip=0
        tested=Counter()
        for x in original(folder):
            if x["event"]=="case":
                shape=x["shape"]
                key=family,shape
                insist(driver_params(x)==configs[key] and x["mode"]=="timing",job,key,"input mismatch")
                actual.append(shape)
                values[shape]=[]
            elif x["event"]=="routing":
                insist(x["distribution"]==slots[key],job,key,"predicate distribution changed")
                skip+=1
            elif x["event"]=="run":
                insist(x["index"]==len(values[shape]),job,shape,"ordinal gap")
                values[shape].append(x["wall_ns"])
            elif x["event"]=="check":
                insist(x["passed"] and x["index"]==int(worker["rounds"])-1,
                       job,shape,"unexpected oracle")
                tested[shape]+=1
        insist(actual==order and skip==len(order)*int(family=="local"),job,"wrong order or routes")
        first=next(durations(folder,"chip.run.bind"))
        times=list(durations(folder,"chip.run.runner_run.device_wall"))
        dose=int(worker["rounds"])
        count=int(worker["steady"])
        insist(len(times)==dose*len(order) and sum(tested.values())==int(worker["checks"]),job,"wrong coverage")
        for j,x in enumerate(order):
            full=values[x]
            insist(len(full)==dose and min(full)>0 and tested[x]>0,job,x,"length or oracle")
            cell=family,x,worker["arm"]
            runs=full[-count:]
            device=times[(j+1)*dose-count:(j+1)*dose]
            samples[cell].extend(runs)
            if j==0:
                cold[cell].append(first)
            central[cell,block]=middle(runs)
            hardware[cell,block]=middle(device)
            records.append(dict(job=job,family=family,shape=x,arm=worker["arm"],block=block,
                                checks=tested[x],samples=len(runs),sum_ns=sum(runs),median_ns=middle(runs),
                                device_median_ns=middle(device),cold_ns=first if not j else ""))
    main=csvin(output/"cells.csv")
    insist(len(samples)==len(main),"lost cells")
    for r in main:
        cell=r["family"],r["shape"],r["arm"]
        data=samples[cell]
        initial=cold[cell]
        insist(len(data)==int(r["n"]) and len(initial)==int(r["n_cold"]),cell,"activation count")
        if initial:
            match(r["cold_bind_ns"],middle(initial),cell)
        else:
            insist(not r["cold_bind_ns"],cell,"invented cold sample")
        for m,v in (("median",middle(data)),("mean",sum(data)/len(data)),("p99",p99(data))):
            match(r[f"wall_{m}_ns"],v,(cell,m))
    csvout(output/"independent-workers.csv",records)
    return central,hardware

def direct(x):
    return math.prod(x)**(1/len(x))


def verify_interval(r, blocks):
    point=direct(blocks)
    pairs=[math.sqrt(a*b) for a,b in zip(blocks[0::2],blocks[1::2],strict=True)]
    n=len(pairs)
    expanded=[]
    for ids in combinations_with_replacement(range(n),n):
        weight=math.factorial(n)//math.prod(math.factorial(k) for k in Counter(ids).values())
        copy=direct([pairs[idx] for idx in ids])
        expanded.extend([copy]*weight)
    insist(len(expanded)==n**n,"multinomial count")
    expanded.sort()
    lower=expanded[(n**n-1)//40]
    upper=expanded[(39*n**n-1)//40]
    for k,v in (("ratio",point),("lo",lower),("hi",upper)):
        match(r[k],v,(r["family"],r["contrast"],k))
    for i,v in enumerate(blocks):
        match(r["b"+str(i+1)],v,(r["contrast"],i+1))
    return dict(ratio=point,lo=lower,hi=upper)


def reproduce(folder,wall,device):
    recovered=[]
    partial=defaultdict(list)
    for r in csvin(folder/"paired.csv"):
        if r["metric"] not in ("wall_median_ns","device_median_ns"):
            continue
        view=wall if r["metric"]=="wall_median_ns" else device
        family,x,label,metric=(r[k] for k in ("family","shape","contrast","metric"))
        values=[]
        for b in range(1,int(r["blocks"])+1):
            a=view[(family,x,r["reference"]),b]
            d=view[(family,x,r["candidate"]),b]
            values.append(a/d)
        observed=verify_interval(r,values)
        recovered.append(dict(family=family,shape=x,contrast=label,metric=metric,**observed))
        partial[family,label,metric].append(values)
    for r in csvin(folder/"by-family.csv"):
        if r["metric"] not in ("wall_median_ns","device_median_ns"):
            continue
        family,label,metric=(r[k] for k in ("family","contrast","metric"))
        values=partial[family,label,metric]
        insist(len(values)==int(r["shapes"]),family,label,"wrong shape count")
        observed=verify_interval(r,[direct(items) for items in zip(*values,strict=True)])
        recovered.append(dict(family=family,shape="(family)",contrast=label,metric=metric,**observed))
    csvout(folder/"independent-pairs.csv",recovered)
    print("matched raw walls, cold binds and device spans against",len(wall),
          "block cells and",len(recovered),"contrasts including reweighted percentiles")


def main(name,gate):
    raw=ROOT/"raw"/name
    output=ROOT/"results"/name
    configs,slots=identity(ROOT/"raw"/gate)
    central,device=read_workers(raw,output,configs,slots)
    reproduce(output,central,device)


if __name__=="__main__":
    cli=argparse.ArgumentParser()
    cli.add_argument("name")
    cli.add_argument("--gate",default="verified")
    args=cli.parse_args()
    main(args.name,args.gate)
