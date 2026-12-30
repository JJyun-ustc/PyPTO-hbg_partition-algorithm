#!/usr/bin/env bash
set -eo pipefail
tag=${1:?tag}
source "$(dirname "$0")/../bench/env.sh" "$tag"
mkdir "$WORK/logs/$tag"
exec > >(tee "$WORK/logs/$tag/analysis.log") 2>&1
py="$WORK/C/.venv/bin/python"
"$py" -B "$ROOT/native/collect.py" "$WORK/logs" "$WORK/native_tables"
"$py" -B "$ROOT/native/bf16.py" "$WORK/logs" "$WORK/native_tables"
"$py" -B "$ROOT/native/summary.py" "$WORK/native_tables"
"$py" -B "$ROOT/native/driver.py" "$WORK/logs" "$WORK/native_tables"
"$py" -B "$ROOT/native/budget.py" "$WORK/native_tables"
(
    cd "$WORK/native_tables"
    sha256sum -- *.csv > "$WORK/logs/$tag/tables.sha256"
)
echo 'NATIVE REPORT COMPLETE'
