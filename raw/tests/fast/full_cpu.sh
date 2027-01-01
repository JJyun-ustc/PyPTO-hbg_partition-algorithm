#!/bin/bash
set -eo pipefail
H=/data/hbg
U=$H/unified-v4
P=$U/delivery
T=$U/fast
cd "$P"
test "$(pwd -P)" = /data/hbg/unified-v4/delivery
trap 'echo $? > /data/hbg/unified-v4/fast/full_cpu.rc' EXIT
date -u
source tools/env.sh
original="$PACK"
directory=$(mktemp -d "$LAB/replays/short-rebuild-XXXXXXXX")
echo "Private reproduction in $directory"
git clone --quiet --local --no-hardlinks "$original" "$directory/delivery"
cd "$directory/delivery"
test "$(pwd -P)" = "$directory/delivery"
echo "Commit $(git rev-parse HEAD)"
nice -n 14 bash tools/fresh.sh build
cmp audit/core-callables.csv "$original/audit/core-callables.csv"
cmp audit/runtime.patch "$original/audit/runtime.patch"
for which in arm-ops arm-sites arm-handoffs; do
    cmp "../tmp/elf/$which.csv" "$original/results/fast-elf/r2verify/$which.csv"
done
git diff --exit-code -- simpler/src simpler/examples workloads
echo "Independent rebuild verified, three static ARM tables, operator bytes, patch and original graph sources"
date -u
