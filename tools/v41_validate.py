"""Second, streaming read of raw runs. No estimator or protocol generator imports."""
import collections
import gzip
import hashlib
import json
import math
from pathlib import Path
import re
import statistics
import subprocess
import tempfile

from evidence import ROOT, csvin, rows, sha
from fast_elf import check as arm_check

BASE=ROOT/"results/v41"
RAW=ROOT/"raw/v41"
PREVIOUS="v4.0-60339ea-verified"
if not __debug__:
    raise SystemExit("Assertions must be enabled")


def git(*args):
    return subprocess.check_output(["git",*args],cwd=ROOT,text=True).strip()


def identity():
    assert git("rev-parse",PREVIOUS)=="61384ade926fd2461e3351c295f6c512ec268a62"
    assert not git("diff","--name-only",PREVIOUS,"HEAD","--","simpler/examples","workloads",
                   "simpler/simpler_setup","simpler/python",".gitignore")
    prod=git("diff","--name-only",PREVIOUS,"HEAD","--","simpler/src").splitlines()
    assert prod and all("/host_build_graph/" in f for f in prod)
    assert not any("/incore/" in f for f in prod)
    for trial in ("check1","stream2","probe1","check2","stream3","probe2","study_v41"):
        des=json.loads((RAW/trial/"design.json").read_text())
        stamp=des["identity"]
        assert stamp["inputs"]==sha(ROOT/"raw/inputs/inputs.sha256")
        for k,path in [("src","simpler/src"),("examples","simpler/examples"),("workloads","workloads")]:
            assert stamp[k]==git("rev-parse",stamp["head"]+":"+path)
    change=json.loads((RAW/"study_v41/amendment.json").read_text())
    fixed=json.loads((RAW/"probe2/design.json").read_text())["identity"]
    assert change["src"]==git("rev-parse",change["head"]+":simpler/src")==fixed["src"]
    assert change["builds"]["U.runtime.sha256"]==fixed["builds"]["U.runtime.sha256"]
    for f in git("diff","--name-only",change["head"],"HEAD","--","simpler/src").splitlines():
        assert f=="simpler/src/common/host_build_graph/prg/README.md"
    files=["fast_entry.py","fast_arm.sh","trial.py","v41_packet.py","v41_burst.py","v41_protocol.py",
           "qwen.py","ds_run.py","operators.py","cases.py","onboard.sh"]
    assert not git("diff","--name-only","ae21fae","HEAD","--",*["tools/"+p for p in files])
    assert not git("diff","--name-only","815ab06",change["head"],"--","simpler/src")
    for name in ("gate-a","rings","gate-b"):
        assert "APPROVED" in (ROOT/("reviews/v41/"+name+".md")).read_text()
    lab=ROOT/"raw/tests/v41"
    for f in ("unit2","unit3","native2","native3","build2","build4","link42","packet1"):
        assert (lab/(f+".rc")).read_text().strip()=="0"
    assert (lab/"unit3.log").read_text().count("modulo_D2 baseline=2 renamed=1 bytes=64 backing=256 patches=3")==2
    assert (lab/"native3.log").read_text().count("[  PASSED  ]")==4
    assert (lab/"packet1.log").read_text().count("SAME CHILDREN")==3
    logs=list(rows(lab/"build4.log"))
    cases=[r for r in logs if r.startswith("internal_OPERANDS ")]
    assert len(cases)==28 and all(" output=0 " in r and " renamed=0 " in r for r in cases)
    assert all(" total=23320 " in s and " inout=11080 " in s for s in cases[:4])
    assert all(" total=253 " in s and " input=253 " in s for s in cases[4:8])
    before,now,after=[json.loads((lab/f"installation-{key}.json").read_text()) for key in ("before","rings","after")]
    assert now==after
    assert all(before[k]==now[k] for k in before if k!="installation")
    assert before["installation"].keys()==now["installation"].keys()
    delta={k for k,v in before["installation"].items() if now["installation"][k]!=v}
    assert delta=={"delivery/simpler/build/lib/a2a3/onboard/host_build_graph/"+name for name in
                   ("libhost_runtime.so","libaicpu_kernel.so")}
    assert len(now["inputs"])==81
    for line in rows(ROOT/"raw/inputs/inputs.sha256"):
        h,file=line.split()
        assert now["inputs"][file][0]==h
    for idx in range(1,9):
        d=RAW/"study_v41"/f"{idx:03d}"
        j=json.loads((d/"receipt.json").read_text())["job"]
        tree="delivery/simpler" if j["label"]=="U" else "work/"+j["label"]
        for path in d.glob("*.sha256"):
            for text in rows(path):
                hash_,name=text.split()
                assert now["installation"][tree+"/"+name]==hash_,(path,name)
    print("Checked immutable Git roots, kernels, fixture identities and the one U runtime amendment")


