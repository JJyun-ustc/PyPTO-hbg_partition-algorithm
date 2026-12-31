#!/usr/bin/env bash
# Install a self-contained editable A2/A3 package. No step needs an NPU.
set -eo pipefail
source "$(dirname "$0")/env.sh"
for label in "$@"; do
    case "$label" in
        U) tree="$PACK/simpler" ;;
        O|F|C|D2|ZW2)
            tree="$LAB/work/$label"
            origin="/data/hbg/repo/work/$label"
            if [[ ! -d "$tree" ]]; then
                mkdir -p "$tree"
                cp -a "$origin"/{CMakeLists.txt,LICENSE,README.md,cmake,examples,pto_isa.pin,pyproject.toml,python,simpler_setup,src,tests} "$tree/"
            fi
            for folder in src examples python simpler_setup; do
                diff -qr -x compile_commands.json -x __pycache__ "$origin/$folder" "$tree/$folder" || exit 2
            done
            ;;
        *) exit 2 ;;
    esac
    cd "$tree"
    echo "Building $label in $PWD"
    date -u
    mkdir -p build
    pin=$(cat pto_isa.pin)
    if [[ ! -d build/pto-isa ]]; then
        git clone -q --local --no-hardlinks --no-checkout /data/hbg/isa build/pto-isa
        git -C build/pto-isa checkout -q --detach "$pin"
    fi
    [[ $(git -C build/pto-isa rev-parse HEAD) == "$pin" ]]
    [[ -z $(git -C build/pto-isa status --porcelain --untracked-files=no) ]]
    if [[ ! -x .venv/bin/python ]]; then
        /data/hbg/env/bin/python -m venv --system-site-packages .venv
    fi
    site_dir=$(.venv/bin/python -c 'import sysconfig; print(sysconfig.get_path("purelib"))')
    /data/hbg/env/bin/python -c 'import site; print(site.getsitepackages()[0])' > "$site_dir/hbg.pth"
    (
        source .venv/bin/activate
        export PATH="$VIRTUAL_ENV/bin:/data/hbg/env/bin:$PATH"
        python -c 'import nanobind,scikit_build_core,sys;print(sys.executable)'
        python -m pip install --no-index --no-cache-dir --disable-pip-version-check --no-build-isolation --no-deps \
            --config-settings=build.targets=build_package_a2a3 -e .
        python -B -c 'import simpler.task_interface, simpler_setup; print(simpler_setup.__file__)'
        sha256sum build/lib/a2a3/onboard/host_build_graph/lib*.so > "$LAB/logs/$label.runtime.sha256"
        date -u
    )
done
