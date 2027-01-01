#!/usr/bin/env bash
# This script is only called inside a new private reproduction clone.
set -eo pipefail
source "$(dirname "$0")/env.sh"
test "${1:-build}" = build
[[ "$LAB" == /data/hbg/unified-v4/replays/* && "$LAB" != *..* ]]
mkdir -p "$LAB/work" "$LAB/logs" "$LAB/qualification" "$LAB/inputs"
python3 -B tools/inventory.py
python3 -B tools/wrap.py
python3 -B tools/extract_ds.py
python3 -B tools/slices.py
python3 -B tools/structure.py
git diff --exit-code -- workloads simpler/examples
bash tools/build.sh O F C D2 ZW2 U
python3 -B tools/budgets.py
git diff --exit-code -- audit/thread-limits.csv audit/lineage.csv
python3 -B tools/review_index.py
git diff --exit-code -- audit/runtime-files.csv audit/runtime-review.csv
python3 -B tools/export_patch.py
git diff --exit-code -- audit/runtime.patch
bash tools/prebuild_qwen.sh O F C D2 ZW2 U
bash tools/compile_cases.sh attention bgemm stack local routing
bash tools/test.sh
python3 -B tools/native_deps.py
python3 -Bu tools/native_test.py
bash tools/alloc.sh
python3 -B tools/device_static.py
python3 -B - <<'PYARM'
from pathlib import Path
import sys
sys.path.insert(0,"tools")
import arm_order,fast_elf
from evidence import LAB
where=LAB/"tmp/elf"
arm_order.capture(where)
pairs=[(k,("schedule","go_.store(") if k=="grant" else src,dst) for k,src,dst in fast_elf.PAIRS]
pairs.append(("observe_grant",("schedule","go_.store("),("advance","go_.load(")))
arm_order.derive(where,where,True,pairs=pairs)
PYARM
(
    source simpler/.venv/bin/activate
    python -Bu tools/kernel_identity.py
)
bash tools/operator_bytes.sh "$LAB/tmp/operator-check"
cmp raw/operators/graph.csv "$LAB/tmp/operator-check/graph.csv"
cmp raw/operators/flat.csv "$LAB/tmp/operator-check/flat.csv"
# Inputs are immutable reads of the installed jin_ver fixtures. There is no
# weight copy, device initialization, or replacement of the reference tensors.
for name in tmp ds ds-reference; do
    test -d "/data/hbg/unified-v4/work/$name"
    ln -s "/data/hbg/unified-v4/work/$name" "$LAB/work/$name"
done
(
    cd "$LAB"
    sha256sum --quiet -c delivery/raw/inputs/inputs.sha256
)
(
    source simpler/.venv/bin/activate
    export PATH="$VIRTUAL_ENV/bin:/data/hbg/env/bin:$PATH"
    python -Bu tests/official_link.py --tables "$LAB/tmp/tables"
    (cd simpler; python -Bu "$PACK/tools/fast_materials.py")
)
cmp audit/core-callables.csv raw/tests/rebuilt-callables.csv
for item in raw/tests/fast/topology/*.csv.gz; do
    name=$(basename "$item" .gz)
    cmp <(gzip -dc "$item") "$LAB/tmp/tables/$name"
done
git diff --exit-code -- raw/operators/short.csv audit/core-callables.csv simpler/src simpler/examples workloads
echo "CPU BUILD VERIFIED"
