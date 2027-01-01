#!/usr/bin/env bash
# v4.1 releases. Default is CPU-only offline replay of the signed records.
set -euo pipefail
root=$(cd "$(dirname "$0")" && pwd -P)
cd "$root"
export PYTHONDONTWRITEBYTECODE=1
mode=${1:-verify}
case "$mode" in
    verify|analyze|build|check|probe|study) ;;
    *) echo 'Usage: bash reproduce.sh [verify|analyze|build|check|probe|study]' >&2;exit 2 ;;
esac
test "$(git rev-parse --is-shallow-repository)" = false || {
    echo "Verification needs the release history, use a full clone or the offline bundle." >&2
    exit 1
}
git diff --quiet HEAD --
git diff --cached --quiet
sha256sum --quiet -c SHA256SUMS
python3 -B tools/seal.py --verify
python3 -B tools/doc_links.py
python3 -B tools/v41_analysis.py --check
python3 -B tools/v41_clock.py --check
python3 -B tools/v41_validate.py
python3 -B tools/v41_dashboard.py --check
python3 -B tools/v41_figures.py --check
python3 -B tools/v41_tables.py --check
python3 -B tools/v41_textcheck.py
echo "HBG-Unified v4.1 evidence verified"
case "$mode" in
    verify) exit 0 ;;
    analyze)
        out=$(mktemp -d "${TMPDIR:-/tmp}/v41-analysis-XXXXXXXX")
        python3 -B - "$out" <<'PY'
from pathlib import Path
import sys
sys.path.insert(0, "tools")
from v41_analysis import analysis
analysis(Path(sys.argv[1]))
PY
        echo "Recomputed numerical exports are in $out"
        exit 0 ;;
esac
[[ "$root" == /data/hbg/unified-v4/delivery ]] || {
    echo "The hardware and source snapshots for this command are on jin_ver." >&2
    exit 2
}
mkdir -p /data/hbg/unified-v4/replays
out=$(mktemp -d /data/hbg/unified-v4/replays/v41-XXXXXXXX)
git clone -q --local --no-hardlinks "$root" "$out/delivery"
echo "Private replay in $out"
cd "$out/delivery"
bash tools/v41_fresh.sh "$mode" 2>&1 | tee "$out/replay.log"
