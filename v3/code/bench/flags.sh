#!/usr/bin/env bash
set -eo pipefail
tag=${1:?tag}
source "$(dirname "$0")/env.sh" "$tag"
"$WORK"/C/.venv/bin/python -B "$ROOT"/bench/flags.py "$@" | tee "$WORK/logs/flags-$tag.log"
cp "$WORK/logs/flags-$tag.log" "$WORK/logs/$tag/flags.log"
