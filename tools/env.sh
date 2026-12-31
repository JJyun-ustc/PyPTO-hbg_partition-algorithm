#!/usr/bin/env bash
set -eo pipefail
export PACK=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
export LAB=$(dirname "$PACK")
source /data/hbg/activate.sh
cd "$PACK"
export TMPDIR="$LAB/tmp" PIP_CACHE_DIR="$LAB/tmp/pip"
export XDG_CACHE_HOME="$LAB/tmp/cache" ASCEND_CACHE_PATH="$LAB/tmp/ascend"
export ASCEND_PROCESS_LOG_PATH="$LAB/logs/ascend" TORCH_HOME="$LAB/tmp/torch"
export CMAKE_BUILD_PARALLEL_LEVEL=6
export PYTHONDONTWRITEBYTECODE=1 PYTHONNOUSERSITE=1
mkdir -p "$TMPDIR" "$PIP_CACHE_DIR" "$XDG_CACHE_HOME" "$ASCEND_CACHE_PATH" "$ASCEND_PROCESS_LOG_PATH" "$LAB/build"