def eligible():
    table=set()
    def add(suite,shape,label,levels,threads):
        for level in levels:
            for t in threads:
                table.add((label,suite,shape,level,t))
    add("qwen","m","O",[0],[4])
    for l in ("F","ZW2"):
        add("qwen","m",l,[0],[4,6])
    for q in ("m","s","d","w"):
        add("qwen",q,"U",range(5) if q=="m" else (0,2,3,4),[4,6])
    add("stack","all","U",range(5),[4,6])
    for case in ["0","4","32","native"]:
        add("local",case,"U",range(5),[4,6])
    for family,shapes in {"attention":["short","wide","ragged","many"],
                          "bgemm":["128x2x250x1","128x2x250x2","128x2x250x4","128x2x32x32"]}.items():
        for shape in shapes:
            add(family+"_graph",shape,"U",range(5),[4,6])
            add(family+"_flat",shape,"U",[0],[4,6])
    for family,shape in (("local","32"),("attention","wide"),("bgemm","128x2x250x1"),("bgemm","128x2x32x32")):
        add(family+"_burst",shape,"U",[2,3,4],[4,6])
    assert len(table)==209
    return table


def uid(row):
    return (row["label"],row["suite"],row["shape"],int(row["level"]),int(row["threads"]))


def close(a,b):
    return math.isclose(float(a),float(b),rel_tol=1e-12,abs_tol=1e-12)

