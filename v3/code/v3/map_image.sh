#!/usr/bin/env bash
set -eo pipefail
tag=${1:?job}
source "$(dirname "$0")/../bench/env.sh" "$tag"
python3 -B "$ROOT/v3/map_image.py" "$@"
