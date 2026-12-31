#!/usr/bin/env bash
set -eo pipefail
a=${1:?build}
tag=${2:?tag}
source "$(dirname "$0")/env.sh" "$tag"
mkdir "$WORK/logs/$tag"
exec > >(tee "$WORK/logs/$tag/host.log") 2>&1
cd "$WORK/$a"
sha256sum --quiet -c "$WORK/$a.sha256"
source .venv/bin/activate
readarray -t flags < <(python -B "$ROOT/bench/hostflags.py")
stubs=(tests/ut/cpp/support/{unified_log,assert}_stubs.cpp)
check=(-std=c++17 -O2 -Wall -Wextra -pthread)
run_test() {
    echo "TEST $1"
    case "$1" in
        release)
           c++ "${check[@]}" "${flags[@]}" "$ROOT/bench/release_test.cpp" "${stubs[@]}" -o "$TMPDIR/release"
           for m in D T G S P A M Y; do
               HBG_V2_MODE=$m "$TMPDIR/release" || return
           done
           ;;
        template)
           c++ "${check[@]}" "${flags[@]}" "tests/elastic/$1_test.cpp" src/common/host_build_graph/device/graph_execution.cpp "${stubs[@]}" -o "$TMPDIR/$1"
           "$TMPDIR/$1" ;;
        integration)
           c++ "${check[@]}" "${flags[@]}" "tests/elastic/$1_test.cpp" "${stubs[@]}" -o "$TMPDIR/$1"
           "$TMPDIR/$1" ;;
        schedule|handoff|ir|cache|pipeline|decode)
           c++ "${check[@]}" -Werror -Isrc/common "tests/elastic/$1_test.cpp" -o "$TMPDIR/$1"
           "$TMPDIR/$1" ;;
        *) exit 2 ;;
    esac
    echo "PASS $1"
}
for t in release cache schedule handoff ir pipeline decode template integration; do run_test "$t"; done
echo "HOST TESTS PASS"
