#!/usr/bin/env bash
set -eo pipefail
source "$(dirname "$0")/env.sh"
cd "$PACK/simpler"
source .venv/bin/activate
export PATH="$VIRTUAL_ENV/bin:/data/hbg/env/bin:$PATH"
python -Bu "$PACK/tools/ds_fixture.py"
