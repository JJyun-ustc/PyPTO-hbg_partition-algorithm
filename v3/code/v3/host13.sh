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
    python3 -B "$ROOT/v3/tests/pipe.py" "$src" "$arm" | tee "$d/$arm.pipe.txt"
    flags=(-std=c++17 -pthread -Werror -Wall -Wextra -I"$src/src/common")
    cfg="$src/src/common/host_build_graph/v3_config.h"
    tune=$(awk '/^#define V3_TUNE /{print $3}' "$cfg")
    pass=$(awk '/^#define V3_PASS /{print $3}' "$cfg")
    [[ $tune =~ ^[0-9]+$ && $pass =~ ^[0-9]+$ ]]
    width=32
    if (( tune & 2 ));then width=48; fi
    python3 -B "$ROOT/v3/tests/heads.py" "$src" "$width" | tee "$d/$arm.heads.txt"
    if (( tune & 12 ));then
        cut=$(( (tune >> 2) & 3 ))
        pieces=$(( cut%3+1 ))
        srcp="$src/examples/a2a3/tensormap_and_ringbuffer/qwen3_14b_decode/kernels/vendor/paged_attention_cce"
        python3 -B "$ROOT/v3/tests/terminal_math.py" "$src" "$pieces" | tee "$d/$arm.merge.txt"
        u="$ROOT/v3/tests/terminal.cpp"
        g++ "${flags[@]}" -isystem "$srcp" -O2 "$u" -o "$TMPDIR/$arm.tail"
        "$TMPDIR/$arm.tail" "$pieces" | tee "$d/$arm.tail.txt"
        g++ "${flags[@]}" -isystem "$srcp" -O1 -g -fsanitize=undefined -fsanitize-undefined-trap-on-error -fno-sanitize-recover=all "$u" -o "$TMPDIR/$arm.tailub"
        "$TMPDIR/$arm.tailub" "$pieces" | tee "$d/$arm.tailub.txt"
        cmp "$d/$arm.tail.txt" "$d/$arm.tailub.txt"
    fi
    f="$ROOT/v3/tests/mflush.cpp"
    g++ "${flags[@]}" -O2 "$f" -o "$TMPDIR/${arm}test"
    "$TMPDIR/${arm}test" | tee "$d/$arm.host.txt"
    g++ "${flags[@]}" -O1 -g -fno-omit-frame-pointer -fsanitize=undefined -fsanitize-undefined-trap-on-error -fno-sanitize-recover=all "$f" -o "$TMPDIR/$arm.ubsan"
    "$TMPDIR/$arm.ubsan" > "$d/$arm.ubsan.txt"
    grep -F 'HOST PROTOCOL PASS' "$d/$arm.ubsan.txt"
    grep -F 'CLOSE PASS' "$d/$arm.ubsan.txt"
    grep -F 'ORDERED PASS' "$d/$arm.ubsan.txt"
    altdir=$(dirname "$(readlink -f "$(g++ -print-file-name=libasan.so)")")
    if [[ -f $altdir/libtsan.so.0 ]];then
        g++ "${flags[@]}" -O1 -g -fsanitize=thread -fPIE -pie -Wl,-rpath,"$altdir" "$f" -o "$TMPDIR/$arm.tsan"
        TSAN_OPTIONS=halt_on_error=1 "$TMPDIR/$arm.tsan" > "$d/$arm.tsan.txt" 2>&1
        grep 'HOST PROTOCOL PASS' "$d/$arm.tsan.txt"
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
    if grep -q '^#define V3_CACHE 1' "$cfg" || (( pass & (4 | 32 | 64) ));then
        common=$src/src/common
        extra=(-I"$common/platform/include" -I"$common/task_interface" -I"$common/log/include"
               -I"$common/host_build_graph" -I"$src/src/a2a3/platform/include"
               -I"$src/src/a2a3/runtime/host_build_graph" -I"$src/src" -I"$common/utils"
               -Wno-error -Wno-class-memaccess)
        extra2=(-ffunction-sections -fdata-sections -Wl,--gc-sections)
        if (( pass & 32 ));then
            exact="$ROOT/v3/tests/exact.cpp"
            verify_exact() {
                local kind=$1
                shift
                g++ "${flags[@]}" "${extra[@]}" "${extra2[@]}" "$@" "$exact" -o "$TMPDIR/$arm.$kind"
                ASAN_OPTIONS=detect_leaks=0 TSAN_OPTIONS=halt_on_error=1 "$TMPDIR/$arm.$kind" | tee "$d/$arm.$kind.txt"
                grep -q 'EXACT PASS' "$d/$arm.$kind.txt"
            }
            verify_exact exact -O2
            verify_exact exactub -O1 -g -fsanitize=undefined -fsanitize-undefined-trap-on-error -fno-sanitize-recover=all
            if [[ -f $d/$arm.asan.txt ]];then verify_exact exactas -O1 -g -fsanitize=address; fi
            if [[ -f $altdir/libtsan.so.0 ]];then
                verify_exact exactts -O1 -g -fsanitize=thread -fPIE -pie -Wl,-rpath,"$altdir"
            fi
        fi
        if (( pass & 64 ));then
            defer="$ROOT/v3/tests/deferred.cpp"
            verify_deferred() {
                local kind=$1
                shift
                g++ "${flags[@]}" "${extra[@]}" "${extra2[@]}" "$@" "$defer" -o "$TMPDIR/$arm.$kind"
                ASAN_OPTIONS=detect_leaks=0 TSAN_OPTIONS=halt_on_error=1 "$TMPDIR/$arm.$kind" | tee "$d/$arm.$kind.txt"
                grep -q 'DEFER PASS' "$d/$arm.$kind.txt"
            }
            verify_deferred defer -O2
            verify_deferred deferub -O1 -g -fsanitize=undefined -fsanitize-undefined-trap-on-error -fno-sanitize-recover=all
            if [[ -f $d/$arm.asan.txt ]];then verify_deferred deferas -O1 -g -fsanitize=address; fi
            if [[ -f $altdir/libtsan.so.0 ]];then
                verify_deferred deferts -O1 -g -fsanitize=thread -fPIE -pie -Wl,-rpath,"$altdir"
            fi
        fi
        if (( pass & 4 ));then
            la=("$ROOT/v3/tests/lifetime.cpp" "$common/host_build_graph/host/tensormap.cpp")
            g++ "${flags[@]}" "${extra[@]}" "${extra2[@]}" -O2 "${la[@]}" -o "$TMPDIR/$arm.life"
            "$TMPDIR/$arm.life" | tee "$d/$arm.lifetime.txt"
            g++ "${flags[@]}" "${extra[@]}" "${extra2[@]}" -O1 -g -fsanitize=undefined -fsanitize-undefined-trap-on-error -fno-sanitize-recover=all "${la[@]}" -o "$TMPDIR/$arm.lu"
            "$TMPDIR/$arm.lu" | tee "$d/$arm.lifeub.txt"
            if [[ -f $d/$arm.asan.txt ]];then
                g++ "${flags[@]}" "${extra[@]}" "${extra2[@]}" -O1 -g -fsanitize=address "${la[@]}" -o "$TMPDIR/$arm.las"
                ASAN_OPTIONS=detect_leaks=0 "$TMPDIR/$arm.las" | tee "$d/$arm.lifeasan.txt"
            fi
        fi
        if (( pass & 8 ));then
            seed="$ROOT/v3/tests/seed_link.cpp"
            g++ "${flags[@]}" "${extra[@]}" -O2 "$seed" -o "$TMPDIR/$arm.init"
            "$TMPDIR/$arm.init" | tee "$d/$arm.seed.txt"
            g++ "${flags[@]}" "${extra[@]}" -O1 -g -fsanitize=undefined -fsanitize-undefined-trap-on-error -fno-sanitize-recover=all "$seed" -o "$TMPDIR/$arm.su"
            "$TMPDIR/$arm.su" | tee "$d/$arm.seedub.txt"
        fi
    fi
    if grep -q '^#define V3_CACHE 1' "$cfg";then
        u="$ROOT/v3/tests/archive.cpp"
        g++ "${flags[@]}" "${extra[@]}" -O2 "$u" -o "$TMPDIR/$arm.slot"
        "$TMPDIR/$arm.slot" | tee "$d/$arm.archive.txt"
        if [[ -f $altdir/libtsan.so.0 ]];then
            g++ "${flags[@]}" "${extra[@]}" -O1 -g -fsanitize=thread -fPIE -pie "$u" -o "$TMPDIR/$arm.slot_tsan"
            TSAN_OPTIONS=halt_on_error=1 "$TMPDIR/$arm.slot_tsan" > "$d/$arm.archivetsan.txt" 2>&1
            grep 'V3 ARCHIVE PASS' "$d/$arm.archivetsan.txt"
        fi
    fi
    python3 -B "$ROOT/v3/tests/orders.py" | tee "$d/$arm.orders.txt"
    if grep -Eq '^#define V3_(STATIC|YIELD) 1' "$src/src/common/host_build_graph/v3_config.h";then
        f="$ROOT/v3/tests/region.cpp"
        g++ "${flags[@]}" -O2 "$f" -o "$TMPDIR/$arm.region"
        "$TMPDIR/$arm.region" | tee "$d/$arm.region.txt"
        g++ "${flags[@]}" -O1 -g -fsanitize=undefined -fsanitize-undefined-trap-on-error "$f" -o "$TMPDIR/$arm.ru"
        "$TMPDIR/$arm.ru" > "$d/$arm.regub.txt"
        grep 'REGION PASS' "$d/$arm.regub.txt"
        if [[ -f $altdir/libtsan.so.0 ]];then
            g++ "${flags[@]}" -O1 -g -fsanitize=thread -fPIE -pie -Wl,-rpath,"$altdir" "$f" -o "$TMPDIR/$arm.rt"
            TSAN_OPTIONS=halt_on_error=1 "$TMPDIR/$arm.rt" > "$d/$arm.regtsan.txt" 2>&1
            grep 'REGION PASS' "$d/$arm.regtsan.txt"
        fi
    fi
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
