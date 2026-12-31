#!/usr/bin/env bash
set -eo pipefail
tag=${1:?job}
shift
source "$(dirname "$0")/../bench/env.sh" "$tag"
d=$WORK/logs/$tag
mkdir "$d"
python3 -B "$ROOT/v3/save_space.py" "$@" | tee "$d/space.txt"
