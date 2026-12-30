#!/usr/bin/env bash
# One allocation, one shape. Independently started workers, no pip/compiler.
set -eo pipefail
tag=${1:?tag}
variant=${2:?variant}
mode=${3:?mode}
n=${4:?rounds}
key=${5:?shape}
dev=${!#}
[[ $# -ge 7 && $tag =~ ^[A-Za-z0-9_.-]+$ && $variant =~ ^D2$ && $mode =~ ^(gold|verify)$ ]]
[[ $n =~ ^[1-9][0-9]*$ && $dev == "${TASK_DEVICE:?}" && $dev =~ ^[0-9]+$ ]]
case "$key" in
    m) seed=1234; seq=3500 ;;
    s) seed=2027; seq=2049 ;;
    d) seed=7301; seq=2113 ;;
    w) seed=9413; seq=2057 ;;
    *) exit 2 ;;
esac
source "$(dirname "$0")/../bench/env.sh" "$tag"
dir=$WORK/logs/$tag
mkdir "$dir"
mkdir -p "$WORK/native_gates"
exec > >(tee "$dir/run.log") 2>&1
date -u
echo "RUN tag=$tag version=$variant mode=$mode n=$n shape=$key seed=$seed seq=$seq device=$dev"
bash "$ROOT/bench/check_arch.sh" a2a3
cat "$TMPDIR"/onboard-arch-precheck-*.cache
# Upstream changed device-phase tracing from opt-out to opt-in.
# Use the identical explicit setting for every arm in the cross-revision suite.
if [[ $tag == onu* && $mode == verify ]];then
    export SIMPLER_DEVICE_STRACE_ENABLE=1
    echo "SIMPLER_DEVICE_STRACE_ENABLE=1"
fi
sha256sum --quiet -c "$WORK/tmp/fixture_${seed}_${seq}.pt.sha256"
i=0
for label in "${@:6:$#-6}";do
    i=$((i+1))
    [[ $label =~ ^([OSVU]4|[CFD][46]|R[45]|L5)$ ]] || exit 2
    arm=${label: -2}
    build=${arm:0:1}
    if [[ $build == D ]];then build=$variant;fi
    cd "$WORK/$build"
    sha256sum --quiet -c "$WORK/$build.sha256"
    sha256sum --quiet -c "$WORK/logs/$build.sha"
    digest=$(sha256sum "$WORK/logs/$build.sha" | cut -f1 -d' ')
    fhash=$(cut -f1 -d' ' "$WORK/tmp/fixture_${seed}_${seq}.pt.sha256")
    gate="$WORK/native_gates/${digest}_${arm}_${key}_${fhash}"
    if [[ $mode != gold ]];then
        [[ -s $gate && -s "$(cat "$gate")/stdout.log" ]] || { echo "Missing exact gold approval for $label $key";exit 2; }
    fi
    folder="$dir/${i}_${label}"
    mkdir "$folder"
    cp "$WORK/logs/$build."{artifact,sha} "$folder/"
    cp "$WORK/tmp/fixture_${seed}_${seq}.pt.sha256" "$folder/"
    unset HBG_V2_MODE HBG_V2_PROBE HBG_V2_AUDIT_DIR
    if [[ $build == D* ]];then
        export HBG_V2_MODE="${arm:0:1}"
        if [[ $mode == gold ]];then
            export HBG_V2_PROBE=1
        fi
        if [[ $mode == gold ]];then
            mkdir "$folder/model"
            export HBG_V2_AUDIT_DIR="$folder/model"
        fi
    fi
    export ASCEND_PROCESS_LOG_PATH="$WORK/logs/ascend/$tag/$i"
    export XDG_CACHE_HOME="$TMPDIR/cache_$build"
    mkdir -p "$ASCEND_PROCESS_LOG_PATH"
    echo "START $label $build"
    log="$folder/stdout.log"
    rc=0
    .venv/bin/python -B -u "$ROOT/native/combined.py" "$arm" "$mode" "$dev" "$n" "$seed" "$seq" "$folder" \
        >"$log" 2>"$folder/stderr.log" || rc=$?
    cat "$log" "$folder/stderr.log" > "$folder/full.log"
    grep -hE '\[(Elastic-|V2-|HDS-|HBG-|ERROR|FATAL)|Config: threads=' "$ASCEND_PROCESS_LOG_PATH"/debug/device-*/*.log \
        >"$folder/events.log" || true
    if [[ $rc != 0 ]];then
        echo "RUNNER FAILED rc=$rc $label"
        tail -18 "$log";tail -16 "$folder/stderr.log";exit "$rc"
    fi
    grep -qF '[qwen] PASSED' "$folder/full.log"
    grep -qF 'verified prebuilt callable' "$folder/full.log"
    checks=3
    if [[ $mode == gold ]];then checks=$((n*3));fi
    [[ $(grep -c '^CHECK .* PASS$' "$log") == "$checks" && $(grep -c '^DIRECT .* PASS$' "$log") == "$checks" ]]
    if grep -qE 'Traceback|READY_QUEUE_OVERFLOW|Golden mismatch|aclrtSynchronizeStream failed' "$folder/full.log";then exit 2;fi
    if [[ $mode == verify ]];then
        [[ $(grep -cF 'name=chip.run.runner_run.device_wall ' "$folder/full.log") == "$n" ]]
        [[ $(grep -cF 'name=chip.run ' "$folder/full.log") == "$n" ]]
    else
        [[ $(grep -cF "Config: threads=${arm:1}, cores=72," "$folder/events.log") == "$n" ]]
        if [[ $build == C || $build == D2 ]];then
            [[ $(grep -cF "threads=${arm:1} graphs=41 resident=41" "$folder/events.log") -ge "$n" ]]
            grep -qF 'drained=1' "$folder/events.log"
            if grep -qF 'drained=0' "$folder/events.log";then exit 3;fi
        fi
        if [[ $build == D2 ]];then
            [[ $(grep -cF "[V2-check] ext=40 probes=40 " "$folder/events.log") -ge "$n" ]]
        fi
    fi
    grep -E '^CHECK |^DIRECT |^HBM ' "$log" | tail -9
    echo "PASS $label $mode $n"
done
date -u
echo "FINISHED $tag"
