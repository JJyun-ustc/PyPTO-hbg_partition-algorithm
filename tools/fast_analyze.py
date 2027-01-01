"""Validate every paired arm from immutable stdout, STRACE, manifests and device witnesses."""
import argparse
import collections
from datetime import datetime
import json
import math
from pathlib import Path
import re
import statistics as st

from evidence import (ROOT, csvin, csvout, device_evidence, insist, join_spans, positive,
                      python_calls, rows, sha)
from fast_protocol import plan, calls, cells, manifests, SHORT
from qualification import validate_card, origins
from transfer_audit import device
from placements import chip


def groupby(data, fields):
    groups=collections.defaultdict(list)
    for r in data:
        groups[tuple(r[k] for k in fields)].append(r)
    return groups


def unpack(path,spec):
    verify=spec["mode"]=="matrix"
    phase=spec["mode"]
    label=spec["label"]
    expected=[label if r["suite"]=="qwen" else r["suite"] for r in spec["segments"]]
    callables={}
    sections=[]
    active=None
    materials=[]
    for text in rows(path/"stdout.log"):
        if not text.startswith("RESULT "):continue
        event=json.loads(text[7:])
        kind=event["event"]
        if kind=="callable":
            name=event["manifest"]
            insist(name not in callables and name in expected,path,"unknown callable")
            f=path/(name+(".qwen" if name==label else "")+".sha256")
            insist("/"+event["key"]+"/callable.bin" in f.read_text(),path,"callable manifest")
            callables[name]=text
        elif kind=="start_segment":
            i=len(sections)
            k=spec["segments"][i]
            insist(not active and all(k[key]==event[key] for key in k),path,"wrong sequence")
            active=[callables[expected[i]]]
        elif kind=="end_segment":
            insist(active and spec["segments"][len(sections)]["suite"]==event["suite"],path,"end order")
            sections.append(active)
            active=None
        else:
            insist(active is not None,path,"unframed evidence")
            active.append(text)
            if kind=="materials":materials.append(event)
    insist(active is None and set(expected)==set(callables),path,"missing segments")
    reference={}
    for f in ["graph.csv","short.csv"]:
        for r in csvin(ROOT/"raw/operators"/f):
            key=(r["suite"],r["shape"])
            check=(r["inputs"],r["golden"])
            insist(reference.setdefault(key,check)==check,key,"oracle conflict")
    expected_materials=[(s["suite"].split("_")[0],x) for s in spec["segments"]
                        if "_" in s["suite"] for x in s["shapes"]] if phase!="alloc" else []
    insist([(r["suite"],r["shape"]) for r in materials]==expected_materials,path,"missing material identity")
    for r in materials:
        insist(reference[r["suite"],r["shape"]]==(r["inputs"],r["golden"]),path,"tensor or oracle changed")
    measurements,checks=[],[]
    for s,section in zip(spec["segments"],sections,strict=True):
        level,budget=s["sequence"][0]
        a,b=python_calls(path,s["suite"],label,level,budget,phase,spec["rounds"],s["shapes"],
                         stream=section,sequence=s["sequence"] if phase=="timing" else None)
        for x in b:x["call"]+=len(measurements)
        measurements.extend(a)
        checks.extend(b)
    insist(len(measurements)==calls(spec),path,"wrong dose")
    join_spans(path,measurements,phase)
    if verify:
        device_evidence(path,measurements)
    schema=[positive(line.split("[PRG-schema]",1)[1]) for line in rows(path/"stderr.log") if "[PRG-schema]" in line]
    optimized=[r for r in measurements if r["level"]]
    for row,extra in zip(optimized,schema,strict=True):
        insist(extra["handles"]==1 and extra["stored_nodes"]<=row["nodes"],path,"invalid template identity")
        row.update(extra)
    if verify:
        local=[]
        batches=[]
        for line in rows(path/"events.log"):
            if "[PRG-batch]" in line:
                a,b=line.split("[PRG-batch]",1)
                batches.append((a,positive(b)))
            if "[PRG-local]" in line:
                local.append((line.split("[PRG-local]")[0],positive(line.split("[PRG-local]",1)[1])))
        stamp=re.compile(r"\d{4}-\d\d-\d\d-\d\d:\d\d:\d\d\.\d+\.\d+")
        ordered=[q[1] for q in sorted(local,key=lambda x:stamp.search(x[0])[0])]
        pub=[q[1] for q in sorted(batches,key=lambda x:stamp.search(x[0])[0])]
        if pub:insist(len(pub)==len(ordered),path,"truncated batch records")
        at=0
        for row in optimized:
            n=row["threads"]
            group=ordered[at:at+n]
            if pub:
                parties=pub[at:at+n]
                insist(sorted(x["tid"] for x in parties)==list(range(n)),path,"missing senders")
                remote={r["tid"]:r["remote"] for r in group}
                insist(all(x["publishes"]<=remote[x["tid"]] for x in parties),path,"more batches than words")
                row["publishes"]=sum(x["publishes"] for x in parties)
                if "single" in parties[0]:
                    row["single_arrivals"]=sum(x["single"] for x in parties)
                    insist(row["single_arrivals"]<=row["groups"],path,"too many direct gates")
            at+=n
            insist(sorted(x["tid"] for x in group)==list(range(n)),path,"partial worker group")
            totals={key:sum(x[key] for x in group) for key in ("direct","remote","admitted","sync_blocks","complete","groups")}
            insist(totals["complete"]==row["nodes"] and totals["groups"]==row["groups"] and
                   totals["direct"]+totals["remote"]==totals["admitted"],path,"unbalanced releases",totals)
            row.update({k:v for k,v in totals.items() if k not in ("complete","groups")})
        insist(at==len(ordered),path,"extra owner activity")
    for x in measurements:
        if x["level"] and x["suite"]=="local":
            branch=(ROOT/"workloads/local.cpp").read_text().count(".set_predicate(")
            insist(branch>0 and x["observed_skipped"]==branch*x["inactive_experts"],path,"wrong skip count")
        if phase=="timing":
            insist(x["verified"]==(x["index"]==spec["rounds"]-1),path,"last oracle")
            if x["level"]:
                insist(x["hit"]==int(x["index"]!=0),path,x["inv"],"unexpected cold/hot state")
    if phase=="alloc":
        for r,heap,backend in zip(measurements,origins(path),device(path),strict=True):
            insist(r["index"]==heap["index"]==backend["index"],path,"bad allocation boundary")
            r.update(heap,**{k:v for k,v in backend.items() if k!="index"})
    return measurements,checks


