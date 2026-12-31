"""Fetch the matching openEuler GCC runtimes into the isolated work tree."""

import gzip
import hashlib
import os
from pathlib import Path
import subprocess
import tarfile
import xml.etree.ElementTree as ET

lab = Path(os.environ["LAB"])
prefix = lab / "build" / "sanitizers"
prefix.mkdir(exist_ok=True)
os.chdir(prefix)
compiler = subprocess.check_output(["rpm", "-q", "gcc"], text=True).strip().removeprefix("gcc-")
cache = Path("/var/cache/dnf")
ns = "{http://linux.duke.edu/metadata/common}"
repo = "https://repo.openeuler.org/openEuler-24.03-LTS-SP2/update/aarch64/"
primary = next(cache.glob("update-[0-9a-f]*/repodata/*primary.xml.gz"))
with gzip.open(primary) as stream:
    packages = ET.parse(stream).getroot()
for name in ("libasan", "libubsan"):
    filename = f"{name}-{compiler}.rpm"
    entry = next(pkg for pkg in packages if pkg.find(ns + "location").attrib["href"] == f"Packages/{filename}")
    checksum = entry.find(ns + "checksum")
    assert checksum.attrib["type"] == "sha256"
    rpm = Path(filename)
    if not rpm.exists() or hashlib.sha256(rpm.read_bytes()).hexdigest() != checksum.text:
        subprocess.run(["curl", "--silent", "--show-error", "--fail", "--location", "--retry", "2", "--max-time", "45",
                        "-o", filename, repo + "Packages/" + filename], check=True)
    assert hashlib.sha256(rpm.read_bytes()).hexdigest() == checksum.text
    archive = Path(f"{filename}.tgz")
    with archive.open("wb") as out:
        subprocess.run(["rpm2archive", filename], stdout=out, check=True)
    with tarfile.open(archive) as ar:
        target = next(m for m in ar.getmembers() if m.isfile() and Path(m.name).name.startswith(name + ".so."))
        parts = Path(target.name).name.split(".")
        soname = ".".join(parts[:3])
        output = prefix / soname
        output.write_bytes(ar.extractfile(target).read())
        link = prefix / f"{name}.so"
        link.unlink(missing_ok=True)
        link.symlink_to(soname)
        print("Verified", filename, soname)
