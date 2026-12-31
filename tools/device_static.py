"""Static AICPU allocation-site inventory. Only direct edges are classifiable."""
import collections
from pathlib import Path
import re
import subprocess
from evidence import ROOT, csvout, insist, sha


def audit(output):
    image = ROOT / "simpler/build/lib/a2a3/onboard/host_build_graph/libaicpu_kernel.so"
    disassembly = subprocess.check_output(["objdump","-d","-C","--no-show-raw-insn",image], text=True)
    fingerprints = sha(image)
    direct = collections.defaultdict(set)
    indirect = collections.Counter()
    sites = []
    label = re.compile(r"^([a-f0-9]+) <(.*)>:$")
    edge = re.compile(r"^\s*([a-f0-9]+):\s+(?:bl|b)\s+[0-9a-f]+ <(.*)>")
    allocation = re.compile(r"^(?:operator new|malloc|calloc|realloc|memalign|aligned_alloc|posix_memalign|mmap)")
    function = ""
    for line in disassembly.splitlines():
        where = label.match(line)
        if where:
            function = where.group(2)
        elif re.search(r"\b(?:blr|br)\s+x[0-9]+",line):
            indirect[function] += 1
        else:
            call = edge.match(line)
            if not call:
                continue
            pc, target = call.groups()
            if "+0x" in target:
                continue
            target = target.removesuffix("@plt")
            direct[function].add(target)
            if allocation.match(target):
                sites.append((function,pc,target))
    entry = {k for k in direct if "prg::Executor::" in k or k.startswith(
        ("graph_execution_localize(", "graph_execution_materialize_slice("))}
    insist(entry and sites, "need unstripped AICPU symbols")
    def reachable_from(omit_assertion):
        visited = set(entry)
        queue = list(entry)
        while queue:
            fn = queue.pop()
            for callee in direct.get(fn,()):
                if omit_assertion and callee.startswith(("AssertionError::","get_stacktrace","addr_to_line")):
                    continue
                if callee not in visited:
                    visited.add(callee)
                    queue.append(callee)
        return visited
    reachable = reachable_from(False)
    regular = reachable_from(True)
    evidence = []
    for func, pc, api in sites:
        if func.startswith("SchedulerContext::on_graph_attached"):
            owner = "legacy branch after release_.active() early return"
        elif func.startswith("set_dump_args"):
            owner = "argument capture"
        elif func.startswith("DeviceArena::"):
            owner = "default host arena callback"
        elif func.startswith(("AssertionError::","addr_to_line","get_stacktrace")):
            owner = "assertion diagnostics"
        else:
            owner = "library function, inspect callers"
        evidence.append(dict(sha256=fingerprints, address=pc, origin=func, target=api, context=owner,
                             prg_entry=func in entry, direct_path=func in reachable, without_assertion=func in regular))
    csvout(output / "device-allocation-sites.csv", evidence)
    csvout(output / "device-indirect.csv", [
        dict(origin=k, indirect=v, direct_path=k in reachable, without_assertion=k in regular) for k,v in sorted(indirect.items())])
    print(len(entry),"entry functions",len(sites),"sites",sum(r["direct_path"] for r in evidence),
          "reachable by a direct path including errors")
    insist(not any(r["prg_entry"] or r["without_assertion"] for r in evidence),
           "possible allocator call outside assertion diagnostics")


if __name__ == "__main__":
    audit(ROOT/"audit")