def reparse(tag):
    folder=ROOT/"raw/fast"/tag
    design=folder/"design.json"
    header=json.loads(design.read_text())
    phase=header["phase"]
    jobs=plan(phase)
    insist(header["tag"]==tag and header["plan"]==jobs,"changed schedule",tag)
    parent=sha(design)
    witnesses=[]
    rows_out=[]
    checks=[]
    board_info=json.loads((ROOT/"audit/placement-b.json").read_text())
    identity=header["identity"]
    insist(identity["machine"]==board_info["machine"] and identity["activation"]==board_info["activation_sha256"],
           tag,"wrong machine")
    last=0
    for i,j in enumerate(jobs,1):
        d=folder/f"{i:03d}"
        receipt=d/"receipt.json"
        r=json.loads(receipt.read_text())
        insist(r["parent"]==parent and r["job"]==j and r["index"]==i and r["rc"]==0 and
               last<=r["start"]<r["end"],d,"receipt chain")
        insist({x.name for x in d.iterdir()}==set(r["files"])|{"receipt.json"},d,"evidence inventory")
        parent=sha(receipt)
        last=r["end"]
        for f,value in r["files"].items():
            insist(sha(d/f)==value,d,f,"raw file digest changed")
        for f in [j["label"]+".runtime.sha256",*manifests(j)]:
            insist(sha(d/f)==identity["build"][f],d,"build changed")
        validate_card(d)
        card=(d/"card.log").read_text()
        board=chip(card)
        insist(board_info["board"]==board and
               [x for x in card.splitlines() if x.startswith("SUCCESS ")]==["SUCCESS "+j["label"]+" "+j["mode"]],
               d,"wrong card or unfinished")
        a,b=unpack(d,j)
        insist(len(a)==r["invocations"] and len(b)==r["checks"],d,"count mismatch")
        prev=r["start"]
        for row in a:
            insist(prev <= row["begin_ns"] and row["begin_ns"]+row["chip_ns"]<=last,d,"clock envelope")
            prev=row["begin_ns"]+row["chip_ns"]
        for row in a+b:
            row.update(block=j["block"],job=i)
        rows_out.extend(a)
        checks.extend(b)
        witnesses.append(dict(job=i,block=j["block"],label=j["label"],cells=cells(j),calls=len(a),checks=len(b),
                              **board,started=r["utc_start"],ended=r["utc_end"],elapsed_s=r["elapsed_s"],receipt=parent))
    end=json.loads((folder/"closed.json").read_text())
    insist(end["parent"]==parent and len(jobs)==end["count"] and
           len([p for p in folder.iterdir() if p.is_dir()])==len(jobs),"incomplete campaign")
    print(tag,phase,len(rows_out),"calls",len(checks),"verified outputs",sum(r.get("state_checks",0) for r in rows_out),
          "state matches",sum(int(r["n"]) for r in checks),"elements")
    return phase,sha(design),witnesses,rows_out,checks

