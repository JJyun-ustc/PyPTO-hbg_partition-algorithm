"""Derive workload properties from recorded inputs and independent source counts."""
import argparse
from collections import Counter, defaultdict
import json
from pathlib import Path
import re

from evidence import ROOT, SHAPES, csvin, csvout, rows, insist
from structure import stack_census, verify, compare_payloads


def group(data, keys):
    bins=defaultdict(list)
    for row in data:
        bins[tuple(row[k] for k in keys)].append(row)
    return bins


def events(path, event):
    for s in rows(path/"stdout.log"):
        if s.startswith("RESULT "):
            v=json.loads(s[7:])
            if v["event"]==event:
                yield v


def operator_cases(matrix, calls, name):
    # Flat and Graph must agree on every field naming numerical inputs.
    flat,graph=([*events(matrix/(name+"_"+suffix),"case")] for suffix in ("flat","graph"))
    keys="workload shape params rtol atol rounds".split()
    insist([[r[k] for k in keys] for r in flat]==[[r[k] for k in keys] for r in graph],
           name,"different inputs by form")
    source=(ROOT/"workloads"/(name+"_graph.cpp")).read_text()
    if name=="attention":
        unroll=int(re.search(r"#define N_UNROLL (\d+)",source)[1])
        heads=int(re.search(r"q_tile = std::min\(num_heads, (\d+)UL\)",source)[1])
    for r in graph:
        shape,p=r["shape"],r["params"]
        if name=="attention":
            lens=p.get("context_lens_list",[p["context_len"]]*p["batch"])
            insist(len(lens)==p["batch"] and all(x>0 for x in lens),shape,"invalid lengths")
            q=(p["num_heads"]+heads-1)//heads
            length=unroll*p["block_size"]
            iterations=q*sum((n+length-1)//length for n in lens)
            graphs,defs=q*len(lens),len(set(lens))
            lanes=iterations*4
            # One alloc_tensors and one completion per manual scope.
            nodes=lanes+2*graphs
            extras=dict(batch=p["batch"],heads=p["num_heads"],dimension=p["head_dim"],block=p["block_size"],
                        shortest=min(lens),longest=max(lens),unroll=unroll,unrolled_groups=iterations)
        else:
            tile,k,groups,n=map(int,shape.split("x"))
            insist([tile,k,groups*k,n]==[p[x] for x in
                   ("incore_data_size","grid_k","matmul_add_task_num","incore_loop")],shape,"BGEMM parameters")
            graphs,defs=k*groups,1
            lanes=graphs*2
            nodes=lanes+graphs
            # Logical loads/stores from the official vector and matrix kernels.
            # No cache or external-memory inference.
            extras=dict(tile=tile,k=k,group_count=groups,incore_loop=n,
                        flops=graphs*n*(2*tile**3+tile**2),logical_bytes=graphs*n*24*tile**2,
                        distinct_tensor_bytes=n*groups*(2*k+1)*4*tile**2)
        matches=[c for c in calls if c["suite"]==name+"_graph" and c["shape"]==shape and int(c["level"])]
        insist(len(matches)==12,shape,"missing calls")
        for c in matches:
            if name=="bgemm" and c["cross_csr"]!="":
                expected=(k-1)*groups*(2 if c["level"]=="1" else 1)
                insist(int(c["cross_csr"])==expected,shape,"unexpected K-step frontier",c["level"])
            for key,value in dict(graphs=graphs,defs=defs,nodes=nodes,lanes=lanes).items():
                if key=="lanes" and not c[key]:
                    continue
                insist(int(c[key])==value,shape,key,c[key],value,"unexpected workload structure")
        yield dict(suite=name,shape=shape,defs=defs,graphs=graphs,nodes=nodes,lanes=lanes,**extras)


def summarize(calls, checks):
    for (suite,label),data in group(calls, ["suite","label"]).items():
        evidence = [c for c in checks if c["suite"]==suite and c["label"]==label]
        insist(all(int(r["verified"])==1 for r in data) and all(r["passed"]=="True" for r in evidence),
               suite,label,"incomplete verification")
        def total(field, items=evidence):
            return sum(int(c.get(field) or 0) for c in items)
        n=total("n")
        if suite in ("stack","local"):
            insist(n==total("exact") and total("state_checks",data)==7*len(data),suite,"reference mismatch")
        yield dict(suite=suite,label=label,configurations=len(set(c["shape"] for c in data)),
                   calls=len(data),checks=len(evidence),elements=n,exact=total("exact") if suite in ("stack","local") else "",
                   preserved=total("preserved"),max_abs=max(float(r["maximum"]) for r in evidence),
                   untouched_predicated=total("untouched",data),state_hashes=total("state_checks",data),
                   peak_sample_bytes=max(int(r["peak_sample_bytes"]) for r in data),
                   prg=sum(int(c["level"])>0 for c in data),
                   closure_builds=sum(c["hit"]=="0" for c in data),exact_reuses=sum(c["hit"]=="1" for c in data))


def routing(matrix,calls):
    probes=events(matrix/"local","routing")
    path=ROOT/"workloads/local.cpp"
    per=path.read_text().count(".set_predicate(")
    for shape,r in zip(SHAPES["local"],probes,strict=True):
        distribution=r["distribution"]
        active=sum(int(k>0) for k in distribution)
        inactive=len(distribution)-active
        insist(active==r["active"] and sum(distribution)==r["size"] and min(distribution)>=0,shape)
        data=[c for c in calls if c["suite"]=="local" and c["shape"]==shape]
        insist(len(data)==16 and all(int(c["route_count"])==r["size"] and int(c["active"])==active and
               int(c["inactive_experts"])==inactive for c in data),shape,"inconsistent routing")
        for c in data:
            if int(c["level"]):
                insist(int(c["observed_skipped"])==per*inactive and int(c["predicates"])==per*len(distribution),
                       shape,"inconsistent dispatch")
        yield dict(shape=shape,distribution=" ".join(map(str,distribution)),rows=r["size"],active=active,
                   inactive=inactive,task_sites_per_expert=per,predicates=per*len(distribution),
                   skipped=per*inactive,passed=per*active,unchanged_per_call=data[0]["untouched"])


def structural(calls):
    for (suite,shape,level,budget),data in group([c for c in calls if int(c["level"])],
                                               ["suite","shape","level","threads"]).items():
        result=dict(suite=suite,shape=shape,level=level,threads=budget)
        for k in ("defs","graphs","nodes","groups","formulas","edges","cross","strong","repairs","fragments",
                  "owners","image","work","cpu_list","raw","encoded","cross_csr","join_csr",
                  "redundant","lanes","distinct_kernel_ids","predicates","skipped"):
            values={row[k] for row in data if row.get(k,"")!=""}
            insist(len(values)<=1,suite,shape,level,budget,k,"unstable compiled structure",values)
            result[k]=next(iter(values),"")
        result["hits"]=sum(int(c["hit"]) for c in data)
        result["calls"]=len(data)
        for k in ("m_graphs","before_join","changes","exposed_ticks","prep_ticks","sync","deferred"):
            seq=[int(c[k]) for c in data]
            result[k+"_min"]=min(seq)
            result[k+"_max"]=max(seq)
        yield result


def main(name):
    path=ROOT/"results"/name
    source=ROOT/"raw"/name/"matrix"
    calls=csvin(path/"validation.csv")
    checks=csvin(path/"checks.csv")
    compare_payloads()
    verify(name,list(stack_census()))
    analyses=[part for op in ("attention","bgemm") for part in operator_cases(source,calls,op)]
    csvout(path/"geometry.csv",analyses)
    csvout(path/"routes.csv",list(routing(source,calls)))
    csvout(path/"summary.csv",list(summarize(calls,checks)))
    csvout(path/"structure.csv",list(structural(calls)))
    print("verified",len(calls),"calls",len(checks),"oracles",len(analyses),"operator configurations")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("name")
    main(p.parse_args().name)
