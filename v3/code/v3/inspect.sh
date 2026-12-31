#!/usr/bin/env bash
# Optional second runtime for sites with a broken system TSan. Never replace system libraries.
set -euo pipefail
ulimit -c 0
tag=${1:?};arm=${2:?}
source "$(dirname "$0")/../bench/env.sh" "$tag"
[[ $arm =~ ^Z[A-Z0-9]+$ ]]
d=$WORK/logs/$tag
mkdir "$d"
exec > >(tee "$d/second.log") 2>&1
src=$WORK/$arm
(cd "$src";sha256sum --quiet -c "$src.sha256")
alt=$(dirname "$(readlink -f "$(g++ -print-file-name=libasan.so)")")
if [[ ! -f $alt/libtsan.so.0 || $alt/libtsan.so.0 -ef /usr/lib64/libtsan.so.0 ]];then
    echo "No additional TSAN runtime"
    exit 0
fi
echo 'int main(){return 0;}' > "$TMPDIR/empty.cpp"
f=(-std=c++17 -pthread -O1 -g -fsanitize=thread -fPIE -pie -Wl,-rpath,"$alt" -I"$src/src/common")
export TSAN_OPTIONS=halt_on_error=1
g++ "${f[@]}" "$TMPDIR/empty.cpp" -o "$TMPDIR/smoke"
if "$TMPDIR/smoke" > "$d/smoke.txt" 2>&1;then
    g++ "${f[@]}" "$ROOT/v3/tests/protocol.cpp" -o "$TMPDIR/checked"
    "$TMPDIR/checked" > "$d/instrumented.txt" 2>&1
    grep 'HOST PROTOCOL PASS' "$d/instrumented.txt"
    echo "TSAN alternate PASS"
else
    echo "TSAN alternate unavailable, empty program exit $?"
    head -3 "$d/smoke.txt"
fi
