"""Rebuild the selected experimental trees without importing the original Git history."""
from __future__ import annotations
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import tarfile

ROOT = Path(__file__).resolve().parents[1]
WORK = ROOT / "work"
SRC = ROOT / "versions"
ORDER = "VFC"


def digest(data):
    return hashlib.sha256(data).hexdigest()


def restore(choices, check_only=False):
    spec = json.loads((SRC / "digests.json").read_text(encoding="utf8"))
    files = {}
    with tarfile.open(SRC / "base.tar.xz", "r|xz") as archive:
        for member in archive:
            name = PurePosixPath(member.name)
            if (not member.isfile() or name.is_absolute() or ".." in name.parts
                    or chr(92) in member.name or ":" in member.name
                    or member.name in files or member.size > 5000000):
                raise ValueError(member.name)
            files[member.name] = archive.extractfile(member).read()
    for version in ORDER:
        changed = 0
        for p in sorted((SRC / version).rglob("*")):
            if p.is_symlink():
                raise ValueError(p)
            if p.is_file():
                files[p.relative_to(SRC / version).as_posix()] = p.read_bytes()
                changed += 1
        manifest = "".join(digest(files[k]) + "  " + k + "\n" for k in sorted(files))
        record = dict(files=len(files), changed=changed, digest=digest(manifest.encode()))
        if record != spec[version]:
            raise ValueError(f"{version}: source mismatch, check checkout line endings and local changes")
        if version not in choices:
            continue
        dst = WORK / version
        if not check_only:
            dst.mkdir(parents=True, exist_ok=False)
            for key, data in files.items():
                path = dst / key
                path.parent.mkdir(parents=True, exist_ok=True)
                with path.open("xb") as f:
                    f.write(data)
            (WORK / (version + ".sha256")).write_bytes(manifest.encode())
        if dst.is_dir():
            for key, data in files.items():
                p = dst / key
                if p.is_symlink() or p.read_bytes() != data:
                    raise ValueError(f"{version}: local tree mismatch in {key}")
        print(version, len(files), "source files verified")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("versions", nargs="*", metavar="V|F|C")
    ap.add_argument("--check", action="store_true", help="verify without writing any files")
    args = ap.parse_args()
    if not set(args.versions).issubset(ORDER):
        ap.error("version must be V, F or C")
    restore(args.versions or ORDER, args.check)
