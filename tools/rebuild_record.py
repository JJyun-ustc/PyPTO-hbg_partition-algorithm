"""Verify that a clean build used the same production sources and child kernel bytes."""
import argparse
from collections import Counter
from pathlib import Path
import re
import shutil
import subprocess

from evidence import ROOT, LAB, csvin, csvout, rows, sha, insist


def archive(name, deployment_b=False):
    insist(re.fullmatch(r"[a-z0-9]+",name),"invalid build log name")
    log=LAB/"logs"/(name+".log")
    insist((LAB/"logs"/(name+".rc")).read_text().strip()=="0","clean build did not finish")
    msg=log.read_text()
    where=re.search(r"Private reproduction in (.+)",msg)[1]
    tree=(Path(where)/"delivery").resolve()
    insist(tree.is_relative_to((LAB/"replays").resolve()),"expected a private build directory")
    subprocess.run(["git","diff","--quiet","--","simpler/src","simpler/examples","workloads"],cwd=tree,check=True)
    rev=subprocess.check_output(["git","rev-parse","HEAD"],cwd=tree,text=True).strip()
    subprocess.run(["git","diff","--quiet",rev,"HEAD","--","simpler/src","simpler/examples","workloads"],
                   cwd=ROOT,check=True)
    witnesses=ROOT/"raw/tests"
    if deployment_b:
        witnesses=witnesses/"placement-b"
        witnesses.mkdir(exist_ok=True)
        for filename in ("clean-build.log","rebuilt-callables.csv","rebuilt.csv"):
            insist(not (witnesses/filename).exists(),filename,"previous rebuild receipt exists")
        for filename in ("arm-handoffs.csv","arm-ops.csv","arm-sites.csv"):
            current_table=ROOT/"results/ordering"/filename
            rebuilt_table=tree/"results/replay_ordering"/filename
            insist(sha(current_table)==sha(rebuilt_table),filename,"changed publication sites")
    current=csvin(ROOT/"audit/core-callables.csv")
    clean=csvin(tree/"audit/core-callables.csv")
    def key(r):
        return (r["manifest"],r["id"])
    a,b=({key(r):r for r in items} for items in (current,clean))
    insist(set(a)==set(b) and len(current)==len(clean)==len(b),"incomplete set")
    summaries=[]
    for group in sorted({r["manifest"] for r in current}):
        keys=[k for k in a if k[0]==group]
        matches=sum(a[k]==b[k] for k in keys)
        summaries.append(dict(revision=rev,manifest=group,children=len(keys),identical=matches))
        print(group,matches,"of",len(keys))
    insist(all(r["children"]==r["identical"] for r in summaries),"different payloads between checkouts")
    csvout((witnesses if deployment_b else ROOT/"audit")/"rebuilt.csv",summaries)
    shutil.copyfile(log,witnesses/"clean-build.log")
    shutil.copyfile(tree/"audit/core-callables.csv",witnesses/"rebuilt-callables.csv")


def check_tests(path):
    report=path.read_text()
    expected="geometry anchored_affinity topology frontier local_hazards predicates live_ins leases " \
             "relocation gates publication adaptive strong_order measured_admission"
    batches=[x[5:] for x in report.splitlines() if x.startswith("PASS geometry ")]
    native=re.findall(r"^\[  PASSED  \] (\d+) tests\.$",report,re.MULTILINE)
    insist(batches==[expected]*2 and native==["50","5","6"],path,"incomplete CPU test receipt")


def verify(deployment_b):
    root=ROOT/"raw/tests"
    path=root/"placement-b" if deployment_b else root
    counts=csvin((path if deployment_b else ROOT/"audit")/"rebuilt.csv")
    original=ROOT/"audit/core-callables.csv"
    expected=Counter(r["manifest"] for r in csvin(original))
    revisions={r["revision"] for r in counts}
    insist(len(revisions)==1 and len(counts)==len(expected) and
           all(int(r["identical"])==int(r["children"]) for r in counts) and
           {r["manifest"]:int(r["children"]) for r in counts}==expected and
           sha(path/"rebuilt-callables.csv")==sha(original),path,"independent rebuild evidence mismatch")
    revision,=revisions
    insist(re.fullmatch(r"[0-9a-f]{40}",revision),path,"invalid rebuild revision")
    subprocess.run(["git","diff","--quiet",revision,"HEAD","--","simpler/src","simpler/examples","workloads"],
                   cwd=ROOT,check=True)
    log=path/"clean-build.log"
    check_tests(log)
    if deployment_b:
        check_tests(path/"placement_cpu.log")
        insist("Compared all core manifests and static ARM obligations" in log.read_text(),path,"comparison record")
    print("clean rebuild",revision[:10],len(expected),"programs",sum(expected.values()),"matching kernel entries")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("name",nargs="?")
    p.add_argument("--verify",action="store_true",help="check both published records without private clones")
    p.add_argument("--deployment-b",action="store_true",help="archive the post-migration rebuild separately")
    args=p.parse_args()
    if args.verify and not args.name and not args.deployment_b:
        verify(False)
        verify(True)
    elif args.name and not args.verify:
        archive(args.name,args.deployment_b)
    else:
        p.error("supply a log name to archive or --verify to inspect both published rebuilds")
