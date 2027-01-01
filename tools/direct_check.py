"""Direct CPU audit of the short timing screens. No dependency on the measurement parser."""
import csv
import gzip
from collections import defaultdict
from fractions import Fraction
import json
from pathlib import Path
import re

ROOT=Path(__file__).resolve().parents[1]
TARGETS={"qwen":{"m"},"stack":{"all"},"local":{"native","32"},"attention_graph":{"wide","ragged"},
         "bgemm_graph":{"128x2x250x1","128x2x250x4"}}
ORACLES={"qwen":{"k_cache","v_cache","out"},"stack":{"states"},
         "local":{"expert_out","shared_out","states"},"attention_graph":{"out"},"bgemm_graph":{"C"}}
SPAN={"chip.run":"chip","chip.run.runner_run":"runner","chip.run.bind":"bind",
      "chip.run.publish_image":"publish","chip.run.runner_run.device_wall":"device"}


def csv_rows(f):
    with (gzip.open(f,"rt") if f.suffix==".gz" else open(f)) as reader:
        return list(csv.DictReader(reader))


def aligned(points,box):
    # Independent witness: take two slopes that strictly bracket the
    # reported endpoints, then test inner endpoint and mid-rate mappings.
    # A fixed rate is feasible iff the translation intervals intersect.
    start=points[0]["s"]
    def limits(slope):
        low=max(d["b"]-slope*(d["s"]-start) for d in points)
        high=min(d["e"]-slope*(d["t"]-start) for d in points)
        return low,high
    left,right=(Fraction(box[k]) for k in ("minimum_ns_per_tick","maximum_ns_per_tick"))
    span=right-left
    assert span>0
    step=span/10000
    for slope in (left-step,right+step):
        low,high=limits(slope)
        assert low>high,"rate range was not tight"
    for slope in (left+step,(left+right)/2,right-step):
        low,high=limits(slope)
        assert low<=high
        for p in points:
            for offset in (low,high):
                before=slope*(p["s"]-start)+offset-p["b"]
                after=p["e"]-(slope*(p["t"]-start)+offset)
                assert before>=0 and after>=0
                assert int(p["lower_before_ns"])<=before<=int(p["upper_before_ns"])
                assert int(p["lower_after_ns"])<=after<=int(p["upper_after_ns"])
                assert int(p["lower_after_launch_before_firmware_ns"])<=before-(p["launch"]-p["b"])
                assert int(p["upper_after_launch_before_firmware_ns"])>=before-(p["launch"]-p["b"])


