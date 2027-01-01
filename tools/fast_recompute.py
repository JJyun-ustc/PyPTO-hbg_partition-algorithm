"""Recompute all fast-study artifacts in a clone after removing the original results."""
import sys
import json
import subprocess
from pathlib import Path

from evidence import ROOT,LAB,insist
from compare_replay import digest

published=Path(sys.argv[1]).resolve()
insist(ROOT.is_relative_to(Path("/data/hbg/unified-v4/replays")) and published!=ROOT,"private copy required")
assert (ROOT/"raw/fast").is_dir()


def run(*args):
    subprocess.run([sys.executable,"-Bu",*args],cwd=ROOT,check=True)


def files(dir):
    return {p.relative_to(dir):digest(p) for p in dir.rglob("*") if p.is_file()}


for key in ("fast","fast-elf","diagnostic","final_transport"):
    (ROOT/"results"/key).rename(LAB/("pre-"+key))
run("tools/fast_critical.py")
run("tools/transfer_audit.py","final_transport")
tags=[]
gate=[]
for d in sorted((ROOT/"raw/fast").glob("*/design.json"),key=lambda p:json.loads(p.read_text())["created"]):
    spec=json.loads(d.read_text())
    tag=spec["tag"]
    tags.append(tag)
    run("tools/fast_analyze.py",tag)
    phase=spec["phase"]
    if phase=="check":
        run("tools/fast_elf.py",tag)
    elif phase=="gate":
        run("tools/fast_diagnose.py",tag)
        gate.append(tag)
run("tools/fast_integrity.py")
run("tools/fast_ledger.py",*tags)
run("tools/fast_architecture.py","r2verify")
run("tools/fast_structure.py")
run("tools/fast_tables.py",*gate,"--verify")
run("tools/fast_gaps.py",*gate)
run("tools/fast_alignment.py",*gate)
run("tools/fast_ui.py",*gate)
before,after=files(published/"results"),files(ROOT/"results")
insist(before==after,"different report data",[str(p) for p in before.keys()|after.keys() if before.get(p)!=after.get(p)])
for name in ("runtime-files.csv","runtime-review.csv"):
    (ROOT/"audit"/name).rename(LAB/("pre-"+name))
run("tools/review_index.py")
for name in ("runtime-files.csv","runtime-review.csv"):
    assert digest(ROOT/"audit"/name)==digest(published/"audit"/name),name
print("All",len(after),"result files match after decompression, plus 2 final runtime audits")
