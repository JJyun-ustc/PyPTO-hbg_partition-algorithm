"""Compare the rederived publications including the decompressed individual call tables."""
import gzip
import hashlib
from pathlib import Path
import sys

from evidence import insist

AUDITS = ('argument-order.csv', 'stack-census.csv', 'structural-rounds.csv', 'source-spans.csv', 'submissions.csv')


def digest(path):
    h=hashlib.sha256()
    with (gzip.open if path.suffix==".gz" else open)(path,"rb") as stream:
        for part in iter(lambda: stream.read(1<<20),b""):
            h.update(part)
    return h.digest()


def compare(original, replica):
    n=0
    for folder in ("results/gate2_initial", "results/verified", "results/transfer",
                   "results/precision", "results/profile_a", "results/placement_b",
                   "results/transfers_b", "results/precision_b", "results/profile_b",
                   "results/identity", "results/ordering", "results/study1"):
        old={p.relative_to(original) for p in (original/folder).rglob("*") if p.is_file()}
        new={p.relative_to(replica) for p in (replica/folder).rglob("*") if p.is_file()}
        insist(old==new and old, "report population mismatch",old^new)
        for file in sorted(old):
            insist(digest(original/file)==digest(replica/file), file,"recovered content differs")
            n+=1
    for name in AUDITS:
        file=Path("audit")/name
        insist(digest(original/file)==digest(replica/file),file,"recovered audit differs")
    print("verified",n,"result files and",len(AUDITS),"regenerated audits (after decompression)")


if __name__=="__main__":
    compare(*(Path(arg) for arg in sys.argv[1:3]))
