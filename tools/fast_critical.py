"""Recover a measured predecessor chain without treating gaps as pure scheduler cost."""
import collections
import gzip
import json
import statistics as st
from pathlib import Path

from evidence import ROOT,LAB,rows,csvin,csvout,insist,sha


def trace_data(label, top, document, epoch):
    meta=document["metadata"]
    freq=int(meta["clock_freq_hz"])
    scale=1e6/freq
    clusters=meta["core_types"].count("aic")
    vector=meta["core_types"].count("aiv")
    by_token=collections.defaultdict(list)
    by_core=collections.defaultdict(list)
    records=[x for x in document["aicore_tasks"] if x[-1]==epoch]
    expected=sum(int(x["lanes"])*int(x["blocks"]) for x in top)
    insist(len(records)==expected and freq>0 and clusters and vector,label,"incomplete task count")
    for core,token,reg,start,end,arrival,run in records:
        insist(0<=core<int(meta["num_cores"]) and run==epoch and end>=start and reg>=0,"invalid event")
        by_token[token].append((start,end,arrival,core))
        by_core[core].append((start,end,reg))
    for k,row in by_core.items():
        ordered=sorted(row)
        insist(all(x[1]<=y[0] for x,y in zip(ordered,ordered[1:])),k,"overlap within one core")
    begin=min(x[3] for x in records)
    end=max(x[4] for x in records)
    facts=[]
    for i,row in enumerate(top):
        node=int(row["node"])
        parents=list(map(int,row["parents"].split()))
        assert node==i and all(0<=p<i for p in parents)
        pred=max(parents,key=lambda k:facts[k]["end_tick"]) if parents else None
        release=facts[pred]["end_tick"] if pred is not None else begin
        lanes=int(row["lanes"])*int(row["blocks"])
        key=(1<<62)|(int(row["shell"])<<32)|int(row["local"]) if int(row["graph"]) else int(row["shell"])
        seen=by_token.pop(key,[])
        insist(len(seen)==lanes,label,node,"task multiplicity",len(seen),lanes)
        left=min((x[0] for x in seen),default=release)
        right=max((x[1] for x in seen),default=release)
        lag=left-release
        span=right-left
        slow=max(seen,key=lambda item:item[1]) if seen else (left,right,0,0)
        own=slow[1]-slow[0]
        facts.append(dict(level=label,node=i,shell=row["shell"],member=row["local"],fn=row["fn"],
                          kind=row["kind"],sync=row["sync"],tasks=lanes,fanin=len(parents),
                          group_size=row["members"],last_parent=pred,start_tick=left,end_tick=right,
                          gap_us=lag*scale,span_us=span*scale,critical_lane_us=own*scale,
                          spread_us=(span-own)*scale,span_from_start_us=(right-begin)*scale))
    insist(not by_token,"unexpected tasks")
    key=max(range(len(facts)),key=lambda i:facts[i]["end_tick"])
    path=[]
    while key is not None:
        item=facts[key]
        path.append(item)
        key=item["last_parent"]
    insist(abs(sum(x["span_us"]+x["gap_us"] for x in path)-(end-begin)*scale)<1e-4,"path sum")
    sides={}
    for kind in ("aic","aiv","both"):
        events=sorted((x[3],x[4]) for x in records if kind=="both" or meta["core_types"][x[0]]==kind)
        covered=0
        last=begin
        for a,b in events:
            covered+=max(0,b-max(a,last))
            last=max(last,b)
        parallel=sum(b-a for a,b in events)
        sides[kind+"_idle_us"]=(end-begin-covered)*scale
        sides[kind+"_mean_lanes"]=parallel/(end-begin)
    info=dict(level=label,lanes=len(records),busy_cores=len(by_core),clock_hz=freq,span_us=(end-begin)*scale,
              path_hardware=sum(x["tasks"]>0 for x in path),
              chain_gaps_us=sum(x["gap_us"] for x in path),
              chain_spread_us=sum(x["spread_us"] for x in path),
              chain_compute_us=sum(x["critical_lane_us"] for x in path),negative=sum(x["gap_us"]<0 for x in facts),
              **sides)
    return info,facts,path[::-1]


