#!/usr/bin/env bash
# Published artifact stays read-only. All temporary work uses a fresh private clone.
set -eo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
cd "$here"
mode=${1:-verify}
if [[ "$here" != /data/hbg/unified-v4/delivery ]]; then
    [[ "$here" == /data/hbg/unified-v4/replays/*/delivery && "$mode" =~ ^(verify|analyze)$ ]] || {
        echo "Build or launch only from the published jin_ver tree." >&2
        exit 2
    }
fi
case "$mode" in
    verify|analyze|build|check|gate|probe) ;;
    *) echo "verify | analyze | build | check | gate | probe" >&2; exit 2 ;;
esac
export PYTHONDONTWRITEBYTECODE=1
git diff --quiet HEAD --
git diff --cached --quiet
sha256sum --quiet -c SHA256SUMS
python3 -B tools/seal.py --verify
python3 -B tools/reviews.py
python3 -B tools/doc_links.py
python3 -B tools/clean_rebuild.py
python3 -B tools/fast_validate.py
python3 -B tools/direct_check.py
echo "Published evidence verified"
if [[ "$mode" == verify ]]; then exit 0; fi
dir=/data/hbg/unified-v4/replays
mkdir -p "$dir"
out=$(mktemp -d "$dir/short-XXXXXXXX")
echo "Private reproduction in $out"
git clone -q --local --no-hardlinks "$here" "$out/delivery"
cd "$out/delivery"
sha256sum --quiet -c SHA256SUMS
if [[ "$mode" == analyze ]]; then
    bash tools/legacy_replay.sh "$here" "$out" > "$out/legacy-check.log" 2>&1 || {
        tail -12 "$out/legacy-check.log" >&2
        exit 1
    }
    tail -1 "$out/legacy-check.log"
    python3 -Bu tools/fast_recompute.py "$here"
    exit 0
fi
bash tools/fresh.sh build 2>&1 | tee "$out/reproduction.log"
if [[ "$mode" == build ]]; then exit 0; fi
source tools/env.sh
python3 -Bu tools/fast_run.py recheck check
python3 -B tools/fast_analyze.py recheck
if [[ "$mode" == check ]]; then exit 0; fi
if [[ "$mode" == probe ]]; then
    python3 -Bu tools/fast_run.py reprobe probe
    python3 -B tools/fast_analyze.py reprobe
    exit 0
fi
python3 -Bu tools/fast_run.py regate gate --admission recheck
python3 -B tools/fast_analyze.py regate
python3 -B tools/fast_diagnose.py regate
python3 -B tools/fast_tables.py regate
cat results/fast/regate/decision.json
echo "Replayed screening only. See $out/delivery/results/fast/regate"
