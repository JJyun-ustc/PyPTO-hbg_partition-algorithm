#!/usr/bin/env bash
# Run exactly one allocation. All arms in a comparison share the assigned device.
set -eo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd -P)
tag=${1:?Pass a label from bench/matrix.json}
dev=${2:?The queue must expand TASK_DEVICE inside the job}
[[ $dev =~ ^[0-9]+$ && $dev == "${TASK_DEVICE:?}" && $tag =~ ^[a-zA-Z0-9]+$ ]] || exit 2
source "$ROOT/bench/env.sh" "$tag"
spec=$(python3 -B "$ROOT/bench/results.py" --spec "$tag")
read -r mode n seed seq arms <<< "$spec"
dir="$WORK/logs/$tag"
mkdir "$dir"
if [[ -n ${HBG_ARCH_CHECK:-} ]]; then
    bash "$HBG_ARCH_CHECK" a2a3
else
    bash "$ROOT/bench/check_arch.sh" a2a3
fi
i=0
for label in $arms; do
    i=$((i+1))
    arm=${label:0:1}
    cd "$WORK/$arm"
    sha256sum --quiet -c "$WORK/$arm.sha256"
    sha256sum --quiet -c "$WORK/logs/$arm.sha"
    export ASCEND_PROCESS_LOG_PATH="$WORK/logs/ascend/$tag/$i"
    export XDG_CACHE_HOME="$TMPDIR/cache_$arm"
    mkdir -p "$ASCEND_PROCESS_LOG_PATH"
    log="$dir/${i}_${label}.log"
    .venv/bin/python -B -u "$ROOT/bench/combined.py" "$label" "$mode" "$dev" "$n" "$seed" "$seq" \
        > "$log" 2> "$log.stderr" || { tail -20 "$log"; tail -15 "$log.stderr"; exit 1; }
    cat "$log.stderr" >> "$log"
    grep -qF '[qwen] PASSED' "$log"
    grep -qF 'verified prebuilt callable' "$log"
    [[ $(grep -c '^CHECK .* PASS$' "$log") == 3 ]]
    if grep -qE 'Traceback|READY_QUEUE_OVERFLOW|Golden mismatch|aclrtSynchronizeStream failed' "$log"; then exit 2; fi
    if [[ $mode == verify ]]; then
        [[ $(grep -cF 'name=chip.run.runner_run.device_wall ' "$log") == "$n" ]]
        [[ $(grep -cF 'name=chip.run ' "$log") == "$n" ]]
    elif [[ $arm == C ]]; then
        grep -hF '[Elastic-run]' "$ASCEND_PROCESS_LOG_PATH"/debug/device-*/*.log > "$dir/${i}_${label}.events"
        grep -qF "threads=${label:1} graphs=41 resident=41" "$dir/${i}_${label}.events"
        grep -qF 'drained=1' "$dir/${i}_${label}.events"
        if grep -qF 'drained=0' "$dir/${i}_${label}.events"; then exit 3; fi
    fi
    grep '^CHECK ' "$log"
    echo "$tag $label $n PASS"
done
