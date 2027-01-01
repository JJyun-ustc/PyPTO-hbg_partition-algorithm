"""Independent HBM series. No measurements here feed a timed study."""
from collections import defaultdict
from decimal import Decimal, ROUND_HALF_EVEN
import argparse
import bisect
import json
import math
import re
import statistics
import struct

from evidence import ROOT, LAB, rows, insist, sha, csvin, csvout
from run_study import package, validate_job, manifests, write

# 'profile' arms are outside all primary and qualification estimates.
CASES = dict(m3=("qwen","m",6,3), m0=("qwen","m",4,0),
             large=("bgemm_graph","128x2x32x128",6,3), small=("bgemm_graph","128x2x32x1",6,3))


def sessions(path, point, gate):
    suite,shape,threads,level=CASES[point]
    job=dict(suite=suite,label="U",threads=threads,level=level,shapes=shape,rounds=107)
    seal={"build/"+k:sha(path/k) for k in manifests(job)}
    data,checks=validate_job(path,job,seal,"profile")
    reference=ROOT/"raw"/gate/"matrix"/("U" if suite=="qwen" else suite)
    for k in manifests(job):
        insist(sha(path/k)==sha(reference/k),point,"profiler version mismatch")
    windows=[]
    for line in rows(path/"stdout.log"):
        if line.startswith("RESULT "):
            info=json.loads(line[7:])
            if info["event"]=="interval":
                windows.append(info)
    observed=[]
    for i,(w,d) in enumerate(zip(windows,data,strict=True)):
        begin,end=w["begin_ns"],w["end_ns"]
        insist(w["index"]==i==d["index"] and end>begin and
               (not i or begin>=observed[-1]["end_ns"]),point,i,"call alignment")
        observed.append(dict(point=point,shape=shape,index=i,steady=int(i>=6),begin_ns=begin,end_ns=end,
                             wall_ns=d["wall_ns"],offset_ns=begin-d["begin_ns"],
                             envelope_diff_ns=end-begin-d["wall_ns"],device_ns=d["device_ns"],
                             verified=d["verified"]))
    insist(len(observed)==107 and all(r["verified"]==(r["index"]==106) for r in observed),
           point,"incorrect invocation coverage")
    return observed


def contained(point, samples, windows):
    # End-marked interval (i-1, i]. Do not interpolate boundary traffic.
    starts=[w["begin_ns"] for w in windows]
    for s in samples:
        b,e=s["begin_ns"],s["end_ns"]
        k=bisect.bisect_right(starts,b)-1
        match=k if (k>=0 and e<=windows[k]["end_ns"]) else -1
        margin=min(b-starts[k],windows[k]["end_ns"]-e) if match>=0 else -1
        duration=e-b
        insist(duration>0,point,b,e)
        yield dict(point=point,**s,ns=duration,call=match if match>=0 else "",
                   steady=int(match>=6),margin_ns=margin,
                   series=int(b>=starts[6] and e<=windows[-1]["end_ns"]),
                   read_GBs=s["read_bytes"]/duration,write_GBs=s["write_bytes"]/duration,
                   total_GBs=(s["read_bytes"]+s["write_bytes"])/duration)


def statistics_for(point, windows, samples):
    span=windows[-1]["end_ns"]-windows[6]["begin_ns"]
    total=sum(x["end_ns"]-x["begin_ns"] for x in windows[6:])
    drift=[x["offset_ns"] for x in windows]
    # Positive margin trims both ends to assess clock-offset sensitivity.
    for label,margin in [("series",None),("inside",0),("inside_500us",500000),
                         ("inside_1ms",1000000),("inside_2ms",2000000)]:
        if margin is None:
            data=[r for r in samples if r["series"]]
        else:
            data=[r for r in samples if r["steady"] and r["margin_ns"]>=margin]
        duration=sum(r["ns"] for r in data)
        read=sum(r["read_bytes"] for r in data)
        written=sum(r["write_bytes"] for r in data)
        mean=(read+written)/duration if duration else ""
        yield dict(point=point,method=label,samples=len(data),sample_ns=duration,span_ns=span,inside_ns=total,
                   calls=len({r["call"] for r in data if r["call"]!=""}),
                   covered_fraction=duration/(span if margin is None else total),
                   run_fraction=total/span,read_bytes=read,write_bytes=written,
                   read_GBs=read/duration if duration else "",write_GBs=written/duration if duration else "",
                   total_GBs=mean,median_GBs=statistics.median(r["total_GBs"] for r in data) if data else "",
                   maximum_GBs=max((r["total_GBs"] for r in data),default=""),
                   host_lead_range_ns=max(drift)-min(drift),
                   largest_envelope_diff_ns=max(abs(x["envelope_diff_ns"]) for x in windows),
                   median_wall_ns=statistics.median(w["wall_ns"] for w in windows[6:]),
                   median_device_ns=statistics.median(w["device_ns"] for w in windows[6:]))


