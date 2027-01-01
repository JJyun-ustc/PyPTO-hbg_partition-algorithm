#!/usr/bin/env bash
# Run only under tools/onboard.sh. Start a single, fresh L2 Worker.
set -eo pipefail
: "${HBG_LOCK_FD:?use tools/onboard.sh}"
: "${PACK:?}"
d=$1
[[ "$d" == "$LAB/"* && "$d" != *..* && -f "$d/job.json" ]]
label=$2
mode=$3
shift 3
[[ "$label" =~ ^(U|O|F|C|D2|ZW2)$ && "$mode" =~ ^(timing|matrix|alloc)$ ]]
if [[ "$label" == U ]]; then cd "$PACK/simpler"; else cd "$LAB/work/$label"; fi
source .venv/bin/activate
export PATH="$VIRTUAL_ENV/bin:/data/hbg/env/bin:$PATH"
unset HBG_PROFILE_WITNESS HBG_V2_MODE HBG_V2_PROBE HBG_V2_AUDIT_DIR HBG_OPT_LEVEL HBG_VERIFY_ORDER
if [[ "$label" == D2 ]]; then export HBG_V2_MODE=D; fi
if [[ -n "${LD_PRELOAD:-}" || -n "${HBG_HEAP_DIAGNOSTIC:-}" || -n "${PYTHONOPTIMIZE:-}" ]]; then
    echo "Unexpected instrumentation" >&2
    exit 2
fi
if [[ "$mode" == matrix ]]; then export HBG_VERIFY_ORDER=1; fi
if [[ "$label" == U ]]; then export HBG_OPT_LEVEL=0; fi
export ASCEND_PROCESS_LOG_PATH="$d/ascend"
mkdir -p "$ASCEND_PROCESS_LOG_PATH"
for k in "$label.runtime.sha256" "$@"; do
    [[ "$k" =~ ^[a-zA-Z0-9_.-]+\.sha256$ ]]
    sha256sum -c --quiet "$LAB/logs/$k"
    cp "$LAB/logs/$k" "$d/"
done
instrument=()
if [[ "$mode" == alloc ]]; then
    instrument=(env "HBG_HEAP_DIAGNOSTIC=1" "HBG_ALLOCATION_TRACE=$d/heap.log" "LD_PRELOAD=$LAB/build/alloc_watch.so")
fi
date -u +%FT%TZ
rc=0
"${instrument[@]}" python -Bu "$PACK/tools/fast_entry.py" "$d/job.json" >"$d/stdout.log" 2>"$d/stderr.log" || rc=$?
find "$d/ascend" -type f -name '*.log' -exec grep -hE '\[(PRG-|Elastic-|V2-|V3-|HDS-|HBG-|ERROR|FATAL)|Config: threads=|Core discovery|OCCUPY' {} + > "$d/events.log" || true
date -u +%FT%TZ
if [[ "$rc" != 0 ]]; then
    tail -8 "$d/stderr.log" |cut -c1-160
    exit "$rc"
fi
grep -q '"event": "end_segment"' "$d/stdout.log"
echo "SUCCESS $label $mode"
