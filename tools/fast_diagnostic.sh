#!/usr/bin/env bash
set -eo pipefail
: "${HBG_LOCK_FD:?enter via tools/onboard.sh}"
d=$1
[[ "$d" == "$LAB/fast/"* && "$d" != *..* ]]
cd "$PACK/simpler"
source .venv/bin/activate
export PATH="$VIRTUAL_ENV/bin:/data/hbg/env/bin:$PATH"
unset HBG_OPT_LEVEL HBG_VERIFY_ORDER HBG_HEAP_DIAGNOSTIC HBG_PROFILE_WITNESS HBG_V2_MODE HBG_V2_PROBE
[[ -z "${LD_PRELOAD:-}" && -z "${PYTHONOPTIMIZE:-}" ]]
mkdir "$d/ascend"
export ASCEND_PROCESS_LOG_PATH="$d/ascend"
for k in U.runtime.sha256 U.qwen.sha256; do
    cmp "$LAB/logs/$k" "$PACK/raw/diagnostic/observer/$k"
    sha256sum --quiet -c "$LAB/logs/$k"
    cp "$LAB/logs/$k" "$d/$k"
done
python -Bu "$PACK/tools/fast_diagnostic.py" "$d" >"$d/stdout.log" 2>"$d/stderr.log"
grep -q '"event": "pass"' "$d/stdout.log"
test "$(grep -c '"event": "run"' "$d/stdout.log")" = 4
echo "SUCCESS task records"
date -u +%FT%TZ
