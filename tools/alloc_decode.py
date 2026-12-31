"""Resolve malloc callers from tests/alloc_watch.cpp on the machine that built the image."""

import argparse
import collections
import re
import struct
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
D = ROOT / "simpler"
H = D / "build/lib/a2a3/onboard/host_build_graph/libhost_runtime.so"


def orchestration(name, directory):
    key = (ROOT.parent / f"logs/{name}.artifact").read_text().strip()
    data = (D / f"build/cache/kernels/{key}/callable.bin").read_bytes()
    for match in re.finditer(b"\x7fELF\x02\x01", data):
        offset = match.start()
        if struct.unpack_from("<H", data, offset + 16)[0] != 3:
            continue
        table, = struct.unpack_from("<Q", data, offset + 40)
        width, count = struct.unpack_from("<HH", data, offset + 58)
        end = offset + table + width * count
        assert width == 64 and end <= len(data)
        out = directory / "entry.so"
        out.write_bytes(data[offset:end])
        return out
    raise AssertionError(name)


def symbolize(image, pcs):
    if not pcs:
        return {}
    args = ["addr2line", "-f", "-C", "-e", str(image), *pcs]
    output = subprocess.check_output(args, text=True).splitlines()
    return {k: (f, Path(file.split(" ")[0]).name) for k, f, file in zip(pcs, output[::2], output[1::2])}


def decode(path, manifest, detail):
    counters = []
    pcs = collections.defaultdict(set)
    records = []
    ledger = path/"heap.log" if (path/"heap.log").exists() else path/"stderr.log"
    for ln in ledger.read_text().splitlines():
        if ln.startswith("HEAP "):
            _, index, count, total, *trace = ln.split()
            frames = []
            for pc in trace:
                mod, addr = pc.rsplit("@", 1)
                if mod.startswith(("alloc_watch", "libstdc++", "libgcc_s", "libc.so")):
                    continue
                if mod.startswith("orch_so_"):
                    mod = "orch"
                if mod == "libhost_runtime.so":
                    mod = "host"
                if mod in ("host", "orch"):
                    pcs[mod].add(addr)
                frames.append((mod, addr))
            records.append((int(count), int(total), tuple(frames)))
        if ln.startswith("HEAP_TOTAL "):
            _, index, size, lost = ln.split()
            assert int(lost) == 0 and int(size) == sum(x[0] for x in records)
            counters.append((int(index), records))
            records = []
    assert counters and not records
    with tempfile.TemporaryDirectory(dir=ROOT.parent / "tmp") as directory:
        symbols = {"host": symbolize(H, sorted(pcs["host"])),
                   "orch": symbolize(orchestration(manifest, Path(directory)), sorted(pcs["orch"]))}
    for i, (index, records) in enumerate(counters):
        totals = collections.Counter()
        counts = collections.Counter()
        amounts = collections.Counter()
        for count, size, trace in records:
            module = trace[0][0] if trace else "unknown"
            totals[module] += count
            if module not in symbols:
                continue
            info = []
            for mod, addr in trace:
                if mod not in symbols:
                    break
                func, pos = symbols[mod][addr]
                if detail:
                    info.append((pos, func))
                elif pos.startswith(("stl_", "bits/", "shared_ptr", "basic_string", "new_allocator", "hashtable",
                                    "vector.", "alloc_traits", "char_traits", "unique_ptr", "unordered_map",
                                    "functional", "move.", "pair.", "optional", "memory_resource")):
                    continue
                elif pos.startswith("??"):
                    info.append(("@" + addr, func[:48]))
                else:
                    info.append((pos, func.split("(")[0][:60]))
            if not detail:
                info = info[:2] or [(trace[0][1], "stdlib")]
            counts[tuple(info)] += count
            amounts[tuple(info)] += size
        print("RUN", i, index, "HBG", totals["host"] + totals["orch"], dict(totals))
        for info, count in counts.most_common():
            print(count, amounts[info], *[item[0] + " " + item[1] for item in info], sep=" | ")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("path", type=Path)
    parser.add_argument("manifest")
    parser.add_argument("--detail", action="store_true")
    arguments = parser.parse_args()
    decode(arguments.path, arguments.manifest, arguments.detail)
