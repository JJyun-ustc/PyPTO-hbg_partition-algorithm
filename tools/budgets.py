"""Resolve the actual host admission limit of every private baseline from its upstream code."""
import re

from design import HISTORY, plan
from evidence import ROOT, LAB, csvin, csvout, sha, insist

CONF="src/a2a3/platform/include/common/platform_config.h"
VALIDATOR="src/common/platform/onboard/host/device_runner_base.cpp"
ACTIVE="PLATFORM_MAX_AICPU_THREADS"
LAUNCH=ACTIVE+"_JUST_FOR_LAUNCH"
DEFAULT="PLATFORM_DEFAULT_AICPU_THREAD_NUM"


def census():
    upstream={r["file"]:r for r in csvin(ROOT/"audit/lineage.csv")}
    schedule=list(plan())
    for label in [*HISTORY,"U"]:
        folder=ROOT/"simpler" if label=="U" else LAB/"work"/label
        if label!="U":
            for src in (CONF,VALIDATOR):
                insist(sha(folder/src)==upstream[src][label],label,src,"baseline changed")
        fields={}
        lines={}
        for line,text in enumerate((folder/CONF).read_text().splitlines(),1):
            item=re.search(r"constexpr int (PLATFORM_\w+) = (\w+);",text)
            if item:
                fields[item[1]]=item[2]
                lines[item[1]]=line
        def value(name):
            return int(fields[name]) if fields[name].isdecimal() else int(fields[fields[name]])
        stop=[(i,t.strip()) for i,t in enumerate((folder/VALIDATOR).read_text().splitlines(),1)
              if "launch_aicpu_num > "+ACTIVE+")" in t]
        choices=sorted({x["threads"] for x in schedule if x["label"]==label})
        insist(choices and max(choices)<=value(ACTIVE) and len(stop)==1,label,"invalid admission")
        yield dict(label=label,active=value(ACTIVE),launch=value(LAUNCH),default=value(DEFAULT),
                   measured=" ".join(map(str,choices)),definition=CONF,active_line=lines[ACTIVE],
                   launch_line=lines[LAUNCH],declaration=fields[ACTIVE],definition_sha256=sha(folder/CONF),
                   guard_file=VALIDATOR,guard_line=stop[0][0],guard=stop[0][1],guard_sha256=sha(folder/VALIDATOR))


if __name__=="__main__":
    records=list(census())
    csvout(ROOT/"audit/thread-limits.csv",records)
    print("active and launch bounds",[(r["label"],r["active"],r["launch"]) for r in records])
