"""Verify that a clean build used the same production sources and child kernel bytes."""
import argparse
from pathlib import Path
import re
import shutil
import subprocess

from evidence import ROOT, LAB, csvin, csvout, rows, sha, insist


def archive(name):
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
    csvout(ROOT/"audit/rebuilt.csv",summaries)
    shutil.copyfile(log,witnesses/"clean-build.log")
    shutil.copyfile(tree/"audit/core-callables.csv",witnesses/"rebuilt-callables.csv")
    insist(all(r["children"]==r["identical"] for r in summaries),"different payloads between checkouts")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("name")
    archive(p.parse_args().name)
