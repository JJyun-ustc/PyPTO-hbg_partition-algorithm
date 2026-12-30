#!/usr/bin/env bash
set -eo pipefail
a=${1:?variant}
tag=${2:?tag}
source "$(dirname "$0")/env.sh" "$tag"
mkdir "$WORK/logs/$tag"
exec > >(tee "$WORK/logs/$tag/capacity.log") 2>&1
cd "$WORK/$a"
sha256sum --quiet -c "$WORK/$a.sha256"
source .venv/bin/activate
readarray -t flags < <(python -B "$ROOT/bench/hostflags.py")
stubs=(tests/ut/cpp/support/{unified_log,assert}_stubs.cpp)
c++ -std=c++17 -O2 -Wall -Wextra -pthread "${flags[@]}" "$ROOT/bench/limits.cpp" "${stubs[@]}" -o "$TMPDIR/limits"
for m in B K S G M A D T P Y; do HBG_V2_MODE=$m "$TMPDIR/limits"; done
