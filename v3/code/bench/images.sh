#!/usr/bin/env bash
set -eu -o pipefail
tag=${1:?tag}
source "$(dirname "$0")/env.sh" "$tag"
for arm in "${@:2}";do
    [[ $arm =~ ^[a-zA-Z0-9]+$ ]]
    (cd "$WORK/$arm";sha256sum --quiet -c "$WORK/$arm.sha256";sha256sum --quiet -c "$WORK/logs/$arm.sha")
done
"$WORK/C/.venv/bin/python" -B "$ROOT/bench/images.py" "$@"
