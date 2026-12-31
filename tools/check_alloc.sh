#!/usr/bin/env bash
# Trace every CPU thread throughout the actual worker.run, including the cold invocation.
set -eo pipefail
cd "$(dirname "$0")/.."
root=$(pwd -P)
base=$(dirname "$root")
dest=$1
shift
[[ $dest == "$base/"* && $dest != *..* ]]
mkdir -p "$dest"
for suite in "$@"; do
    case "$suite" in
        qwen) shape=m; rounds=4 ;;
        stack) shape=all; rounds=5 ;;
        local) shape=0,native,32; rounds=4 ;;
        attention_graph) shape=short,many; rounds=6 ;;
        bgemm_graph) shape=16x2x4x1,128x2x32x4,128x2x250x4; rounds=6 ;;
        *) exit 2 ;;
    esac
    test ! -e "$dest/$suite"
    mkdir "$dest/$suite"
    printf 'PROBE %s\n' "$suite"
    if ! bash tools/onboard.sh bash tools/arm.sh U "$shape" 6 3 alloc "$rounds" "$dest/$suite" "$suite" > "$dest/$suite/card.log" 2>&1; then
        tail -12 "$dest/$suite/card.log" |cut -c1-170
        exit 1
    fi
    manifest=$suite
    if [[ $suite == qwen ]]; then manifest=U; fi
    python3 -B tools/alloc_decode.py "$dest/$suite" "$manifest" > "$dest/$suite/sites.txt"
    grep '^RUN' "$dest/$suite/sites.txt" |cut -d' ' -f1-5
done
