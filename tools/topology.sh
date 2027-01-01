#!/usr/bin/env bash
# Compile an independent ACL stream/attribute probe, then take the same board lock as a trial.
set -eo pipefail
source "$(dirname "$0")/env.sh"
file=$1
[[ "$file" == "$LAB/"* && "$file" != *..* && ! -e "$file" ]]
binary=$(mktemp "$LAB/build/topology-XXXXXXXX")
g++ -std=c++17 -O2 -Wall -Wextra -Werror tools/topology.cpp \
    -I "$ASCEND_HOME_PATH/include" -L "$ASCEND_HOME_PATH/lib64" -lascendcl -o "$binary"
bash tools/onboard.sh "$binary" "${TASK_DEVICE:?}" > "$file" 2>&1
tail -4 "$file"
