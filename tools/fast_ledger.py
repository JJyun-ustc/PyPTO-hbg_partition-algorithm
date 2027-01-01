"""Reconstruct disjoint worker intervals. No inferred times for missing driver events."""
import argparse
import json
from pathlib import Path

from evidence import ROOT,csvin,csvout,insist,sha


def ledger(tags):
    running=[]
    for tag in tags:
        raw=ROOT/"raw/fast"/tag
        results=ROOT/"results/fast"/tag
        design=json.loads((raw/"design.json").read_text())
        verdict=json.loads((results/"decision.json").read_text())
        insist(verdict["design"]==sha(raw/"design.json"),tag,"decision detached")
        calls=csvin(results/"calls.csv")
        for j,worker in enumerate(design["plan"],1):
            receipt=raw/f"{j:03d}"/"receipt.json"
            header=json.loads(receipt.read_text())
            rows=[x for x in calls if int(x["job"])==j]
            begin,end=header["start"],header["end"]
            lead=int(rows[0]["begin_ns"])-begin
            tail=end-int(rows[-1]["begin_ns"])-int(rows[-1]["chip_ns"])
            internal=sum(int(x["chip_ns"]) for x in rows)
            gaps=end-begin-lead-internal-tail
            insist(min(lead,tail,gaps)>=0 and header["job"]==worker and header["rc"]==0,tag,j,"overlap")
            running.append(dict(tag=tag,worker=j,phase=design["phase"],version=worker["label"],
                        revision=design["base"],started=header["utc_start"],ended=header["utc_end"],
                        start_ns=begin,end_ns=end,calls=len(rows),oracle_calls=sum(int(x["verified"]) for x in rows),
                        checks=header["checks"],seconds=(end-begin)/1e9,lead_s=lead/1e9,tail_s=tail/1e9,
                        chip_s=internal/1e9,other_between_calls_s=gaps/1e9,receipt=sha(receipt)))
    diagnostic=ROOT/"results/diagnostic/workers.csv"
    if diagnostic.is_file():
        for worker in csvin(diagnostic):
            running.append(dict(tag="task-records",worker=worker["source"],phase="diagnostic",version="U",
                                revision="039f098" if worker["source"]=="observer" else "ff74eb9",
                                start_ns=int(worker["start_ns"]),end_ns=int(worker["end_ns"]),
                                calls=int(worker["invocations"]),checks=int(worker["checks"]),oracle_calls=1,
                                seconds=float(worker["seconds"]),receipt=sha(ROOT/"raw/diagnostic"/worker["source"]/"span.json")))
    extra=ROOT/"raw/final_transport/elapsed.json"
    if extra.is_file():
        d=json.loads(extra.read_text())
        assert d["rc"]==0 and d["end_ns"]>d["start_ns"]
        path=ROOT/"results/final_transport"
        serial=csvin(path/"transfers.csv")
        delayed=[r for r in csvin(path/"delayed.csv") if r["event"]=="delayed"]
        count=len(serial)+len(delayed)
        assert len(serial)==144 and len(delayed)==2
        for k in ["U.runtime.sha256","attention_graph.sha256"]:
            assert sha(extra.parent/"final"/k)==sha(ROOT/"raw/fast/r2verify/001"/k)
        running.append(dict(tag="transport",worker="final",phase="allocation",version="U",
                            revision="60339ea",start_ns=d["start_ns"],end_ns=d["end_ns"],
                            calls=count,checks=count,oracle_calls=count,seconds=d["seconds"],receipt=sha(extra)))
    ordered=sorted(running,key=lambda x:x["start_ns"])
    running_seconds=0
    for i,d in enumerate(ordered):
        insist(i==0 or ordered[i-1]["end_ns"]<d["start_ns"],d["tag"],i,"overlapping jobs")
        running_seconds+=d["seconds"]
        d["cumulative_s"]=running_seconds
    csvout(ROOT/"results/fast/ledger.csv",ordered)
    print(len(tags),"admission batches",len(ordered),"disjoint workers",round(running_seconds,2),"seconds",
          sum(d["calls"] for d in ordered),"invocations",sum(d["checks"] for d in ordered),"output checks")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("tags",nargs="+")
    args=p.parse_args()
    ledger(args.tags)
