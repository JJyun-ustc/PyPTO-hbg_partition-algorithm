#!/usr/bin/env bash
# CPU only, scheduled through the queue. Does not run an NPU executable.
set -eo pipefail
ulimit -c 0
tag=${1:?job}
source "$(dirname "$0")/../bench/env.sh" "$tag"
d=$WORK/logs/$tag
mkdir "$d"
exec > >(tee "$d/tests.log") 2>&1
date -u
for a in F C D2 PF ZFX ZRT ZTP ZB;do
    (cd "$WORK/$a"; sha256sum --quiet -c "$WORK/$a.sha256")
done
src=$WORK/ZB
common=$src/src/common
u=$TMPDIR/views.cpp
python3 -B "$ROOT/v3/tests/extract.py" "$u"
flags=(-std=c++17 -pthread -O2 -I"$common" -I"$common/platform/include" -I"$common/task_interface"
   -I"$common/log/include" -I"$common/host_build_graph" -I"$src/src/a2a3/platform/include"
   -I"$src/src/a2a3/runtime/host_build_graph" -I"$src/src" -I"$common/utils"
   -I"$ROOT/v3/revisions/ZU0/src/common/host_build_graph" -Wno-class-memaccess)
g++ "${flags[@]}" "$u" "$common/task_interface/assert_compat.cpp" -o "$TMPDIR/views"
"$TMPDIR/views" | tee "$d/views.txt"
g++ "${flags[@]}" -fsanitize=undefined -fsanitize-undefined-trap-on-error "$u" "$common/task_interface/assert_compat.cpp" -o "$TMPDIR/vu"
"$TMPDIR/vu" > "$d/ub.txt"
grep 'LAYERS PASS' "$d/ub.txt"
diff -u "$d/views.txt" "$d/ub.txt"
date -u
echo "VIEWS PASS $tag"
