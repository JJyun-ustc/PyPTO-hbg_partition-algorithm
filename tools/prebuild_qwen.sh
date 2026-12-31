#!/usr/bin/env bash
set -eo pipefail
source "$(dirname "$0")/env.sh"
for label in "$@"; do
    (
        export TREE_LABEL="$label"
        if [[ $label == U ]]; then cd "$PACK/simpler"; else cd "$LAB/work/$label"; fi
        source .venv/bin/activate
        export PATH="$VIRTUAL_ENV/bin:/data/hbg/env/bin:$PATH"
        sha256sum --quiet -c "$LAB/logs/$label.runtime.sha256"
        echo "Compiling Qwen $label"
        python -B -u "$PACK/tools/prebuild_qwen.py"
        key=$(cat "$LAB/logs/$label.artifact")
        sha256sum "build/cache/kernels/$key/callable.bin" > "$LAB/logs/$label.qwen.sha256"
    )
done
