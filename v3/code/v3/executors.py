"""Read-only snapshot of installed AI Core dispatch executors (separate from
both per-callable child objects and the AI CPU runtime). This does not inspect
device memory. Reconcile the installed and build-tree copies when both exist.
"""
from pathlib import Path
from hashlib import sha256
import re,sys
from collections import Counter
work=Path(__file__).resolve().parents[1]/'work'
log=work/'logs'
def main(tag):
    assert re.fullmatch(r'[A-Za-z][A-Za-z0-9]+',tag)
    rows=[];counts=Counter();paired=0;payloads={}
    # Only the fixed cohort from the end of round 2 was admitted.
    cohort=None
    if tag=='elfLast':
        path=log/'elfIC'/'executors.sha256'
        cohort={line.split('  ')[1].split('/')[0] for line in path.read_text().splitlines()}
        assert len(cohort)==139
    for p in sorted(log.glob('*.artifact')):
        name=p.stem
        if cohort is not None and name not in cohort:continue
        assert re.fullmatch(r'Z[A-Z0-9]+|C|F|D2|O|R|P[CFD]',name)
        assert (log/(name+'.sha')).is_file()
        label=work/name
        build=label/'build'
        target=build/'lib/a2a3/onboard/host_build_graph/aicore_kernel.o'
        assert target.resolve()==target and target.is_file()
        img=target.read_bytes()
        assert len(img)>0
        match=list((build/'cache/a2a3/onboard/host_build_graph/aicore').glob('aicore_kernel.o'))
        for q in match:
            assert q.resolve()==q and q.read_bytes()==img,name
            paired+=1
        d=sha256(img).hexdigest()
        counts[d]+=1
        payloads.setdefault(d,img)
        rows.append(d+'  '+target.relative_to(work).as_posix()+'\n')
    assert rows and (cohort is None or len(rows)==len(cohort))
    folder=log/tag
    assert folder.resolve()==folder
    folder.mkdir()
    (folder/'executors.sha256').write_bytes(''.join(rows).encode())
    for d,img in sorted(payloads.items()):
        if not any((base/(d+'.bin')).is_file() for base in log.glob('elf*') if base.is_dir()):
            (folder/(d+'.bin')).write_bytes(img)
    print('Executor receipts',len(rows),'cache',paired,'distinct',len(counts),'largest',counts.most_common(3))
if __name__=='__main__':main(sys.argv[1])
