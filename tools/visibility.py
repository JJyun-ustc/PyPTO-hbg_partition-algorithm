"""Audit individual owner and materializer counters. No timing workers run in info mode."""
import argparse
from collections import defaultdict
import re
import statistics as st

from evidence import ROOT, positive, rows, csvin, csvout, insist

STAMP=re.compile(r"\d{4}-\d\d-\d\d-\d\d:\d\d:\d\d\.\d+\.\d+")


def read_workers(source):
    messages=[]
    for r in rows(source/"events.log"):
        if "[PRG-worker]" in r:
            stamp=STAMP.search(r)
            insist(stamp,source,"missing sequence marker")
            messages.append((stamp[0],positive(r.split("[PRG-worker]",1)[1])))
    # Firmware timestamps are local to this ordered stream. Do not align
    # their printed wall-clock values with the host UTC date.
    return [msg for _,msg in sorted(messages,key=lambda pair:pair[0])]


def listing(source, data):
    workers=read_workers(source)
    start=0
    for r in data:
        n,k=int(r["threads"]),int(r["owners"])
        ranks=sorted(workers[start:start+n],key=lambda x:x["tid"])
        start+=n
        insist([t["tid"] for t in ranks]==list(range(n)) and 1<=k<n,source,"role sequence")
        s,m,p=ranks[:k],ranks[k:-1],ranks[-1]
        num_m=sum(t["prepared"] for t in m)
        num_s=sum(t["prepared"] for t in s)
        active=sum(t["prepared"]>0 for t in m)
        changes=int(r["changes"])
        work=sum(t["ticks"] for t in ranks)
        extra=sum(t["polls"] for t in m)
        graphs=int(r["graphs"])
        exposed=int(r["exposed_ticks"])
        cycles,hz=int(r["device_cycles"]),int(r["clock_hz"])
        completions=[t["tasks"] for t in s]
        insist(work==int(r["prep_ticks"]) and num_s+num_m==graphs and not p["prepared"]
               and num_m==int(r["m_graphs"]) and active<=int(r["candidates"]) and
               (not num_m or changes) and (not extra or int(r["candidates"])) and
               max(completions)==int(r["max_owner_tasks"]) and min(completions)==int(r["min_owner_tasks"])
               and exposed<=cycles and hz>0,source,r["inv"],"inconsistent control activity")
        yield dict(suite=r["suite"],shape=r["shape"],level=r["level"],threads=n,inv=r["inv"],hit=r["hit"],
                   graphs=graphs,before_join=int(r["before_join"]),owners=k,owner_completed=" ".join(map(str,completions)),
                   s_prepared=num_s,m_prepared=num_m,m_per_thread=" ".join(str(t["prepared"]) for t in m),
                   candidates=int(r["candidates"]),active=active,polls=extra,changes=changes,frequency_hz=hz,
                   summed_service_ticks=work,blocked_ticks=exposed,device_ticks=cycles,
                   ewma_prep_ticks=int(r["prep"]),ewma_slack_ticks=int(r["slack"]),
                   blocked_fraction=exposed/cycles,blocked_us=exposed*1e6/hz,
                   summed_service_us=work*1e6/hz,service_per_graph_us=work*1e6/(hz*graphs))
    insist(start==len(workers),source,"unmatched firmware rows")


def scan(tag):
    base=ROOT/"results"/tag
    matrix=defaultdict(list)
    all_calls=csvin(base/"validation.csv")
    for r in all_calls:
        if r["label"]=="U" and int(r["level"]):
            key="U" if r["suite"]=="qwen" else r["suite"]
            matrix[key].append(r)
    return [a for sub,items in matrix.items() for a in listing(ROOT/"raw"/tag/"matrix"/sub,items)]


def summarize(data):
    by=defaultdict(list)
    for item in data:
        by[item["suite"],item["level"],item["threads"]].append(item)
    for (suite,level,threads),batch in sorted(by.items()):
        def total(field):
            return sum(t[field] for t in batch)
        yield dict(suite=suite,level=level,threads=threads,calls=len(batch),graphs=total("graphs"),
                   active_once=sum(t["active"]>=1 for t in batch),active_two=sum(t["active"]>=2 for t in batch),
                   changed_no_materialization=sum(t["changes"]>0 and t["active"]==0 for t in batch),
                   grants_changed=total("changes"),candidate_polls=total("polls"),m_prepared=total("m_prepared"),
                   m_fraction=total("m_prepared")/total("graphs"),before_join=total("before_join"),
                   blocked_nonzero=sum(t["blocked_ticks"]>0 for t in batch),
                   blocked_fraction_median=st.median(t["blocked_fraction"] for t in batch),
                   blocked_fraction_max=max(t["blocked_fraction"] for t in batch),
                   service_per_graph_us_median=st.median(t["service_per_graph_us"] for t in batch))


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("name")
    args=p.parse_args()
    path=ROOT/"results"/args.name
    observations=scan(args.name)
    csvout(path/"visibility.csv",observations)
    csvout(path/"visibility-summary.csv",list(summarize(observations)))
    print("firmware and host control observations",len(observations))
