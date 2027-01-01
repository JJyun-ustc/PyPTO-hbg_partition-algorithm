"""Match each raw campaign to its own committed sources, payloads, order and deployment."""
import argparse
from collections import Counter
import json
from pathlib import Path
import re
import subprocess

from evidence import ROOT,csvin,csvout,insist,sha,rows
from fast_protocol import plan

BASES=("base","r1","r2")
BOARD=ROOT/"audit/placement-b.json"


def git(*args):
    return subprocess.check_output(["git",*args],cwd=ROOT)


def check():
    root=ROOT/"raw/fast"
    before=json.loads(BOARD.read_text())
    files={n for h,n in (row.split() for row in rows(ROOT/"raw/inputs/inputs.sha256"))}
    history=[]
    stages=sorted((root.glob("*/design.json")),key=lambda f:json.loads(f.read_text())["created"])
    for f in stages:
        tag=f.parent.name
        h=json.loads(f.read_text())
        revision=h["base"]
        insist(re.fullmatch("[a-f0-9]{40}",revision),tag,"invalid git pointer")
        current=h["identity"]
        insist(current["source"]==git("rev-parse",revision+":simpler/src").decode().strip() and
               current["official"]==git("rev-parse",revision+":simpler/examples").decode().strip(),
               tag,"source closure")
        insist(not git("diff","--name-only","dba4e79",revision,"--","simpler/examples","workloads",
                       "simpler/simpler_setup/goldens"),tag,"official workload changed")
        import hashlib
        for k,d in current["scripts"].items():
            insist(not Path(k).is_absolute() and ".." not in Path(k).parts and
                   hashlib.sha256(git("show",revision+":"+k)).hexdigest()==d,tag,k,"script or fixture table mismatch")
        insist(current["machine"]==before["machine"] and current["activation"]==before["activation_sha256"] and
               files==set(h["inputs"]),tag,"unexpected environment or input set")
        for k,d in before["installed"].items():
            # The optimized runtime and the orchestration objects were rebuilt.
            if k.startswith("work/"):
                insist(current["installed"][k]==d,k,"historical installation changed")
        for n,v in current["build"].items():
            if n.split(".")[0] in ("O","F","C","D2","ZW2"):
                insist(before["seal"]["build/"+n]==v,tag,n,"historical binary changed")
        if h["phase"]=="gate":
            link=h["previous"]
            gate=json.loads((root/link["name"]/"design.json").read_text())
            verdict=ROOT/"results/fast"/link["name"]/"decision.json"
            insist(gate["identity"]==current and gate["phase"]=="check" and
                   sha(verdict)==link["sha256"] and json.loads(verdict.read_text())["passed"],tag,"admission seal")
        for i,j in enumerate(h["plan"],1):
            d=f.parent/f"{i:03d}"
            home="delivery/simpler/" if j["label"]=="U" else "work/"+j["label"]+"/"
            for manifest in d.glob("*.sha256"):
                for row in rows(manifest):
                    digest,rel=row.split()
                    insist(current["installed"][home+rel]==digest,tag,manifest.name,rel,"installation mismatch")
        history.append(dict(tag=tag,phase=h["phase"],revision=revision,production=current["source"],
                            official=current["official"],inputs=len(h["inputs"]),installed=len(current["installed"]),
                            build_manifests=len(current["build"]),frozen=len(current["scripts"]),workers=len(h["plan"]),
                            design=sha(f),terminal=sha(f.parent/"closed.json")))
    frozen={r["tag"]:r for r in history}
    for prefix in BASES:
        if prefix+"gate" not in frozen:continue
        insist(frozen[prefix+"verify"]["production"]==frozen[prefix+"gate"]["production"],prefix)
    insist(len({v["official"] for v in history})==1 and len({v["inputs"] for v in history})==1,
           "official ancestry")
    csvout(ROOT/"results/fast/sources.csv",history)
    print("matched",len(history),"campaigns to Git sources, preflight, input and installation manifests")


if __name__=="__main__":
    check()