def estimates(data, phase):
    warmup=3 if phase=="gate" else 5
    steady=25 if phase=="gate" else 31
    output=[]
    for key,group in groupby(data, ["job","suite","shape","label","level","threads"]).items():
        start=group[0]
        assert [x["index"] for x in group]==list(range(steady+warmup+1))
        hot=group[1+warmup:]
        item={k:start[k] for k in ("block","job","suite","shape","label","threads","level")}
        item.update(first_inv=start["inv"],process_first=int(start["inv"]==1),warmup=warmup,steady=len(hot),
                    cold_ms=start["wall_ns"]/1e6,cold_bind_ms=start["bind_ns"]/1e6,
                    hot_hits=sum(r.get("hit",0) for r in hot),peak_GiB=start["peak_sample_bytes"]/2**30)
        for stage in ("wall","bind","publish","prepare","runner","device","chip"):
            values=[r[stage+"_ns"]/1e6 for r in hot]
            item[stage+"_ms"]=st.median(values)
            item[stage+"_mean_ms"]=st.mean(values)
            item[stage+"_p99_ms"]=sorted(values)[math.ceil(.99*len(values))-1]
        for metric in ("observed_prepared_m","observed_changes","observed_skipped","image","work","scratch"):
            values=[r[metric] for r in hot if metric in r]
            if values:item[metric]=st.mean(values)
        output.append(item)
    return output


def screen(table):
    tests=[]
    def check(name, suite, shape, level, threads, value, bound, strict=False):
        passed=value<bound if strict else value<=bound
        tests.append(dict(test=name,suite=suite,shape=shape,level=level,threads=threads,value_ms=value,
                          bound_ms=bound,op="<" if strict else "<=",passed=int(passed)))
    for suite,shapes in SHORT.items():
        for shape in shapes:
            rows=[r for r in table if r["suite"]==suite and r["shape"]==shape]
            def arm(level,threads,label="U"):
                found,=[r for r in rows if (r["label"],r["level"],r["threads"])==(label,level,threads)]
                return found
            def wall(level,threads,label="U"):
                return arm(level,threads,label)["wall_ms"]
            def test(name,l,t,limit,strict=False,field="wall_ms"):
                check(name,suite,shape,l,t,arm(l,t)[field],limit,strict)
            for t in (4,6):
                if suite=="qwen":
                    for l in (1,2,3):
                        test("W1_absolute",l,t,37.2,True)
                        test("W1_F_reference",l,t,36.89)
                        test("W1_F_paired",l,t,wall(0,4,"F"))
                        test("W1_O_paired",l,t,wall(0,4,"O"),True)
                        test("W1_compatibility",l,t,wall(0,t),True)
                        test("W1_cold",l,t,70,True,"cold_ms")
                        test("W1_bind",l,t,.35,False,"bind_ms")
                        if t==6:test("W1_6T",l,t,wall(l,4))
                elif suite=="local":
                    for l in (2,3):
                        test("W2B_compatibility",l,t,wall(0,t))
                        if t==4:test("W2B_absolute",l,t,3.12 if shape=="native" else 3.44)
                        else:test("W2B_6T",l,t,wall(l,4))
                else:
                    for l in (2,3):
                        test("others_compatibility",l,t,wall(0,t))
            if suite=="bgemm_graph" and shape=="128x2x250x1":
                # A visible gain means >=0.5% speed improvement on a predeclared direct comparison.
                ratios=[wall(l-1,t)/wall(l,t) for l in (1,2,3) for t in (4,6)]
                ratios.extend(wall(l,4)/wall(l,6) for l in (2,3))
                best=max(ratios)
                tests.append(dict(test="fine_positive",suite=suite,shape=shape,level="",threads="",
                                  op=">=",value_ratio=best,bound_ratio=1.005,passed=int(best>=1.005)))
    return tests


def analyze(tag):
    phase,digest,processes,data,checks=reparse(tag)
    out=ROOT/"results/fast"/tag
    csvout(out/"processes.csv",processes)
    csvout(out/"calls.csv",data)
    csvout(out/"checks.csv",checks)
    verdict=dict(tag=tag,phase=phase,design=digest,workers=len(processes),invocations=len(data),checks=len(checks),
                 elapsed_s=sum(row["elapsed_s"] for row in processes),passed=True)
    if phase in ("gate","formal"):
        summary=estimates(data,phase)
        csvout(out/"cells.csv",summary)
        if phase=="gate":
            assert len(summary)==66
            rules=screen(summary)
            csvout(out/"thresholds.csv",rules)
            misses=[r for r in rules if not r["passed"]]
            verdict.update(passed=not misses,thresholds=len(rules),failed=len(misses),
                           failures=dict(collections.Counter(r["test"] for r in misses)))
    elif phase=="probe":
        later=[r for r in data if r["index"]>0]
        metrics={k:sum(r[k] for r in later) for k in ("hbg_count","rtMalloc","rtFree","dropped")}
        verdict.update(passed=not any(metrics.values()),hot=len(later),**metrics)
    elif phase in ("check","expand"):
        selected=[r for r in data if r["level"]]
        verdict.update(prg=len(selected),local_words=sum(x["direct"] for x in selected),
                       cross_thread_words=sum(x["remote"] for x in selected),
                       sync_blocks=sum(x["sync_blocks"] for x in selected),
                       state_checks=sum(r["state_checks"] for r in data))
    (out/"decision.json").write_text(json.dumps(verdict,indent=2,sort_keys=True)+"\n")
    print("decision",verdict["passed"],"worker seconds",round(verdict["elapsed_s"],1),verdict.get("failures",{}))


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("tag")
    args=p.parse_args()
    analyze(args.tag)
