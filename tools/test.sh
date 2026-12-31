#!/usr/bin/env bash
set -eo pipefail
source "$(dirname "$0")/env.sh"
common=simpler/src/common
src="$common/host_build_graph/host/prg"
for build in optimized sanitized; do
    flags=(-O2)
    if [[ $build == sanitized ]]; then
        san="$LAB/build/sanitizers"
        if [[ ! -f $(g++ -print-file-name=libasan.so) || ! -f $(g++ -print-file-name=libubsan.so) ]]; then
            if [[ ! -f "$san/libasan.so" || ! -f "$san/libubsan.so" ]]; then
                python tools/sanitizers.py
            fi
            export LIBRARY_PATH="$san:${LIBRARY_PATH:-}" LD_LIBRARY_PATH="$san:${LD_LIBRARY_PATH:-}"
        fi
        flags=(-O1 -g -fno-omit-frame-pointer -fsanitize=address,undefined -fno-sanitize-recover=all)
    fi
    target="$LAB/build/prg-unit-$build"
    g++ -std=c++17 -pthread -I "$common" -Wall -Wextra -Werror "${flags[@]}" \
        tests/prg_contract_test.cpp "$src"/{compiler,liveness,verify}.cpp -o "$target"
    echo "$build"
    "$target"
done
