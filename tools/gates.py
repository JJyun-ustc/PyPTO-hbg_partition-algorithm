"""Compare qualification populations and summarize the coverage, never qualification speed."""
from collections import defaultdict
import argparse

from evidence import ROOT, csvin, csvout, insist


def buckets(items, field):
    d=defaultdict(list)
    for r in items:
        d[r[field]].append(r)
    return d


def total(rows, key):
    return sum(int(i.get(key) or 0) for i in rows)


def extrema(rows, key):
    x=[int(r[key]) for r in rows if r.get(key)]
    return (min(x),max(x)) if x else ("","")


def groups(path):
    calls=buckets(csvin(path/"validation.csv"),"suite")
    summary=buckets(csvin(path/"summary.csv"),"suite")
    proofs=buckets(csvin(path/"proofs.csv"),"suite")
    for suite,ss in summary.items():
        runs=calls[suite]
        data=[r for r in runs if r["level"]=="3" and r["threads"]=="6"]
        prg=[r for r in runs if int(r["level"])]
        fresh=proofs[suite]
        insist(len(runs)==total(ss,"calls") and len(prg)==total(ss,"prg") and
               len(fresh)==total(ss,"closure_builds"),suite,"mismatched coverage")
        out=dict(suite=suite,cells=len(set(tuple(r[k] for k in ("label","shape","level","threads"))
                                           for r in runs)), max_abs=max(float(r["max_abs"]) for r in ss),
                 sampled_GiB=max(int(r["peak_sample_bytes"]) for r in ss)/(1<<30))
        for field in ("calls","checks","elements","preserved","untouched_predicated","state_hashes",
                      "prg","closure_builds","exact_reuses"):
            out[field]=total(ss,field)
        out.update(strong_paths=total(fresh,"strong_paths"),joins=total(fresh,"joins"),
                   join_members=total(fresh,"join_members"),direct_join_csr=total(fresh,"direct_join_csr"),
                   deferred=total(prg,"deferred"))
        for field in ("defs","graphs","nodes","groups","formulas","distinct_kernel_ids","before_join"):
            out["O3_6T_"+field+"_min"],out["O3_6T_"+field+"_max"]=extrema(data,field)
        yield out


def memory(path):
    calls=csvin(path/"allocations.csv")
    usage=csvin(path/"device-allocations.csv")
    host=buckets(calls,"phase")
    dev=buckets(usage,"phase")
    insist(host.keys()==dev.keys(),"different probe populations")
    for phase in ("first","repeat","relink","revisit","new_payload","all_nonfirst"):
        if phase=="all_nonfirst":
            a,b=([v for v in group if v["phase"]!="first"] for group in (calls,usage))
        else:
            a,b=host[phase],dev[phase]
        insist(len(a)==len(b) and total(a,"hbg_count")==total(b,"hbg_count") and
               total(a,"hbg_bytes")==total(b,"hbg_bytes"),phase,"hot audit disagreement")
        count={k:total(a,k) for k in ("hbg_count","hbg_bytes","driver_count","binding_count","other_count","dropped")}
        yield dict(phase=phase,windows=len(a),hits=total(a,"hit"),**count,
                   rtMalloc=total(b,"rtMalloc"),rtMalloc_bytes=total(b,"rtMalloc_bytes"),rtFree=total(b,"rtFree"))


def comparison(path,baseline):
    previous=ROOT/"results"/baseline
    # Include all checks, even those from historical workers shared by both packages.
    # Differences in numeric error are recorded but do not invalidate a passing tolerance.
    first="suite shape label level threads call index name".split()
    sums="n preserved exact passed".split()
    structure="suite shape label level threads position index".split()
    facts=("cubes vectors verified state_checks elements defs graphs nodes groups formulas edges cross strong "
           "repairs fragments owners complete issued_groups predicates skipped active route_count untouched").split()
    for filename,index,columns,measure in (("checks",first,sums,["maximum","mean"]),
                                            ("validation",structure,facts,["max_error"])):
        def by_key(folder):
            data=csvin(folder/(filename+".csv"))
            keyed={tuple(r[k] for k in index):r for r in data}
            insist(len(keyed)==len(data),filename,"duplicate check")
            return keyed
        old,new=by_key(previous),by_key(path)
        insist(old.keys()==new.keys(),filename,"different trial coverage")
        for key in old:
            insist(all(old[key].get(k,"")==new[key].get(k,"") for k in columns),
                   filename,key,"changed oracle population or structure")
        for suite in sorted({r["suite"] for r in old.values()}):
            ids=[k for k in old if old[k]["suite"]==suite]
            yield dict(category=filename,suite=suite,records=len(ids),key_equal=len(ids),facts_equal=len(ids),
                       numeric_equal=sum(all(old[k].get(f,"")==new[k].get(f,"") for f in measure) for k in ids),
                       keys=" ".join(index),facts=" ".join(columns),metrics=" ".join(measure))


def main(name,baseline):
    path=ROOT/"results"/name
    rows=list(groups(path))
    probes=list(memory(path))
    csvout(path/"gate-summary.csv",rows)
    csvout(path/"probe-summary.csv",probes)
    if baseline:
        diff=list(comparison(path,baseline))
        csvout(path/"regression.csv",diff)
        print("unchanged oracle and structural records",total(diff,"facts_equal"),
              "records with identical error statistics",total(diff,"numeric_equal"))
    print("all families",[(f,total(rows,f)) for f in ("cells","calls","checks","elements","preserved",
          "state_hashes","untouched_predicated","prg","closure_builds","exact_reuses","strong_paths","joins","join_members","direct_join_csr","deferred")])
    print("all non-initial",probes[-1])


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("name")
    p.add_argument("--baseline")
    args=p.parse_args()
    main(args.name,args.baseline)
