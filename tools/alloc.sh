#!/usr/bin/env bash
set -eo pipefail
source "$(dirname "$0")/env.sh"
g++ -O2 -fPIC -shared -Werror -Wall -std=c++17 \
    -I"$ASCEND_HOME_PATH/pkg_inc/runtime" -I"$ASCEND_HOME_PATH/pkg_inc" \
    -I"$ASCEND_HOME_PATH/pkg_inc/profiling" -I"$ASCEND_HOME_PATH/include" \
    -o "$LAB/build/alloc_watch.so" tests/alloc_watch.cpp -ldl
