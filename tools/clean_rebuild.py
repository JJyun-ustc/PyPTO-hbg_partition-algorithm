"""Archive the isolated CPU reproduction and verify its records without the working build tree."""
import argparse
from pathlib import Path
import re
import shutil
import subprocess

from compare_replay import digest
from evidence import ROOT,LAB,csvin,csvout,insist,sha

BASE=ROOT/"raw/tests/fast"
SUMMARY=ROOT/"audit/clean-rebuild.csv"


def collect():
    top=LAB/"fast"
    log=top/"full_cpu.log"
    assert (top/"full_cpu.rc").read_text().strip()=="0"
    match=re.search("^Private reproduction in (.+)$",log.read_text(),re.M)
    folder=Path(match[1]).resolve()
    insist(folder.is_relative_to(LAB/"replays") and folder.name.startswith("short-rebuild-"),"not a private build")
    tree=folder/"delivery"
    revision=subprocess.check_output(["git","rev-parse","HEAD"],cwd=tree,text=True).strip()
    assert "Commit "+revision in log.read_text()
    for ext in ("log","rc","sh"):
        f=top/("full_cpu."+ext)
        assert not (BASE/f.name).exists()
        shutil.copyfile(f,BASE/f.name)
    checks=[
        ("source","audit/runtime-files.csv"),("patch","audit/runtime.patch"),
        ("scanned-lines","audit/runtime-review.csv"),("kernels","audit/core-callables.csv"),
        ("reference","raw/operators/graph.csv"),("reference","raw/operators/flat.csv"),
        ("reference","raw/operators/short.csv")]
    pairs=[(purpose,ROOT/name,tree/name) for purpose,name in checks]
    for f in sorted((BASE/"topology").glob("*.csv.gz")):
        pairs.append(("topology",f,folder/"tmp/tables"/f.stem))
    for name in ("arm-sites.csv","arm-handoffs.csv","arm-ops.csv"):
        pairs.append(("ARM",ROOT/"results/fast-elf/r2verify"/name,folder/"tmp/elf"/name))
    report=[]
    for purpose,left,right in pairs:
        a,b=digest(left),digest(right)
        insist(a==b,purpose,left,"private rebuild mismatch")
        report.append(dict(revision=revision,role=purpose,source=str(left.relative_to(ROOT)),
                           independent=str(right.relative_to(folder)),published_content=a.hex(),rebuilt_content=b.hex()))
    csvout(SUMMARY,report)


def verify():
    report=csvin(SUMMARY)
    revision,={x["revision"] for x in report}
    assert re.fullmatch("[0-9a-f]{40}",revision) and len(report)==31
    assert not subprocess.check_output(["git","diff","--name-only",revision,"HEAD","--","simpler/src",
                                        "simpler/examples","workloads","tests/official_link.cpp",
                                        "tests/dispatch_test.cpp","tools/fresh.sh"],cwd=ROOT)
    assert subprocess.check_output(["git","diff","--name-only","60339ea","HEAD","--","simpler/src",
                                    "simpler/examples","workloads"],cwd=ROOT,text=True).splitlines()==[
                                        "simpler/src/common/host_build_graph/prg/README.md"]
    for r in report:
        assert digest(ROOT/r["source"]).hex()==r["published_content"]==r["rebuilt_content"]
    lines=(BASE/"full_cpu.log").read_text()
    assert (BASE/"full_cpu.rc").read_text().strip()=="0" and "CPU BUILD VERIFIED" in lines
    assert set(re.findall(r"^Building ([A-Z0-9]+) in ",lines,re.M))=={"O","F","C","D2","ZW2","U"}
    assert lines.count("iteration=3 audit=1")==21
    for text in (lines,(BASE/"r2units.log").read_text()):
        assert re.findall(r"^\[  PASSED  \] (\d+) tests\.$",text,re.M)==["50","5","6","9"]
        assert text.count("PASS geometry anchored_affinity")==2
    assert len(csvin(ROOT/"audit/core-callables.csv"))==1338
    print("verified clean CPU rebuild",revision[:9],len(report),"paired artifacts, 70 tests and two contract builds")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--record",action="store_true")
    options=p.parse_args()
    if options.record:
        collect()
    verify()
