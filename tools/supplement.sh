#!/usr/bin/env bash
# Separate counter study. Never run concurrently with a timing worker.
set -eo pipefail
source "$(dirname "$0")/env.sh"
folder=$1
shift
[[ $folder == "$LAB/"* && $folder != *..* ]]
mkdir -p "$folder"
for point in "$@"; do
    case "$point" in
        m3)      suite=qwen; shape=m; budget=6; level=3 ;;
        m0)      suite=qwen; shape=m; budget=4; level=0 ;;
        large)   suite=bgemm_graph; shape=128x2x32x128; budget=6; level=3 ;;
        small)   suite=bgemm_graph; shape=128x2x32x1; budget=6; level=3 ;;
        *)       exit 2 ;;
    esac
    dest="$folder/$point"
    mkdir "$dest"
    printf 'PROFILE %s\n' "$point"
    if ! bash tools/onboard.sh bash tools/arm.sh U "$shape" "$budget" "$level" profile 107 "$dest" "$suite" > "$dest/card.log" 2>&1; then
        tail -12 "$dest/card.log" |cut -c1-145
        exit 1
    fi
    tail -1 "$dest/card.log"
done
