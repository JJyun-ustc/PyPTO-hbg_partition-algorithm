#!/usr/bin/env bash
set -eo pipefail
source "$(dirname "$0")/env.sh"
exec 9<>/data/hbg/check.lock
flock -n 9 || { echo 'NPU is locked' >&2; exit 75; }
smi=$(npu-smi info)
printf '%s\n' "$smi"
grep -q '910B2.*OK' <<< "$smi" && grep -q 'No running processes found' <<< "$smi" || exit 75
date -u +%FT%TZ
export HBG_LOCK_FD=9
"$@"
