#!/usr/bin/env bash
# All new files, including CPU-only analysis, go below this study's root.
set -eo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
cd "$here"
[[ "$here" == /data/hbg/unified-v4/delivery ]] || { echo 'Use the published jin_ver tree.' >&2; exit 2; }
mode=${1:-verify}
case "$mode" in verify|analyze|build|qualify|full) ;; *) echo 'verify | analyze | build | qualify | full' >&2; exit 2 ;; esac
sha256sum --quiet -c SHA256SUMS
python3 -B tools/seal.py --verify
python3 -B tools/reviews.py
python3 -B tools/doc_links.py
python3 -B tools/rebuild_record.py --verify
python3 -B tools/paper.py study1 --verify
echo "Published file checks passed"
if [[ "$mode" == verify ]]; then exit 0; fi
blocks=$(python3 -B -c 'import csv;print(max(int(j["block"]) for j in csv.DictReader(open("results/study1/workers.csv"))))')
dir="$here/../replays"
mkdir -p "$dir"
out=$(mktemp -d "$dir/replica-XXXXXXXX")
echo "Private reproduction in $out"
git clone --quiet --local --no-hardlinks "$here" "$out/delivery"
cd "$out/delivery"
sha256sum --quiet -c SHA256SUMS
if [[ "$mode" == analyze ]]; then
    # Recreate from raw logs. No pre-existing summary may satisfy a comparison.
    mkdir "$out/published"
    for table in gate2_initial verified transfer precision profile_a placement_b transfers_b precision_b profile_b identity ordering study1; do
        mv "results/$table" "$out/published/$table"
    done
    mkdir "$out/published/audits"
    for audit in argument-order stack-census structural-rounds source-spans submissions; do
        mv "audit/$audit.csv" "$out/published/audits/"
    done
    python3 -B tools/arm_order.py
    python3 -B tools/rounds.py
    python3 -B tools/pack_validation.py gate2_initial --reparse
    python3 -B tools/structure.py --matrix gate2_initial
    python3 -B tools/admission.py gate2_initial
    python3 -B tools/heap_sites.py gate2_initial
    python3 -B tools/pack_validation.py verified --reparse
    python3 -B tools/slices.py
    python3 -B tools/structure.py --matrix verified
    python3 -B tools/admission.py verified
    python3 -B tools/heap_sites.py verified
    python3 -B tools/witness.py verified
    python3 -B tools/gates.py verified --baseline gate2_initial
    python3 -B tools/visibility.py verified
    python3 -B tools/diagrams.py verified
    python3 -B tools/phase_axes.py verified
    python3 -B tools/mechanisms.py verified
    python3 -B tools/transfer_audit.py transfer
    python3 -B tools/precision.py precision
    python3 -B tools/counters.py profile_a --points m3 m0 large
    python3 -B tools/traffic.py profile_a
    python3 -Bu tools/pack_validation.py placement_b --reparse
    python3 -B tools/structure.py --matrix placement_b
    python3 -B tools/admission.py placement_b
    python3 -B tools/heap_sites.py placement_b
    python3 -B tools/witness.py placement_b
    python3 -B tools/gates.py placement_b --baseline verified
    python3 -B tools/visibility.py placement_b
    python3 -B tools/diagrams.py placement_b
    python3 -B tools/phase_axes.py placement_b
    python3 -B tools/mechanisms.py placement_b
    python3 -B tools/transfer_audit.py transfers_b
    python3 -B tools/precision.py precision_b --gate placement_b
    python3 -B tools/counters.py profile_b --gate placement_b
    python3 -B tools/traffic.py profile_b --gate placement_b
    python3 -Bu tools/collect.py study1 --blocks "$blocks"
    python3 -Bu tools/ledger.py study1
    python3 -Bu tools/estimate.py study1
    python3 -Bu tools/crosscheck.py study1 --gate placement_b
    python3 -Bu tools/secondary.py study1 --gate placement_b
    python3 -Bu tools/temporal.py study1
    python3 -Bu tools/sensitivity.py study1
    python3 -B tools/phase_axes.py placement_b --timed study1
    python3 -B tools/mechanisms.py placement_b --timed study1
    python3 -B tools/placements.py --timed study1
    python3 -B tools/figures.py study1
    python3 -B tools/explore.py study1
    python3 -B tools/paper.py study1
    python3 -B tools/paper.py study1 --verify
    python3 -B tools/compare_replay.py "$here" "$out/delivery"
else
    bash tools/fresh.sh "$mode" "$blocks" 2>&1 | tee "$out/reproduction.log"
fi
