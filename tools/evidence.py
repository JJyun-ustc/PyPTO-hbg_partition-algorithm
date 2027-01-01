"""Parse actual runner and firmware evidence. No timing is inferred from nominal sizes."""
import collections
import csv
import gzip
import hashlib
import json
from pathlib import Path
import re


ROOT = Path(__file__).resolve().parents[1]
LAB = ROOT.parent
SHAPES = json.loads((ROOT / "study/suite.json").read_text())
CORE = ["bind", "publish_image", "stage_inputs", "prepare_execution", "runner_run",
        "runner_run.device_wall", "claim_release", ""]
NAMES = {"chip.run" + ("." + key if key else ""): key for key in CORE}
CHECKS = {"qwen": {"out", "k_cache", "v_cache"}, "stack": {"states"},
          "local": {"states", "shared_out", "expert_out"},
          "attention": {"out"}, "bgemm": {"C"}}


def insist(condition, *why):
    if not condition:
        raise ValueError(why)


def sha(path):
    digest = hashlib.sha256()
    with open(path, "rb") as fp:
        for chunk in iter(lambda: fp.read(4 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def rows(path):
    path = Path(path)
    if not path.exists():
        path = path.with_suffix(path.suffix + ".gz")
    with (gzip.open if path.suffix == ".gz" else open)(path, "rt", errors="replace") as fp:
        yield from fp


def csvout(path, records, fields=None):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    fields = fields or list(dict.fromkeys(k for row in records for k in row))
    with (gzip.open if path.suffix == ".gz" else open)(path, "wt", newline="") as fp:
        writer = csv.DictWriter(fp, fieldnames=fields, lineterminator="\n")
        writer.writeheader()
        writer.writerows(records)


def csvin(path):
    return list(csv.DictReader(rows(path)))


def pairs(text):
    return dict(re.findall(r"(\w+)=([^ \t,\n\"]+)", text))


def positive(text):
    return {k: int(v) for k, v in pairs(text).items() if v.isdecimal()}


def host(directory):
    spans = collections.defaultdict(dict)
    links = []
    for line in rows(directory / "stderr.log"):
        if "[PRG-link]" in line:
            attrs = line.split("[PRG-link]", 1)[1]
            links.append(dict(positive(attrs), change=pairs(attrs).get("diff", "")))
        if "[STRACE]" not in line:
            insist(not any(x in line for x in ("Traceback (most recent call", "PRG: rejected", "[FATAL]")),
                   directory, line[:180])
            continue
        data = pairs(line)
        name = data.get("name")
        if name not in NAMES:
            continue
        inv, duration = int(data["inv"]), int(data["dur"])
        key = NAMES[name]
        record = spans[inv]
        insist(inv > 0 and duration >= 0 and key not in record, directory, inv, name)
        record[key] = duration
        if key == "runner_run.device_wall":
            cycles = int(data["dev_end_cycle"]) - int(data["dev_start_cycle"])
            freq = int(data["dev_cnt_hz"])
            insist(data.get("clk") == "dev" and cycles > 0 and freq > 0 and
                   abs(cycles * 1e9 / freq - duration) <= 1.01, directory, inv, "device clock")
            record.update(cycles=cycles, hz=freq)
            for item in ("threads", "owners", "prepared_m", "skipped", "changes"):
                if item in data:
                    record["observed_"+item] = int(data[item])
        elif not key:
            record.update(begin_ns=int(data["ts"]), pid=int(data["pid"]), epoch=int(data["run_epoch"]))
    insist(spans and sorted(spans) == list(range(1, len(spans)+1)), directory, "missing invocations")
    result = []
    for inv in range(1, len(spans)+1):
        d = spans[inv]
        insist(set(CORE) <= d.keys() and d[""] >= d["bind"] > 0, directory, inv, "incomplete host spans", d)
        result.append(dict(inv=inv, bind_ns=d["bind"], publish_ns=d["publish_image"], input_ns=d["stage_inputs"],
                           prepare_ns=d["prepare_execution"], runner_ns=d["runner_run"],
                           device_ns=d["runner_run.device_wall"], release_ns=d["claim_release"], chip_ns=d[""],
                           device_cycles=d["cycles"], clock_hz=d["hz"], begin_ns=d["begin_ns"],
                           pid=d["pid"], epoch=d["epoch"],
                           **{k:v for k,v in d.items() if k.startswith("observed_")}))
    return result, iter(links)


def python_calls(directory, suite, label, level, threads, phase, rounds, shapes, *, stream=None, sequence=None):
    seen, calls, checks = [], [], []
    current = condition = latest = None
    peak = 0
    key = None
    for line in (stream if stream is not None else rows(directory / "stdout.log")):
        if not line.startswith("RESULT "):
            continue
        data = json.loads(line[7:])
        kind = data.pop("event")
        if kind == "callable":
            key = data["key"]
            insist(data["manifest"] == (label if suite == "qwen" else suite), directory, "wrong callable")
        elif kind == "memory":
            peak = max(peak, data["used"])
            insist(data["used"] < data["total"], directory, "invalid HBM snapshot")
        elif kind == "case":
            insist(current is None and key is not None, directory, "unclosed case")
            current = data["shape"]
            insist(current == shapes[len(seen)] and data["rounds"] == rounds, directory, "shape order", data)
            insist(data["workload"] == suite.split("_")[0], directory, data)
            if "_" in suite:
                insist(suite == data["workload"] + "_" + data["form"], directory, data)
            seen.append(current)
            condition = None if phase == "matrix" or sequence else (level, threads)
            if phase == "timing":
                insist(data.get("mode") == phase and data.get("label") == label and "level" in data,
                       directory, "incorrect job metadata")
            if condition:
                insist(int(data["threads"]) == threads, directory, "thread budget")
                if "level" in data:
                    insist(int(data["level"] or 0) == level, directory, "optimization level")
            route = {}
            counter = collections.Counter()
            case_conditions = []
        elif kind == "condition":
            insist((phase == "matrix" or sequence) and data["label"] == label, directory, "unexpected condition")
            if sequence:
                insist(data["registration"]=="fresh" and data["rounds"]==rounds, directory, "timing registration")
            condition = (data["level"], data["threads"])
            case_conditions.append(condition)
        elif kind == "routing":
            counts = data["distribution"]
            insist(suite == "local" and counts and min(counts) >= 0 and
                   sum(x>0 for x in counts)==data["active"] and sum(counts)==data["size"],
                   directory, "route metadata")
            route = {"active": data["active"], "route_count": data["size"],
                     "inactive_experts": len(counts) - data["active"]}
        elif kind == "run":
            insist(condition is not None and current is not None and data["index"] == counter[condition],
                   directory, "run ordinal", data)
            counter[condition] += 1
            latest = dict(suite=suite, shape=current, label=label, level=condition[0], threads=condition[1],
                          position=len(seen)-1, index=data["index"], wall_ns=data["wall_ns"], key=key,
                          verified=0, state_checks=0, **route)
            calls.append(latest)
            fields = set()
        elif kind == "skip_check":
            insist(data["checked"] == latest["index"] and data["active"] == route["active"] and
                   data["valid_rows"] == route["route_count"], directory, "predicate witness")
            insist(latest["inactive_experts"]==data["skipped"], directory, "inactive count")
            latest["untouched"] = data["n_unchanged"]
        elif kind == "state_match":
            insist(data["matched"], directory, "changed cache", data)
            latest["state_checks"] += 1
        elif kind == "check":
            insist(data["passed"] and data["index"] == latest["index"] and data["name"] not in fields and
                   (data.get("shape", current) == current), directory, "failed or duplicate oracle", data)
            fields.add(data["name"])
            checks.append(dict(suite=suite, shape=current, label=label, level=condition[0],
                               threads=condition[1], call=len(calls), **{k:v for k,v in data.items() if k!="shape"}))
            latest["verified"] = int(fields == CHECKS[suite.split("_")[0]])
            latest["elements"] = latest.get("elements", 0) + data["n"]
            latest["max_error"] = max(latest.get("max_error", 0), data["maximum"])
        elif kind == "pass":
            budgets = (4,) if label == "O" else (4, 6)
            levels = range(4) if label == "U" and not suite.endswith("_flat") else [0]
            expected = [(l,t) for l in levels for t in budgets] if phase == "matrix" else [(level,threads)]
            if sequence:
                expected = [tuple(x) for x in sequence]
            insist(((phase != "matrix" and not sequence) or case_conditions == expected) and
                   counter == collections.Counter({k:rounds for k in expected}), directory, current, "condition grid")
            current = None
    insist(current is None and seen == shapes and peak and calls, directory, "missing shape or pass")
    for call in calls:
        call["peak_sample_bytes"] = peak
        insist(call["wall_ns"] > 0 and (call["verified"] or
               (phase not in ("matrix","audit","gold") and call["index"] != rounds - 1)),
               directory, "missing verification", call)
        if suite=="local":
            insist("inactive_experts" in call and (not call["verified"] or "untouched" in call),
                   directory,"route or skip oracle missing",call["shape"],call["index"])
        if phase == "matrix" and suite in ("stack","local"):
            insist(call["state_checks"] == 7, directory, "missing state check", call)
    return calls, checks

def parse(directory, suite, label, level, threads, phase, rounds, shapes):
    directory = Path(directory)
    calls, checks = python_calls(directory, suite, label, level, threads, phase, rounds, shapes)
    join_spans(directory, calls, phase)
    return calls, checks


def join_spans(directory, calls, phase):
    spans, links = host(directory)
    insist(len(calls) == len(spans), directory, "trace length", len(calls), len(spans))
    for call, span in zip(calls, spans):
        label = call["label"]
        call.update(span)
        insist(call["wall_ns"] >= span["chip_ns"], directory, "inconsistent call envelope", span["inv"])
        if "observed_threads" in span:
            insist(call["threads"] == span["observed_threads"], directory, span["inv"], "launched threads")
        if phase in ("timing", "matrix") and label == "U":
            insist("observed_changes" in span, directory, "missing control counters", span["inv"])
        if call["level"] and label == "U":
            link = next(links, None)
            insist(link and link["level"] == call["level"], directory, span["inv"], "link mismatch")
            if phase == "matrix":
                insist(link["audited"] == 1, directory, "missing reachability verification")
            elif phase in ("timing", "pilot"):
                insist(link["audited"] == 0, directory, "audit overhead")
            link.pop("level")
            call.update(link)
            if "observed_owners" in span:
                insist(span["observed_owners"] == call["owners"] and span["observed_prepared_m"] <= call["graphs"],
                       directory, "invalid partition observations", call["inv"])
                if call["level"] < 3 or call["threads"] == 1 + call["owners"]:
                    insist(not span["observed_prepared_m"] and not span["observed_changes"], directory, "unexpected M")
    insist(next(links, None) is None, directory, "extra PRG links")


def device_evidence(directory, calls, adaptive_level=3):
    """Info mode only. Firmware records are emitted outside timed campaigns."""
    configs, discovered, boots, done, workers, entries = [], [], [], [], [], []
    # A long driver may rotate files. Reassemble firmware records by
    # device timestamp, retaining arrival order on ties.
    stamp = re.compile(r"\d{4}-\d{2}-\d{2}-\d{2}:\d{2}:\d{2}\.\d+\.\d+")
    def timekey(text):
        match = stamp.search(text)
        return match[0] if match else ""
    for line in sorted(rows(directory / "events.log"), key=timekey):
        if "Config: threads=" in line:
            configs.append(positive(line.split("Config:", 1)[1]))
        found = re.search(r"Core discovery complete: (\d+) AIC, (\d+) AIV", line)
        if found:
            discovered.append(tuple(map(int, found.groups())))
        for tag, events in (("boot",boots), ("done",done), ("worker",workers), ("enter",entries)):
            marker = f"[PRG-{tag}]"
            if marker in line:
                data = line.split(marker, 1)[1]
                events.append(positive(data) if tag != "enter" else pairs(data))
        insist("[FATAL]" not in line and "PRG: " not in line, directory, line[:130])
    insist(len(configs) == len(calls) == len(discovered), directory, "device configurations",
           len(configs), len(calls), len(discovered))
    jit = [r for r in calls if r["level"] >= adaptive_level - 2]
    insist(len(boots) == len(done) == len(jit), directory, "incomplete PRG trace", len(boots), len(done), len(jit))
    for r, (cubes,vectors), config in zip(calls,discovered,configs):
        insist(config["threads"] == r["threads"] and config["cores"] == cubes+vectors,
               directory, "thread or hardware mismatch", config, r["inv"])
        r.update(cubes=cubes, vectors=vectors, firmware_threads=config["threads"])
    w = 0
    for r, boot, result in zip(jit, boots, done):
        n = r["threads"]
        for k in ("threads","level","graphs","owners","cubes","vectors"):
            insist(boot[k] == r[k], directory, k, r["inv"])
        group = sorted(workers[w:w+n], key=lambda x:x["tid"])
        roles = sorted(entries[w:w+n], key=lambda x:int(x["tid"]))
        insist([x["tid"] for x in group] == list(range(n)) and
               [int(x["tid"]) for x in roles] == list(range(n)), directory, r["inv"], "worker coverage")
        insist(len(set(x["cpu"] for x in roles)) == n, directory, r["inv"], "duplicate CPU admission")
        owners = boot["owners"]
        candidates = n - 1 - owners if boot["level"] == adaptive_level else 0
        if adaptive_level == 4:
            assert boot["candidates"] in (0, candidates)
            candidates = boot["candidates"]
            r["m_polls"] = sum(x["polls"] for x in group[owners:-1])
            insist(candidates or not r["m_polls"], directory, "polling after static retirement")
        insist(boot["candidates"] == candidates and
               [x["role"] for x in roles] == ["S"]*owners+["M"]*(n-owners-1)+["P"], directory, "wrong role")
        prepared = sum(x["prepared"] for x in group)
        background = sum(x["prepared"] for x in group[owners:-1])
        insist(prepared == r["graphs"] and (not background or candidates) and
               r["nodes"] == result["complete"] and r["groups"] == result["issued_groups"],
               directory, "unretired work", r["inv"])
        r.update(result, cpu_list=" ".join(x["cpu"] for x in roles), candidates=candidates,
                 m_graphs=background, prepared_graphs=prepared, prep_ticks=sum(x["ticks"] for x in group),
                 max_owner_tasks=max(x["tasks"] for x in group[:owners]),
                 min_owner_tasks=min(x["tasks"] for x in group[:owners]))
        if "inactive_experts" in r:
            admitted = r["active"] + r["inactive_experts"]
            insist(admitted and r["predicates"] % admitted == 0 and
                   r["skipped"] == r["inactive_experts"] * (r["predicates"] // admitted) and
                   r["predicates"] > 0, directory, r["inv"],"dispatch predicate count")
        if "observed_owners" in r:
            insist(r["observed_prepared_m"] == min(65535,background) and
                   r["observed_changes"] == min(65535,r["changes"]) and
                   r["observed_skipped"] == min(65535,r["skipped"]), directory, "activity witness",r["inv"])
        w += n
    insist(w == len(workers) == len(entries), directory, "spurious workers")
    insist(not any(r["level"] and r["label"]=="U" and not r.get("graphs") for r in calls),
           directory,"missing graph instances")
