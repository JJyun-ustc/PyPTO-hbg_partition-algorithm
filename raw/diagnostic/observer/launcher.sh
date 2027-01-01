#!/bin/bash
set -eo pipefail
H=/data/hbg
U=$H/unified-v4
P=$U/delivery
T=$U/fast
cd "$P"
test "$(pwd -P)" = /data/hbg/unified-v4/delivery
trap 'echo $? > /data/hbg/unified-v4/fast/trace3.rc' EXIT
date -u
source tools/env.sh
d="$LAB/fast/verified_tasks"
mkdir "$d"
python3 -Bu - "$d" <<'PY'
import time,subprocess,sys,json
from pathlib import Path
p=Path(sys.argv[1])
with (p/"card.log").open("x") as fp:
 a=time.monotonic_ns()
 rc=subprocess.run(["bash","tools/onboard.sh","bash","tools/fast_diagnostic.sh",str(p)],stdout=fp,stderr=subprocess.STDOUT).returncode
 b=time.monotonic_ns()
(p/"span.json").write_text(json.dumps(dict(start_ns=a,end_ns=b,rc=rc,seconds=(b-a)/1e9),indent=2)+"\n")
print("diagnostic seconds",(b-a)/1e9,"return",rc)
sys.exit(rc)
PY
date -u
