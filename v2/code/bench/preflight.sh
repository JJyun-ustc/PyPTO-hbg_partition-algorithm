#!/usr/bin/env bash
set -eo pipefail
source "$(dirname "$0")/env.sh" "$2"
mkdir "$WORK/logs/$2"
exec > >(tee "$WORK/logs/$2/preflight.log") 2>&1
cd "$ROOT"
bash -n bench/run.sh
for a in C F "$1"; do
    (cd "$WORK/$a";sha256sum --quiet -c "$WORK/$a.sha256";sha256sum --quiet -c "$WORK/logs/$a.sha")
done
for p in "$WORK"/tmp/fixture_*.pt.sha256; do sha256sum --quiet -c "$p"; done
"$WORK/C/.venv/bin/python" -B bench/kernels.py "$1"
grep -q 'HOST TESTS PASS' "$WORK/logs/$3/host.log"
echo "PREFLIGHT PASS $1"
