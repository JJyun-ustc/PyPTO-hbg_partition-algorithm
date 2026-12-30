#!/usr/bin/env bash
set -eo pipefail
t=${1:?trial}
source "$(dirname "$0")/env.sh" "$t"
mkdir "$WORK/logs/$t"
exec > >(tee "$WORK/logs/$t/fixtures.log") 2>&1
cd "$WORK/C"
source .venv/bin/activate
for x in 1234:3500:standard 2027:2049:standard 7301:2113:distinct 9413:2057:columns;do
    IFS=: read -r a b style <<< "$x"
    path="$WORK/tmp/fixture_${a}_${b}.pt"
    if [[ ! -f "$path" ]];then
        time python -Bu "$ROOT/bench/fixture.py" "$a" "$b" "$style"
    fi
    sha256sum "$path" | tee "$path.sha256"
done
echo "FIXTURES READY"
