#!/usr/bin/env bash
# Standalone snapshot with the two source histories used by CPU replay.
set -eo pipefail
root=/data/hbg/unified-v4
cd "$root/delivery"
bash reproduce.sh verify
mkdir -p "$root/exports"
artifact="$root/exports/HBG-Unified-60339ea.bundle"
test ! -e "$artifact"
test "$(git branch --show-current)" = unified
git bundle create "$artifact" HEAD refs/heads/unified refs/tags/prg-stopped
git bundle verify "$artifact"
(
    cd "$root/exports"
    sha256sum HBG-Unified-60339ea.bundle > HBG-Unified-60339ea.bundle.sha256
    sha256sum -c HBG-Unified-60339ea.bundle.sha256
)
testdir=$(mktemp -d "$root/replays/package-test-XXXXXXXX")
git clone --quiet "$artifact" "$testdir/delivery"
test "$(git rev-parse HEAD)" = "$(git -C "$testdir/delivery" rev-parse HEAD)"
(
    cd "$testdir/delivery"
    git fsck --full --no-progress
    bash reproduce.sh verify
)
echo "Validated private clone $testdir/delivery"
echo "Portable copy $artifact"
