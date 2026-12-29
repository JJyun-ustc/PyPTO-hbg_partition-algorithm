"""Check the 40-layer C traces from integer device clocks, without chip software."""
from collections import defaultdict
import csv
import json
import lzma
from pathlib import Path
from statistics import mean
import sys

ROOT = Path(__file__).resolve().parents[1] / "results"


def table(name):
    with (ROOT / (name + ".csv")).open(newline="", encoding="utf8") as f:
        return list(csv.DictReader(f))


def union(intervals):
    result = []
    for a, b in sorted(intervals):
        if result and a <= result[-1][1]:
            result[-1][1] = max(result[-1][1], b)
        else:
            result.append([a, b])
    return result


def overlap(x, y):
    right = union(y)
    return sum(max(0, min(b, d) - max(a, c)) for a, b in union(x) for c, d in right)


def check(arm):
    with lzma.open(ROOT / (arm + "-lanes.json.xz"), "rt") as f:
        data = json.load(f)
    assert len(data) == 19208
    cores = defaultdict(list)
    shells = defaultdict(lambda: defaultdict(list))
    cubes = defaultdict(list)
    for cpu, token, seq, start, end in data:
        assert 0 <= cpu < 72 and 0 <= start < end
        cores[cpu].append((seq, start, end))
        if token >> 62 == 1:
            graph, task = (token >> 32) & 0x3fffffff, token & 0xffffffff
            shells[graph][task].append((start, end))
            if task and cpu < 24:
                cubes[graph, cpu].append((start, end))
    assert len(cores) == 72
    for v in cores.values():
        ordered = sorted(v)
        assert all(i == j for i, (j, _, _) in enumerate(ordered, 1))
        assert all(a[2] <= b[1] for a, b in zip(ordered, ordered[1:]))
    assert sorted(shells) == list(range(6, 47))
    assert [sum(map(len, shells[i].values())) for i in sorted(shells)] == [75]+[480]*39+[405]
    stats = next(r for r in table("trace_summary") if r["arm"] == arm)
    periods = {int(r["layer"]): r for r in table("period") if r["arm"] == arm}
    parts = {(int(r["layer"]), int(r["cube"])): r for r in table("cube") if r["arm"] == arm}
    assert len(periods) == 39 and len(parts) == 39*24
    merged, down_only, elapsed = [], [], []
    for layer in range(39):
        g = 7 + layer
        tasks = shells[g]
        assert sorted(tasks) == list(range(199)) and len(tasks[0]) == 72
        mix = min(tasks[0])[0]
        nxt = min(shells[g+1][0])[0]
        assert max(e for v in tasks.values() for _, e in v) <= nxt
        t = (nxt - mix) / 50
        elapsed.append(t)
        assert abs(t - float(periods[layer]["period"])) < 1e-7
        # Steady C: Down[5][17], DCR[5], next init[3], Q/K/V[3][5].
        down, dcr, qkv = [], [], []
        for c in range(5):
            partial = [z for i in range(17) for z in tasks[91+17*c+i]]
            res = tasks[176+c]
            assert len(partial) == 17 and len(res) == 1
            assert max(e for _, e in partial) <= res[0][0]
            down.extend(partial)
            dcr.extend(res)
            for p, count in enumerate((10, 2, 2)):
                projection = tasks[184+5*p+c]
                clear = tasks[1 if p == 0 else 2]
                assert len(projection) == count
                assert max(e for _, e in clear + res) <= min(projection)[0]
                qkv.extend(projection)
        merged.append(overlap(qkv, down + dcr))
        down_only.append(overlap(qkv, down))
        group = [cubes[g, c] for c in range(24)]
        assert sum(map(len, group)) == 375
        first = min(b for v in group for b, _ in v)
        last = max(e for v in group for _, e in v)
        for c, v in enumerate(group):
            v.sort()
            values = dict(blocks=len(v), active_ticks=sum(e-b for b, e in v),
                          head_ticks=v[0][0]-first, tail_ticks=last-v[-1][1],
                          internal_ticks=sum(j[0]-i[1] for i, j in zip(v, v[1:])),
                          span_ticks=last-first)
            assert all(int(parts[layer, c][k]) == val for k, val in values.items())
    assert sum(x > 0 for x in merged) == int(stats["overlap_count"])
    assert sum(x > 0 for x in down_only) == int(stats["overlap_down_count"])
    assert sum(merged)/50 == float(stats["overlap_sum_us"])
    print(arm, len(data), "records,", sum(x > 0 for x in merged), "overlaps,",
          sum(x > 0 for x in down_only), "with Down alone, mean period (us)", round(mean(elapsed), 3))
    return elapsed


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Run without -O to enable assertions")
    a, b = check("C4"), check("C6")
    summary = next(r for r in table("period_summary") if r["metric"] == "period")
    assert abs(mean(b) - mean(a) - float(summary["mean_delta"])) < 1e-7
    print("6T minus 4T (us)", round(mean(b) - mean(a), 3))
