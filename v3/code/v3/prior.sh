#!/usr/bin/env bash
set -eo pipefail
tag=${1:?job}
source "$(dirname "$0")/../bench/env.sh" "$tag"
"$WORK/C/.venv/bin/python" -B "$ROOT/v3/prior.py" "$tag"
