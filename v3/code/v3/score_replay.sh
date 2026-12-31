#!/usr/bin/env bash
# Final CPU job of the standalone replay client. Never opens historical raw files.
set -eo pipefail
tag=${1:?job}
selector=${2:?mode}
[[ $tag == replayReport && ( $selector == formal || $selector == all ) ]]
source "$(dirname "$0")/../bench/env.sh" "$tag"
mkdir "$WORK/logs/$tag"
exec > >(tee "$WORK/logs/$tag/score.log") 2>&1
export V3_RAW="$WORK/logs" V3_TABLES="$WORK/logs/$tag"
"$WORK/C/.venv/bin/python" -B -X utf8 "$ROOT/v3/score_replay.py" "$selector"
