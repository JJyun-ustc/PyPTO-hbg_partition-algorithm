"""Relate counted release structures to paired estimates without claiming isolated pass effects."""
import argparse
import statistics as st
from collections import defaultdict

from evidence import ROOT, csvin, csvout, insist

SAME=("defs graphs nodes lanes owners distinct_kernel_ids predicates skipped sync_min sync_max").split()
COUNTS=("groups formulas raw redundant encoded cross_csr join_csr image work repairs strong fragments").split()


def signature(source):
    structures={}
    symptoms=defaultdict(list)
    for row in csvin(source/"structure.csv"):
        suite,shape,level,budget=(row[k] for k in ("suite","shape","level","threads"))
        key=suite,shape,int(level),int(budget)
        insist(key not in structures,"repeated structure",key)
        structures[key]=row
    for row in csvin(source/"visibility.csv"):
        symptoms[row["suite"],row["shape"],int(row["level"]),int(row["threads"])].append(row)
    insist(structures.keys()==symptoms.keys() and all(len(p)==2 for p in symptoms.values()),"coverage")
    positions=sorted(set((f,s) for f,s,_,_ in structures))
    for suite,shape in positions:
        family=suite.split("_")[0]
        for budget in (4,6):
            a,b,c=[structures[suite,shape,i,budget] for i in (1,2,3)]
            key=(suite,shape,budget)
            insist(all(a[k]==b[k]==c[k] for k in SAME) and all(b[k]==c[k] for k in COUNTS),key,
                   "structural count shift between controller levels")
            info=dict(family=family,suite=suite,shape=shape,threads=budget)
            info.update({k:int(a[k]) for k in SAME})
            for level,record in [(1,a),(2,b)]:
                data={k:int(record[k]) for k in COUNTS}
                info.update({f"o{level}_{k}":v for k,v in data.items()})
                rem=data["raw"]-data["redundant"]-data["encoded"]
                insist(rem>=0 and int(record["edges"])==data["encoded"],key,level,"edge population")
                info[f"o{level}_after_reduction_minus_csr"]=rem
            for field in ("groups","encoded","image","work"):
                denom=int(a[field])
                info[field+"_saving"]=1-int(b[field])/denom if denom else ""
            for level in (1,2,3):
                obs=symptoms[suite,shape,level,budget]
                cpu=[]
                for item in obs:
                    owners=[int(q) for q in item["owner_completed"].split()]
                    insist(len(owners)==info["owners"] and sum(owners)>0,key,"owner activity")
                    cpu.append(max(owners)/st.fmean(owners))
                info[f"o{level}_max_count_over_mean"]=max(cpu)
                for field in ("before_join","blocked_fraction","service_per_graph_us","m_prepared"):
                    read=[float(r[field]) for r in obs]
                    info[f"o{level}_{field}_min"]=min(read)
                    info[f"o{level}_{field}_max"]=max(read)
                info[f"o{level}_terminal_estimate_positive"]=sum(
                    int(r["ewma_prep_ticks"])>int(r["ewma_slack_ticks"]) for r in obs)
            yield info


def attach(source,markers):
    per_cell={(x["family"],x["shape"],x["arm"]):x for x in csvin(source/"cells.csv")}
    ratios={(x["family"],x["shape"],x["contrast"],x["metric"]):x
            for x in csvin(source/"paired.csv")}
    observed=("owners graphs nodes groups defs formulas edges cross strong repairs fragments image work").split()
    for item in markers:
        family,shape,threads=item["family"],item["shape"],item["threads"]
        local=dict(family=family,shape=shape,threads=threads)
        for i in (1,2,3):
            row=per_cell[family,shape,f"U-O{i}-{threads}T"]
            for key in observed:
                if key in SAME:
                    att=item[key]
                elif key=="edges":
                    att=item[f"o{min(i,2)}_encoded"]
                elif key=="cross":
                    # Number of generated cross-shell order pairs is
                    # distinct from the final cross-shell CSR edges.
                    continue
                else:
                    att=item[f"o{min(i,2)}_{key}"]
                insist(float(row[key+"_avg"])==att,family,shape,i,threads,key,"timed structural count")
            local[f"o{i}_hits"]=row["n_hits"]
            local[f"o{i}_observations"]=row["n"]
        for lo,hi in ((1,2),(2,3)):
            ab=f"O{lo}_to_O{hi}"
            for metric in ("wall_median_ns","bind_median_ns","device_median_ns","initial_bind_ns"):
                term=ratios[family,shape,f"{ab}_{threads}T",metric]
                for field in ("ratio","lo","hi"):
                    local[ab+"_"+metric.removesuffix("_ns")+"_"+field]=term[field]
        u=per_cell[family,shape,f"U-O3-{threads}T"]
        local["activity"]=float(u["observed_prepared_m_positive"])/int(u["n"])
        local["m_fraction"]=float(u["observed_prepared_m_avg"])/float(u["graphs_avg"])
        local.update({k:v for k,v in item.items() if k not in local})
        yield local


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("gate")
    p.add_argument("--timed")
    args=p.parse_args()
    folder=ROOT/"results"/args.gate
    markers=list(signature(folder))
    if args.timed:
        dest=ROOT/"results"/args.timed
        data=list(attach(dest,markers))
        csvout(dest/"mechanisms.csv",data)
    else:
        csvout(folder/"mechanisms.csv",markers)
    print(len(markers),"matched structural treatments across optimization levels")
