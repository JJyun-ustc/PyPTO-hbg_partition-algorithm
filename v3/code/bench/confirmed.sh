#!/usr/bin/env bash
# One allocation, one shape. Independently started workers, no pip/compiler.
set -eo pipefail
tag=${1:?tag}
variant=${2:?variant}
mode=${3:?mode}
n=${4:?rounds}
key=${5:?shape}
dev=${!#}
[[ $# -ge 7 && $tag =~ ^[A-Za-z0-9_.-]+$ && $variant == V3 && $mode =~ ^(guard|trace[123]|audit|verify|bridge)$ ]]
[[ $n =~ ^[1-9][0-9]*$ && $dev == "${TASK_DEVICE:?}" && $dev =~ ^[0-9]+$ ]]
case "$key" in
    m) seed=1234; seq=3500 ;;
    s) seed=2027; seq=2049 ;;
    d) seed=7301; seq=2113 ;;
    w) seed=9413; seq=2057 ;;
    e) seed=13017; seq=3167; [[ $mode == guard && $n == 3 ]] ;;
    *) exit 2 ;;
esac
source "$(dirname "$0")/env.sh" "$tag"
dir=$WORK/logs/$tag
mkdir "$dir"
mkdir -p "$WORK/gates"
exec > >(tee "$dir/run.log") 2>&1
date -u
echo "RUN tag=$tag version=$variant mode=$mode n=$n shape=$key seed=$seed seq=$seq device=$dev"
bash "$ROOT/bench/check_arch.sh" a2a3
cat "$TMPDIR"/onboard-arch-precheck-*.cache
i=0
for label in "${@:6:$#-6}";do
    i=$((i+1))
    [[ $label =~ ^([CFD][46]|O4|R[45]|Z[A-Z0-9]+[46])$ ]] || exit 2
    arm="$label"
    build=${label:0:-1}
    if [[ $build == D ]];then build=D2;fi
    cd "$WORK/$build"
    sha256sum --quiet -c "$WORK/$build.sha256"
    sha256sum --quiet -c "$WORK/logs/$build.sha"
    digest=$(sha256sum "$WORK/logs/$build.sha" | cut -f1 -d' ')
    comparator=$(cd "$ROOT/bench" && sha256sum guard.py all_layers.py layered.py paired.py | sha256sum | cut -f1 -d' ')
    gate="$WORK/gates/safe_${digest}_${arm}_${comparator}_${key}"
    [[ $mode == verify && $n -ge 65 ]]
    script=paired_setup.py
    if [[ $mode == bridge ]];then script=sandwich.py;fi
    if [[ $mode == guard ]];then
        script=guard.py
    else
        for previous in m s d w e;do
            file="$WORK/gates/safe_${digest}_${arm}_${comparator}_${previous}"
            [[ -s $file ]] || { echo "Missing guard approval for $label $previous"; exit 2; }
            approval=$(cat "$file")
            [[ -s "$approval/accepted.sha256" ]]
            (cd "$approval";sha256sum --quiet -c accepted.sha256)
            grep -qF "FINISHED $(basename "$(dirname "$approval")")" "$approval/../run.log"
        done
    fi
    folder="$dir/${i}_${label}"
    mkdir "$folder"
    cp "$WORK/logs/$build."{artifact,sha} "$folder/"
    cp "$WORK/tmp/fixture_${seed}_${seq}.pt.sha256" "$folder/"
    echo "$comparator" > "$folder/comparator.txt"
    sha256sum build/lib/a2a3/onboard/host_build_graph/aicore_kernel.o > "$folder/executor.sha256"
    (cd "$ROOT/bench" && sha256sum paired_setup.py confirmed.sh) > "$folder/launcher.sha256"
    unset HBG_V2_MODE HBG_V2_PROBE HBG_V2_AUDIT_DIR HBG3_ARCHIVE_TRACE
    if [[ $mode == trace* || $mode == audit ]];then export HBG3_ARCHIVE_TRACE=1;fi
    if [[ $build == D* ]];then
        export HBG_V2_MODE="${arm:0:1}"
        if [[ $mode == audit ]];then
            export HBG_V2_PROBE=1
        fi
    fi
    export ASCEND_PROCESS_LOG_PATH="$WORK/logs/ascend/$tag/$i"
    export XDG_CACHE_HOME="$TMPDIR/cache_$build"
    mkdir -p "$ASCEND_PROCESS_LOG_PATH"
    echo "START $label $build"
    log="$folder/stdout.log"
    rc=0
    .venv/bin/python -B -u "$ROOT/bench/$script" "$arm" "$mode" "$dev" "$n" "$seed" "$seq" "$folder" \
        >"$log" 2>"$folder/stderr.log" || rc=$?
    cat "$log" "$folder/stderr.log" > "$folder/full.log"
    if [[ $mode == bridge ]];then cat "$folder"/host.*.log >> "$folder/full.log";fi
    grep -hE '\[(Elastic-|V2-|V3-|HDS-|HBG-|ERROR|FATAL)|Config: threads=' "$ASCEND_PROCESS_LOG_PATH"/debug/device-*/*.log \
        >"$folder/events.log" || true
    if [[ $rc != 0 ]];then
        echo "RUNNER FAILED rc=$rc $label"
        tail -18 "$log";tail -16 "$folder/stderr.log";exit "$rc"
    fi
    [[ $(grep -Ec "^SETUP [0-9]+ [0-9]+ [0-9]+$" "$log") == 1 ]]
    grep -qF '[qwen] PASSED' "$folder/full.log"
    grep -qF 'verified prebuilt callable' "$folder/full.log"
    checks=3
    if [[ $mode == guard ]];then checks=$((n*3));fi
    [[ $(grep -c '^CHECK .* PASS$' "$log") == "$checks" && $(grep -c '^DIRECT .* PASS$' "$log") == "$checks" ]]
    if grep -qE 'Traceback|READY_QUEUE_OVERFLOW|Golden mismatch|aclrtSynchronizeStream failed' "$folder/full.log";then exit 2;fi
    if [[ $mode == bridge ]];then [[ $(grep -c "^BRIDGE " "$log") == "$n" ]];fi
    if [[ $mode == verify || $mode == guard || $mode == bridge ]];then
        [[ $(grep -cF 'name=chip.run.runner_run.device_wall ' "$folder/full.log") == "$n" ]]
        [[ $(grep -cF 'name=chip.run ' "$folder/full.log") == "$n" ]]
    else
        [[ $(grep -cF "Config: threads=${arm: -1}, cores=72," "$folder/events.log") == "$n" ]]
        if [[ $build == C || $build == D2 ]];then
            [[ $(grep -cF "threads=${arm: -1} graphs=41 resident=41" "$folder/events.log") -ge "$n" ]]
            grep -qF 'drained=1' "$folder/events.log"
            if grep -qF 'drained=0' "$folder/events.log";then exit 3;fi
        fi
        if [[ $build == D2 ]];then
            probes=0
            if [[ $mode == gold || $mode == audit ]];then probes=40;fi
            [[ $(grep -cF "[V2-check] ext=40 probes=$probes " "$folder/events.log") -ge "$n" ]]
        fi
    fi
    if [[ $mode == guard ]];then
        [[ $(grep -cF 'KVtouched=poison' "$log") == "$n" && $(grep -cF 'bits_equal=1' "$log") == "$((n*2))" ]]
        if [[ $key == e ]]; then grep -q 'DIRECTED relocated input-output prior-preserved' "$log";fi
        (cd "$folder";sha256sum *.artifact *.sha fixture_*.pt.sha256 comparator.txt stdout.log round_*/*.i16 > accepted.sha256)
        printf '%s\n' "$folder" > "$gate"
    fi
    grep -E '^CHECK |^DIRECT |^HBM ' "$log" | tail -9
    (cd "$WORK/$build"; sha256sum --quiet -c "$folder/executor.sha256")
    echo "PASS $label $mode $n"
done
date -u
echo "FINISHED $tag"
