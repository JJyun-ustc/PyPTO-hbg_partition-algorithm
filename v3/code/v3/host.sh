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
    flags=(-std=c++17 -pthread -Werror -Wall -Wextra -I"$src/src/common")
    f="$ROOT/v3/tests/protocol.cpp"
    g++ "${flags[@]}" -O2 "$f" -o "$TMPDIR/${arm}test"
    "$TMPDIR/${arm}test" | tee "$d/$arm.host.txt"
    g++ "${flags[@]}" -O1 -g -fno-omit-frame-pointer -fsanitize=undefined -fsanitize-undefined-trap-on-error -fno-sanitize-recover=all "$f" -o "$TMPDIR/$arm.ubsan"
    "$TMPDIR/$arm.ubsan" > "$d/$arm.ubsan.txt"
    grep -F 'HOST PROTOCOL PASS' "$d/$arm.ubsan.txt"
    # Distinguish a runtime which cannot even enter main from a test failure.
    echo 'int main(){return 0;}' > "$TMPDIR/empty.cpp"
    if [[ -f "$WORK/logs/testZFXd/tsan-unavailable.txt" && $tag != testZFXd ]]; then
        echo 'TSAN smoke unavailable, see testZFXd'
    elif g++ -g -fPIE -pie -fsanitize=thread "$TMPDIR/empty.cpp" -o "$TMPDIR/smoke" > "$d/$arm.tsan_compile.txt" 2>&1 &&
       TSAN_OPTIONS=halt_on_error=1 "$TMPDIR/smoke" > "$d/$arm.tsan_smoke.txt" 2>&1;then
        g++ "${flags[@]}" -O1 -g -fsanitize=thread -fPIE -pie "$f" -o "$TMPDIR/$arm.tsan"
        TSAN_OPTIONS=halt_on_error=1 "$TMPDIR/$arm.tsan" > "$d/$arm.tsan.txt" 2>&1
        grep 'HOST PROTOCOL PASS' "$d/$arm.tsan.txt"
        echo 'TSAN PASS'
    else
        rc=$?
        echo "TSAN unsupported on this host, empty program rc=$rc"
        head -3 "$d/$arm.tsan_smoke.txt" || true
        echo "empty TSAN probe exit=$rc" > "$d/tsan-unavailable.txt"
    fi
    # The memory check cannot certify happens-before. Keep separate receipts.
    libasan=$(g++ -print-file-name=libasan.so)
    if [[ -f "$libasan" ]];then
        rpath=$(dirname "$(readlink -f "$libasan")")
        flags+=(-Wl,-rpath,"$rpath")
    fi
    if g++ "${flags[@]}" -O1 -g -fno-omit-frame-pointer -fsanitize=address "$TMPDIR/empty.cpp" -o "$TMPDIR/smokeA" > "$d/$arm.asan_compile.txt" 2>&1 &&
       ASAN_OPTIONS=detect_leaks=0 "$TMPDIR/smokeA" > "$d/$arm.asan_smoke.txt" 2>&1;then
        g++ "${flags[@]}" -O1 -g -fno-omit-frame-pointer -fsanitize=address "$f" -o "$TMPDIR/$arm.asan"
        ASAN_OPTIONS=detect_leaks=0 "$TMPDIR/$arm.asan" > "$d/$arm.asan.txt" 2>&1
        grep 'HOST PROTOCOL PASS' "$d/$arm.asan.txt"
        echo 'ASAN PASS'
    else
        echo 'ASAN failed for an empty application. Checking with libstdc++ debug mode'
        g++ "${flags[@]}" -D_GLIBCXX_DEBUG -Og "$f" -o "$TMPDIR/$arm.debug"
        "$TMPDIR/$arm.debug" > "$d/$arm.debug.txt"
        grep 'HOST PROTOCOL PASS' "$d/$arm.debug.txt"
    fi
    python3 -B "$ROOT/v3/tests/orders.py" | tee "$d/$arm.orders.txt"
    lib="$src/build/lib/a2a3/onboard/host_build_graph/libaicpu_kernel.so"
    readelf -h "$lib" > "$d/$arm.elf.txt"
    if command -v objdump >/dev/null && objdump -d -C "$lib" > "$TMPDIR/$arm.asm";then
        awk '/^[[:xdigit:]]+ <.*>:$/{keep=($0 ~ /Scheduler(State|Context)::|GraphExecution|graph_execution_localize|AicpuExecutor::run/)} keep' "$TMPDIR/$arm.asm" > "$d/$arm.disasm.txt"
        echo "disassembly bytes $(wc -c < "$d/$arm.disasm.txt")"
    fi
    (cd "$src"; sha256sum --quiet -c "$WORK/logs/$arm.sha")
    echo "HOST ACCEPT $arm"
done
date -u
echo "HOST PASS $tag"