def records():
    expected=eligible()
    bycell=collections.defaultdict(list)
    ordered={1:[],2:[]}
    calls=iter(csvin(BASE/"calls.csv.gz"))
    total=0
    memory=collections.Counter()
    clock_delta=collections.Counter()
    for idx in range(1,9):
        folder=RAW/"study_v41"/f"{idx:03d}"
        block=1 if idx<5 else 2
        spans={}
        for line in rows(folder/"stderr.log"):
            if "[STRACE]" not in line:
                continue
            m=re.search(r"\binv=(\d+) .*?\bname=chip\.run\.(runner_run\.device_wall|bind|runner_run)\s+.*?dur=(\d+)",line)
            if not m:
                continue
            inv,key,ns=m.groups()
            field={"runner_run.device_wall":"device","runner_run":"runner","bind":"bind"}[key]
            row=spans.setdefault(int(inv),{})
            assert field not in row
            if field=="device":
                cycles=re.search(r"dev_start_cycle=(\d+) dev_end_cycle=(\d+) dev_cnt_hz=(\d+)",line)
                a,b,hz=map(int,cycles.groups())
                assert b>a and hz>0 and abs((b-a)*1_000_000_000-int(ns)*hz)<=hz
                clock_delta[((b-a)*1_000_000_000)//hz-int(ns)]+=1
            row[field]=int(ns)
        position=0
        condition=None
        for line in rows(folder/"stdout.log"):
            if not line.startswith("RESULT "):
                continue
            x=json.loads(line[7:])
            if x["event"]=="start_segment":
                suite=x["suite"]
            elif x["event"]=="memory":
                memory[suite]=max(memory[suite],x["used"])
            elif x["event"]=="case":
                shape=x["shape"]
            elif x["event"]=="condition":
                assert not condition or ordinal==29
                condition=(x["label"],suite,shape,x["level"],x["threads"])
                assert condition in expected
                ordered[block].append(condition)
                ordinal=0
            elif x["event"]=="run":
                entry=next(calls)
                position+=1
                assert int(entry["job"])==idx and int(entry["inv"])==position and int(entry["block"])==block
                assert condition==uid(entry) and ordinal==x["index"]==int(entry["index"])
                assert int(entry["wall_ns"])==x["wall_ns"]
                for key in ("bind","device","runner"):
                    assert int(entry[key+"_ns"])==spans[position][key]
                if condition[3]:
                    assert int(entry["hit"])==int(ordinal>0)
                if ordinal>=4:
                    bycell[condition,block].append(entry)
                    bycell[condition,"both"].append(entry)
                ordinal+=1
                total+=1
        assert ordinal==29 and position==len(spans)
    assert total==12122 and next(calls,None) is None
    report=next(ROOT.glob("03_*.md")).read_text()
    for name in ("qwen","stack","local","local_burst"):
        assert f"{memory[name]/2**30:.3f} GiB" in report
    assert set(clock_delta)<={0,1}
    print("Clock differences in ns",sorted(clock_delta.items()))
    assert ordered[1]==ordered[2][::-1] and set(ordered[1])==expected and len(ordered[1])==209
    pooled={}
    for row in csvin(BASE/"cells.csv")+csvin(BASE/"blocks.csv"):
        block=int(row["block"]) if row["block"]!="both" else "both"
        subset=bycell.pop((uid(row),block))
        assert int(row["steady"])==len(subset)==(50 if block=="both" else 25)
        for key in ("wall","device","bind","runner"):
            values=sorted(int(r[key+"_ns"]) for r in subset)
            n=len(values)
            med=(values[n//2]+values[(n-1)//2])/2e6
            assert close(row[key+"_ms"],med)
            if key!="runner":
                assert close(row[key+"_p95_ms"],values[math.ceil(.95*n)-1]/1e6)
        k=8 if row["suite"].endswith("_burst") else 1
        assert int(row["steps"])==k
        assert close(float(row["requests_s"])*float(row["wall_ms"]),1000*k)
        assert int(row["m_nonzero"])==sum(int(x.get("observed_prepared_m") or 0)>0 for x in subset)
        key=(row["suite"],row["shape"],row["arm"],int(row["threads"]),str(block))
        assert key not in pooled
        pooled[key]=row
    assert not bycell
    comp=csvin(BASE/"comparisons.csv")
    for r in comp:
        suite=r["suite"]
        s=suite
        if r["kind"]=="packet_per_step":
            s="local" if suite=="local_burst" else suite.replace("_burst","_graph")
        if r["kind"]=="flat":
            s=suite.replace("_graph","_flat")
        for block in ("both","1","2"):
            a=pooled[s,r["shape"],r["a"],int(r["a_threads"]),block]
            b=pooled[suite,r["shape"],r["b"],int(r["b_threads"]),block]
            for metric in ["wall","device","bind"]:
                ratio=float(a[metric+"_ms"])/float(b[metric+"_ms"])
                ratio*=int(b["steps"])/int(a["steps"])
                if block=="both":
                    assert close(r[metric+"_speedup"],ratio)
                    assert close(r[metric+"_reduction_pct"],100*(1-1/ratio))
                    assert int(r[metric+"_band"])==int(abs(1-1/ratio)<.005)
                else:
                    assert close(r[metric+"_block"+block],ratio)
        for metric in ("bind","device","wall"):
            first,second=(float(r[metric+"_block"+n]) for n in ("1","2"))
            p=float(r[metric+"_speedup"])
            assert int(r[metric+"_reversal"])==int((first-1)*(second-1)<0)
            assert close(float(r[metric+"_paired_speedup"])**2,first*second)
            assert close(r[metric+"_paired_reduction_pct"],100*(1-1/math.sqrt(first*second)))
            assert int(r[metric+"_pool_disagrees"])==int((p-1)*(first-1)<0 and (p-1)*(second-1)<0)
    print("Independent raw replay passed",total,"calls,",len(pooled),"summaries,",len(comp),"contrasts")


def main():
    identity()
    records()
    with tempfile.TemporaryDirectory() as temp:
        report=Path(temp)/"arm"
        arm_check("v41-probe2",False,output=report)
        for f in report.iterdir():
            assert sha(f)==sha(ROOT/"results/fast-elf/v41-probe2"/f.name)
    print("Independent HBG-Unified v4.1 evidence checks passed")


if __name__=="__main__":
    main()
