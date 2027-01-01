#!/usr/bin/env bash
# Restore the previous code revision in a second private directory. CPU only.
set -eo pipefail
src=$1
out=$2
[[ "$out" == /data/hbg/unified-v4/replays/* && "$out" != *..* ]]
git clone -q --local --no-hardlinks "$src" "$out/legacy"
cd "$out/legacy"
git -c advice.detachedHead=false checkout -q --detach prg-stopped
test "$(git rev-parse --short=7 HEAD)" = dba4e79
python3 -B tools/rebuild_record.py --verify
python3 -B tools/stopped.py
git diff --exit-code -- results/stopped
# Keep only the CPU admission analysis from this revision. No code from
# the incomplete study is executed as a workload.
python3 -B - "$out" <<'PY'
from pathlib import Path
import sys
script=Path('reproduce.sh').read_text()
start=script.index('    mkdir "$out/published"')
end=script.index('    python3 -Bu tools/collect.py')
selected=script[start:end].replace(" ordering study1;"," ordering;")
assert 'study1' not in selected and 'onboard.sh' not in selected and "run_study.py" not in selected
(Path(sys.argv[1])/"legacy-cpu.sh").write_text(selected)
PY
source "$out/legacy-cpu.sh"
python3 -B tools/placements.py
python3 -B - "$src" <<'PY'
import sys
from pathlib import Path
sys.path.insert(0,'tools')
from compare_replay import digest,AUDITS
old=Path(sys.argv[1])
count=0
for name in ('gate2_initial','verified','transfer','precision','profile_a','placement_b','transfers_b',
             'precision_b','profile_b','identity','ordering','stopped'):
 folder=Path("results")/name
 items={f.relative_to(folder) for f in folder.rglob("*") if f.is_file()}
 previous={f.relative_to(old/folder) for f in (old/folder).rglob("*") if f.is_file()}
 assert items==previous and items,name
 for key in items:
  f=folder/key
  assert digest(f)==digest(old/f),str(f)
  count+=1
for name in AUDITS:
 f=Path("audit")/name
 assert digest(f)==digest(old/f),str(f)
print("Historical and interrupted data",count,"results and",len(AUDITS),"audit tables matched")
PY
