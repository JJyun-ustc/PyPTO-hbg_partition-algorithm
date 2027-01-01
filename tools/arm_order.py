"""Cross-check the observed ARM64 instruction sites of the optimized PRG executor.

This census is restricted to the measured ELF and linked source tree. It does
not infer which PCs were executed, or model the accelerator MMIO protocol.
"""
import argparse
from collections import Counter
import json
import re
import subprocess

from evidence import ROOT, csvout, insist, rows, sha

KERNEL = "build/lib/a2a3/onboard/host_build_graph/libaicpu_kernel.so"
PREFIX = "simpler::hbg::prg::Executor::"
OPERATIONS = re.compile(r"^(?:ldar[bwh]?|stlr[bwh]?|ldaxr[bwh]?|stlxr[bwh]?|"
                        r"ldxr[bwh]?|stxr[bwh]?|dsb|isb|dmb|yield|wfe|sev|sevl|"
                        r"cas[a-z]*|ld(?:add|set|clr|eor)[a-z]*|swp[a-z]*)$")
NAME = re.compile(r"^([a-f0-9]+) <(.*)>:$")
CODE = re.compile(r"^\s*([a-f0-9]+):\s+(\S+)\s*(.*)$")


def capture(folder):
    image=ROOT/"simpler"/KERNEL
    dump=subprocess.check_output(["objdump","-dC","--no-show-raw-insn",image],text=True)
    selected=[]
    active=False
    for line in dump.splitlines():
        hit=NAME.match(line)
        if hit:
            active=hit[2].startswith(PREFIX) and not hit[2].endswith("@plt")
        if active and line.strip():
            selected.append(line.rstrip())
    folder.mkdir(exist_ok=False,parents=True)
    output=folder/"executor.asm"
    output.write_text("\n".join(selected)+"\n")
    sites=list(scan(output))
    args=["addr2line","-aCif","-e",image,*("0x"+s["pc"] for s in sites)]
    labels=subprocess.check_output(args,text=True).replace(str(ROOT/"simpler")+"/","")
    (folder/"source-lines.txt").write_text(labels)
    data=dict(image=KERNEL,sha256=sha(image),sites=len(sites),
              listing=sha(output),locations=sha(folder/"source-lines.txt"))
    (folder/"evidence.json").write_text(json.dumps(data,indent=2,sort_keys=True)+"\n")


def scan(file):
    function=""
    for line in rows(file):
        name=NAME.match(line)
        if name:
            insist(name[2].startswith(PREFIX),name[2])
            function=name[2].removeprefix(PREFIX)
            continue
        op=CODE.match(line)
        if not op:
            continue
        pc,mnemonic,args=op.groups()
        if OPERATIONS.fullmatch(mnemonic):
            yield dict(pc=pc,method=function.split("(")[0],mnemonic=mnemonic,operands=args.strip())
        elif mnemonic in ("b","bl"):
            insist(not any(n in args for n in ("__atomic_", "__aarch64_cas", "pthread_mutex_")),
                   function,pc,"inspect out-of-line synchronization before using this census")


# Pairs of source obligations, not presumed addresses. Inline expansion may
# duplicate one instruction. We keep every match and require both endpoints.
PAIRS = [
    ("visible",("prepare","&published.visible"),("observe","&materialized.visible")),
    ("budget",("observe","grants_.store("),("materialize","grants_.load(")),
    ("fallback",("observe","grants_.store("),("schedule","grants_.load(")),
    ("window",("finish","limit_.store("),("prepare","limit_.load(")),
    ("queue",("release","&tail, cursor"),("schedule","&space_.tails[owner].size")),
    ("freeze",("release","request_.store("),("schedule","request_.load(")),
    ("ready",("schedule","&reservation.ready"),("advance","&r.ready")),
    ("grant",("advance","go_.store("),("schedule","go_.load(")),
    ("sent",("schedule","&reservation.sent"),("advance","&r.sent")),
    ("stop_S",("resolve","completed_.store("),("schedule","completed_.load(")),
    ("stop_M",("resolve","completed_.store("),("materialize","completed_.load(")),
]


def obligations(sites,pairs=PAIRS):
    for key,writer,reader in pairs:
        row=dict(handoff=key)
        for (method,marker),prefix,role in [(writer,"stlr","publisher"),(reader,"ldar","observer")]:
            found=[s for s in sites if s["method"]==method and marker in s["source"] and
                   s["mnemonic"].startswith(prefix)]
            insist(found,key,role,"missing named publication endpoint")
            where={s["path"]+":"+str(s["line"]) for s in found}
            insist(len(where)==1,key,role,"inspect multiple source sites")
            row[role]=method
            row[role+"_code"]=next(iter(where))
            row[role+"_pc"]=" ".join(s["pc"] for s in found)
        yield row


def derive(folder,report,live,*,pairs=PAIRS,reference=None,source_rev=None):
    data=json.loads((folder/"evidence.json").read_text())
    listing,locations=folder/"executor.asm",folder/"source-lines.txt"
    if reference:
        expected=reference
    elif live:
        expected=sha(ROOT/"simpler"/KERNEL)
    else:
        digest=ROOT/"raw/verified/matrix/U/U.runtime.sha256"
        expected,=[line.split()[0] for line in rows(digest) if line.split()[1]==KERNEL]
    insist(data["sha256"]==expected and data["image"]==KERNEL and data["listing"]==sha(listing)
           and data["locations"]==sha(locations),"inconsistent executor records")
    sites=list(scan(listing))
    symbols=re.split(r"^0x([0-9a-f]+)\n",locations.read_text(),flags=re.M)
    insist(not symbols[0] and data["sites"]==len(sites)==len(symbols)//2,"site count")
    files={}
    for site,pc,frame in zip(sites,symbols[1::2],symbols[2::2],strict=True):
        insist(int(site["pc"],16)==int(pc,16),pc,"unmatched PC")
        parts=frame.splitlines()
        locs=[]
        for entry in parts[1::2]:
            m=re.match(r"^(src/.*?):(\d+)\b",entry)
            if m:
                locs.append((m[1],int(m[2])))
        insist(locs,pc,"no source location")
        path,line=locs[0]
        if path not in files:
            if source_rev is not None:
                from posixpath import normpath
                canonical=normpath(path)
                insist(re.fullmatch(r"[a-f0-9]{40}",source_rev) and canonical.startswith("src/"),
                       "invalid immutable source path")
                files[path]=subprocess.check_output(["git","show",source_rev+":simpler/"+canonical],
                                                    cwd=ROOT,text=True).splitlines()
            else:
                files[path]=(ROOT/"simpler"/path).read_text().splitlines()
        site.update(path=path,line=line,source=files[path][line-1].strip(),
                    outer=locs[-1][0]+":"+str(locs[-1][1]))
    csvout(report/"arm-sites.csv",sites)
    csvout(report/"arm-handoffs.csv",list(obligations(sites,pairs)))
    totals=Counter((r["method"],r["mnemonic"]) for r in sites)
    csvout(report/"arm-ops.csv",[dict(method=fn,op=op,sites=n) for (fn,op),n in sorted(totals.items())])
    print("observed static ARM sites",len(sites),dict(Counter(r["mnemonic"] for r in sites)))
    return sites


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--record",action="store_true",help="extract into a new evidence directory")
    parser.add_argument("--live",action="store_true",help="record the independently built ELF in a private replay")
    args=parser.parse_args()
    label="replay_ordering" if args.live else "ordering"
    base=ROOT/"raw"/label
    if args.record or args.live:
        capture(base)
    derive(base,ROOT/"results"/label,args.live)
