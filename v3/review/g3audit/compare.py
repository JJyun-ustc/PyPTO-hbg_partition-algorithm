"""以原始调用复核统计表，使用 python -B review/g3audit/compare.py RAW TABLES。

只使用独立复核模块。先按队列重建全部成功的无探针测试，再打开待核表。
表中以微秒为单位，底层序列以纳秒为单位。可加 --all-guards 逐元素复核全部入表版本。
"""
import argparse
import csv
import itertools
import math
from collections import Counter, defaultdict
from pathlib import Path
import re
from statistics import mean, median

import numpy as np

from check import (ROOT, CODE, MAIN, BATCHES, GOOD, SKIP, sha, read, load, jobs, limits,
                   signs, build_of, check_builds, guards, inspect, spans, images, verify_code)


def inventory(raw):
    q, plans, pins = jobs(raw)
    all_fail = {t for t, e in q.items() if e["status"] != GOOD}
    assert {e[0] for e in load(ROOT / "review/failures.json")} == all_fail
    stopped = ROOT / "evidence/excluded/round3/queue.json"
    if stopped.is_file():
        excluded = load(stopped)
        assert {e["tag"] for e in excluded if e["status"] != GOOD} == {"guR3Hd", "testR3K", "buildZJ0"}
        assert all(" V3 verify " not in e["lex"] and e["tag"] not in q for e in excluded)
        print("第三轮隔离条目、计分行", len(excluded), 0)
    for p in sorted((CODE / "v3/plans").glob("pin*.json")):
        plan = load(p)
        binding = load(raw / p.stem / "binding.json")
        assert binding["plan"] == sha(p.read_bytes())
        for build, info in binding["binaries"].items():
            assert pins.setdefault(build, info) == info
        for d in plan["designs"]:
            if d["kind"] == "screen":
                plans[d["id"]] = d
                for row in d["rows"]:
                    t = row["tag"]
                    assert q[p.stem]["finished_check"] <= q[t]["submitted"]
                    assert q[t]["lex"].split(" V3 verify 25 m ")[1].split()[:-1] == row["order"]
    lock = ROOT / "review/iterations/lock2.json"
    assert sha(lock.read_bytes()) in load(CODE / "v3/plans/pinFormal.json")["condition"]
    assert load(lock)["issued"] < q["pinFormal"]["submitted"]
    assert tuple(load(lock)["primary_family"]) == MAIN
    usage = defaultdict(dict)
    done = {}
    builds = set()
    for tag, e in q.items():
        if not e["dev"] or e["status"] != GOOD:
            continue
        if " V3 guard " in e["lex"]:
            _, key, *arms = e["lex"].split(" V3 guard ")[1].split()[:-1]
            for a in arms:
                done[a, key] = e["submitted"]
        if " V3 verify " not in e["lex"] or tag == "crossdr0":
            continue
        n, shape, *arms = e["lex"].split(" V3 verify ")[1].split()[:-1]
        prefix = re.fullmatch(r"(.+)r\d+b?", tag).group(1)
        assert int(n) == (plans[prefix]["n"] if prefix in BATCHES else 25)
        for a in arms:
            assert all(done[a, k] < e["submitted"] for k in "msdwe")
            builds.add(build_of(a))
        usage[prefix][tag] = int(n), shape, arms
    for group, records in usage.items():
        if group in BATCHES:
            assert plans[group]["actual"] == [(t, v[2]) for t, v in records.items()]
        else:
            assert len(records) in (2, 4)
            rows = [v[2] for v in records.values()]
            assert rows[0] == rows[1][::-1]
            if len(rows) == 4:
                assert rows[2] == rows[3][::-1] and set(rows[2]) <= set(rows[0])
    for b in builds - pins.keys():
        build = raw / ("build" + b)
        pins[b] = dict(manifest=sha((build / "sources.sha256").read_bytes()),
                       receipt=sha((build / f"{b}.sha").read_bytes()), key=read(build / f"{b}.artifact").strip())
    return usage, q, plans, check_builds(raw, q, pins, builds)


