"""Export and check the runtime-only patch against a private O source checkout."""
import argparse
from pathlib import Path
import subprocess
import tempfile
import shutil

from evidence import ROOT, LAB, insist, csvin, sha


def extract(target):
    baseline="d2a7c26"
    payload=subprocess.check_output(["git","diff","--no-ext-diff","--full-index","--relative=simpler",
                                     baseline,"HEAD","--","simpler/src"],cwd=ROOT)
    manifest=csvin(ROOT/"audit/runtime-files.csv")
    insist(payload and len(manifest)==payload.count(b"diff --git "),"patch coverage")
    with tempfile.TemporaryDirectory(dir=LAB/"tmp",prefix="basecheck-") as scratch:
        tmp=Path(scratch)
        shutil.copytree(LAB/"work/O/src",tmp/"src",symlinks=True)
        for opts in (["--check"],[]):
            subprocess.run(["git","apply","--no-index","--whitespace=error",*opts,"-"],input=payload,
                           cwd=tmp,check=True)
        for r in manifest:
            p=tmp/Path(r["source"]).relative_to("simpler")
            insist(sha(p)==r["sha256"]==sha(ROOT/r["source"]),p,"patch result differs")
        subprocess.run(["diff","-qr","--exclude=compile_commands.json",str(tmp/"src"),
                        str(ROOT/"simpler/src")],check=True)
    target.parent.mkdir(exist_ok=True,parents=True)
    target.write_bytes(payload)
    print("verified patch from pristine O to U",len(manifest),"files",len(payload),"bytes")


if __name__=="__main__":
    extract(ROOT/"audit/runtime.patch")
