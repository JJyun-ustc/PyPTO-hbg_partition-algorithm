#!/usr/bin/env bash
set -eo pipefail
source "$(dirname "$0")/env.sh"
mkdir -p "$LAB/work/tmp" "$LAB/build/native"
if [[ ! -e "$LAB/work/tmp/fixture_1234_3500.pt" ]]; then
    cp /data/hbg/run/work/tmp/fixture_1234_3500.pt "$LAB/work/tmp/"
fi
cp /data/hbg/repo/work/O/.venv/lib/python*/site-packages/_task_interface*.so "$LAB/build/native/"
cd "$PACK/simpler"
export PYTHONPATH="$LAB/build/native:$PWD/python:$PWD:$PYTHONPATH"
for x in 2027:2049:standard 7301:2113:distinct 9413:2057:columns; do
    IFS=: read -r seed seq style <<< "$x"
    file="$LAB/work/tmp/fixture_${seed}_${seq}.pt"
    if [[ ! -s $file ]]; then
        python -Bu "$PACK/tools/fixture.py" "$seed" "$seq" "$style"
    fi
done
(cd "$LAB/work/tmp" && sha256sum fixture_*.pt > "$LAB/logs/qwen-fixtures.sha256")
