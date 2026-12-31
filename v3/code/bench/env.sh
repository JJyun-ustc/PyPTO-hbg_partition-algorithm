# Source from scripts running inside one task-submit allocation.
set -eo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
WORK=$ROOT/work
[[ $1 =~ ^[a-zA-Z0-9_.-]+$ ]]
export TMPDIR="$WORK/tmp/$1"
export XDG_CACHE_HOME="$TMPDIR/cache" ASCEND_CACHE_PATH="$TMPDIR/ascend"
export ASCEND_PROCESS_LOG_PATH="$WORK/logs/ascend/$1" TORCH_HOME="$TMPDIR/torch"
export PYTHONDONTWRITEBYTECODE=1
mkdir -p "$TMPDIR" "$WORK/logs" "$WORK/audit" "$ASCEND_CACHE_PATH" "$ASCEND_PROCESS_LOG_PATH"
if [[ -f "$ROOT/env/site.local.sh" ]]; then
    source "$ROOT/env/site.local.sh"
elif command -v pypto-setup >/dev/null; then
    eval "$(pypto-setup --export)"
    source "$ASCEND_HOME_PATH/set_env.sh"
fi
: "${ASCEND_HOME_PATH:?Initialize the CANN toolkit first}"
export TMPDIR="$WORK/tmp/$1"
export PYTHONNOUSERSITE=1 OMP_NUM_THREADS=4 OPENBLAS_NUM_THREADS=4 MKL_NUM_THREADS=4 TORCH_NUM_THREADS=4
export CMAKE_BUILD_PARALLEL_LEVEL=6
export PTO_ISA_SRC="${PTO_ISA_SRC:-$ROOT/../deps/pto-isa}"
export PTO_ISA_SWITCH="${PTO_ISA_SWITCH:-$ROOT/../deps/pto-materialize.git}"
export HBG_PTH="${HBG_PTH:-}"
unset HBG_V2_MODE HBG_V2_AUDIT_DIR HBG_V2_PROBE
set -u
