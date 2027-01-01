"""Build a single-file, network-free drilldown from audited estimates and raw call ticks."""
import argparse
from pathlib import Path
import json
from evidence import ROOT, csvin

FILES=Path(__file__).parent
NAMES={"qwen":"W1　Qwen","stack":"W2A　Stack","local":"W2B　Local",
       "attention_graph":"W3　PA","bgemm_graph":"W4　BGEMM",
       "local_burst":"W2B　Local × 8","attention_burst":"W3　PA × 8","bgemm_burst":"W4　BGEMM × 8"}


def extract(base):
    names={}
    keys={}
    result=[]
    def scene(row):
        name=row["suite"].replace("_flat","_graph")
        return name+"-"+row["shape"]
    def signature(r):
        return tuple(r[k] for k in ("suite","shape","label","level","threads"))
    for path in ["cells.csv","blocks.csv"]:
        for r in csvin(base/path):
            group=scene(r)
            s=r["suite"].replace("_flat","_graph")
            names[group]=NAMES[s]+"　"+r["shape"]
            i=keys.setdefault(signature(r),len(keys))
            item=dict(id=i,scene=group,arm=r["arm"],suite=r["suite"],label=r["label"],
                      shape=r["shape"],block=r["block"])
            for col in ("level","threads","steady","steps","m_nonzero","gap_over_5ms"):
                item[col]=int(r[col])
            for col in ("wall_ms","device_ms","bind_ms","runner_gap_ms","wall_p95_ms","m_prepared","requests_s"):
                item[col]=float(r[col])
            result.append(item)
    audit=[]
    for r in csvin(base/"mechanisms.csv"):
        audit.append(dict(scene=scene(r),**{f:int(r[f]) for f in (
            "threads","graphs","nodes","csr2","csr3","early2","early3","renamed_bytes","rename_removed")}))
    calls=[]
    for r in csvin(base/"calls.csv.gz"):
        calls.append([keys[signature(r)],*[int(r[x]) for x in ("block","index","wall_ns","device_ns","bind_ns")],
                      int(r.get("observed_prepared_m") or 0),int(r["job"]),int(r["inv"])])
    assert len(calls)==12122 and len(keys)==209 and len(result)==627 and len(names)==21
    order={k:n for n,k in enumerate(NAMES)}
    ordered=dict(sorted(names.items(),key=lambda x:order[x[0].rsplit("-",1)[0]]))
    return dict(names=ordered,cells=result,runs=calls,audit=audit,initial="qwen-m")


def html(base):
    data=json.dumps(extract(base),ensure_ascii=False,separators=(",",":"),allow_nan=False).replace("</","<\\/")
    page=(FILES/"v41_dashboard.html").read_text()
    return (page.replace("@@CSS@@",(FILES/"v41_dashboard.css").read_text())
                .replace("@@JS@@",(FILES/"v41_dashboard.js").read_text()).replace("@@DATA@@",data))


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--check",action="store_true")
    flags=p.parse_args()
    path=ROOT/"results/v41/index.html"
    text=html(path.parent)
    if flags.check:
        assert path.read_text()==text
        print("Dashboard matches all 12,122 raw invocations")
    else:
        path.write_text(text)
