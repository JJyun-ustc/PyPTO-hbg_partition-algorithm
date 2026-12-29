# Sourced by the single-job scripts. CANN must be initialized in this shell.
if [[ -f $ROOT/env/site.local.sh ]]; then source "$ROOT/env/site.local.sh"; fi
WORK=$ROOT/work
: "${ASCEND_HOME_PATH:?Initialize the CANN toolkit environment first}"
export TMPDIR="$WORK/tmp/$1"
export XDG_CACHE_HOME="$TMPDIR/cache" ASCEND_CACHE_PATH="$TMPDIR/ascend"
export ASCEND_PROCESS_LOG_PATH="$WORK/logs/ascend/$1" TORCH_HOME="$TMPDIR/torch"
export PYTHONDONTWRITEBYTECODE=1 PYTHONNOUSERSITE=1
export OMP_NUM_THREADS=4 OPENBLAS_NUM_THREADS=4 MKL_NUM_THREADS=4 TORCH_NUM_THREADS=4
export CMAKE_BUILD_PARALLEL_LEVEL=6
mkdir -p "$TMPDIR" "$WORK/logs" "$ASCEND_PROCESS_LOG_PATH" "$ASCEND_CACHE_PATH"
set -u
