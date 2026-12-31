#!/usr/bin/env bash
set -eo pipefail
: "${HBG_LOCK_FD:?use onboard.sh}"
where=$1
[[ $where == "$LAB/"* && $where != *..* ]]
cd "$PACK/simpler"
source .venv/bin/activate
export PATH="$VIRTUAL_ENV/bin:/data/hbg/env/bin:$PATH"
unset HBG_PROFILE_WITNESS HBG_OPT_LEVEL HBG_HEAP_DIAGNOSTIC
export HBG_VERIFY_ORDER=1
export ASCEND_PROCESS_LOG_PATH="$where/ascend"
mkdir -p "$ASCEND_PROCESS_LOG_PATH"
for name in U.runtime U.qwen attention_flat attention_graph bgemm_graph; do
    sha256sum --quiet -c "$LAB/logs/$name.sha256"
    cp "$LAB/logs/$name.sha256" "$where/"
done
date -u
env "PYTHONPATH=$PACK/tools:${PYTHONPATH:-}" python -Bu "$PACK/tests/repeatability.py" > "$where/stdout.log" 2> "$where/stderr.log"
find "$where/ascend" -type f -name '*.log' -exec grep -hE '\[(PRG-|ERROR|FATAL)|Config: threads=|Core discovery|OCCUPY' {} + > "$where/events.log" || true
[[ $(grep -c '"event": "pass"' "$where/stdout.log") == 6 ]]
[[ $(grep -c '"event": "observation"' "$where/stdout.log") == 32 ]]
[[ $(grep -c '"event": "retained"' "$where/stdout.log") == 24 ]]
date -u
echo "SUCCESS fixed-input numerical repeats"
