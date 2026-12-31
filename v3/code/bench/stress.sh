#!/usr/bin/env bash
set -eo pipefail
tag=${1:?tag}
source "$(dirname "$0")/env.sh" "$tag"
mkdir "$WORK/logs/$tag"
exec > >(tee "$WORK/logs/$tag/fixtures.log") 2>&1
cd "$WORK/C"
.venv/bin/python -B -u "$ROOT/bench/all_layers.py"
path="$WORK/tmp/fixture_13017_3167.pt"
sha256sum "$path" | tee "$path.sha256"
cp "$path.sha256" "$WORK/logs/$tag/extended.txt"
echo "DIRECTED PREFLIGHT PASS"
