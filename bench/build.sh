#!/usr/bin/env bash
# Run inside the host's CPU job. Requires CANN and an environment with the packages in env/.
set -eo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd -P)
: "${1:?Usage: bash bench/build.sh V|F|C}"
case "$1" in V|F|C) arm=$1;; *) exit 2;; esac
source "$ROOT/bench/env.sh" "build-$arm"
cd "$WORK/$arm"
sha256sum --quiet -c "$WORK/$arm.sha256"
mkdir -p build
pin=$(cat pto_isa.pin)
if [[ ! -d build/pto-isa && -n ${PTO_ISA_SRC:-} ]]; then
    [[ $(git -C "$PTO_ISA_SRC" rev-parse HEAD) == "$pin" ]]
    git clone -q --local --no-checkout "$PTO_ISA_SRC" build/pto-isa
    git -C build/pto-isa checkout -q --detach "$pin"
fi
if [[ ! -x .venv/bin/python ]]; then
    "${HBG_PYTHON:-python3}" -m venv --system-site-packages .venv
fi
source .venv/bin/activate
python -m pip install --no-cache-dir --disable-pip-version-check --no-build-isolation --no-deps \
    --config-settings=build.targets=build_package_a2a3 -e .
python -c 'import simpler.task_interface'
[[ $(git -C build/pto-isa rev-parse HEAD) == "$pin" ]]
sha256sum build/lib/a2a3/onboard/host_build_graph/lib*.so > "$WORK/logs/$arm.sha"
python -B "$ROOT/bench/prebuild.py"
echo "Built $arm and precompiled Qwen3-14B"
