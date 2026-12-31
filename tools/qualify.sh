#!/usr/bin/env bash
# Fresh worker and idle check per workload. No arm in this file is timed.
set -eo pipefail
cd "$(dirname "$0")/.."
root=$(pwd -P)
base=$(dirname "$root")
dest=$1
shift
[[ $dest == "$base/"* && $dest != *..* ]]
mkdir -p "$dest"
for key in "$@"; do
    case "$key" in
        O|F|C|D2|ZW2|U) label=$key; suite=qwen ;;
        stack|local|attention_graph|attention_flat|bgemm_graph|bgemm_flat) label=U; suite=$key ;;
        *) exit 2 ;;
    esac
    shape=$(python3 -c 'import json,sys;print(",".join(json.load(open("study/suite.json"))[sys.argv[1]]))' "$suite")
    test ! -e "$dest/$key"
    mkdir "$dest/$key"
    printf 'QUALIFY %s\n' "$key"
    if ! bash tools/onboard.sh bash tools/arm.sh "$label" "$shape" 4 0 matrix 2 "$dest/$key" "$suite" > "$dest/$key/card.log" 2>&1; then
        tail -12 "$dest/$key/card.log" |cut -c1-170
        exit 1
    fi
    tail -1 "$dest/$key/card.log" |cut -c1-100
done
