#!/usr/bin/env bash
set -eo pipefail
cd "$(dirname "$0")"/../..
bash code/v3/build.sh "$@"
python3 -B code/v3/compact.py "$1" | tee "code/work/logs/$2/fit.txt"
echo "BUILT-FIT $1"
