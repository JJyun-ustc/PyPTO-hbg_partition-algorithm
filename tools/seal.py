"""Construct or verify the full source and evidence manifest from a closed index."""
import argparse
from pathlib import Path
import subprocess

from evidence import ROOT, insist, sha


def run(verify=False):
    def git(*args):
        return subprocess.check_output(["git", *args],cwd=ROOT)
    insist(not git("ls-files","--others","--exclude-standard"), "untracked output, stage all delivery files")
    target=ROOT/"SHA256SUMS"
    files=[f.decode() for f in git("ls-files","-z").split(b"\0") if f and f!=b"SHA256SUMS"]
    insist(all("\n" not in f and "\\" not in f and not (ROOT/f).is_symlink() for f in files),
           "unsupported path in distribution")
    lines = "".join(sha(ROOT/name)+"  "+name+"\n" for name in sorted(files))
    if verify:
        insist(target.read_text()==lines,"content or population changed")
    else:
        target.write_text(lines)
    print("verified" if verify else "sealed",len(files),"files excluding SHA256SUMS")


if __name__=="__main__":
    args=argparse.ArgumentParser()
    args.add_argument("--verify",action="store_true")
    run(args.parse_args().verify)
