"""Restore omitted upstream test support and RPM dependencies into the private build tree."""
import hashlib
import io
import os
from pathlib import Path
import subprocess
import tarfile
import xml.etree.ElementTree as ET

root = Path(os.environ["LAB"]) / "build" / "upstream"
root.mkdir(parents=True, exist_ok=True)
os.chdir(root)


def fetch(url, path):
    subprocess.run(["curl", "--silent", "--show-error", "--fail", "--location", "--max-time", "35",
                    "--retry", "2", "-o", str(path), url], check=True)


ns = "{http://linux.duke.edu/metadata/common}"
meta = next(Path("/var/cache/dnf").glob("everything-*/repodata/*primary.xml.zst"))
primary = subprocess.Popen(["zstd", "-dc", meta], stdout=subprocess.PIPE)
found = set()
for _, package in ET.iterparse(primary.stdout):
    if package.tag != ns+"package":
        continue
    name = package.findtext(ns+"name")
    if name not in ("gtest", "gtest-devel"):
        package.clear()
        continue
    found.add(name)
    rel = package.find(ns+"location").attrib["href"]
    checksum = package.find(ns+"checksum")
    assert checksum.attrib["type"] == "sha256"
    rpm = Path(Path(rel).name)
    if not rpm.is_file() or hashlib.sha256(rpm.read_bytes()).hexdigest() != checksum.text:
        fetch("https://repo.openeuler.org/openEuler-24.03-LTS-SP2/everything/aarch64/"+rel, rpm)
    assert hashlib.sha256(rpm.read_bytes()).hexdigest() == checksum.text
    with tarfile.open(fileobj=io.BytesIO(subprocess.check_output(["rpm2archive",rpm]))) as ar:
        for target in ar.getmembers():
            if not target.isfile():
                continue
            dst = root / target.name
            assert dst.resolve().is_relative_to(root.resolve())
            if "/include/" in str(dst) or "/lib64/" in str(dst):
                dst.parent.mkdir(parents=True, exist_ok=True)
                dst.write_bytes(ar.extractfile(target).read())
                if ".so." in dst.name:
                    short = dst.name.split(".so.")[0]+".so"
                    for link in (short, short+"."+dst.name.split(".so.")[1].split(".")[0]):
                        if link == dst.name:
                            continue
                        (dst.parent/link).unlink(missing_ok=True)
                        (dst.parent/link).symlink_to(dst.name)
    print("verified",rpm)
assert primary.wait() == 0 and found == {"gtest","gtest-devel"}


# This revision exactly matches the test_hbg_graph_cache.cpp blob in O.
# The later snapshot used for W2/W3/W4 has already changed GraphSubTask.
pin = "24bb7641a951339f957bd8e592a38083cc18b186"
path = "tests/ut/cpp/common/host_build_graph/"
helper = Path("hbg_graph_image_test_support.h")
checkout = Path(os.environ["PACK"])
test = checkout / "simpler" / path / "test_hbg_graph_cache.cpp"
assert hashlib.sha256(test.read_bytes()).hexdigest() == "2d1f20d2db3fc0165def2d292941b11fb92c158c627b8a14443a3559f21cd862"
payload = (checkout / "tests/upstream" / helper.name).read_bytes()
assert hashlib.sha256(payload).hexdigest() == "c589d088833c84fffae11312e7334c7ec927916dce549701b8c0bb0a9bc5038f"
helper.write_bytes(payload)
print("verified",helper, pin[:12])