def only(directory,pattern):
    matches=[p for p in directory.rglob(pattern) if p.is_file() and not p.name.endswith(('.done','.complete'))]
    insist(len(matches)==1,"unknown profile layout",directory,pattern,[p.name for p in matches])
    return matches[0]


def preserve(tag,origin,points):
    import shutil
    receipts=[]
    for point in points:
        original=LAB/"supplement"/origin/point
        dest=ROOT/"raw"/tag/point
        package(original,dest)
        measurement=only(original/"prof","hbm.data.*slice_0")
        configuration=measurement.parent.parent
        identity=only(configuration,"info.json.*")
        parameters=only(configuration,"sample.json")
        clocks={name:only(configuration,name+"*") for name in ("host_start.log","dev_start.log","start_info","end_info")}
        vendor=configuration/"sqlite/hbm.db"
        report=only(configuration.parent/"mindstudio_profiler_output","hbm_*.csv")
        source={"machine":identity,"parameters":parameters,"database":vendor,"published":report,**clocks}
        shutil.copyfile(vendor,dest/"hbm.db")
        shutil.copyfile(report,dest/"hbm.csv")
        for name,where in clocks.items():
            ext="" if name.endswith(".log") else ".json"
            shutil.copyfile(where,dest/(name+ext))
        # Retain the calibration fields and fingerprints of the complete
        # collector metadata. Exclude host inventory unrelated to the clock.
        setup=json.loads(parameters.read_text())
        info=json.loads(identity.read_text())
        slices=sorted((x for x in measurement.parent.glob("hbm.data.*.slice_*")
                       if re.fullmatch(r"hbm\.data\..+\.slice_\d+",x.name)),key=lambda p:int(p.name.rsplit("_",1)[1]))
        insist([int(f.name.rsplit("_",1)[1]) for f in slices]==list(range(len(slices))),point,"slice sequence")
        with (dest/"hbm.bin").open("xb") as raw:
            for piece in slices:
                raw.write(piece.read_bytes())
                source[piece.name]=piece
        metadata=dict(host_frequency_MHz=info["CPU"][0]["Frequency"],
                      rate_hz=1e6/int(setup["hardware_mem_sampling_interval"]),
                      hwts_frequency_MHz=info["DeviceInfo"][0]["hwts_frequency"],
                      sample={k:v for k,v in setup.items() if k.startswith("hbm_")},
                      components={k:dict(file=str(x.relative_to(original)),size=x.stat().st_size,sha256=sha(x))
                                  for k,x in source.items()})
        write(dest/"machine.json",metadata)
        for path in sorted(dest.iterdir()):
            receipts.append(dict(point=point,file=path.name,sha256=sha(path)))
    csvout(ROOT/"raw"/tag/"receipts.csv",receipts)


def counter_rows(point, ledger, sync):
    """Read 24-byte CANN records. Counts are per interval, not cumulative."""
    decoded=struct.Struct("<QQII")
    insist(len(ledger)%decoded.size==0 and ledger,point,"incomplete HBM data")
    data=defaultdict(dict)
    for ticks_us,count,direction,channel in decoded.iter_unpack(ledger):
        identity=(direction,channel)
        insist(direction in (0,1) and identity not in data[ticks_us],point,ticks_us,"event group")
        data[ticks_us][identity]=count
    stamps=sorted(data)
    channels=sorted({channel for _,channel in data[stamps[0]]})
    expected={(d,i) for d in range(2) for i in channels}
    insist(channels and all(group.keys()==expected for group in data.values()),
           point,"missing or inconsistent HBM samples")
    insist(len(stamps)>1,point,"empty HBM sample population")
    # The first interval's start time is unknown. The dev_start offset
    # cancels when translating elapsed samples to host MONOTONIC_RAW.
    anchor=sync["epoch_ns"]
    for i,now in enumerate(stamps[1:],1):
        group=data[now]
        amounts=[32*sum(group[d,h] for h in channels) for d in range(2)]
        yield dict(ordinal=i,sample_us=now,begin_ns=anchor+1000*stamps[i-1],end_ns=anchor+1000*now,
                   read_bytes=amounts[0],write_bytes=amounts[1],
                   **{f"{kind}_{h}_transactions":group[d,h]
                      for d,kind in enumerate(("read","write")) for h in channels})


