#!/usr/bin/env bash
set -eo pipefail
tag=${1:?tag}
source "$(dirname "$0")/env.sh" "$tag"
mkdir "$WORK/logs/$tag"
exec > >(tee "$WORK/logs/$tag/analysis.log") 2>&1
export HBG_RAW=$WORK/logs HBG_TABLES=$WORK/tables
"$WORK/C/.venv/bin/python" -B "$ROOT/../scripts/analyze.py"
echo 'REPLAY COMPLETE'
