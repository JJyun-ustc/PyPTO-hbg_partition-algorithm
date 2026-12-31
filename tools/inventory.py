"""Read-only provenance inventory. Do not call Git's lazy-fetch path in sparse worktrees."""
from pathlib import Path
import csv
import hashlib
import re
import subprocess

P = Path(__file__).resolve().parents[1]
OUT = P / "audit"
H = Path("/data/hbg")
W = H / "repo/work"
E = H / "official_simpler_examples"
SNAPSHOTS = ("O", "F", "C", "D2", "ZW2")
ORIGINS = ("src", "examples", "python", "simpler_setup", "cmake", "tests")
def file_set(path):
    return {x.relative_to(path).as_posix(): x for d in ORIGINS
            for x in (path / d).rglob("*") if x.is_file() and x.name != "compile_commands.json"
            and "__pycache__" not in x.parts and not x.is_symlink()}

def sha(file):
    return hashlib.sha256(file.read_bytes()).hexdigest()

def audit():
    OUT.mkdir(exist_ok=True)
    tables = {name: file_set(W / name) for name in SNAPSHOTS}
    with (OUT / "lineage.csv").open("w") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(("file", *SNAPSHOTS))
        for rel in sorted(set.union(*(set(tab) for tab in tables.values()))):
            writer.writerow((rel, *(sha(tab[rel]) if rel in tab else "" for tab in tables.values())))
    print("inventory", {k: len(t) for k, t in tables.items()})
    for a, b in zip(SNAPSHOTS, SNAPSHOTS[1:]):
        def table(label):
            return {p: sha(x) for p, x in tables[label].items()}
        ta, tb = table(a), table(b)
        changed = [x for x in set(ta) | set(tb) if ta.get(x) != tb.get(x)]
        print(a, b, "changed", len(changed), "example delta", [x for x in changed if x.startswith("examples/")])
    patterns = {
        "geometry": r"\b(309|170|85|5120|17408|277|199|289|293|291|408|479)\b",
        "topology": r"\b(24|48|72)\b",
        "heap": r"\b(malloc|calloc|realloc|new|make_shared|make_unique|push_back|emplace|reserve|resize|assign)\b",
        "variant": r"\bV3_\w+|\bHBG_V2_\w+",
    }
    with (OUT / "candidates.csv").open("w") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(("tree", "category", "file", "line", "statement"))
        for name, table in tables.items():
            for rel, file in sorted(table.items()):
                if not (rel.startswith("src/") and "host_build_graph" in rel and file.suffix in (".cpp", ".h")):
                    continue
                for i, src in enumerate(file.read_text(errors="replace").splitlines(), 1):
                    stmt = src.split("//")[0].strip()
                    if not stmt or stmt.startswith("*"):
                        continue
                    for key, regex in patterns.items():
                        if re.search(regex, stmt):
                            writer.writerow((name, key, rel, i, stmt[:220]))
    with (OUT / "official.csv").open("w") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(("path", "origin", "sha256", "kind"))
        for file in sorted((P / "simpler/examples").rglob("*")):
            if not file.is_file() or "__pycache__" in file.parts:
                continue
            rel = file.relative_to(P / "simpler")
            if (W / "O" / rel).is_file():
                origin = W / "O"
                label = "O"
            elif (E / rel).is_file():
                origin = E
                label = subprocess.check_output(["git", "-C", str(E), "rev-parse", "HEAD"], text=True).strip()
            else:
                raise ValueError(f"untracked example {rel}")
            kind = "incore" if "kernels" in file.parts and "orchestration" not in file.parts else "driver"
            assert sha(file) == sha(origin / rel), rel
            if label == "O" and kind == "incore":
                assert all(sha(W / arm / rel) == sha(file) for arm in SNAPSHOTS), rel
            writer.writerow((str(rel), label, sha(file), kind))
    smoke = H / "logs/all-13.csv"
    (OUT / "historical-smoke.csv").write_bytes(smoke.read_bytes())
    print("historical-smoke", sha(smoke))

if __name__ == "__main__":
    audit()