def alignment(path):
    """Clock conversion in installed CANN: TimerBean and InfoConfReader."""
    import configparser
    timer=configparser.ConfigParser()
    timer.read(path/"host_start.log")
    fields=dict(timer.items(timer.sections()[0]))
    start=json.loads((path/"start_info.json").read_text())
    end=json.loads((path/"end_info.json").read_text())
    details=json.loads((path/"machine.json").read_text())
    freq=round(float(details["host_frequency_MHz"])*1e6)
    correction=int(fields.get("cntvct_diff","0"))
    host_ns=int(fields["clock_monotonic_raw"])+round(correction*1e9/freq)
    base=int(start["collectionTimeBegin"])*1000-int(start["clockMonotonicRaw"])
    finish=int(end["collectionTimeEnd"])*1000-int(end["clockMonotonicRaw"])
    clock_ns=host_ns+base
    return dict(epoch_ns=clock_ns,offset_ns=base,host_start_raw_ns=host_ns,
                frequency_hz=freq,
                adjustment_cycles=correction,offset_drift_ns=finish-base,
                recorded_rate_hz=details.get("rate_hz",""))


def vendor(path,clock,point):
    """Independent reconstruction compared with msprof SQLite and exported channel rates."""
    import sqlite3
    raw=(path/"hbm.bin").read_bytes()
    manifest=json.loads((path/"machine.json").read_text())
    insist(manifest["rate_hz"]==100 and manifest["sample"]["hbm_profiling_events"]=="read,write",
           point,"unexpected hardware configuration")
    facts=manifest["components"]
    for k,file in (("database","hbm.db"),("published","hbm.csv"),("host_start.log","host_start.log"),
                   ("dev_start.log","dev_start.log"),("start_info","start_info.json"),("end_info","end_info.json")):
        insist(sha(path/file)==facts[k]["sha256"],point,file,"collector file diverged")
    offset=0
    import hashlib
    for i in range(sum(k.startswith("hbm.data.") for k in facts)):
        part=next(v for k,v in facts.items() if k.startswith("hbm.data.") and k.endswith(f"slice_{i}"))
        data=raw[offset:offset+part["size"]]
        insist(hashlib.sha256(data).hexdigest()==part["sha256"],point,"slice content")
        offset+=part["size"]
    insist(offset==len(raw),point,"raw slice sizes")
    device=dict(line.split(":",1) for line in rows(path/"dev_start.log") if ":" in line)
    dev_start=int(device["clock_monotonic_raw"])
    db=sqlite3.connect((path/"hbm.db").resolve().as_uri()+"?mode=ro&immutable=1",uri=True)
    start=dev_start+clock["offset_ns"]+(clock["host_start_raw_ns"]-dev_start)
    insist(clock["epoch_ns"]==start,point,"alignment")
    events={}
    timestamps=[]
    for tick,n,r,i in struct.iter_unpack("<QQII",raw):
        key=(dev_start+tick*1000,"write" if r else "read",i)
        events[key]=n
        if not timestamps or timestamps[-1]!=key[0]:
            timestamps.append(key[0])
    actual={(int(t),r,i):n for t,r,i,n in db.execute(
        "SELECT timestamp,event_type,hbmid,counts FROM HBMOriginalData WHERE device_id=0 AND replayid=0")}
    insist(actual==events and len(actual)==len(raw)//24 and timestamps==sorted(set(timestamps)),point,"raw counters")
    rates={(int(t),r,i):v for t,r,i,v in db.execute(
           "SELECT timestamp,event_type,hbmid,bandwidth FROM HBMbwData WHERE device_id=0")}
    db.close()
    insist(rates.keys()==events.keys(),point,"device rate fields")
    periods=dict(zip(timestamps[1:],(b-a for a,b in zip(timestamps,timestamps[1:])),strict=True))
    channels=defaultdict(list)
    for (stamp,direction,channel),n in events.items():
        value=0.0 if stamp==timestamps[0] else n*32*1e9/(periods[stamp]*(1<<20))
        insist(math.isclose(value,rates[stamp,direction,channel],rel_tol=1e-10),
               point,stamp,direction,channel,"vendor rate mismatch")
        channels[direction,str(channel)].append(value)
    report=csvin(path/"hbm.csv")
    expected={"Average"}|{str(i) for d,i in channels}
    insist({row["Metric"] for row in report}==expected and len(report)==len(expected),point,"vendor channel census")
    # CANN 9.0.0 get_hbm_summary_data uses float_calculate twice.
    # Each operation (sum, then division) rounds to three decimal places.
    # Check the actual exported decimal, keeping the interval integration unrounded.
    quantum=Decimal(".001")
    for direction in ("read","write"):
        means={c:statistics.fmean(series) for (kind,c),series in channels.items() if kind==direction}
        subtotal=sum(Decimal(str(v)) for v in means.values()).quantize(quantum,rounding=ROUND_HALF_EVEN)
        predicted={c:Decimal(str(round(v,3))) for c,v in means.items()}
        predicted["Average"]=(subtotal/len(means)).quantize(quantum,rounding=ROUND_HALF_EVEN)
        for row in report:
            match=row["Metric"]
            published=Decimal(row[direction.title()+"(MB/s)"])
            insist(published==predicted[match],point,match,direction,"vendor CSV mismatch",published,predicted[match])
    return dict(vendor_counts=len(events),vendor_rates=len(rates),vendor_csv_rates=2*len(report))


def enclosures(point,samples,windows):
    """Bracket bytes inside the entire train, including its inter-call gaps.

    No interpolation. Whole bins give a lower bound. Add all bins intersecting
    either uncertain edge to obtain an upper bound. Bounds assume end stamps
    and absence of counter loss; no attribution to a single kernel.
    """
    begin,end=windows[6]["begin_ns"],windows[-1]["end_ns"]
    count=len(windows)-6
    for uncertainty in (0,500000,1000000,2000000):
        insist(samples[0]["begin_ns"]<=begin-uncertainty and samples[-1]["end_ns"]>=end+uncertainty,
               point,"incomplete support for train bounds")
        lower=[v for v in samples if v["begin_ns"]>=begin+uncertainty and v["end_ns"]<=end-uncertainty]
        upper=[v for v in samples if v["end_ns"]>begin-uncertainty and v["begin_ns"]<end+uncertainty]
        info=dict(point=point,margin_ns=uncertainty,calls=count,span_ns=end-begin,
                  contained=len(lower),overlapping=len(upper))
        for direction,binset in [("min",lower),("max",upper)]:
            read=sum(x["read_bytes"] for x in binset)
            write=sum(x["write_bytes"] for x in binset)
            info.update({direction+"_read":read,direction+"_write":write,
                         direction+"_bytes_per_call":(read+write)/count,
                         direction+"_mean_GBs":(read+write)/(end-begin)})
        yield info


def derive(tag,points,gate):
    folder=ROOT/"raw"/tag
    out=ROOT/"results"/tag
    coverage=csvin(folder/"receipts.csv")
    registered={(r["point"],r["file"]):r["sha256"] for r in coverage}
    actual={(d.name,k.name):sha(k) for d in folder.iterdir() if d.is_dir() for k in d.iterdir()}
    insist(registered==actual and len(registered)==len(coverage) and
           {k[0] for k in registered}==set(points),tag,"counter evidence changed")
    clocks,all_windows,measurements,coverage=[],[],[],[]
    bounds=[]
    for point in points:
        d=folder/point
        windows=sessions(d,point,gate)
        clock=alignment(d)
        raw=(d/"hbm.bin").read_bytes()
        groups=list(counter_rows(point,raw,clock))
        samples=list(contained(point,groups,windows))
        report=list(statistics_for(point,windows,samples))
        bounds.extend(enclosures(point,samples,windows))
        period=[r["ns"] for r in samples]
        clocks.append(dict(point=point,**clock,**vendor(d,clock,point),binary_records=len(raw)//24,timestamps=1+len(groups),
                           min_ns=min(period),median_ns=statistics.median(period),max_ns=max(period),
                           first_ns=samples[0]["begin_ns"],last_ns=samples[-1]["end_ns"],
                           run_start_ns=windows[0]["begin_ns"],run_end_ns=windows[-1]["end_ns"]))
        all_windows.extend(windows)
        measurements.extend(samples)
        coverage.extend(report)
        print(point,"HBM groups",len(groups)+1,"median period ns",statistics.median(period),
              "window coverage",[(k["method"],k["samples"],k["total_GBs"]) for k in report])
    csvout(out/"bounds.csv",bounds)
    csvout(out/"windows.csv",all_windows)
    csvout(out/"clocks.csv",clocks)
    csvout(out/"channels.csv.gz",measurements)
    csvout(out/"coverage.csv",coverage)


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("tag")
    p.add_argument("--from-run")
    p.add_argument("--gate",default="verified")
    p.add_argument("--points",nargs="+",choices=list(CASES),default=list(CASES))
    opts=p.parse_args()
    insist(opts.tag.isidentifier() and (not opts.from_run or opts.from_run.isidentifier()),"bad folder")
    if opts.from_run:
        preserve(opts.tag,opts.from_run,opts.points)
    derive(opts.tag,opts.points,opts.gate)
