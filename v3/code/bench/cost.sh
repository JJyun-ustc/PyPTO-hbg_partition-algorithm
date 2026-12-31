#!/usr/bin/env bash
# Independent full-process rotations. No timings are used in the main comparison.
set -eo pipefail
tag=${1:?tag}
variant=${2:?D}
dev=${!#}
[[ $# -ge 4 && $tag =~ ^[A-Za-z0-9_.-]+$ && $variant =~ ^D[012]$ && $dev == "${TASK_DEVICE:?}" && $dev =~ ^[0-9]+$ ]]
source "$(dirname "$0")/env.sh" "$tag"
dir=$WORK/logs/$tag
mkdir "$dir"
exec > >(tee "$dir/run.log") 2>&1
date -u
bash "$ROOT/bench/check_arch.sh" a2a3
cat "$TMPDIR"/onboard-arch-precheck-*.cache
echo "RUN tag=$tag version=$variant mode=overhead n=1 shape=m seed=1234 seq=3500 device=$dev"
i=0
for label in "${@:3:$#-3}";do
    i=$((i+1))
    [[ $label =~ ^[0-3][CD][46]$ ]]
    arm=${label:1}
    build=${arm:0:1}
    if [[ $build == D ]];then build=$variant;fi
    cd "$WORK/$build"
    sha256sum --quiet -c "$WORK/$build.sha256"
    sha256sum --quiet -c "$WORK/logs/$build.sha"
    digest=$(sha256sum "$WORK/logs/$build.sha" | cut -f1 -d' ')
    [[ -s "$WORK/gates/${digest}_${arm}_m" ]]
    folder="$dir/${i}_${label}"
    mkdir "$folder"
    cp "$WORK/logs/$build."{artifact,sha} "$folder/"
    cp "$WORK/tmp/fixture_1234_3500.pt.sha256" "$folder/"
    unset HBG_V2_MODE HBG_V2_PROBE HBG_V2_AUDIT_DIR
    if [[ $build == D* ]];then export HBG_V2_MODE=D;fi
    export ASCEND_PROCESS_LOG_PATH="$WORK/logs/ascend/$tag/$i" XDG_CACHE_HOME="$TMPDIR/cache_$build"
    mkdir -p "$ASCEND_PROCESS_LOG_PATH"
    echo "START $label $build"
    rc=0
    .venv/bin/python -B -u "$ROOT/bench/capture.py" "${label:0:1}" "$arm" verify "$dev" 1 1234 3500 "$folder" \
        >"$folder/stdout.log" 2>"$folder/stderr.log" || rc=$?
    cat "$folder"/{stdout,stderr}.log "$folder"/host*.log > "$folder/full.log" || true
    grep -hE '\[(Elastic-|V2-|HDS-|HBG-|ERROR|FATAL)|Config: threads=' "$ASCEND_PROCESS_LOG_PATH"/debug/device-*/*.log \
        >"$folder/events.log" || true
    if [[ $rc != 0 ]];then tail -18 "$folder/stderr.log";exit "$rc";fi
    grep -qF '[qwen] PASSED' "$folder/full.log"
    [[ $(grep -c '^CHECK .* PASS$' "$folder/stdout.log") == 3 && $(grep -c '^DIRECT .* PASS$' "$folder/stdout.log") == 3 ]]
    grep '^INSTRUMENT' "$folder/stdout.log"
    grep -F 'name=chip.run.runner_run.device_wall ' "$folder/full.log"
    echo "PASS $label $build"
done
date -u
echo "FINISHED $tag"
