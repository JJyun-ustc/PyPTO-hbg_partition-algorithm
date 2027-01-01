"""Keep per-call primary measurements separate from estimates and mechanism witnesses."""
from collections import defaultdict
from pathlib import Path
import argparse
import math
import json
from statistics import median
import tempfile

from evidence import ROOT, csvout, csvin, sha, rows
from fast_structure import check
from v41_read import OUT, RAW, read_trial, K
from v41_protocol import plan, conditions


def group(rows, fields):
    result=defaultdict(list)
    for r in rows:
        result[tuple(r[k] for k in fields.split())].append(r)
    return result


def topology(audited):
    folder=ROOT/"raw/tests/v41/topology"
    witnesses=[]
    for x in audited:
        if x["threads"]!=6 or x["level"]<2:
            continue
        suite=x["suite"]
        name="U" if suite=="qwen" else suite
        if (folder/f'{name}-{x["shape"]}-o{x["level"]}.csv.gz').exists():
            row=check(folder,suite,x["shape"],x["level"],x,ownership=2)
            witnesses.append(row)
    assert len(witnesses)==len(list(folder.glob("*.csv.gz")))==21
    return witnesses


def admission(target, singles="check2", packets="stream3", probe="probe2"):
    all_data,all_checks,receipts,stamps=[],[],[],[]
    for name,phase in [(singles,"verify"),(packets,"stream"),(probe,"probe")]:
        data,checks,proc,stamp=read_trial(name,phase)
        all_data+=data
        all_checks+=checks
        receipts+=proc
        stamps.append(stamp)
        csvout(target/(phase+".csv"),data)
    assert len({s["src"] for s in stamps})==1
    builds={}
    for s in stamps:
        for key,digest in s["builds"].items():
            assert builds.setdefault(key,digest)==digest
    csvout(target/"preflight_checks.csv",all_checks)
    csvout(target/"preflight_processes.csv",receipts)
    matrix=[r for r in all_data if "firmware_threads" in r]
    csvout(target/"topology.csv",topology(matrix))
    audit=[]
    for key,parts in sorted(group(matrix,"suite shape threads").items()):
        if key[0].endswith("_flat"):
            continue
        levels={p["level"]:p for p in parts}
        a,b,c=(levels[l] for l in (2,3,4))
        assert all(b[k]==c[k] for k in ("nodes","groups","graphs","edges","cross","actual_cross","stored_nodes","image"))
        assert all(p["graphs"]==b["graphs"] for p in (a,b,c))
        audit.append(dict(suite=key[0],shape=key[1],threads=key[2],steps=b["steps"],graphs=b["graphs"],
                          nodes=b["nodes"],stored=b["stored_nodes"],groups2=a["groups"],groups3=b["groups"],
                          csr2=a["actual_cross"],csr3=b["actual_cross"],csr4=c["actual_cross"],
                          path="template" if b["templates"] else "guarded",
                          closures=b["internal"] if b["templates"] else "",live=b["live_in"] if b["templates"] else "",
                          escapes=b.get("mod_escaped",""),renamed=b.get("mod_components",0),renamed_bytes=b.get("mod_bytes",0),
                          extra_backing=b.get("mod_backing",0),patches=b.get("mod_patches",0),
                          rename_removed=b.get("mod_before",0)-b.get("mod_after",0),early2=a["before_join"],
                          early3=b["before_join"],early4=c["before_join"],early_delta=b["before_join"]-a["before_join"],
                          direct2=a["direct"],direct3=b["direct"],m4=c["m_graphs"],polls4=c["m_polls"],
                          inactive=b["inactive"],skipped=b["skipped"],owner_count=c["owners"]))
    csvout(target/"mechanisms.csv",audit)
    probes=[r for r in all_data if "rtMalloc" in r]
    hot=[r for r in probes if r["index"]>0]
    assert hot and all(not r[k] for r in hot for k in ("hbg_count","rtMalloc","rtFree","dropped"))
    print("Hot",len(hot),"hits",sum(x["hit"] for x in hot),"scope HBG/rtMalloc/rtFree all zero")
    return stamps[0]["src"],builds,audit


def estimate(series):
    a=series[0]
    base={k:a[k] for k in ("label","suite","shape","level","threads","steps")}
    blocks=group(series,"block")
    for key,seq in blocks.items():
        assert [r["index"] for r in seq]==list(range(29))
        assert all(r["checks"]>0 if r["index"]==28 else r["checks"]==0 for r in seq)
    cold=[x for x in series if x["index"]==0]
    hot=[x for x in series if x["index"]>=4]
    assert len(hot)==25*len(blocks)
    base.update(block=a["block"] if len(blocks)==1 else "both",steady=len(hot),
                arm=a["label"] if a["label"]!="U" else "Flat" if a["suite"].endswith("_flat") else "O"+str(a["level"]))
    for key in ("wall","device","bind","runner","chip","prepare","publish","input","release"):
        values=sorted(r[key+"_ns"] for r in hot)
        mid=median(values)
        base[key+"_ms"]=mid/1e6
        if key in ("wall","device","bind"):
            base[key+"_cold_ms"]=median(r[key+"_ns"] for r in cold)/1e6
            base[key+"_p95_ms"]=values[math.ceil(.95*len(values))-1]/1e6
            base[key+"_mad_ms"]=median(abs(x-mid) for x in values)/1e6
    gaps=[r["runner_ns"]-r["device_ns"] for r in hot]
    base.update(runner_gap_ms=median(gaps)/1e6,gap_over_5ms=sum(x>5000000 for x in gaps),
                wall_per_step_ms=base["wall_ms"]/a["steps"],device_per_step_ms=base["device_ms"]/a["steps"],
                bind_per_step_ms=base["bind_ms"]/a["steps"],
                requests_s=a["steps"]*1000/base["wall_ms"],hits=sum(x.get("hit",0) for x in hot),
                m_prepared=median(x.get("observed_prepared_m",0) for x in hot),
                m_nonzero=sum(x.get("observed_prepared_m",0)>0 for x in hot),
                graphs=a.get("graphs",""))
    return base


