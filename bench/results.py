"""Summarize a balanced experiment or independently verify the published timings."""
from __future__ import annotations
import argparse
import csv
from collections import defaultdict
import itertools
import json
import math
from pathlib import Path
import re
from statistics import median

ROOT = Path(__file__).resolve().parents[1]
PLAN = json.loads((ROOT / "bench/matrix.json").read_text())
GROUPS = {"final": "V4 V6 C4 C6", "strict": "F4 F6 C4 C6",
          "distinct": "V4 V6 C4 C6", "short": "V4 V6 C4 C6"}
KEYS = ("wall", "run", "bind")


def read(folder, name):
    with (folder / (name + ".csv")).open(newline="", encoding="utf8") as f:
        return list(csv.DictReader(f))


def write(folder, name, rows):
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / (name + ".csv")).open("w", newline="", encoding="utf8") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator="\n")
        w.writeheader()
        w.writerows(rows)


def collect(logs, tags):
    samples, accuracy = [], []
    for tag in tags:
        spec = PLAN[tag]
        devices = set()
        for i, arm in enumerate(spec["arms"], 1):
            path = logs / tag / f"{i}_{arm}.log"
            if not path.exists():
                path = logs / tag / f"{i}_{arm}_verify.log"
            text = path.read_text(errors="replace")
            assert "[qwen] PASSED" in text and "verified prebuilt callable" in text, path
            devices.add(re.search(r"\[qwen\] device=(\d+)", text)[1])
            values = re.findall(r"^CHECK (\w+) max_abs (\S+) mean_abs (\S+) PASS$", text, re.M)
            assert [v[0] for v in values] == ["out", "k_cache", "v_cache"], path
            base = dict(tag=tag, order=i, arm=arm)
            accuracy.append(dict(**base, rounds=spec["n"], out_max_abs=values[0][1],
                                 k_max_abs=values[1][1], v_max_abs=values[2][1]))
            spans = defaultdict(dict)
            for line in text.splitlines():
                m = re.search(r" inv=(\d+) .*?name=chip.run(?:\.(bind|runner_run.device_wall))? ts=\d+ dur=(\d+)", line)
                if not m:
                    continue
                inv, name, ns = int(m[1]), m[2] or "run", int(m[3])
                if name == "runner_run.device_wall":
                    name = "wall"
                    clock = re.search(r"dev_id=(\d+) dev_start_cycle=(\d+) dev_end_cycle=(\d+) dev_cnt_hz=(\d+)", line)
                    assert clock and clock[1] in devices and int(clock[4]) == 50000000
                    spans[inv]["ticks"] = int(clock[3]) - int(clock[2])
                assert name + "_ns" not in spans[inv]
                spans[inv][name + "_ns"] = ns
            assert sorted(spans) == list(range(1, spec["n"] + 1)), path
            for inv, timing in sorted(spans.items()):
                samples.append(dict(**base, inv=inv, **timing))
        assert len(devices) == 1
    return samples, accuracy


