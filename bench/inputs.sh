#!/usr/bin/env bash
set -eo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd -P)
source "$ROOT/bench/env.sh" prepare
case "${1:-1234}:${2:-3500}" in
    1234:3500|2027:2049) mode=standard ;;
    7301:2113) mode=distinct ;;
    *) echo "Use 1234 3500, 2027 2049 or 7301 2113" >&2; exit 2 ;;
esac
cd "$WORK/F"
sha256sum --quiet -c "$WORK/F.sha256"
.venv/bin/python -B "$ROOT/bench/fixture.py" "${1:-1234}" "${2:-3500}" "$mode"
