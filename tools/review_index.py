"""Review index for new compiler/runtime lines. Inspection complements testing."""
import collections
import re
import subprocess
from pathlib import Path

from evidence import ROOT, csvout, sha, insist

BASE = "d2a7c26"
rules = {
    "model-name":r"\b(?:qwen\w*|deepseek\w*|bgemm\w*|paged_?attention\w*|ZW2|ZTP|ZCL|ZKO|ZFD3|V3Shape)\b",
    "model-literal":r"(?<![\w.])(?:309|170|17|85|5120|17408)(?:[ul]+)?(?![\w.])",
    "device-literal":r"(?<![\w.])(?:20|40|24|48)(?:[ul]+)?(?![\w.])",
    "allocation-review":r"\b(?:new|make_shared|make_unique|run_unique|run_shared|allocate|allocate_shared|"
                        r"malloc|calloc|mmap|realloc|emplace\w*|reserve|resize|assign|push_back|insert)\b",
    "switch-review":r"getenv|^\s*#\s*(?:if|define)\b"
}


def approve():
    out, files = [], {}
    diff = subprocess.check_output(["git","diff",BASE,"--unified=0","--","simpler/src"],text=True,cwd=ROOT)
    reasons = collections.Counter()
    path = None
    for line in diff.splitlines():
        if line.startswith("+++ b/"):
            path = line[6:]
            files[path] = {"source":path,"sha256":sha(ROOT/path),"added":0,"removed":0}
        elif line.startswith("@@"):
            number = int(re.search(r"\+(\d+)",line)[1])
        elif path and line.startswith("-") and not line.startswith("--- "):
            files[path]["removed"]+=1
        elif path and line.startswith("+"):
            files[path]["added"]+=1
            s=line[1:]
            if Path(path).suffix in (".cc",".cpp",".c",".h",".hpp"):
                for name, pat in rules.items():
                    if re.search(pat,s,re.IGNORECASE):
                        reasons[name]+=1
                        out.append(dict(source=path,line=number,category=name,text=s.strip()))
            number+=1
    evidence = ROOT/"audit"
    csvout(evidence/"runtime-files.csv",list(files.values()))
    csvout(evidence/"runtime-review.csv",out)
    print(len(files),"files",dict(reasons))
    insist(len(files)>0 and len(out)>0,"empty review")
    for k in list(rules)[:3]:
        insist(reasons[k]==0,"unreviewed specialization",k)


if __name__=="__main__":
    approve()
