#!/usr/bin/env bash
set -eo pipefail
: "${HBG_LOCK_FD:?use tools/onboard.sh}"
: "${PACK:?}"
label=$1
shape=$2
threads=$3
level=$4
mode=$5
rounds=$6
report=$7
suite=${8:-qwen}
[[ $label =~ ^(O|F|C|D2|ZW2|U)$ && $threads =~ ^(4|6)$ && $mode =~ ^(audit|gold|timing|pilot|profile|ref|alloc|matrix)$ ]]
[[ $level =~ ^[0-3]$ && $rounds =~ ^[1-9][0-9]*$ ]]
[[ $report == "$LAB/"* && $report != *..* ]]
if [[ $label == U ]]; then cd "$PACK/simpler"; else cd "$LAB/work/$label"; fi
source .venv/bin/activate
export PATH="$VIRTUAL_ENV/bin:/data/hbg/env/bin:$PATH"
unset HBG_PROFILE_WITNESS HBG_V2_MODE HBG_V2_PROBE HBG_V2_AUDIT_DIR HBG_OPT_LEVEL HBG_VERIFY_ORDER
if [[ $label == D2 ]]; then export HBG_V2_MODE=D; fi
if [[ $label == U ]]; then
    export HBG_OPT_LEVEL="$level"
    if [[ $mode == audit || $mode == matrix ]]; then export HBG_VERIFY_ORDER=1; fi
fi
if [[ $mode == timing && ( -n "${LD_PRELOAD:-}" || -n "${HBG_HEAP_DIAGNOSTIC:-}" || -n "${PYTHONOPTIMIZE:-}" ) ]]; then
    echo 'Refusing inherited preload, heap probe or Python optimization in timed arm.' >&2
    exit 2
fi
runner="$suite"
extra=()
IFS=, read -r -a shapes <<< "$shape"
case "$suite" in
    qwen) checksum="$label.qwen" ;;
    attention_graph|attention_flat|bgemm_graph|bgemm_flat)
        runner=operators
        checksum="$suite"
        extra+=("$suite")
        ;;
    stack|local|routing)
        runner=ds_run
        checksum="$suite"
        extra+=("$suite")
        ;;
    *) exit 2 ;;
esac
export ASCEND_PROCESS_LOG_PATH="$report/ascend"
mkdir -p "$ASCEND_PROCESS_LOG_PATH"
sha256sum -c --quiet "$LAB/logs/$label.runtime.sha256" "$LAB/logs/$checksum.sha256"
cp "$LAB/logs/$label.runtime.sha256" "$LAB/logs/$checksum.sha256" "$report/"
printf '%s %s %s %s %s %s %s\n' "$suite" "$shape" "$label" "$threads" "$level" "$mode" "$rounds"
date -u +%FT%TZ
rc=0
instrument=()
if [[ $mode == profile ]]; then
    export HBG_PROFILE_WITNESS=1
    instrument=(msprof "--output=$report/prof" --task-time=off --ai-core=off
                --sys-hardware-mem=on --sys-hardware-mem-freq=100 --ascendcl=off)
elif [[ $mode == alloc ]]; then
    instrument=(env "HBG_HEAP_DIAGNOSTIC=1" "HBG_ALLOCATION_TRACE=$report/heap.log" "LD_PRELOAD=$LAB/build/alloc_watch.so${LD_PRELOAD:+:$LD_PRELOAD}")
fi
"${instrument[@]}" python -Bu "$PACK/tools/$runner.py" "$label" "$shape" "$threads" "$mode" "$rounds" "${extra[@]}" >"$report/stdout.log" 2>"$report/stderr.log" || rc=$?
find "$report/ascend" -type f -name '*.log' -exec grep -hE '\[(PRG-|Elastic-|V2-|V3-|HDS-|HBG-|ERROR|FATAL)|Config: threads=|Core discovery|OCCUPY' {} + > "$report/events.log" || true
date -u +%FT%TZ
if [[ $rc != 0 ]]; then
    tail -12 "$report/stdout.log" | cut -c1-200
    tail -20 "$report/stderr.log" | cut -c1-200
    tail -10 "$report/events.log" | cut -c1-210
    exit "$rc"
fi
grep -q '"event": "pass"' "$report/stdout.log"
multiplier=1
if [[ $mode == matrix ]]; then
    case "$label/$suite" in
        O/*) multiplier=1 ;;
        U/*_flat) multiplier=2 ;;
        U/*) multiplier=8 ;;
        *) multiplier=2 ;;
    esac
    [[ $(grep -c '"event": "condition"' "$report/stdout.log") -eq "$((multiplier * ${#shapes[@]}))" ]]
fi
[[ $(grep -c '"event": "run"' "$report/stdout.log") -eq "$((rounds * multiplier * ${#shapes[@]}))" ]]
grep -E '"event": "(check|pass|memory)"' "$report/stdout.log" |tail -8
echo "SUCCESS $suite $shape $label $threads $level $mode $rounds"
