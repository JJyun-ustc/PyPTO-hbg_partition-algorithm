#!/usr/bin/env bash
set -eo pipefail
tag=${1:?job}
source "$(dirname "$0")/../bench/env.sh" "$tag"
shift
d="$WORK/logs/$tag"
mkdir "$d"
python3 -B "$ROOT/v3/tests/pipe_dag.py" "$@" > "$d/schedule.jsonl"
[[ $(wc -l < "$d/schedule.jsonl") == $# ]]
echo "PROVED $*"
