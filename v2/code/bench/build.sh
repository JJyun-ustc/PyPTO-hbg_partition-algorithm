#!/usr/bin/env bash
set -eo pipefail
label=${1:?Use C F D0 D1 D2}
trial=${2:?new job name}
[[ $label =~ ^(C|F|D[012])$ && $trial =~ ^[a-zA-Z0-9_.-]+$ ]]
source "$(dirname "$0")/env.sh" "$trial"
mkdir "$WORK/logs/$trial"
exec > >(tee "$WORK/logs/$trial/build.log") 2>&1
date -u
cd "$ROOT"
git diff --check -- bench variants
case "$label" in
    C|F)
        if [[ -d $WORK/$label ]]; then
            python3 -B bench/materialize.py --check "$label"
        else
            python3 -B bench/materialize.py "$label"
        fi
        ;;
    *) python3 -B bench/variant.py "$label" ;;
esac
cd "$WORK/$label"
sha256sum --quiet -c "$WORK/$label.sha256"
cp "$WORK/$label.sha256" "$WORK/logs/$trial/sources.sha256"
mkdir -p build
pin=$(cat pto_isa.pin)
if [[ ! -d build/pto-isa ]]; then
    [[ $(git -C "$PTO_ISA_SRC" rev-parse HEAD) == "$pin" ]]
    git clone -q --local --no-hardlinks --no-checkout "$PTO_ISA_SRC" build/pto-isa
    git -C build/pto-isa checkout -q --detach "$pin"
fi
[[ $(git -C build/pto-isa rev-parse HEAD) == "$pin" ]]
[[ -z $(git -C build/pto-isa status --porcelain --untracked-files=no) ]]
if [[ ! -x .venv/bin/python ]]; then
    "${HBG_PYTHON:-python3}" -m venv --system-site-packages .venv
    if [[ -f $HBG_PTH ]];then
        cp "$HBG_PTH" .venv/lib/python*/site-packages/
    fi
fi
source .venv/bin/activate
python -V
c++ --version | head -1
cmake --version | head -1
ninja --version
python - <<'PY'
from importlib import metadata
import platform
print('platform',platform.machine())
for name in ('numpy','torch','scikit-build-core','cloudpickle','nanobind','cmake','ptoas','PyYAML','pip'):
    try:print(name,metadata.version(name))
    except metadata.PackageNotFoundError:print(name,'not packaged')
PY
time python -m pip install --no-cache-dir --disable-pip-version-check --no-build-isolation --no-deps \
    --config-settings=build.targets=build_package_a2a3 -e .
python -c 'import simpler.task_interface'
[[ $(git -C build/pto-isa rev-parse HEAD) == "$pin" ]]
sha256sum build/lib/a2a3/onboard/host_build_graph/lib*.so | tee "$WORK/logs/$label.sha"
time python -B "$ROOT/bench/prebuild.py"
key=$(cat "$WORK/logs/$label.artifact")
sha256sum "build/cache/kernels/$key/callable.bin" | tee -a "$WORK/logs/$label.sha"
cp "$WORK/logs/$label."{artifact,sha} "$WORK/logs/$trial"
date -u
echo "BUILT $label"
