#!/bin/bash
set -eo pipefail
H=/data/hbg
U=$H/unified-v4
P=$U/delivery
T=$U/fast
cd "$P"
test "$(pwd -P)" = /data/hbg/unified-v4/delivery
trap 'echo $? > /data/hbg/unified-v4/fast/diagnosticfix.rc' EXIT
date -u
source tools/env.sh
cd simpler
source .venv/bin/activate
export PATH="$VIRTUAL_ENV/bin:/data/hbg/env/bin:$PATH"
src=build/cache/a2a3/onboard/host_build_graph/aicpu
out=build/lib/a2a3/onboard/host_build_graph
mkdir "$T/pre-observer"
sha256sum --quiet -c "$LAB/logs/U.runtime.sha256"
cp "$out/libaicpu_kernel.so" "$LAB/logs/U.runtime.sha256" "$T/pre-observer/"
ninja -C "$src" -j6
cp "$src/libaicpu_kernel.so" "$out/libaicpu_kernel.so"
sha256sum "$out"/lib*.so > "$LAB/logs/U.runtime.sha256"
cmp <(grep 'libhost_runtime.so' "$LAB/logs/U.runtime.sha256") <(grep 'libhost_runtime.so' "$T/pre-observer/U.runtime.sha256")
cmp "$LAB/logs/U.qwen.sha256" "$PACK/raw/fast/r1verify/001/U.qwen.sha256"
date -u