def analyze(samples, accuracy, groups):
    tags = {tag for tag, v in PLAN.items() if v["mode"] == "verify" and tag[:-1] in groups}
    ordered = defaultdict(dict)
    for r in samples:
        tag, n, arm, inv = r["tag"], int(r["order"]), r["arm"], int(r["inv"])
        assert tag in tags and n >= 1 and PLAN[tag]["arms"][n-1] == arm
        assert 0 < int(r["ticks"]) and abs(int(r["ticks"])*20-int(r["wall_ns"])) <= 1
        assert inv not in ordered[tag, arm]
        ordered[tag, arm][inv] = {k: int(r[k+"_ns"]) * 1e-3 for k in KEYS}
    assert len(accuracy) == len(ordered) == len(tags)*4
    assert {(r["tag"], r["arm"]) for r in accuracy} == set(ordered)
    for r in accuracy:
        assert int(r["rounds"]) == PLAN[r["tag"]]["n"]
        assert all(math.isfinite(float(r[k+"_max_abs"])) for k in ("out", "k", "v"))
    result, pairs, proc = [], [], {}
    for (tag, arm), v in ordered.items():
        assert sorted(v) == list(range(1, PLAN[tag]["n"] + 1))
        proc[tag, arm] = {k: [x[k] for i, x in v.items() if i>5] for k in KEYS}
    for g in groups:
        arms = GROUPS[g].split()
        batch = sorted(t for t in tags if t[:-1] == g)
        order = [PLAN[t]["arms"] for t in batch]
        if len(batch) == 4:
            assert all(set(col) == set(arms) for col in zip(*order))
            assert sorted(p for x in order for p in zip(x, x[1:])) == sorted(itertools.permutations(arms, 2))
        else:
            assert len(batch) == 2 and order[0] == order[1][::-1]
        for arm in arms:
            row = dict(group=g, arm=arm, processes=len(batch))
            for k in KEYS:
                data = [proc[t,arm][k] for t in batch]
                medians = [round(median(a), 3) for a in data]
                pool = sorted(y for a in data for y in a)
                row["warm_samples"] = len(pool)
                row[k+"_p50_ms"] = round(median(medians)/1000, 5)
                row[k+"_pooled_p95_ms"] = round(pool[math.ceil(len(pool)*.95)-1]/1000, 5)
            result.append(row)
        for a, b in itertools.combinations(arms, 2):
            row = dict(group=g, base=a, candidate=b, paired=len(batch))
            for k in KEYS:
                gains = []
                for t in batch:
                    u, v = (round(median(proc[t, x][k]), 3) for x in (a,b))
                    gains.append(round(100*(1-v/u), 5))
                row[k+"_pct"] = round(median(gains), 5)
                row[k+"_wins"] = sum(x>0 for x in gains)
            pairs.append(row)
    return result, pairs


def compare(expected, calculated):
    assert len(expected) == len(calculated)
    for x, y in zip(expected, calculated):
        for k, v in y.items():
            if isinstance(v, str):
                assert x[k] == v
            else:
                assert abs(float(x[k])-v) <= .000011, (k, x, y)


def main():
    if not __debug__:
        raise RuntimeError("Run Python without -O to enable validation")
    p = argparse.ArgumentParser(description=__doc__)
    sub = p.add_mutually_exclusive_group()
    sub.add_argument("--spec", choices=PLAN)
    sub.add_argument("--collect", choices=GROUPS)
    p.add_argument("--logs", type=Path, default=ROOT/"work/logs")
    args = p.parse_args()
    if args.spec:
        v = PLAN[args.spec]
        print(v["mode"], v["n"], v["seed"], v["seq"], *v["arms"])
        return
    if args.collect:
        group = args.collect
        out = ROOT/"work/results"/group
        raw, checks = collect(args.logs, sorted(k for k in PLAN if k[:-1]==group))
        stats, pairs = analyze(raw, checks, [group])
        for name, rows in (("samples",raw),("accuracy",checks),("summary",stats),("paired",pairs)):
            write(out,name,rows)
    else:
        out = ROOT/"results"
        raw, checks = read(out,"samples"), read(out,"accuracy")
        stats, pairs = analyze(raw,checks,list(GROUPS))
        compare(read(out,"summary"), stats)
        compare(read(out,"paired"), pairs)
    print(f"{len(raw)} invocations, {len(checks)} processes, {sum(r['warm_samples'] for r in stats)} warm samples")
    for x in stats:
        print(x["group"], x["arm"], "device ms", x["wall_p50_ms"], "chip.run ms", x["run_p50_ms"])
    for x in pairs:
        if x["base"][-1]==x["candidate"][-1] or x["base"]=="C4":
            print(x["group"],x["base"],"->",x["candidate"],"device saving %",x["wall_pct"])


if __name__ == "__main__":
    main()
