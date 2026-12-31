"""Compare the exact compiled CoreCallable payloads, including their signatures."""
import ctypes
import hashlib
import os
from pathlib import Path
from simpler.task_interface import ChipCallable
from evidence import ROOT, LAB, csvout, insist


def kernel_hashes(label, manifest):
    tree = ROOT / "simpler" if label == "U" else LAB / "work" / label
    os.chdir(tree)
    key = (LAB / "logs" / (manifest + ".artifact")).read_text().strip()
    raw = (tree / "build/cache/kernels" / key / "callable.bin").read_bytes()
    check = manifest + (".qwen" if label == manifest else "")
    expected = (LAB / "logs" / (check + ".sha256")).read_text().split()[0]
    insist(hashlib.sha256(raw).hexdigest() == expected, label, manifest, "changed callable")
    chip = ChipCallable.from_bytes(raw)
    for index in range(chip.child_count):
        kernel = chip.child(index)
        raw = ctypes.string_at(int(kernel.buffer_ptr()), int(kernel.buffer_size()))
        insist(len(raw) >= kernel.binary_size > 0, manifest, index)
        yield dict(manifest=manifest, label=label, id=chip.child_func_id(index), arguments=kernel.sig_count,
                   bytes=kernel.binary_size, core_callable_sha256=hashlib.sha256(raw).hexdigest())


def audit(path):
    output = []
    families = {"qwen": ["O","F","C","D2","ZW2","U"],
                "deepseek": ["stack","local","routing"],
                "attention": ["attention_flat","attention_graph"],
                "bgemm": ["bgemm_flat","bgemm_graph"]}
    for suite, manifests in families.items():
        counts = []
        canonical = None
        for m in manifests:
            label = m if suite == "qwen" else "U"
            current = {r["id"]:r for r in kernel_hashes(label,m)}
            if canonical is None:
                canonical = current
            insist(current.keys() == canonical.keys(), suite, m, "different kernel ids")
            matches = 0
            for i, r in current.items():
                equal = r["core_callable_sha256"] == canonical[i]["core_callable_sha256"]
                output.append(dict(suite=suite, **r, reference=manifests[0], equal=equal))
                matches += equal
            counts.append(matches)
        print(suite, len(canonical), "full payload matching reference", counts, flush=True)
    csvout(path, output)
    insist(all(r["equal"] for r in output), "compiled CoreCallable differs", path)


if __name__ == "__main__":
    audit(ROOT / "audit/core-callables.csv")
