#!/usr/bin/env bash
set -eo pipefail
tag=${1:?tag};shift
source "$(dirname "$0")/env.sh" "$tag"
mkdir "$WORK/logs/$tag"
exec > >(tee "$WORK/logs/$tag/approval.log") 2>&1
"$WORK/C/.venv/bin/python" -B "$ROOT/bench/contract.py" "$WORK/logs" "$WORK/logs/$tag/qualified.json" "$@"
