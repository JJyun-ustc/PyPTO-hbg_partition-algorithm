#!/usr/bin/env bash
# Host protocol tests only. Always invoked by task-submit --no-device.
set -eo pipefail
ulimit -c 0
tag=${1:?job}
source "$(dirname "$0")/../bench/env.sh" "$tag"
shift
test $# -ge 1
d=$WORK/logs/$tag
mkdir "$d"
exec > >(tee "$d/tests.log") 2>&1
date -u
for arm in "$@";do
    [[ $arm =~ ^Z[A-Z0-9]+$ ]]
    src=$WORK/$arm
    (cd "$src" && sha256sum --quiet -c "$src.sha256" && sha256sum --quiet -c "$WORK/logs/$arm.sha")
    python3 -B "$ROOT/v3/make.py" "$arm" --check
    echo "BEGIN tests $arm"
    common=$src/src/common
    flags=(-std=c++17 -pthread -Wall -Wextra -I"$common" -I"$common/platform/include" -I"$common/task_interface"
           -I"$common/log/include" -I"$common/host_build_graph" -I"$src/src/a2a3/platform/include"
           -I"$src/src/a2a3/runtime/host_build_graph" -I"$src/src" -I"$common/utils" -Wno-class-memaccess)
    f="$ROOT/v3/tests/observe_plus.cpp"
    deps="$common/task_interface/assert_compat.cpp"
    g++ "${flags[@]}" -O2 "$f" "$deps" -o "$TMPDIR/${arm}test"
    "$TMPDIR/${arm}test" | tee "$d/$arm.host.txt"
    g++ "${flags[@]}" -O1 -g -fno-omit-frame-pointer -fsanitize=undefined -fsanitize-undefined-trap-on-error -fno-sanitize-recover=all "$f" "$deps" -o "$TMPDIR/$arm.ubsan"
    "$TMPDIR/$arm.ubsan" > "$d/$arm.ubsan.txt"
    grep -F 'OBSERVER PASS' "$d/$arm.ubsan.txt"
    altdir=$(dirname "$(readlink -f "$(g++ -print-file-name=libasan.so)")")
    if [[ -f $altdir/libtsan.so.0 ]];then
        g++ "${flags[@]}" -O1 -g -fsanitize=thread -fPIE -pie -Wl,-rpath,"$altdir" "$f" "$deps" -o "$TMPDIR/$arm.tsan"
        TSAN_OPTIONS=halt_on_error=1 "$TMPDIR/$arm.tsan" > "$d/$arm.tsan.txt" 2>&1
        grep 'OBSERVER PASS' "$d/$arm.tsan.txt"
        echo 'TSAN PASS'
    else
        echo 'No alternate TSAN runtime. Check site with inspect.sh'
    fi
    echo 'int main(){return 0;}' > "$TMPDIR/empty.cpp"
    # The memory check cannot certify happens-before. Keep separate receipts.
    libasan=$(g++ -print-file-name=libasan.so)
    if [[ -f "$libasan" ]];then
        rpath=$(dirname "$(readlink -f "$libasan")")
        flags+=(-Wl,-rpath,"$rpath")
    fi
    if g++ "${flags[@]}" -O1 -g -fno-omit-frame-pointer -fsanitize=address "$TMPDIR/empty.cpp" -o "$TMPDIR/smokeA" > "$d/$arm.asan_compile.txt" 2>&1 &&
       ASAN_OPTIONS=detect_leaks=0 "$TMPDIR/smokeA" > "$d/$arm.asan_smoke.txt" 2>&1;then
        g++ "${flags[@]}" -O1 -g -fno-omit-frame-pointer -fsanitize=address "$f" "$deps" -o "$TMPDIR/$arm.asan"
        ASAN_OPTIONS=detect_leaks=0 "$TMPDIR/$arm.asan" > "$d/$arm.asan.txt" 2>&1
        grep 'OBSERVER PASS' "$d/$arm.asan.txt"
        echo 'ASAN PASS'
    else
        echo 'ASAN failed for an empty application. Checking with libstdc++ debug mode'
        g++ "${flags[@]}" -D_GLIBCXX_DEBUG -Og "$f" "$deps" -o "$TMPDIR/$arm.debug"
        "$TMPDIR/$arm.debug" > "$d/$arm.debug.txt"
        grep 'OBSERVER PASS' "$d/$arm.debug.txt"
    fi
    lib="$src/build/lib/a2a3/onboard/host_build_graph/libaicpu_kernel.so"
    readelf -h "$lib" > "$d/$arm.elf.txt"
    if command -v objdump >/dev/null && objdump -d -C "$lib" > "$TMPDIR/$arm.asm";then
        awk '/^[[:xdigit:]]+ <.*>:$/{keep=($0 ~ /Scheduler(State|Context)::|GraphExecution|graph_execution_localize|get_sys_cnt_aicpu|AicpuExecutor::run/)} keep' "$TMPDIR/$arm.asm" > "$d/$arm.disasm.txt"
        echo "disassembly bytes $(wc -c < "$d/$arm.disasm.txt")"
    fi
    (cd "$src"; sha256sum --quiet -c "$WORK/logs/$arm.sha")
    echo "HOST ACCEPT $arm"
done
date -u
echo "HOST PASS $tag"
