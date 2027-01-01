"""Validate published local links, source anchors and relative paths."""
import argparse
import re
import subprocess
from urllib.parse import unquote

from evidence import ROOT, insist
from reviews import HEADER

LINK=re.compile(r"\[[^\]\n]*\]\(([^\n\)]+)\)")
CODE=re.compile(r"L(\d+)(?:-L?(\d+))?$")


def verify(before=False):
    sources=[*sorted(ROOT.glob("*.md")),*sorted((ROOT/"study").glob("*.md")),
             *sorted((ROOT/"audit").glob("*.md")),ROOT/"simpler/src/common/host_build_graph/prg/README.md"]
    sources.append(ROOT/"results/README.md")
    paths=set(subprocess.check_output(["git","ls-files","-z"],cwd=ROOT).decode().split("\0"))
    count=0
    anchors=0
    for path in sources:
        main=path.read_text().split(HEADER)[0]
        for token in LINK.findall(main):
            if token.startswith(("https://","http://")):
                continue
            reference,_,anchor=token.partition("#")
            if before and reference=="SHA256SUMS":
                continue
            resolved=(path.parent/unquote(reference)).resolve() if reference else path
            insist(resolved.is_relative_to(ROOT) and resolved.exists(),path,token,"missing relative target")
            if not before:
                relative=str(resolved.relative_to(ROOT))
                published=(relative in paths if resolved.is_file() else any(s.startswith(relative+"/") for s in paths))
                insist(published,path,token,"untracked reference")
            match=CODE.fullmatch(anchor)
            if match:
                a,b=map(int,[match[1],match[2] or match[1]])
                insist(1<=a<=b<=len(resolved.read_text().splitlines()),path,token,"line reference")
                anchors+=1
            count+=1
    print("checked",count,"local references including",anchors,"source line references")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--before-seal",action="store_true")
    verify(p.parse_args().before_seal)