def parse_all(raw, usage, receipt, fixture, worst, *, partial=False):
    expected_code = images(raw, receipt)
    points, flags, gap = {}, Counter(), {}
    for batch, records in usage.items():
        for tag, (n, shape, arms) in records.items():
            root = raw / tag
            log = read(root / "run.log")
            assert re.findall(r"^START (\S+) ", log, re.M) == arms
            assert re.findall(rf"^PASS (\S+) verify {n}$", log, re.M) == arms
            card = re.search(r"\bdevice=(\d+)", log).group(1)
            for slot, a in enumerate(arms, 1):
                f = root / f"{slot}_{a}"
                _, s, _ = inspect(raw, f, a, shape, n, "verify", receipt, fixture, worst, card)
                verify_code(s, expected_code[build_of(a)])
                dv, host, bind = spans(s, n, card, flags)
                col = dict(device=dv, wall=host, bind=bind, cum=list(itertools.accumulate(host)))
                for k, path in [("runner", "runner_run"), ("prepare", "prepare_execution"),
                                ("image", "publish_image")]:
                    col[k] = list(map(int, re.findall(r"name=chip\.run\." + path + r" ts=\d+ dur=(\d+)", s)))
                    assert len(col[k]) == n
                col["cycles"] = [(d + 1) // 20 for d in dv]
                col["extra"] = [v-u for u, v in zip(dv, col["runner"])]
                col["outside"] = [host[j] - sum(col[k][j] for k in ("bind", "prepare", "image", "runner"))
                                  for j in range(n)]
                times = list(map(int, re.findall(r"name=chip\.run ts=(\d+) ", s)))
                assert len(times) == n
                gap[tag, a] = times[-1] + host[-1] - times[0] - sum(host)
                points[tag, a] = col
    print("单行描述" if partial else "入表分组、行、进程、逐次调用", len(usage), sum(map(len, usage.values())),
          len(points), sum(len(v["device"]) for v in points.values()))
    return points, gap


def center(col, limit=None):
    v = {k: arr[:limit] for k, arr in col.items()}
    hot = {k: x[SKIP:] for k, x in v.items()}
    s = {k: median(hot[k]) for k in ("device", "wall", "runner", "prepare", "image", "extra", "outside")}
    for k in ("device", "wall"):
        s[k+"_p95"] = sorted(hot[k])[math.ceil(.95*len(hot[k]))-1]
        s[k+"1"] = v[k][0]
        if len(hot[k]) == 100:
            s[k+"_early"] = median(hot[k][:50])
            s[k+"_late"] = median(hot[k][50:])
    s.update(bind1=v["bind"][0], bind_hot=median(hot["bind"]), total=sum(v["wall"]),
             mean=mean(hot["device"]), lo=min(hot["device"]), hi=max(hot["device"]))
    return {k: x/1000 for k, x in s.items()}


def stats(x):
    w, l, t, p = signs(x)
    lo, hi = limits(x)
    return dict(rows=len(x), wins=w, loss=l, ties=t, delta=median(x), mean_delta=mean(x),
                worst=min(x), best=max(x), ci_lo=lo, ci_hi=hi, sign_p=p)


def pair_stats(pairs):
    u, v = zip(*pairs)
    delta = [a-b for a, b in pairs]
    pct = [100*(a-b)/a for a, b in pairs]
    return dict(control=median(u), test=median(v), pct=median(pct), **stats(delta))


def factorial(x):
    a, b, c, d = x
    return dict(left_alone=a-b, right_alone=a-c, left_after=c-d, right_after=b-d, combined=a-d,
                interaction=b+c-a-d, versus_single=min(b, c)-d, versus_alternatives=min(a, b, c)-d,
                joint=min(b+c-a-d, min(a, b, c)-d))


class Comparison:
    def __init__(self, root):
        self.root = root
        self.rows = Counter()
        self.fields = Counter()
        self.errors = Counter()

    def table(self, name):
        with (self.root / f"{name}.csv").open(encoding="utf-8-sig") as fp:
            for r in csv.DictReader(fp):
                self.rows[name] += 1
                self.current = name
                self.source = r
                yield r

    def verify(self, **recomputed):
        for k, expected in recomputed.items():
            name = self.current
            self.fields[name] += 1
            text = self.source[k]
            same = (text == expected if isinstance(expected, str) else
                    text != "" and math.isclose(float(text), expected, rel_tol=1e-12, abs_tol=1e-7))
            if not same:
                if self.errors[name, k] < 2:
                    idkeys = ("batch", "base", "candidate", "metric", "tag", "arm", "i")
                    print("不符", name, [self.source.get(key) for key in idkeys], k, text, expected)
                self.errors[name, k] += 1

    def final(self):
        for name, rows in self.rows.items():
            print(name, rows, self.fields[name])
        print("核对值合计", sum(self.fields.values()), "不符", dict(self.errors))
        assert not self.errors


def compare_tables(c, usage, plans, points):
    values = {k: center(v) for k, v in points.items()}
    short = {k: center(v, 65) for k, v in points.items() if len(v["device"]) >= 65}
    seen = set()
    for r in c.table("trial_calls_ns"):
        tag, a, i = r["tag"], r["arm"], int(r["i"])
        n, shape, order = usage[r["batch"]][tag]
        assert 1 <= i <= n and (tag, a, i) not in seen
        seen.add((tag, a, i))
        c.verify(**{k: x[i-1] for k, x in points[tag, a].items()}, slot=order.index(a)+1, shape=shape)
    assert len(seen) == sum(len(x["device"]) for x in points.values())
    keys = ("device", "wall", "wall1", "device1", "bind1", "bind_hot", "total",
            "device_p95", "wall_p95", "runner", "prepare", "image", "extra", "outside", "mean", "lo", "hi")
    for r in c.table("trial_process_us"):
        obs = values[r["tag"], r["arm"]]
        c.verify(cool=5, **{k: obs[k] for k in keys})
    for r in c.table("trial_centers"):
        x = [values[t, r["arm"]] for t in usage[r["batch"]] if (t, r["arm"]) in values]
        c.verify(n_rows=len(x), **{k: median(s[k] for s in x) for k in keys})
    for r in c.table("trial_spread"):
        x = [values[t, r["arm"]][r["metric"]] for t in usage[r["batch"]] if (t, r["arm"]) in values]
        lo, hi = limits(x)
        c.verify(rows=len(x), median=median(x), lo=lo, hi=hi, min=min(x), max=max(x))
    def common(g, *arms):
        return [t for t in usage[g] if all((t, a) in values for a in arms)]
    def pair(r, results=values, metric=None):
        a, b = r["base"], r["candidate"]
        k = metric or r["metric"]
        return [(results[t, a][k], results[t, b][k]) for t in common(r["batch"], a, b)]
    for table, data in [("trial_diff", values), ("transfer65_rows", short)]:
        for r in c.table(table):
            t, k = r["tag"], r["metric"]
            a, b = [data[t, r[s]][k] for s in ("base", "candidate")]
            c.verify(control=a, test=b, delta=a-b, pct=100*(a-b)/a)
    claimed = defaultdict(set)
    for table, data in [("trial_pair", values), ("transfer65_paired", short)]:
        for r in c.table(table):
            stats_row = pair_stats(pair(r, data))
            if table == "trial_pair":
                claimed[r["batch"]].add((r["base"], r["candidate"]))
                if r["batch"] == "final":
                    c.verify(majority6=int(stats_row["wins"] >= 6 and stats_row["delta"] > 0))
                    if r["base"] in MAIN and r["candidate"] == "ZFD36" and r["metric"] == "device":
                        holm = min(1., 3 * stats_row["sign_p"]) if r["base"] != "ZFD34" else stats_row["sign_p"]
                        c.verify(holm=holm, reject_05=int(holm <= .05))
            c.verify(**stats_row)
    for g, d in plans.items():
        if g in usage:
            assert claimed[g] == {tuple(p) for p in d["pairs"]}, g
    first_set = Counter()
    extra = defaultdict(set)
    for r in c.table("trial_screen"):
        dx = [a-b for a, b in pair(r, metric="device")]
        dy = [a-b for a, b in pair(r, metric="wall")]
        w1 = sum(x > 0 for x in dx[:2])
        w = sum(x > 0 for x in dx)
        if min(dx[:2]) > 0 and median(dx[:2]) >= 35 and median(dy[:2]) >= -35:
            first = "advance"
        elif max(dx[:2]) < 0 and median(dx[:2]) <= -35:
            first = "drop"
        else:
            first = "extend"
        decision = first
        if first == "extend":
            assert len(dx) == 4
            extra[r["batch"]].update((r["base"], r["candidate"]))
            decision = "reserve" if w >= 3 and median(dx) > 0 and median(dy) >= -35 else "drop"
        c.verify(first_device=median(dx[:2]), first_wall=median(dy[:2]), first_wins=w1, first=first,
                 rows=len(dx), all_device=median(dx), all_wall=median(dy), wins=w, decision=decision,
                 one_challenge=int(decision == "reserve" and median(dx) < 35))
        first_set[first, decision] += 1
    for g, v in usage.items():
        if g not in BATCHES:
            fourth = list(v.values())[3][2] if len(v) == 4 else []
            assert set(fourth) == extra[g], (g, extra[g] ^ set(fourth))
    print("初筛决定", dict(first_set))
    for r in c.table("trial_prefix"):
        i = int(r["i"]) - 1
        a, b = [points[r["tag"], r[k]]["cum"][i] for k in ("base", "candidate")]
        c.verify(parent=a/1000, test=b/1000, delta=(a-b)/1000)
    for r in c.table("trial_cross"):
        a, b = [points[r["tag"], r[k]]["cum"] for k in ("base", "candidate")]
        pos = [j for j, (x, y) in enumerate(zip(a, b), 1) if x > y]
        last = max((j for j, (x, y) in enumerate(zip(a, b), 1) if x <= y), default=0)
        c.verify(positive=len(pos), first=(min(pos) if pos else ""),
                 sustained=(last+1 if last < len(a) else ""))
    for r in c.table("trial_curve"):
        g, a, b, i = r["batch"], r["base"], r["candidate"], int(r["i"])-1
        x = [(points[t, a]["cum"][i] - points[t, b]["cum"][i])/1000 for t in common(g, a, b)]
        c.verify(**stats(x))
    for name in ("trial_four", "conditional_rows", "trial_interactions", "conditional_effects"):
        for r in c.table(name):
            arms, k = r["arms"].split(), r["metric"]
            def get4(t):
                return [values[t, a][k] for a in arms]
            if "tag" in r:
                x = get4(r["tag"])
                f = factorial(x)
                if name == "trial_four":
                    f.update(zip(("off", "left", "right", "both"), x))
                c.verify(**{k: v for k, v in f.items() if k in r})
            else:
                c.verify(**stats([factorial(get4(t))[r.get("effect", "interaction")]
                                  for t in common(r["batch"], *arms)]))
    return values


def extended(c, usage, values, points, gaps, raw):
    # 不依赖主分析中的模型和求解器。用虚拟变量和最小二乘独立复算先行处理效应。
    fitted = {}
    for g in ("final", "direct"):
        tags = list(usage[g])
        arms = sorted(usage[g][tags[0]][2])
        n = len(arms)
        design, cells = [], []
        def vector(index):
            out = np.zeros(n)
            if index >= 0:
                out[index] = 1.
            return out[:-1] - out[-1]
        for i, tag in enumerate(tags):
            seq = usage[g][tag][2]
            for j, a in enumerate(seq):
                previous = seq[j-1] if j else ""
                cells.append((tag, a, j+1, previous))
                design.append(np.r_[1., vector(i), vector(j), vector(arms.index(a)),
                                    vector(arms.index(previous) if previous else -1)])
        matrix = np.stack(design)
        for k in ("device", "device_early", "device_late", "wall", "wall_early", "wall_late", "total", "bind1"):
            y = np.array([values[t, a][k] for t, a, _, _ in cells])
            beta, _, rank, _ = np.linalg.lstsq(matrix, y, rcond=None)
            assert rank == matrix.shape[1]
            resid = y - matrix @ beta
            effects = [np.r_[z, -sum(z)] for z in np.split(beta[1:], 4)]
            fitted[g, k] = (effects, dict(zip(arms, effects[2])), dict(zip(cells, resid)))
    for r in c.table("williams_residuals"):
        g, k = r["batch"], r["metric"]
        ident = r["tag"], r["arm"], int(r["position"]), r["preceding"]
        c.verify(value=values[ident[:2]][k], residual=fitted[g, k][2][ident])
    for r in c.table("williams_sensitivity"):
        g, a, b, k = r["batch"], r["base"], r["candidate"], r["metric"]
        effects, beta, residuals = fitted[g, k]
        d = [values[t, a][k] - values[t, b][k] for t in usage[g]]
        leave = [median(d[:i]+d[i+1:]) for i in range(len(d))]
        c.verify(paired=median(d), wins=sum(x > 0 for x in d), loo_min=min(leave), loo_max=max(leave),
                 raw_mean=mean(d), adjusted=beta[a]-beta[b], prior_bias=mean(d)-beta[a]+beta[b],
                 row_span=np.ptp(effects[0]), slot_span=np.ptp(effects[1]), residual_max=max(map(abs, residuals.values())))
    for r in c.table("paired_order_bounds"):
        g, a, b, k = r["batch"], r["base"], r["candidate"], r["metric"]
        d = sorted(values[t, a][k] - values[t, b][k] for t in usage[g])
        family = 3 if g == "final" and k == "device" and a in MAIN and b == "ZFD36" else 1
        n = len(d)
        def cov(j):
            return 1 - 2*sum(math.comb(n, i) for i in range(j))/2**n
        j = max(i for i in range(1, n//2 + 1) if cov(i) >= 1-.05/family)
        c.verify(center=median(d), n=n, family=family, k=j, lower=d[j-1], upper=d[-j], min=d[0], max=d[-1],
                 span_coverage=cov(1), nominal_coverage=cov(j), family_bound=1-family*(1-cov(j)))
    for r in c.table("joint_summary"):
        g, a, pool = r["batch"], r["entry"], r["controls"].split()
        tests = {}
        for key in ("device", "wall", "total", "first"):
            k = "wall1" if key == "first" else key
            d = [min(values[t, b][k] for b in pool) - values[t, a][k] for t in usage[g]]
            tests[key] = d
            c.verify(**{key: median(d), key+"_wins": sum(x > 0 for x in d), key+"_ties": d.count(0)})
        c.verify(joint_session=sum(min(x[:3]) > 0 for x in zip(*tests.values())),
                 joint_all=sum(min(x) > 0 for x in zip(*tests.values())))
    for r in c.table("joint_prefix"):
        g, a, pool, j = r["batch"], r["entry"], r["controls"].split(), int(r["prefix"])
        d, one, per = [], [], []
        for t in usage[g]:
            y = points[t, a]["cum"]
            x = [min(points[t, b]["cum"][i] for b in pool) - y[i] for i in range(j-1, len(y))]
            d.append(x[0]/1000)
            one.append(min(x)/1000)
            per.append(min(z/i for i, z in enumerate(x, j))/1000)
        c.verify(point_wins=sum(v > 0 for v in d), held=sum(v > 0 for v in one), rows=len(d),
                 center=median(d), setup_median=median(one), setup_min=min(one),
                 per_call_median=median(per), per_call_min=min(per))
    pre = {}
    for g in BATCHES:
        for tag, (n, shape, arms) in usage[g].items():
            for i, a in enumerate(arms, 1):
                s = read(raw / tag / f"{i}_{a}" / "stdout.log")
                t, l, u = map(int, re.search(r"^SETUP (\d+) (\d+) (\d+)$", s, re.M).groups())
                z = t+l+u
                total = sum(points[tag, a]["wall"])
                first = points[tag, a]["wall"][0]
                pre[tag, a] = dict(fixture=t, cache=l, upload=u, setup=z, first=first, total=total,
                                   with_cache=total+l, with_fixture=total+l+t, with_setup=total+z, first_setup=first+z)
    for r in c.table("setup_exposure_process_ns"):
        c.verify(**pre[r["tag"], r["arm"]])
    for r in c.table("setup_exposure_pair_ns"):
        t, a, b = r["tag"], r["base"], r["candidate"]
        x, y = pre[t, a], pre[t, b]
        dif = {k: x[k]-y[k] for k in x}
        end = max((j for j, (p, q) in enumerate(zip(points[t,a]["cum"], points[t,b]["cum"]), 1)
                   if p-q+dif["setup"] <= 0), default=0)
        c.verify(**dif, flip=int(dif["with_setup"] * dif["total"] < 0), setup_held_from=end+1)
    for r in c.table("setup_exposure_summary"):
        g, a, b, k = r["group"], r["base"], r["candidate"], r["coverage"]
        d = [(pre[t,a][k] - pre[t,b][k])/1e6 for t in usage[g]]
        lo, hi = limits(d)
        c.verify(rows=len(d), wins=sum(x > 0 for x in d), ties=d.count(0), median_ms=median(d),
                 mean_ms=mean(d), lo_ms=lo, hi_ms=hi, worst_ms=min(d), best_ms=max(d))
    for r in c.table("span_workers_ns"):
        key = r["tag"], r["arm"]
        total = sum(points[key]["wall"])
        c.verify(total=total, span=total+gaps[key], gaps=gaps[key])
    for r in c.table("span_contrasts_ns"):
        t, a, b = r["tag"], r["base"], r["candidate"]
        total = pre[t,a]["total"] - pre[t,b]["total"]
        gap = gaps[t,a] - gaps[t,b]
        c.verify(total=total, span=total+gap, gaps=gap, flipped=int(total*(total+gap) < 0))
    for r in c.table("repeat_cost_workers_ns"):
        obs = points[r["tag"], r["arm"]]
        s = obs["bind"][1:]
        high = [i for i, x in enumerate(s, 2) if x > 10**6]
        runs = [len(list(seq)) for k, seq in itertools.groupby(s, key=lambda x: x > 10**6) if k]
        c.verify(**{k: sum(obs[k]) for k in ("device", "bind", "prepare", "image", "extra", "outside", "wall")},
                 hot_median_x2=2*median(obs["device"][SKIP:]), bind1=obs["bind"][0], repeat_bind=sum(s),
                 median_repeat_x2=2*median(s), max_repeat=max(s), gt500us=sum(x>500000 for x in s),
                 gt1ms=len(high), gt2ms=sum(x>2000000 for x in s), consecutive_gt1ms=max(runs, default=0),
                 first_gt1ms=min(high, default=""), last_gt1ms=max(high, default=""),
                 repeat_gt1ms_sum=sum(x for x in s if x > 10**6), repeat_le1ms_sum=sum(x for x in s if x <= 10**6))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("raw", type=Path)
    parser.add_argument("tables", type=Path)
    parser.add_argument("--all-guards", action="store_true")
    args = parser.parse_args()
    raw = args.raw.resolve()
    usage, q, plans, receipt = inventory(raw)
    fixture, worst = {}, defaultdict(float)
    points, gaps = parse_all(raw, usage, receipt, fixture, worst)
    if args.all_guards:
        guards(raw, q, {a for t, a in points}, receipt, fixture, worst)
    compare = Comparison(args.tables.resolve())
    values = compare_tables(compare, usage, plans, points)
    extended(compare, usage, values, points, gaps, raw)
    d = plans["crossd"]
    t, order = d["actual"][0]
    partial, dgaps = parse_all(raw, {"crossd": {t: (d["n"], d["shape"], order)}},
                               {build_of(a): receipt[build_of(a)] for a in order},
                               fixture, worst, partial=True)
    for r in compare.table("partial_d_calls_ns"):
        col = partial[r["tag"], r["arm"]]
        compare.verify(**{k: v[int(r["i"])-1] for k, v in col.items()})
    for r in compare.table("partial_d_process_us"):
        key = r["tag"], r["arm"]
        values_d = center(partial[key])
        compare.verify(**values_d, scope="descriptive_only", span_us=values_d["total"]+dgaps[key]/1000)
    assert compare.rows["partial_d_calls_ns"] == 520 and compare.rows["partial_d_process_us"] == 8
    compare.final()


if __name__ == "__main__":
    main()
