"""Gate 3 独立复核。运行 python -B review/g3audit/check.py RAW。

只读冻结材料和原始目录，所有统计从进程日志重算。原始目录须已解开外层归档。
Python 3.10+ 与 NumPy。拒绝优化模式。--emit 可在指定目录生成可比对的明细。
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import itertools
import json
import math
from collections import Counter, defaultdict
from functools import lru_cache
from pathlib import Path
import re
from statistics import median
import tarfile
import zlib

import numpy as np


ROOT = Path(__file__).resolve().parents[2]
CODE = ROOT / "code"
NAMES = ("out", "k_cache", "v_cache")
LENGTH = dict(zip(NAMES, (81920, 655360, 655360)))
BATCHES = ("final", "direct", "upstream", "separate", "crosss", "transfers")
MAIN = ("F4", "F6", "ZFD34")
SKIP = 5
GOOD = "completed (exit=0)"
DEF = {"m": (1234, 3500), "s": (2027, 2049), "d": (7301, 2113),
       "w": (9413, 2057), "e": (13017, 3167)}
DUR = ("device", "host", "bind", "first", "hot_bind", "sum", "device_first",
       "fixture", "load", "upload")
if not __debug__:
    raise RuntimeError("复核需要打开断言")


def sha(b):
    return hashlib.sha256(b).hexdigest()


def read(path):
    return path.read_text(encoding="utf-8")


def load(path):
    return json.loads(path.read_bytes())


def build_of(arm):
    return "D2" if arm.startswith("D") else arm[:-1]


def safe_path(root, name):
    p = root / name
    assert not Path(name).is_absolute() and p.resolve().is_relative_to(root.resolve())
    return p


def sparse(folder):
    return {p.relative_to(folder).as_posix(): sha(p.read_bytes())
            for p in folder.rglob("*") if p.is_file()}


def archive(path):
    with tarfile.open(path, "r:xz") as tf:
        return {e.name: sha(tf.extractfile(e).read()) for e in tf if e.isfile()}


def manifest(hashes):
    return "".join(f"{digest}  {name}\n" for name, digest in sorted(hashes.items())).encode()


def sources(builds):
    """根据文件原文重算指纹，不调用仓库中的还原或构建函数。"""
    base = archive(CODE / "versions/base.tar.xz")
    data = {"O": base | sparse(CODE / "native/official"),
            "R": archive(CODE / "native/R.tar.xz")}
    for name in ("O", "R"):
        with (CODE / "native" / f"{name}.csv").open(encoding="utf8") as fp:
            entries = {r["path"]: r["sha256"] for r in csv.DictReader(fp)}
        assert all(data[name][k] == v for k, v in entries.items())
        data[name] = entries
    for name in "VFC":
        base = base | sparse(CODE / "versions" / name)
        data[name] = base
    data["D2"] = data["C"] | sparse(CODE / "variants/D2")
    for name in builds:
        if not name.startswith("Z"):
            continue
        d = load(CODE / "v3/arms" / f"{name}.json")
        assert d["label"] == name and d["flags"]["DIAG"] == 0
        version = dict(data["F"])
        header = "#pragma once\n" + "".join(f"#define V3_{k} {v}\n"
                                              for k, v in sorted(d["flags"].items()))
        version["src/common/host_build_graph/v3_config.h"] = sha(header.encode())
        for k, meta in d["overlays"].items():
            file = safe_path(CODE / "v3/revisions", meta["revision"] + "/" + k)
            version[k] = sha(file.read_bytes())
            assert version[k] == meta["sha256"], (name, k)
        assert d["source_hash"] == sha(manifest(version))
        data[name] = version
    return data


def jobs(raw):
    entries = load(ROOT / "logs/queue.json")
    q = {e["tag"]: e for e in entries}
    assert len(q) == len(entries)
    dev = [e for e in entries if e["dev"]]
    for e in dev:
        assert "--device auto " in e["lex"] and "--max-time " in e["lex"] and e["done"]
    failed = {e["tag"] for e in dev if e["status"] != GOOD}
    assert failed == {"bridge0", "i1wr0", "mgBp3", "directr0"}
    missing = {e["tag"] for e in dev if not (raw / e["tag"]).is_dir()}
    assert missing <= failed
    print("队列设备作业、失败、非设备失败", len(dev), len(failed),
          sum(e["status"] != GOOD and not e["dev"] for e in entries))
    designs, pins, specs = {}, {}, {}
    for name in ("pinFormal", "pinValidation"):
        source = CODE / "v3/plans" / (name + ".json")
        evidence = load(raw / name / "binding.json")
        assert q[name]["status"] == GOOD and not q[name]["dev"]
        assert evidence["plan"] == sha(source.read_bytes()) and evidence["tag"] == name
        plan = load(source)
        assert plan["binary"] and plan["job"] == name
        for build, pin in evidence["binaries"].items():
            assert pins.setdefault(build, pin) == pin
            if build.startswith("Z"):
                assert plan["source"][build] == pin["manifest"]
        for d in plan["designs"]:
            designs[d["id"]] = d
            specs[d["id"]] = name
    used = {e["tag"] for e in dev if "confirmed.sh " in e["lex"]}
    retry = load(ROOT / "review/iterations/direct_restart.json")
    assert retry["issued"] < q["directr0b"]["submitted"]
    assert q["directr0"]["finished_check"] < retry["issued"]
    assert q["directr0"]["lex"].replace("directr0 ", "directr0b ") == q["directr0b"]["lex"]
    assert "No space left" in q["directr0"]["tail"]
    assert retry["order"] == designs["direct"]["rows"][0]["order"]
    excluded = ROOT / "evidence/excluded/directr0"
    if (excluded / "run.log").is_file():
        logs = read(excluded / "run.log")
        assert re.findall(r"^PASS (\S+) ", logs, re.M) == retry["order"][:4]
        assert "FINISHED directr0" not in logs
    expected = {"directr0"}
    for group in BATCHES + ("crossd",):
        d = designs[group]
        arms, rows = d["arms"], d["rows"]
        n = len(arms)
        assert d["balance"] == "williams" and n == len(rows)
        positions = Counter((i, a) for r in rows for i, a in enumerate(r["order"]))
        adjacent = Counter(pair for r in rows for pair in itertools.pairwise(r["order"]))
        assert positions == Counter(itertools.product(range(n), arms))
        assert adjacent == Counter(itertools.permutations(arms, 2))
        accepted = []
        for row in rows:
            tag = row["tag"] + ("b" if row["tag"] == "directr0" else "")
            if tag not in q:
                assert group == "crossd" and tag != "crossdr0"
                continue
            e = q[tag]
            assert e["dev"] and e["status"] == GOOD
            assert q[specs[group]]["finished_check"] <= e["submitted"]
            cmd = e["lex"].split("confirmed.sh ")[1].split()
            assert cmd[:-1] == [tag, "V3", "verify", str(d["n"]), d["shape"], *row["order"]]
            assert cmd[-1].strip("'") == "$TASK_DEVICE"
            expected.add(tag)
            accepted.append((tag, row["order"]))
        d["actual"] = accepted
        assert len(accepted) == (1 if group == "crossd" else n)
    assert used == expected
    return q, designs, pins


def check_builds(raw, q, pins, builds):
    src = sources(builds)
    receipts, env = {}, set()
    # 三种构建入口中的编译、预生成段，须逐字相同。
    recipes = [read(CODE / sub / "build.sh").split("source .venv/bin/activate\n")[1]
               for sub in ("bench", "native", "v3")]
    assert len(set(recipes)) == 1
    for b in sorted(builds):
        name = {"F": "v3buildF", "C": "v3buildC", "D2": "v3buildD"}.get(b, "build" + b)
        assert q[name]["status"] == GOOD and not q[name]["dev"]
        build = raw / name
        pin = pins[b]
        m = manifest(src[b])
        assert sha(m) == pin["manifest"] and m == (build / "sources.sha256").read_bytes(), b
        if b.startswith("Z"):
            assert load(build / "config.json") == load(CODE / "v3/arms" / (b + ".json"))
        data = (build / f"{b}.sha").read_bytes()
        key = read(build / f"{b}.artifact").strip()
        assert sha(data) == pin["receipt"] and pin["key"] == key
        log = read(build / "build.log")
        assert len(data.splitlines()) == 3 and f"{key}/callable.bin" in data.decode()
        assert all(line in log for line in data.decode().splitlines())
        assert f"BUILT {b}" in log
        env.add(tuple(re.findall(r"^(?:Python |c\+\+ |cmake |numpy |torch |platform |ptoas |"
                                 r"scikit-build-core |cloudpickle |nanobind |PyYAML |pip ).+$", log, re.M)))
        receipts[b] = data, key
    assert len(env) == 1
    assert all(src[b]["pto_isa.pin"] == src["F"]["pto_isa.pin"] for b in builds if b != "R")
    print("构建与运行版本、共同环境行、ISA 固定版本", len(receipts), len(next(iter(env))),
          len({src[b]["pto_isa.pin"] for b in builds}))
    return receipts


def images(raw, receipts):
    """以原始字节读取 callable 头字段和各子核，独立于索引重建实际装载指纹。"""
    import struct
    known = {}
    for d in (raw / "snapIMG", *raw.glob("img*")):
        f = d / "image_index.json"
        if f.is_file():
            for b, obj in load(f).items():
                if b in receipts:
                    assert b not in known
                    known[b] = d / f"{b}.bin", obj
    assert known.keys() == receipts.keys()
    loaded = {}
    flags = known["F"][1]["options"]
    assert len(flags) == 85
    for b, (p, data) in known.items():
        digest, key = receipts[b]
        bytecode = p.read_bytes()
        assert data["build"] == b and data["key"] == key
        expected = digest.decode().splitlines()[-1].split()[0]
        m = data["meta"]
        assert sha(bytecode) == expected == m["digest"]
        assert len(bytecode) == m["total"]
        def u32(off):
            return struct.unpack_from("<I", bytecode, off)[0]
        # 两版头均为 17,568 字节，子核描述区 192 字节，代码长取描述区内字段。
        assert (u32(1024), u32(17484), u32(17556)) == (20, 37, m["version"])
        assert u32(1028) == m["orch"]
        assert sha(bytecode[17568:17568+u32(1028)]) == m["program"]
        end = 17568 + u32(1028)
        ids = []
        for j in range(37):
            assert u32(1100+4*j) == j
            start = 17568 + u32(9292+4*j)
            assert start >= end
            n = u32(start+132)
            pos = start+192
            end = pos+n
            assert n > 0 and end <= len(bytecode)
            code = bytecode[pos:end]
            item = m["kernels"][j]
            assert (item["id"], item["n"], item["offset"], item["binary"]) == (j, n, pos, sha(code))
            h = 14695981039346656037
            for x in code:
                h = ((h ^ x)*1099511628211) & ((1 << 64)-1)
            ids.append((str(j), str(n), hex(h)))
        loaded[b] = tuple(ids)
        options = data["options"]
        if b != "R":
            assert options == flags and data["pin"] == known["F"][1]["pin"]
        else:
            assert len(options) == 84 and len(set(flags) - set(options)) == 1
            assert next(iter(set(flags) - set(options))).endswith("kernel_persistent_args.cpp")
            def neutral(row):
                return (row["tool"], tuple(x for x in row["opts"]
                        if not x.startswith(("-DSIMPLER_PTO_ISA_BUILD_COMMIT=", "-DPTO_COMM_WORKSPACE_"))))
            assert all(neutral(row) == neutral(flags[k]) for k, row in options.items())
            assert sum(row != flags[k] for k, row in options.items()) == 53
    for entry in (raw / ("ong" + shape) for shape in "msdw"):
        for i, a in enumerate(("O4", "R4", "R5"), 1):
            f = entry / f"{i}_{a}" / "events.log"
            assert re.findall(r"Config: threads=(\d+), cores=72,", read(f)) == [a[-1]]
    print("已核对原始 callable、子核数", len(loaded), len(loaded)*37)
    return loaded


def verify_code(stderr, expected):
    code = tuple(re.findall(r" func_id=(\d+) .*? code_bytes=(\d+) code_fnv1a64=(\w+)", stderr))
    assert code == expected
    return code


def source_list(names):
    return "".join(f"{sha((CODE / 'bench' / k).read_bytes())}  {k}\n" for k in names).encode()


def reference(shape, i):
    return ("q0e" if shape == "e" else "v3g" + shape) + "/1_C4/round_" + str(
        2 if shape == "e" and i == 2 else 1)


def inspect(raw, folder, arm, shape, n, mode, receipt, fixture, worst, card=None):
    """核对每个进程的输入、程序版本、校验以及已回传的计时文件。"""
    b = build_of(arm)
    stamps, key = receipt[b]
    assert (folder / f"{b}.sha").read_bytes() == stamps
    assert read(folder / f"{b}.artifact").strip() == key
    comparator = source_list(("guard.py", "all_layers.py", "layered.py", "paired.py"))
    assert read(folder / "comparator.txt").strip() == sha(comparator)
    seed, seq = DEF[shape]
    digest = read(folder / f"fixture_{seed}_{seq}.pt.sha256").split()[0]
    assert fixture.setdefault(shape, digest) == digest
    stdout = (folder / "stdout.log").read_bytes()
    stderr = (folder / "stderr.log").read_bytes()
    assert stdout + stderr == (folder / "full.log").read_bytes()
    text = stdout.decode()
    case = text.splitlines()[0].split()
    assert case == ["CASE", b, arm, mode, card or case[4], str(n), str(seed), str(seq), "probe", "False"]
    assert text.count(f"verified prebuilt callable {key[:10]}\n") == 1
    assert text.count("[qwen] PASSED") == 1
    assert text.count("one fixture upload") == 1
    select = "default 0" if arm in ("O4", "R5") else "explicit " + arm[-1]
    assert f"SELECTOR {select}\n" in text
    assert re.findall(r"^\[qwen\] round (\d+/\d+)$", text, re.M) == [
        f"{i}/{n}" for i in range(1, n + 1)]
    assert not re.search(r"Traceback|Golden mismatch|QUEUE_OVERFLOW|HBM |enable-chip-swimlane", text)
    checks = {}
    indexes = list(range(1, n + 1)) if mode == "guard" else [n]
    assert re.findall(r"^C_REF logs/(.+)$", text, re.M) == [reference(shape, i) for i in indexes]
    assert re.findall(r"^PRESERVE (.+)$", text, re.M) == [
        f"{i} {k} 3606446080 bits_equal=1" for i in indexes for k in NAMES[1:]]
    for line in text.splitlines():
        if not line.startswith(("CHECK ", "DIRECT ")):
            continue
        kind, num, name, size, *rest = line.split()
        assert int(size) == LENGTH[name] and rest[-1] == "PASS"
        key = kind, int(num), name
        assert key not in checks
        peak, avg = map(float, rest[-3:-1])
        matches = int(rest[0]) if kind == "DIRECT" else None
        assert np.isfinite(peak) and 0 <= avg <= peak
        checks[key] = peak, avg, matches
        worst[mode, kind, name] = max(worst[mode, kind, name], peak)
    assert set(checks) == set(itertools.product(("CHECK", "DIRECT"), indexes, NAMES))
    if mode == "guard":
        assert text.count("OUT=poison KVtouched=poison") == n
        if shape == "e":
            assert "DIRECTED changed-in-place" in text
            assert "DIRECTED relocated input-output prior-preserved" in text
    return checks, stderr.decode(), text


@lru_cache(24)
def unpack(raw, p):
    """无损恢复 BF16。校验还原后原始字节，不拿压缩记录自带的哈希替代复算。"""
    if p.exists():
        return p.read_bytes()
    buf = p.with_suffix(p.suffix + ".z").read_bytes()
    wanted, key, blob = buf.split(b"\0", 2)
    gold = np.frombuffer(safe_path(raw, key.decode()).read_bytes(), dtype="<u2")
    delta = np.frombuffer(zlib.decompress(blob), dtype="u1")
    mid = len(gold)
    assert len(delta) == 2 * mid
    diff = delta[:mid].astype("<u2") + (delta[mid:].astype("<u2") << 8)
    out = (gold + diff).astype("<u2").tobytes()
    assert sha(out) == wanted.decode()
    return out


def to_float(buf):
    return (np.frombuffer(buf, dtype="<u2").astype("<u4") << 16).view("<f4")


def guards(raw, q, arms, receipt, fixture, worst):
    seen, teacher, maxima = set(), {}, defaultdict(float)
    elements = 0
    for e in q.values():
        if not e["dev"] or " V3 guard " not in e["lex"] or e["status"] != GOOD:
            continue
        count, key, *order = e["lex"].split(" V3 guard ")[1].split()[:-1]
        tag, n = e["tag"], int(count)
        for pos, a in enumerate(order, 1):
            if a not in arms:
                continue
            assert n == (3 if key == "e" else 2)
            assert e["finished_check"] <= q["finalr0"]["submitted"]
            assert f"FINISHED {tag}" in read(raw / tag / "run.log")
            folder = raw / tag / f"{pos}_{a}"
            checks, _, _ = inspect(raw, folder, a, key, n, "guard", receipt, fixture, worst)
            rows = read(folder / "accepted.sha256").splitlines()
            assert len(rows) == (20 if n == 3 else 14)
            contents = {}
            for line in rows:
                h, path = line.split("  ", 1)
                assert path not in contents
                data = unpack(raw, safe_path(folder, path))
                assert sha(data) == h, (a, key, path)
                contents[path] = data
            for i in range(1, n + 1):
                j = 2 if key == "e" and i == 2 else 1
                for name in NAMES:
                    x = contents[f"round_{i}/{name}.i16"]
                    y = contents[f"round_{j}/{name}.torch.i16"]
                    assert teacher.setdefault((key, j, name), sha(y)) == sha(y)
                    z = unpack(raw, raw / reference(key, i) / (name + ".i16"))
                    assert len(x) == len(y) == len(z) == LENGTH[name] * 2
                    elements += LENGTH[name]
                    actual = to_float(x)
                    for which, raw_target in [("CHECK", y), ("DIRECT", z)]:
                        peak, avg, equal = checks[which, i, name]
                        target = to_float(raw_target)
                        assert np.isfinite(actual).all() and np.isfinite(target).all()
                        error = np.abs(actual - target)
                        rel = (error / (.1 + .05 * np.abs(target))).max()
                        maxima[which] = max(maxima[which], float(rel))
                        assert rel <= 1 and error.max() == peak
                        assert abs(error.mean(dtype=np.float64) - avg) < 2e-8
                        if equal is not None:
                            assert np.count_nonzero(np.frombuffer(x, "<u2") ==
                                                    np.frombuffer(z, "<u2")) == equal
            assert (a, key) not in seen
            seen.add((a, key))
    assert seen == set(itertools.product(arms, DEF))
    print("资格进程、逐元素核验量（每种参照）、最大容差比例", len(seen), elements, dict(maxima))


SPAN = re.compile(r" inv=(\d+) hid=0 depth=(\d) name=chip\.run"
                  r"(\.runner_run\.device_wall|\.bind|\.runner_run|) ts=(\d+) dur=(\d+) (.*)")
DEV = re.compile(r"clk=dev dev_id=(\d+) dev_start_cycle=(\d+) dev_end_cycle=(\d+) dev_cnt_hz=(\d+)")


def spans(text, n, card, errors):
    # inv 为进程内调用序号。先从原始计数器核对时差，再以日志给出的 ns 做正式配对。
    record = defaultdict(list)
    last = -1
    for inv, depth, k, ts, dur, tail in SPAN.findall(text):
        t, d = int(ts), int(dur)
        rec = record[k]
        assert int(inv) == len(rec) + 1 and d > 0
        if k.endswith("device_wall"):
            dev, start, end, hz = DEV.fullmatch(tail).groups()
            assert depth == "2" and dev == card and t == 0 and int(hz) == 50_000_000
            assert last < int(start) < int(end)
            last = int(end)
            diff = d - (int(end) - int(start)) * 20
            errors[diff] += 1
            assert diff in (-1, 0)
        elif k == "":
            assert depth == "0" and f"generation={inv} run_epoch={inv}" in tail
            assert not rec or rec[-1][0] + rec[-1][1] <= t
        else:
            assert depth == "1"
        rec.append((t, d))
    keys = (".runner_run.device_wall", "", ".bind", ".runner_run")
    assert set(record) == set(keys) and all(len(record[k]) == n for k in keys)
    for (_, dv), (s, h), (u, b), (v, r) in zip(*(record[k] for k in keys)):
        assert s <= u <= u + b <= v <= v + r <= s + h and dv <= r
    return tuple([d for t, d in record[k]] for k in keys[:3])


def collect(raw, designs, receipt, fixture, worst):
    expected_code = images(raw, receipt)
    tables = {}
    exe, kernels, devices = {}, {}, defaultdict(Counter)
    errors, separated = Counter(), Counter()
    expected_launcher = source_list(("paired_setup.py", "confirmed.sh"))
    for group in (*BATCHES, "crossd"):
        spec = designs[group]
        n, shape = spec["n"], spec["shape"]
        data = []
        for tag, order in spec["actual"]:
            d = raw / tag
            run = read(d / "run.log")
            seed, seq = DEF[shape]
            pre = f"RUN tag={tag} version=V3 mode=verify n={n} shape={shape} seed={seed} seq={seq} device="
            card, = re.findall("^" + pre + r"(\d+)$", run, re.M)
            assert re.findall(r"^START (\S+) ", run, re.M) == order
            assert re.findall(rf"^PASS (\S+) verify {n}$", run, re.M) == order
            assert run.rstrip().endswith("FINISHED " + tag)
            devices[group][card] += 1
            row = {}
            for i, a in enumerate(order, 1):
                f = d / f"{i}_{a}"
                assert (f / "launcher.sha256").read_bytes() == expected_launcher
                b = build_of(a)
                obj = read(f / "executor.sha256").split()[0]
                assert exe.setdefault(b, obj) == obj
                events = read(f / "events.log").splitlines()
                assert len(events) == 1 and "Init: complete " in events[0]
                asked, got = re.search(r"requested=(\d+) written=(\d+)", events[0]).groups()
                assert int(asked) == int(got) > 0
                _, stderr, text = inspect(raw, f, a, shape, n, "verify", receipt, fixture, worst, card)
                code = verify_code(stderr, expected_code[b])
                assert len(code) == 37 and len({t[0] for t in code}) == 37
                assert kernels.setdefault(b, code) == code
                assert stderr.count("host_dlopen_count=1") == 1
                assert not re.search(r"Traceback|Golden mismatch|QUEUE_OVERFLOW|[Ss]wimlane", stderr)
                dev, host, bind = spans(stderr, n, card, errors)
                prep, = re.findall(r"^SETUP (\d+) (\d+) (\d+)$", text, re.M)
                row[a] = dict(zip(DUR, [median(dev[SKIP:]), median(host[SKIP:]), bind[0],
                                        host[0], median(bind[SKIP:]), sum(host), dev[0], *map(int, prep)]))
                row[a]["prefix"] = list(itertools.accumulate(host))
                row[a]["device_prefix"] = list(itertools.accumulate(dev))
                row[a]["hot65"] = median(dev[SKIP:65])
                row[a]["host65"] = median(host[SKIP:65])
                row[a]["sum65"] = sum(host[:65])
                row[a]["position"] = i
                separated[group] += n
            data.append(row)
        tables[group] = data
    assert len(exe) == len(receipt)
    print("完整组、孤立行调用数", sum(separated[g] for g in BATCHES), separated["crossd"])
    print("日志 ns 与整数周期换算差", dict(errors))
    print("各组按设备计数（隐去标识）", {g: sorted(c.values()) for g, c in devices.items()})
    print("相对 F 的 37 段代码长度或哈希差异数",
          {b: sum(x != y for x, y in zip(kernels["F"], seq)) for b, seq in kernels.items()})
    return tables


@lru_cache(None)
def middle_weights(n):
    """对 n 个不同的行号精确重抽 n 次，按两个中间秩计数，重复数据值最后合并。"""
    assert n % 2 == 0
    k = n // 2
    weights = {}
    # 两秩不同时，恰有 k 个抽样落在左侧，左组最大为 i，右组最小为 j。
    def below(m):
        return sum(math.comb(n, l) * m**l * (n - m)**(n - l) for l in range(k, n+1))
    for i in range(n):
        same = below(i+1) - below(i)
        for j in range(i+1, n):
            count = math.comb(n, k) * ((i+1)**k - i**k) * ((n-j)**k - (n-j-1)**k)
            weights[i, j] = count
            same -= count
        weights[i, i] = same
    assert sum(weights.values()) == n**n and min(weights.values()) > 0
    return weights


def limits(diffs):
    x = sorted(diffs)
    n = len(x)
    if n == 1:
        return "", ""
    pairs = sorted(((x[i] + x[j]) / 2, count) for (i, j), count in middle_weights(n).items())
    def quantile(a):
        total = 0
        for sample, count in pairs:
            total += count
            if total * 40 >= a * n**n:
                return sample
        raise ValueError("抽样分布不完整")
    return quantile(1), quantile(39)


def signs(d):
    w = sum(x > 0 for x in d)
    l = sum(x < 0 for x in d)
    n = w + l
    p = min(1., 2 * sum(math.comb(n, i) for i in range(min(w, l) + 1)) / 2**n)
    return w, l, len(d)-n, (p if len(d) > 1 else "")


def check_stats():
    # 以全枚举方式单独核验有重复和负值时的精确次序统计量算法。
    a = (-7, -3, -3, 1, 8, 11)
    brute = sorted(median(t) for t in itertools.product(a, repeat=len(a)))
    assert limits(a) == tuple(brute[math.ceil(len(brute)*i/40)-1] for i in (1, 39))
    assert signs([1]*8)[3] == .0078125 and signs([1]*5 + [-1]*3)[3] == .7265625


def summarize(tables):
    """生成明细。时间原始单位为 ns，百分比逐行计算后求中位。"""
    output = defaultdict(list)
    primary = {}
    for group, records in tables.items():
        arms = list(records[0])
        n = len(next(iter(records[0].values()))["prefix"])
        for index, row in enumerate(records):
            for a, obs in row.items():
                output["partial_process" if group == "crossd" else "process"].append(dict(group=group, row=index, arm=a, **{
                    k: v for k, v in obs.items() if not k.endswith("prefix")}))
                for j, (host, dev) in enumerate(zip(obs["prefix"], obs["device_prefix"]), 1):
                    output["partial_curve" if group == "crossd" else "curve"].append(dict(group=group, row=index, arm=a, k=j,
                                                host_ns=host, device_ns=dev))
        if group == "crossd":
            continue  # 唯一残行仅保留进程实测和原始累计，不计算组内配对、胜次或推断。
        for a in arms:
            output["arms"].append(dict(group=group, arm=a, rows=len(records),
                                       **{k: median(r[a][k] for r in records) for k in DUR}))
        for base, test in itertools.permutations(arms, 2):
            pair = dict(group=group, base=base, test=test)
            for k in (*DUR, "hot65", "host65", "sum65"):
                x = [r[base][k] - r[test][k] for r in records]
                pct = [100*d/r[base][k] for d, r in zip(x, records)]
                win, loss, tie, pv = signs(x)
                lo, hi = limits(x)
                out = dict(**pair, metric=k, md=median(x), pct=median(pct),
                           lo=lo, hi=hi, worst=min(x), best=max(x), win=win, loss=loss, tie=tie,
                           p=pv, holm="", by_row=" ".join(map(str, x)))
                output["pairs"].append(out)
                if (group, test, k) == ("final", "ZFD36", "device") and base in MAIN:
                    primary[base] = out
            deltas = [[x-y for x, y in zip(r[base]["prefix"], r[test]["prefix"])] for r in records]
            for i, d in enumerate(deltas):
                last = max((j for j, v in enumerate(d, 1) if v <= 0), default=0)
                output["break_even"].append(dict(**pair, row=i, last_nonwin=last,
                    first_win=next((j for j, v in enumerate(d, 1) if v > 0), n+1),
                    sustained=last+1, count=sum(v > 0 for v in d), endpoint_ns=d[-1]))
            for j, col in enumerate(zip(*deltas), 1):
                w, l, t, _ = signs(col)
                low, high = limits(col)
                output["prefix"].append(dict(**pair, k=j, win=w, loss=l, tie=t, md=median(col),
                                             lo=low, hi=high, worst=min(col), best=max(col)))
        if "F6" in arms and "ZFD34" in arms:
            for metric in DUR:
                for i, r in enumerate(records):
                    f = r["F4"][metric] - r["F6"][metric]
                    v = r["ZFD34"][metric] - r["ZFD36"][metric]
                    b = r["F4"][metric] - r["ZFD34"][metric]
                    assert b + v == r["F4"][metric] - r["ZFD36"][metric]
                    assert b + v - f == r["F6"][metric] - r["ZFD36"][metric]
                    output["width"].append(dict(group=group, row=i, metric=metric,
                                               f=f, v=v, interaction=v-f, base=b))
    assert set(primary) == set(MAIN)
    prev = 0
    for j, obj in enumerate(sorted(primary.values(), key=lambda x: x["p"])):
        prev = min(1., max(prev, (3-j) * obj["p"]))
        obj["holm"] = prev
    return output


def report(rows, emit):
    print("完整组数、分配数、进程数、逐次累计点数", len(BATCHES),
          sum(r["rows"] for r in rows["arms"] if r["group"] in BATCHES and r["arm"] == "F4"),
          sum(r["group"] in BATCHES for r in rows["process"]),
          sum(r["group"] in BATCHES for r in rows["curve"]))
    print("组 基线 对 ZFD36 的设备节省（微秒） 百分比 胜 负 精确整行区间（微秒） Holm")
    for d in rows["pairs"]:
        if d["metric"] != "device" or d["test"] != "ZFD36" or d["base"] not in (*MAIN, "ZKO4", "O4"):
            continue
        print(d["group"], d["base"], f"{d['md']/1000:.4f}", f"{d['pct']:.6f}",
              d["win"], d["loss"], (d["lo"]/1000, d["hi"]/1000) if d["lo"] != "" else "单行", d["holm"])
    for a in MAIN:
        logs = [r for r in rows["break_even"] if r["group"] == "final"
                and r["base"] == a and r["test"] == "ZFD36"]
        print("主组对", a, "开始持续领先的位置（106 为未持续）", [r["sustained"] for r in logs])
    if emit:
        emit.mkdir(parents=True, exist_ok=True)
        for name, data in rows.items():
            with (emit / (name + ".csv")).open("w", newline="", encoding="utf-8") as fp:
                writer = csv.DictWriter(fp, fieldnames=list(data[0]), lineterminator="\n")
                writer.writeheader()
                writer.writerows(data)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("raw", type=Path)
    parser.add_argument("--emit", type=Path, help="生成独立复核明细的目录")
    args = parser.parse_args()
    raw = args.raw.resolve()
    check_stats()
    q, designs, pins = jobs(raw)
    arms = set().union(*(set(designs[g]["arms"]) for g in BATCHES))
    receipts = check_builds(raw, q, pins, {build_of(a) for a in arms})
    fixture, worst = {}, defaultdict(float)
    guards(raw, q, arms, receipts, fixture, worst)
    results = collect(raw, designs, receipts, fixture, worst)
    print("各项绝对误差上限", dict(worst))
    report(summarize(results), args.emit)


if __name__ == "__main__":
    main()
