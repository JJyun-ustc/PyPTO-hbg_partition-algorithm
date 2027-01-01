#!/usr/bin/env bash
# Build only inside a newly created clone. Keep fixtures read-only.
set -eo pipefail
source "$(dirname "$0")/env.sh"
[[ "$LAB" == /data/hbg/unified-v4/replays/v41-* && "$LAB" != *..* ]]
mode=$1
mkdir -p "$LAB/work" "$LAB/logs" "$LAB/v41"
for n in tmp ds ds-reference; do
    source_dir="/data/hbg/unified-v4/work/$n"
    test -d "$source_dir"
    ln -s "$source_dir" "$LAB/work/$n"
done
(cd "$LAB"; sha256sum --quiet -c delivery/raw/inputs/inputs.sha256)
bash tools/build.sh O F ZW2 U
bash tools/prebuild_qwen.sh O F ZW2 U
bash tools/compile_cases.sh attention bgemm stack local
bash tools/alloc.sh
bash tools/test.sh
python3 -Bu tools/native_deps.py
python3 -Bu tools/native_test.py
(
    source simpler/.venv/bin/activate
    export PATH="$VIRTUAL_ENV/bin:/data/hbg/env/bin:$PATH"
    python -Bu tests/official_link.py --levels 1 2 3 4 --tables "$LAB/tmp/tables"
    cd simpler
    python -Bu "$PACK/tools/v41_packet.py"
)
for item in raw/tests/v41/topology/*.csv.gz; do
    cmp <(gzip -dc "$item") "$LAB/tmp/tables/$(basename "$item" .gz)"
done
git diff --exit-code -- simpler/src simpler/examples workloads
echo "CPU build and graph expansion passed"
if [[ "$mode" == build ]]; then exit 0; fi
function run_v41_phase {
    local stage=$1
    local name=$2
    python3 -Bu tools/v41_run.py "$stage" "$name"
    python3 -B tools/v41_read.py "$name" "$stage"
}
if [[ "$mode" == probe ]]; then run_v41_phase probe reprobe; exit 0; fi
run_v41_phase verify recheck
run_v41_phase stream restream
if [[ "$mode" == check ]]; then exit 0; fi
[[ "$mode" == study ]]
run_v41_phase probe reprobe
run_v41_phase study_v41 replay_pairs
python3 -B - <<'PY'
import sys
sys.path.insert(0,"tools")
from v41_read import read_trial, csvout, ROOT
from v41_analysis import estimate, group, comparisons
d=ROOT/"results/replay_pairs"
calls,checks,process,_=read_trial("replay_pairs","study_v41")
key="suite shape label level threads"
cells=[estimate(v) for v in group(calls,key).values()]
blocks=[estimate(v) for v in group(calls,key+" block").values()]
for name,table in (("cells",cells),("blocks",blocks),("comparisons",comparisons(cells,blocks)),
                   ("output_checks",checks),("processes",process)):
    csvout(d/(name+".csv"),table)
print("Fresh results",d)
PY
