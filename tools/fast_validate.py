"""Read-only audit of the published short screens, each denominator and break point."""
from collections import defaultdict
import json
import math
import re
import subprocess
import sys

if not __debug__:
    sys.exit("Evidence validation requires assertions.")

from evidence import ROOT, csvin, sha
from fast_tables import embed

F=ROOT/"results/fast"
RAW=ROOT/"raw/fast"
GATES=["basegate","r1gate","r2gate"]


def evidence(tag):
    source=RAW/tag
    header=source/"design.json"
    design=json.loads(header.read_text())
    verdict=json.loads((F/tag/"decision.json").read_text())
    assert verdict["design"]==sha(header) and verdict["phase"]==design["phase"]
    previous=sha(header)
    count=check=0
    for j,spec in enumerate(design["plan"],1):
        directory=source/f"{j:03d}"
        receipt=directory/"receipt.json"
        data=json.loads(receipt.read_text())
        assert data["parent"]==previous and data["job"]==spec and data["rc"]==0
        assert {f.name for f in directory.iterdir()}==set(data["files"])|{"receipt.json"}
        for key,h in data["files"].items():assert sha(directory/key)==h,key
        previous=sha(receipt)
        count+=data["invocations"]
        check+=data["checks"]
    assert json.loads((source/"closed.json").read_text())["parent"]==previous
    assert verdict["checks"]==check and verdict["invocations"]==count
    return verdict


def same(a,b):
    return math.isclose(float(a),float(b),rel_tol=1e-12,abs_tol=1e-12)


def screen(tag):
    result=F/tag
    decision=evidence(tag)
    assert decision["invocations"]==1914 and decision["checks"]==118
    calls=csvin(result/"calls.csv")
    groups=defaultdict(list)
    keys=("suite","shape","label","level","threads")
    for r in calls:
        key=tuple(r[k] for k in keys)
        groups[key].append(r)
    assert len(groups)==66 and len(calls)==1914
    for r in csvin(result/"cells.csv"):
        key=tuple(r[k] for k in keys)
        group=groups.pop(key)
        assert [int(x["index"]) for x in group]==list(range(29))
        assert [int(x["verified"]) for x in group]==[0]*28+[1]
        assert same(float(r["cold_ms"])*1e6,group[0]["wall_ns"])
        assert same(float(r["cold_bind_ms"])*1e6,group[0]["bind_ns"])
        for col in ("bind","wall","device","runner","chip","publish","prepare"):
            integers=sorted(int(x[col+"_ns"]) for x in group[4:])
            assert len(integers)==25 and same(r[col+"_ms"],integers[12]/1e6)
            assert same(r[col+"_mean_ms"],sum(integers)/25e6) and same(r[col+"_p99_ms"],integers[-1]/1e6)
        if int(r["level"]):assert [int(x["hit"]) for x in group]==[0]+[1]*28
    assert not groups
    rules=csvin(result/"thresholds.csv")
    passed=0
    for r in rules:
        a,b=(float(r[k+"_ms"] or r[k+"_ratio"]) for k in ("value","bound"))
        good={"<":a<b,"<=":a<=b,">=":a>=b}[r["op"]]
        assert good==bool(int(r["passed"]))
        passed+=good
    assert len(rules)==82 and 82-passed==decision["failed"] and decision["passed"]==(passed==82)
    return passed


def main():
    for tag in ("baseverify","r1verify","r2verify"):
        d=evidence(tag)
        assert d["passed"] and d["invocations"]==64 and d["checks"]==112 and d["state_checks"]==168
    print("passed constraints in chronological order",[screen(k) for k in GATES])
    phases=[]
    for p in RAW.glob("*/design.json"):
        phases.append(json.loads(p.read_text())["phase"])
        if p.parent.name not in GATES:evidence(p.parent.name)
    assert sorted(phases)==sorted(["check","gate"]*3+["probe"])
    assert not json.loads((F/"r2gate/decision.json").read_text())["passed"]
    assert not (ROOT/"raw/study_fast").exists()
    probe=json.loads((F/"finalprobe/decision.json").read_text())
    assert probe["passed"] and probe["hot"]==40 and not (probe["hbg_count"] or probe["rtMalloc"] or probe["rtFree"])
    visit=[x for x in csvin(ROOT/"results/final_transport/transfers.csv") if x["initial"]=="0"]
    assert len(visit)==141 and all(not int(x[k]) for x in visit for k in ("hbg_count","rtMalloc","rtFree","dropped"))
    assert len(csvin(F/"compiled.csv"))==21
    report=(ROOT/"03_Official_Workloads_910B2_Evaluation.md").read_text()
    parts=re.findall(r"<!-- fast ([^\n]+?) -->\n(.*?)\n<!-- end fast \1 -->",report,re.S)
    assert parts and len(parts)==report.count("<!-- fast ")
    for title,table in parts:
        tag,kind=title.split()
        assert embed(tag,kind,table) in report and table in (F/tag/"tables.md").read_text()
    assert set(GATES)=={s.split()[0] for s,_ in parts}
    workers=csvin(F/"ledger.csv")
    assert len(workers)==17 and sum(int(r["calls"]) for r in workers)==6140
    assert sum(int(r["checks"]) for r in workers)==879
    assert all(int(a["end_ns"])<int(b["start_ns"]) for a,b in zip(workers,workers[1:]))
    assert same(sum(float(r["seconds"]) for r in workers),workers[-1]["cumulative_s"])
    index=csvin(ROOT/"audit/runtime-files.csv")
    assert len(index)==(ROOT/"audit/runtime.patch").read_bytes().count(b"diff --git ")
    assert all(sha(ROOT/r["source"])==r["sha256"] for r in index)
    assert not subprocess.check_output(["git","diff","--name-only","d2a7c26","HEAD","--","simpler/examples",
                                        "simpler/simpler_setup/goldens"],cwd=ROOT)
    print("verified",len(parts),"measured tables,",len(index),"integration files and",len(workers),"worker intervals")


if __name__=="__main__":
    main()
