"""Correlate the independent ordering witness and HBM allocator probe with each original call."""
import argparse

from evidence import ROOT, csvin, csvout, rows, positive, insist
from transfer_audit import device


def ordering(path, validation):
    for folder in sorted((path/"matrix").iterdir()):
        key=folder.name
        if key!="U" and key not in ("stack","local","attention_graph","bgemm_graph"):
            continue
        suite="qwen" if key=="U" else key
        admitted=iter(r for r in validation if r["label"]=="U" and r["suite"]==suite and int(r["level"]))
        proof=None
        for text in rows(folder/"stderr.log"):
            if "[PRG-witness]" in text:
                insist(proof is None,"overlapping proof records",key)
                proof=positive(text.split("[PRG-witness]",1)[1])
            elif "[PRG-link]" in text:
                r=next(admitted)
                link=positive(text.split("[PRG-link]",1)[1])
                insist(link["audited"]==1 and link["hit"]==int(r["hit"]),key,"unchecked link")
                if link["hit"]:
                    insist(proof is None,key,"new proof attached to exact reuse")
                    continue
                insist(proof and proof["joins"]==link["graphs"] and proof["strong_paths"]>=0,key,"proof missing")
                # Retired is the full shell prefix at success. Every invocation
                # has one terminal, and each ordinary outer task is a singleton.
                # Subtract both sorts of terminals to count the actual members.
                retired=int(r["retired"])
                join_members=link["nodes"]-retired
                insist(link["nodes"]==int(r["complete"]) and retired>=proof["joins"] and
                       join_members>=int(r["join_csr"]) and
                       (int(r["level"])!=1 or join_members==int(r["join_csr"])),
                       key,"join population or direct edges inconsistent")
                yield dict(suite=suite,shape=r["shape"],threads=r["threads"],level=r["level"],inv=r["inv"],
                           strong_paths=proof["strong_paths"],joins=proof["joins"],join_members=join_members,
                           retired_shells=retired,direct_join_csr=r["join_csr"],
                           direct_strong_before_reduction=link["strong"],removed=r["redundant"],
                           device_completions=r["complete"],deferred=r["deferred"])
                proof=None
        insist(proof is None and next(admitted,None) is None,key,"incomplete proof census")


def memory(path, allocations):
    for folder in sorted((path/"heap").iterdir()):
        pieces=folder.name.split("-")
        key=pieces[0]
        t,l=pieces[1:] if len(pieces)>1 else ("6","3")
        for_probe=[r for r in allocations if (r["suite"],r["threads"],r["level"])==(key,t,l)]
        for r,v in zip(for_probe,device(folder),strict=True):
            insist(v["index"]==int(r["index"]),key,"incorrect heap correlation")
            yield dict(suite=key,shape=r["shape"],inv=r["inv"],threads=t,level=l,phase=r["phase"],
                       hbg_count=r["hbg_count"],hbg_bytes=r["hbg_bytes"],**v)


def main(tag):
    raw=ROOT/"raw"/tag
    out=ROOT/"results"/tag
    matrix=csvin(out/"validation.csv")
    heap=csvin(out/"allocations.csv")
    proofs=list(ordering(raw,matrix))
    calls=[v for v in matrix if v["level"]!="0" and v["label"]=="U"]
    insist(len(proofs)==sum(r["hit"]=="0" for r in calls) and proofs,"missing proofs")
    usage=list(memory(raw,heap))
    insist(len(usage)==len(heap) and sum(r["rtMalloc"] for r in usage)>0,"no positive control")
    csvout(out/"proofs.csv",proofs)
    csvout(out/"device-allocations.csv",usage)
    print("new order witnesses",len(proofs),"exact reuses",len(calls)-len(proofs),
          "strong obligations",sum(r["strong_paths"] for r in proofs),"invocation joins",sum(r["joins"] for r in proofs))
    print("deferred completion count",sum(int(r["deferred"]) for r in calls))
    for phase in sorted(set(r["phase"] for r in usage)):
        data=[r for r in usage if r["phase"]==phase]
        print(phase,len(data),"rtMalloc",sum(r["rtMalloc"] for r in data),
              "rtFree",sum(r["rtFree"] for r in data))


if __name__=="__main__":
    cli=argparse.ArgumentParser()
    cli.add_argument("tag")
    main(cli.parse_args().tag)
