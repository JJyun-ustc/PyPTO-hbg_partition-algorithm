"""Check on-card repeatability independently from tolerance and speed."""
import argparse
import json

from evidence import ROOT, LAB, CHECKS, csvin, csvout, rows, insist, sha, host
from qualification import validate_card
from run_study import package

SELECTED=[(suite,shape) for shape in ("short","ragged") for suite in ("attention_flat","attention_graph")]
SELECTED+=[("bgemm_graph","128x2x250x4"),("qwen","m")]


def retain(tag,source):
    destination=ROOT/"raw"/tag
    proofs=package(LAB/"scratch"/source,destination/"repeats")
    csvout(destination/"receipts.csv",[dict(file=k,sha256=v) for k,v in sorted(proofs.items())])


def check(tag,gate,inputs):
    path=ROOT/"raw"/tag
    source=path/"repeats"
    validate_card(source)
    keys={k["file"]:k["sha256"] for k in csvin(path/"receipts.csv")}
    insist(keys=={file.name:sha(file) for file in source.iterdir()},tag,"repeat evidence")
    for name in ("U.runtime","U.qwen","attention_graph","attention_flat","bgemm_graph"):
        folder="U" if name.startswith("U.") else name
        ref=ROOT/"raw"/gate/"matrix"/folder/(name+".sha256")
        insist(sha(ref)==keys[ref.name],tag,"numerics binary mismatch",name)
    cpu=ROOT/"raw/operators"
    insist(sha(cpu/"graph.csv")==sha(cpu/"flat.csv"),"CPU generations disagree")
    expected={(x["suite"],x["shape"]):x for x in csvin(cpu/"graph.csv")}
    fixture=[r.split()[0] for r in rows(ROOT/"raw"/inputs/"inputs.sha256") if "fixture_1234_3500.pt" in r]
    insist(len(fixture)==1,"expected one m fixture")
    serial,links=host(source)
    seen=[]
    obs=[]
    record=[]
    accepted=set()
    previous={}
    fields=set()
    for line in rows(source/"stdout.log"):
        if not line.startswith("RESULT "):
            continue
        v=json.loads(line[7:])
        kind=v["event"]
        if kind=="case":
            suite,shape=v["suite"],v["shape"]
            family=suite.split("_")[0]
            seen.append((suite,shape))
            trials=[]
            inputs_id=v["fingerprint"]
            if suite=="qwen":
                insist(inputs_id==fixture[0],suite,"m input")
            else:
                test=expected[family,shape]
                insist(test["inputs"]==inputs_id and test["golden"]==v["reference"],suite,shape,"operator bytes")
        elif kind=="repeat":
            level,budget,index=v["level"],v["budget"],v["trial"]
            trials.append((level,budget,index))
            inv=len(record)+1
            trace=serial[inv-1]
            insist(trace["inv"]==inv and trace["observed_threads"]==budget and not fields,suite,inv,"call coverage")
            if level:
                link=next(links)
                insist(link["audited"] and link["level"]==level and link["owners"]==trace["observed_owners"],
                       suite,inv,"unexpected downgrade")
            header=dict(inv=inv,suite=suite,shape=shape,level=level,threads=budget,repeat=index,inputs=inputs_id)
        elif kind=="observation":
            name=v["name"]
            key=suite,shape,level,budget,name
            insist(name in CHECKS[family] and name not in fields and v["n"]>0 and v["max_abs"]>=0 and
                   v["mean_abs"]>=0 and (suite=="qwen" or v["golden"]==test["golden"]),key,"oracle")
            fields.add(name)
            if not index:
                insist(key not in previous and "changed_elements" not in v,key,"duplicate first")
                previous[key]=v
            else:
                first=previous[key]
                insist(v["golden"]==first["golden"] and v["n"]==first["n"] and v["preserved"]==first["preserved"]
                       and 0<=v["changed_elements"]<=v["n"] and v["max_delta"]>=v["mean_delta"]>=0
                       and (v["actual"]==first["actual"])==(not v["changed_elements"]),key,"pair witness")
                accepted.add(key)
            obs.append(dict(**header,**{key:value for key,value in v.items() if key!="event"}))
        elif kind=="retained":
            insist(fields==CHECKS[family] and v["bytes_equal"]>0,suite,inv,"read-only verification")
            record.append(dict(**header,immutable_bytes=v["bytes_equal"]))
            fields.clear()
        elif kind=="pass":
            levels=[(0,4),(0 if suite.endswith("_flat") else 3,6)]
            insist(v["suite"]==suite and v["shape"]==shape and not fields and
                   trials==[(l,b,i) for l,b in levels for i in range(2)],suite,"missing repeat")
    insist(len(serial)==len(record)==24 and len(obs)==32 and accepted==set(previous) and
           len(accepted)==16 and seen==SELECTED and next(links,None) is None,"experiment census")
    return record,obs


def summary(records,observations):
    for suite in dict.fromkeys(r["suite"] for r in records):
        calls=[v for v in records if v["suite"]==suite]
        values=[v for v in observations if v["suite"]==suite]
        seconds=[v for v in values if v["repeat"]==1]
        yield dict(suite=suite,calls=len(calls),checks=len(values),
                   checked_elements=sum(x["n"] for x in values),
                   immutable_bytes=sum(v["immutable_bytes"] for v in calls),
                   preserved=sum(v["preserved"] for v in values),
                   pairs=len(seconds),bit_equal=sum(v["changed_elements"]==0 for v in seconds),
                   compared_elements=sum(x["n"] for x in seconds),
                   changed_elements=sum(x["changed_elements"] for x in seconds),
                   max_delta=max(x["max_delta"] for x in seconds),max_abs=max(x["max_abs"] for x in values))


def qualification_pairs(gate):
    # These logs record per-output moments, not output bytes. Keep them
    # separate from the byte and value comparison in the controlled study.
    key="suite shape label level threads name".split()
    groups={}
    for v in csvin(ROOT/"results"/gate/"checks.csv"):
        groups.setdefault(tuple(v[k] for k in key),[]).append(v)
    for fields,tests in groups.items():
        a,b=tests
        insist(a["index"]=="0" and b["index"]=="1" and a["n"]==b["n"], fields,"repetitions")
        yield dict(zip(key,fields),n=a["n"],max0=a["maximum"],max1=b["maximum"],
                   mean0=a["mean"],mean1=b["mean"],equal_max=int(a["maximum"]==b["maximum"]),
                   equal_mean=int(a["mean"]==b["mean"]),
                   equal_stats=int(a["maximum"]==b["maximum"] and a["mean"]==b["mean"]))


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("tag")
    p.add_argument("--from-run")
    p.add_argument("--gate",default="verified")
    p.add_argument("--inputs",default="inputs")
    opts=p.parse_args()
    if opts.from_run:
        retain(opts.tag,opts.from_run)
    records,observations=check(opts.tag,opts.gate,opts.inputs)
    results=ROOT/"results"/opts.tag
    csvout(results/"calls.csv",records)
    csvout(results/"observations.csv",observations)
    csvout(results/"summary.csv",list(summary(records,observations)))
    csvout(results/"qualification-pairs.csv",list(qualification_pairs(opts.gate)))
    print(len(records),"numerical checks of read-only device data",len(observations),"output checks")
    for v in observations:
        if v["repeat"]:
            print(v["suite"],v["shape"],v["level"],v["threads"],v["name"],
                  v["changed_elements"],"of",v["n"],"max delta",v["max_delta"])
