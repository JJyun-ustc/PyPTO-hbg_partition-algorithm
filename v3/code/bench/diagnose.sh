#!/usr/bin/env bash
# A separate diagnostic process. Never enabled for any unprobed timing group.
set -eo pipefail
export SIMPLER_HBG_BIND_BREAKDOWN_ENABLE=1
exec bash "$(dirname "$0")/run.sh" "$@"