def main():
    from placements import chip
    root=ROOT/"raw/diagnostic"
    target=ROOT/"results/diagnostic"
    receipts=csvin(root/"receipts.csv")
    actual={(f.parent.name,f.name):sha(f) for f in root.glob("*/*") if f.is_file()}
    expected={(x["name"],x["file"]):x["sha256"] for x in receipts}
    insist(len(receipts)==len(expected) and actual==expected,"diagnostic inventory")
    deployment=json.loads((ROOT/"audit/placement-b.json").read_text())["board"]
    processes=[]
    for k in ("legacy","retained","observer"):
        d=root/k
        span=json.loads((d/"span.json").read_text())
        board=chip((d/"card.log").read_text())
        assert board==deployment and span["rc"]==0 and (d/"launcher.rc").read_text().strip()=="0"
        assert "SUCCESS task records" in (d/"card.log").read_text()
        assert sha(d/"U.qwen.sha256")==sha(ROOT/"raw/fast/r1verify/001/U.qwen.sha256")
        assert sha(d/"U.runtime.sha256")==sha(ROOT/"raw/fast/r1verify/001/U.runtime.sha256") or k=="observer"
        events=[json.loads(r[7:]) for r in rows(d/"stdout.log") if r.startswith("RESULT ")]
        checks=[r for r in events if r["event"]=="check"]
        assert len(checks)==3 and all(x["passed"] for x in checks)
        assert len([r for r in events if r["event"]=="run"])==4
        files=sorted(d.glob("o?.json.gz"))
        amounts={f.stem.split(".")[0]:len(json.load(gzip.open(f,"rt"))["aicore_tasks"]) for f in files}
        assert span["end_ns"]>span["start_ns"] and abs(span["seconds"]-(span["end_ns"]-span["start_ns"])/1e9)<1e-6
        processes.append(dict(source=k,**span,**board,invocations=4,checks=3,accepted=int(k=="observer"),**amounts))
    csvout(target/"workers.csv",processes)
    summary=[]
    nodes=[]
    chain=[]
    stats=[]
    for level in range(4):
        key="o"+str(level)
        data=json.load(gzip.open(root/"observer"/(key+".json.gz"),"rt"))
        meta=data["metadata"]["collection"]
        assert meta["processing_complete"] and meta["metadata_complete"] and meta["handoff_identity_verified"]
        assert all(not meta[k] for k in ("not_received_buffers","unpublished_loss","transport_retired_records",
                                          "unattributable_handoffs","cut_failed_queues"))
        assert meta["verdict"]=="published" and meta["run_epoch"]==(4 if level==0 else level)
        # O0 has no PRG. O1 is used only as a token census for this series,
        # never to infer a task-release path for the compatibility implementation.
        graph=csvin(root/"observer"/f"U-m-o{level or 1}.csv.gz")
        info,all_nodes,path=trace_data(key,graph,data,meta["run_epoch"])
        if not level:
            for column in ("chain_compute_us","chain_spread_us","chain_gaps_us","path_hardware","negative"):
                info[column]=""
        else:
            assert info["negative"]==0
            chain.extend(path)
            nodes.extend(all_nodes)
            index=collections.defaultdict(list)
            by_group={}
            for r in graph:
                by_group[int(r["group"])]=r
            for r in all_nodes:
                if int(r["kind"]):index[int(r["fn"])].append(r)
            info.update(groups=len(by_group),singleton_inputs=sum(len(r["parents"].split())==1 for r in by_group.values()))
            for fn,group in sorted(index.items()):
                critical=[r for r in path if int(r["fn"])==fn]
                stats.append(dict(level=key,first_active_function=fn,instances=len(group),
                                 units=sum(int(r["tasks"]) for r in group),
                                 path_instances=len(critical),path_gap_us=sum(r["gap_us"] for r in critical),
                                 path_span_us=sum(r["span_us"] for r in critical),
                                 median_release_gap_us=st.median(x["gap_us"] for x in group)))
        summary.append(info)
    csvout(target/"summary.csv",summary)
    csvout(target/"nodes.csv.gz",nodes)
    csvout(target/"chain.csv",chain)
    csvout(target/"functions.csv",stats)
    print("complete diagnostic arms",len(summary),"physical records",sum(x["lanes"] for x in summary),
          "all probe seconds",sum(x["seconds"] for x in processes))


if __name__=="__main__":
    main()
