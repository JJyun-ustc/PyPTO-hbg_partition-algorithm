"""Track inputs, numerical reference capture, and their identity across the study.

Only the small records travel with the checkout. Work files stay in the same
private directory as their original generation. Does not create NPU contexts.
"""
from collections import Counter
from pathlib import Path
import argparse
import hashlib
import json
import shutil

from evidence import ROOT, LAB, insist, rows, sha, csvout
from qualification import validate_card
from run_study import package


def index():
    for item, sub in (("qwen","tmp"),("deepseek","ds")):
        for r in rows(LAB/"logs"/(item+"-fixtures.sha256")):
            digest, file = r.strip().split()
            path = LAB/"work"/sub/file
            insist(path.is_file() and sha(path)==digest,path,"fixture changed")
            yield item, path, digest
    for file in sorted((LAB/"work/ds-reference").glob("*.pt")):
        yield "reference",file,sha(file)


def archive(out, suite, name, replay):
    target = out/suite
    if not target.exists():
        if replay:
            package(LAB/"inputs"/suite,target)
        else:
            # The original capture kept card.log in the logs directory.
            path = LAB/"scratch"/name
            insist((LAB/"logs"/(name+".rc")).read_text().strip()=="0",name)
            bridge = LAB/"tmp"/("capture-"+name)
            bridge.mkdir(exist_ok=True)
            for p in [*path.glob("*.log"),*path.glob("*.sha256"),path/"ascend"]:
                if not (bridge/p.name).exists():
                    (bridge/p.name).symlink_to(p)
            shutil.copyfile(LAB/"logs"/(name+".log"),bridge/"card.log")
            package(bridge,target)
    validate_card(target)
    return target


def check_reference(folder, suite):
    import torch
    hashes = {}
    count = Counter()
    for line in rows(folder/"stdout.log"):
        if not line.startswith("RESULT "):
            continue
        obj = json.loads(line[7:])
        count[obj["event"]]+=1
        if obj["event"]=="case":
            insist(obj["mode"]=="ref" and obj["rounds"]==2 and int(obj["level"])==0 and
                   obj["threads"]==4 and obj["workload"]==suite, "wrong ref condition",suite)
            hashes.clear()
        if obj["event"]=="state_change":
            hashes[obj["name"]] = obj["hash"]
        if obj["event"]=="reference":
            values = torch.load(LAB/"work/ds-reference"/(suite+"-"+obj["case"]+".pt"),
                                weights_only=True,map_location="cpu")
            tensors = {k:hashlib.sha256(memoryview(v.contiguous().view(torch.uint8).numpy())).hexdigest()
                       for k,v in values.items() if isinstance(v,torch.Tensor)}
            cache = {k:v for k,v in values.items() if isinstance(v,str)}
            insist(len(hashes)==7 and hashes==cache and tensors==obj["hashes"], suite, "reference mismatch")
        if obj["event"] in ("check","state_match"):
            insist(obj.get("matched",obj.get("passed")) is True,suite,"oracle mismatch")
    n = count["case"]
    insist(count["reference"]==n==count["pass"] and count["run"]==2*n and
           count["state_match"]==7*n and count["check"]==n*{"stack":1,"local":3,"routing":5}[suite],
           suite,"unexpected comparison count",count)
    return n


def run(check=False, replay=False):
    out=ROOT/"raw"/("replay_inputs" if replay else "inputs")
    out.mkdir(parents=True,exist_ok=True)
    summaries=list(index())
    counts=Counter(k for k,p,h in summaries)
    insist(counts=={"qwen":4,"deepseek":69,"reference":8},counts)
    table = "".join(h+"  "+str(p.relative_to(LAB))+"\n" for _,p,h in summaries)
    if check or (out/"inputs.sha256").exists():
        insist((out/"inputs.sha256").read_text()==table,"input or reference changes")
    else:
        (out/"inputs.sha256").write_text(table)
        for item in ("deepseek-fixtures.json","deepseek-fixtures.sha256","qwen-fixtures.sha256"):
            shutil.copyfile(LAB/"logs"/item, out/item)
    for suite,name in [("stack","ds-stack-ref2"),("routing","ds-routing-ref1"),("local","ds-local-ref1")]:
        folder=archive(out,suite,name,replay)
        print(suite,check_reference(folder,suite),"reference outputs and all INOUT digests match")
    print("verified",dict(counts),sum(p.stat().st_size for _,p,h in summaries),"serialized bytes")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--check",action="store_true")
    p.add_argument("--replay",action="store_true")
    args=p.parse_args()
    run(args.check,args.replay)
