#!/usr/bin/env bash
# This script is only called inside a new private reproduction clone.
set -eo pipefail
source "$(dirname "$0")/env.sh"
[[ "$LAB" == /data/hbg/unified-v4/replays/* && "$LAB" != *..* ]]
mkdir -p "$LAB/work" "$LAB/logs" "$LAB/qualification" "$LAB/inputs"
python3 -B tools/inventory.py
python3 -B tools/wrap.py
python3 -B tools/extract_ds.py
python3 -B tools/slices.py
python3 -B tools/structure.py
git diff --exit-code -- workloads simpler/examples
bash tools/build.sh O F C D2 ZW2 U
python3 -B tools/budgets.py
git diff --exit-code -- audit/thread-limits.csv audit/lineage.csv
python3 -B tools/export_patch.py
git diff --exit-code -- audit/runtime.patch
bash tools/prebuild_qwen.sh O F C D2 ZW2 U
bash tools/compile_cases.sh attention bgemm stack local routing
bash tools/test.sh
python3 -B tools/native_deps.py
python3 -Bu tools/native_test.py
bash tools/alloc.sh
python3 -B tools/device_static.py
python3 -B tools/arm_order.py --live
(
    source simpler/.venv/bin/activate
    python -Bu tools/kernel_identity.py
)
bash tools/operator_bytes.sh "$LAB/tmp/operator-check"
cmp raw/operators/graph.csv "$LAB/tmp/operator-check/graph.csv"
cmp raw/operators/flat.csv "$LAB/tmp/operator-check/flat.csv"
if [[ "$1" == build ]]; then exit 0; fi
bash tools/fixtures.sh
bash tools/ds_fixture.sh
simpler/.venv/bin/python -B tools/platform_record.py
bash tools/topology.sh "$LAB/logs/topology.txt"
# Create the route once from the real prefix. All references are produced
# in this clone. Reference generation is disjoint from performance trials.
reference() {
    local suite=$1 selection=$2 where="$LAB/inputs/$1"
    mkdir "$where"
    bash tools/onboard.sh bash tools/arm.sh U "$selection" 4 0 ref 2 "$where" "$suite" > "$where/card.log" 2>&1
    tail -1 "$where/card.log"
}
reference stack all
reference routing seed
reference local 0,1,4,16,native,32
simpler/.venv/bin/python -Bu tools/input_record.py --replay
bash tools/qualify.sh "$LAB/qualification/reference" O F C D2 ZW2
bash tools/qualify.sh "$LAB/qualification/primary" U
bash tools/qualify.sh "$LAB/qualification/other" stack local attention_graph attention_flat bgemm_graph bgemm_flat
mkdir -p "$LAB/scratch/transfer"
bash tools/onboard.sh bash tools/host_transfers.sh "$LAB/scratch/transfer" > "$LAB/scratch/transfer/card.log" 2>&1
python3 -B tools/transfer_audit.py replay_transfer --current transfer
mkdir -p "$LAB/scratch/precision"
bash tools/onboard.sh bash tools/repeatability.sh "$LAB/scratch/precision" > "$LAB/scratch/precision/card.log" 2>&1
bash tools/check_alloc.sh "$LAB/qualification/probe" attention_graph bgemm_graph stack local qwen attention_graph:4:1 stack:4:2
python3 -B tools/pack_validation.py replay_gate --references reference --qwen primary --others other --heap probe
python3 -B tools/precision.py replay_precision --from-run precision --gate replay_gate --inputs replay_inputs
python3 -B tools/structure.py --matrix replay_gate
python3 -B tools/admission.py replay_gate
python3 -B tools/heap_sites.py replay_gate
python3 -B tools/witness.py replay_gate
python3 -B tools/gates.py replay_gate --baseline verified
python3 -B tools/visibility.py replay_gate
python3 -B tools/diagrams.py replay_gate
python3 -B tools/phase_axes.py replay_gate
python3 -B tools/mechanisms.py replay_gate
if [[ "$1" == qualify ]]; then exit 0; fi
bash tools/supplement.sh "$LAB/supplement/replay_profile" m3 m0 large small
python3 -B tools/counters.py replay_profile --from-run replay_profile --gate replay_gate
python3 -B tools/traffic.py replay_profile --gate replay_gate
python3 -Bu tools/run_study.py replay --blocks "$2"
python3 -Bu tools/collect.py replay --blocks "$2"
python3 -Bu tools/ledger.py replay
python3 -Bu tools/estimate.py replay
python3 -Bu tools/crosscheck.py replay --gate replay_gate
python3 -Bu tools/secondary.py replay --gate replay_gate
python3 -Bu tools/temporal.py replay
python3 -Bu tools/sensitivity.py replay
python3 -B tools/phase_axes.py replay_gate --timed replay
python3 -B tools/mechanisms.py replay_gate --timed replay
python3 -B tools/figures.py replay
python3 -B tools/explore.py replay
python3 -B tools/paper.py replay
