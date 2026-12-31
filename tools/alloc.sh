#!/usr/bin/env bash
set -eo pipefail
source "$(dirname "$0")/env.sh"
g++ -O2 -fPIC -shared -Werror -Wall -std=c++17 -o "$LAB/build/alloc_watch.so" tests/alloc_watch.cpp -ldl