def comparisons(cells,blocks):
    results=[]
    def key(x):
        return x["suite"],x["shape"],x["label"],x["level"],x["threads"]
    flat={key(c):c for c in cells}
    indexed={(key(c),c["block"]):c for c in blocks}
    def compare(kind,l,r):
        if l not in flat or r not in flat:
            return
        a,b=flat[l],flat[r]
        rec=dict(kind=kind,suite=b["suite"],shape=b["shape"],a=a["arm"],a_threads=a["threads"],
                 b=b["arm"],b_threads=b["threads"],steps=b["steps"])
        for f in ("device","bind","wall"):
            field=f+"_per_step_ms"
            def ratio(x,y):
                return x[field]/y[field]
            speed=ratio(a,b)
            paired=[ratio(indexed[l,n],indexed[r,n]) for n in (1,2)]
            # Secondary sensitivity only. Pooling the 50 observations can
            # reverse a contrast even if both within-block signs agree.
            paired_speed=math.sqrt(paired[0]*paired[1])
            rec.update({f+"_speedup":speed, f+"_reduction_pct":100*(1-1/speed),
                        f+"_paired_speedup":paired_speed,f+"_paired_reduction_pct":100*(1-1/paired_speed),
                        f+"_pool_disagrees":int(all((x-1)*(speed-1)<0 for x in paired)),
                        f+"_block1":paired[0],f+"_block2":paired[1],
                        f+"_reversal":int((paired[0]-1)*(paired[1]-1)<0),
                        f+"_band":int(abs(1-1/speed)<.005)})
        results.append(rec)
    for s,x,l,o,t in flat:
        right=(s,x,l,o,t)
        if t==6:
            compare("threads",(s,x,l,o,4),right)
        if l!="U":
            continue
        if o:
            compare("incremental",(s,x,l,o-1,t),right)
        if o==4:
            compare("total",(s,x,l,0,t),right)
            if s.endswith("_graph"):
                compare("flat",(s.replace("_graph","_flat"),x,l,0,t),right)
            if s=="qwen":
                for label in ("O","F","ZW2"):
                    compare("lineage",(s,x,label,0,4 if label=="O" else t),right)
        if s.endswith("_burst"):
            single="local" if s=="local_burst" else s.replace("_burst","_graph")
            compare("packet_per_step",(single,x,l,o,t),right)
    return results

def analysis(target,pre=False):
    src,builds,audit=admission(target)
    if pre:
        return
    data,checks,process,identity=read_trial("study_v41","study_v41")
    assert src==identity["src"]
    for k,v in builds.items():
        if k in identity["builds"]:
            assert v==identity["builds"][k],k
    for j in (1,2):
        planned=[c for job in plan("study_v41") if job["block"]==j for c in conditions(job)]
        actual=[tuple(x[k] for k in ("label","suite","shape","level","threads")) for x in data
                if x["block"]==j and x["index"]==0]
        assert planned==actual and len(set(actual))==len(actual)
        if j==1:
            first=actual
        else:
            assert first==actual[::-1]
    assert len(data)==2*len(first)*29
    keys="suite shape label level threads"
    cells=[estimate(x) for x in group(data,keys).values()]
    blocks=[estimate(x) for x in group(data,keys+" block").values()]
    assert len(cells)==len(first)==209 and len(blocks)==2*len(cells)
    assert not any(x["m_nonzero"] for x in cells if x["level"]<4 or x["threads"]==4)
    observed={(x["suite"],x["shape"],x["threads"]):x for x in audit}
    for r in data:
        if r["level"]<2:
            continue
        ident=(r["suite"],"m" if r["suite"]=="qwen" else r["shape"],r["threads"])
        record=observed[ident]
        assert r["graphs"]==record["graphs"] and r["nodes"]==record["nodes"]
        assert r["groups"]==record["groups2" if r["level"]==2 else "groups3"]
    csvout(target/"calls.csv.gz",data)
    csvout(target/"output_checks.csv",checks)
    csvout(target/"processes.csv",process)
    csvout(target/"cells.csv",cells)
    csvout(target/"blocks.csv",blocks)
    csvout(target/"comparisons.csv",comparisons(cells,blocks))
    print(len(cells),"paired cells",len(data),"runs",sum(x["steady"] for x in cells),"steady")


def run():
    cli=argparse.ArgumentParser()
    cli.add_argument("--pre",action="store_true")
    cli.add_argument("--check",action="store_true")
    opts=cli.parse_args()
    if opts.check:
        with tempfile.TemporaryDirectory() as temporary:
            target=Path(temporary)
            analysis(target,opts.pre)
            for p in target.iterdir():
                if p.suffix==".gz":
                    assert list(rows(p))==list(rows(OUT/p.name)), p.name
                else:
                    assert sha(p)==sha(OUT/p.name),p.name
        print("Recomputed tables match published values")
    else:
        analysis(OUT,opts.pre)


if __name__=="__main__":
    run()