def recover(tag):
    raw=ROOT/"raw/fast"/tag
    output=ROOT/"results/fast"/tag
    times={(int(r["job"]),int(r["inv"])):r for r in csv_rows(output/"calls.csv")}
    bounds={(int(r["job"]),int(r["inv"])):r for r in csv_rows(output/"clock-bounds.csv.gz")}
    boxes={int(r["job"]):r for r in csv_rows(output/"clock-ranges.csv")}
    checks=csv_rows(output/"checks.csv")
    expected={(r["job"],r["call"],r["name"]):r for r in checks}
    assert len(bounds)==len(times)==1914 and len(expected)==len(checks)==118
    groups=defaultdict(list)
    intervals=0
    for job,version in enumerate(("O","U","F"),1):
        d=raw/f"{job:03d}"
        witness=json.loads((d/"receipt.json").read_text())
        assert witness["rc"]==0
        spans=defaultdict(dict)
        with gzip.open(d/"stderr.log.gz","rt",errors="replace") as source:
            for line in source:
                if "[STRACE]" not in line:continue
                fields=dict(re.findall(r"(\w+)=([^\s]+)",line.split("[STRACE]")[-1]))
                key=fields.get("name")
                if key not in SPAN and key!="chip.run.runner_run.aicpu_launch":continue
                n=int(fields["inv"])
                s=spans[n]
                if key in SPAN:
                    metric=SPAN[key]
                    assert metric not in s
                    s[metric]=int(fields["dur"])
                if key=="chip.run.runner_run.device_wall":
                    s.update(s=int(fields["dev_start_cycle"]),t=int(fields["dev_end_cycle"]))
                    assert abs(Fraction((s["t"]-s["s"])*10**9,int(fields["dev_cnt_hz"]))-s["device"])<=1
                elif key=="chip.run.runner_run":
                    s.update(b=int(fields["ts"]),e=int(fields["ts"])+int(fields["dur"]))
                elif key=="chip.run.runner_run.aicpu_launch":
                    s.update(launch=int(fields["ts"]))
        inv=0
        series=None
        sequence=[]
        case=None
        with gzip.open(d/"stdout.log.gz","rt") as source:
            for line in source:
                if not line.startswith("RESULT "):continue
                row=json.loads(line[7:])
                kind=row["event"]
                if kind=="start_segment":
                    suite=row["suite"]
                elif kind=="case":
                    assert case is None and row["shape"] in TARGETS[suite] and row["rounds"]==29
                    case=row["shape"]
                elif kind=="condition":
                    assert row["label"]==version and case and not row["order_check"]
                    series=(suite,case,version,int(row["level"]),int(row["threads"]))
                    assert not groups[series],"duplicate series"
                elif kind=="run":
                    assert row["index"]==len(groups[series]) and row["index"]<29
                    inv+=1
                    actual=times.pop((job,inv))
                    s=spans[inv]
                    assert series==(actual["suite"],actual["shape"],actual["label"],int(actual["level"]),int(actual["threads"]))
                    assert row["wall_ns"]==int(actual["wall_ns"])>=s["chip"]>=s["runner"]>=s["device"]
                    assert all(s[k]==int(actual[k+"_ns"]) for k in SPAN.values())
                    assert witness["start"]<=int(actual["begin_ns"])<=s["b"]<=s["launch"]<=s["e"]<=witness["end"]
                    assert int(actual["verified"])==(row["index"]==28)
                    groups[series].append(dict(wall=row["wall_ns"],**s))
                    sequence.append(dict(**bounds.pop((job,inv)),**s))
                elif kind=="check":
                    assert row["index"]==28 and row["passed"] and row["name"] in ORACLES[suite]
                    r=expected.pop((str(job),str(inv),row["name"]))
                    assert row["n"]==int(r["n"]) and float(row["maximum"])==float(r["maximum"])
                elif kind=="pass":
                    assert case==row["shape"]
                    series=case=None
        assert not case and len(spans)==inv==witness["invocations"]
        aligned(sequence,boxes[job])
        intervals+=len(sequence)
    assert not times and not expected and not bounds and intervals==1914
    rows=csv_rows(output/"cells.csv")
    assert len(rows)==len(groups)==66
    for r in rows:
        key=(r["suite"],r["shape"],r["label"],int(r["level"]),int(r["threads"]))
        values=groups[key]
        assert len(values)==29
        for col in ("wall","device","bind","runner","publish","chip"):
            sample=sorted(x[col] for x in values[4:])
            for stat,target in (("_ms",sample[12]),("_mean_ms",sum(sample)/25),("_p99_ms",sample[-1])):
                assert abs(float(r[col+stat])*1e6-target)<1e-5,(key,col,stat)
    return groups


def threshold(tag,groups):
    # Ratios and absolute limits use integer nanoseconds, without
    # reformatting an input as a decimal number of milliseconds.
    checks={}
    for family,shapes in TARGETS.items():
        for shape in shapes:
            def measure(l,t,col="wall",label="U"):
                return sorted(x[col] for x in groups[family,shape,label,l,t][4:])[12]
            def check(test,l,t,ok):
                key=test,family,shape,str(l),str(t)
                assert key not in checks
                checks[key]=bool(ok)
            for t in (4,6):
                for l in (1,2,3):
                    y=measure(l,t)
                    if family=="qwen":
                        checks_here=[
                            ("W1_absolute",y<37200000),
                            ("W1_F_reference",y<=36890000),
                            ("W1_F_paired",y<=measure(0,4,label="F")),
                            ("W1_O_paired",y<measure(0,4,label="O")),
                            ("W1_compatibility",y<measure(0,t)),
                            ("W1_cold",groups[family,shape,"U",l,t][0]["wall"]<70000000),
                            ("W1_bind",measure(l,t,"bind")<=350000)]
                        for test,ok in checks_here:check(test,l,t,ok)
                        if t==6:check("W1_6T",l,t,y<=measure(l,4))
                    elif l!=1 and family=="local":
                        check("W2B_compatibility",l,t,y<=measure(0,t))
                        if t==4:check("W2B_absolute",l,t,y<=(3120000 if shape=="native" else 3440000))
                        else:check("W2B_6T",l,t,y<=measure(l,4))
                    elif l!=1:
                        check("others_compatibility",l,t,y<=measure(0,t))
            if family=="bgemm_graph" and shape=="128x2x250x1":
                positive=any(200*measure(l-1,t)>=201*measure(l,t) for l in (1,2,3) for t in (4,6))
                positive|=any(200*measure(l,4)>=201*measure(l,6) for l in (2,3))
                check("fine_positive","","",positive)
    published=csv_rows(ROOT/"results/fast"/tag/"thresholds.csv")
    assert len(checks)==len(published)==82
    for x in published:
        key=tuple(x[k] for k in ("test","suite","shape","level","threads"))
        assert checks.pop(key)==bool(int(x["passed"])),key
    assert not checks
    print(tag,"1914 direct clock pairs, 118 direct endpoint checks, 66 estimates, 82 independent decisions verified")


if __name__=="__main__":
    for tag in ("basegate","r1gate","r2gate"):
        threshold(tag,recover(tag))
