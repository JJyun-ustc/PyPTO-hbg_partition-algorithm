#!/usr/bin/env bash
# Host-only tests. Build C first to obtain the host compiler's actual includes.
set -eo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd -P)
source "$ROOT/bench/env.sh" unit
cd "$WORK/C"
sha256sum --quiet -c "$WORK/C.sha256"
for t in cache decode handoff ir pipeline schedule; do
    c++ -std=c++17 -Isrc/common -pthread -O2 -Wall -Wextra -Werror \
        "tests/elastic/${t}_test.cpp" -o "$TMPDIR/$t"
    "$TMPDIR/$t"
    echo "PASS $t"
done
.venv/bin/python -B - > "$TMPDIR/flags" <<'PY'
import json, shlex
from pathlib import Path
records = json.loads(Path("build/cache/a2a3/onboard/host_build_graph/host/compile_commands.json").read_text())
sample = next(v for v in records if v["file"].endswith("/host/graph_submit.cpp"))
for a in shlex.split(sample["command"]):
    if a.startswith(("-I", "-D", "-isystem/")) and not a.startswith(("-DNDEBUG", "-DSIMPLER_PTO_ISA_BUILD_COMMIT")):
        print(a)
PY
readarray -t flags < "$TMPDIR/flags"
for t in integration template; do
    extra=()
    if [[ $t == template ]]; then extra+=(src/common/host_build_graph/device/graph_execution.cpp); fi
    c++ -std=c++17 -pthread -O2 -Wall -Wextra "${flags[@]}" "tests/elastic/${t}_test.cpp" \
        "${extra[@]}" tests/ut/cpp/support/{unified_log,assert}_stubs.cpp -o "$TMPDIR/$t"
    "$TMPDIR/$t"
    echo "PASS $t"
done
