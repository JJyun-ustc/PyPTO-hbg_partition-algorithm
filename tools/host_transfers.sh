#!/usr/bin/env bash
set -eo pipefail
: "${HBG_LOCK_FD:?use onboard.sh}"
where=$1
probe="$PACK/tests/host_transfers.py"
[[ $where == "$LAB/"* && $where != *..* ]]
cd "$PACK/simpler"
source .venv/bin/activate
export PATH="$VIRTUAL_ENV/bin:/data/hbg/env/bin:$PATH"
unset HBG_PROFILE_WITNESS HBG_VERIFY_ORDER HBG_OPT_LEVEL
export ASCEND_PROCESS_LOG_PATH="$where/ascend"
mkdir -p "$ASCEND_PROCESS_LOG_PATH"
sha256sum --quiet -c "$LAB/logs/U.runtime.sha256" "$LAB/logs/attention_graph.sha256"
cp "$LAB/logs/U.runtime.sha256" "$LAB/logs/attention_graph.sha256" "$where/"
date -u
env "PYTHONPATH=$PACK/tools:${PYTHONPATH:-}" HBG_HEAP_DIAGNOSTIC=1 "HBG_ALLOCATION_TRACE=$where/heap.log" "LD_PRELOAD=$LAB/build/alloc_watch.so${LD_PRELOAD:+:$LD_PRELOAD}" \
    python -Bu "$probe" > "$where/stdout.log" 2> "$where/stderr.log"
find "$where/ascend" -type f -name '*.log' -exec grep -hE '\[(PRG-|ERROR|FATAL)|Config: threads=|Core discovery|OCCUPY' {} + > "$where/events.log" || true
[[ $(grep -c '"event": "check"' "$where/stdout.log") == 144 ]]
python3 -B "$PACK/tools/alloc_decode.py" "$where" attention_graph --detail > "$where/sites.txt"
grep '^RUN' "$where/sites.txt" |cut -d' ' -f1-5
date -u
[[ $(grep -c '"event": "delayed"' "$where/stdout.log") == 2 ]]
echo "SUCCESS PA transfer lifetimes"
