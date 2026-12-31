#!/usr/bin/env bash
set -eo pipefail
ulimit -c 0
tag=${1:?job}
shift
source "$(dirname "$0")/../bench/env.sh" "$tag"
d="$WORK/logs/$tag"
mkdir "$d"
exec > >(tee "$d/geometry.log") 2>&1
for label in "$@";do
    [[ $label =~ ^Z[A-Z0-9]+$ ]]
    (cd "$WORK/$label" && sha256sum --quiet -c "$WORK/$label.sha256" && sha256sum --quiet -c "$WORK/logs/$label.sha")
    python3 -B "$ROOT/v3/observe_geometry.py" "$tag" "$label"
done
echo "OBSERVED $tag"
