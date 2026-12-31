"""Preserve pre-freeze Qwen admission evidence. Never join it to the timing population."""
import json
from pathlib import Path

from evidence import ROOT, LAB, SHAPES, csvin, csvout, device_evidence, parse, sha
from qualification import opportunities, validate_card
from run_study import package


def retain():
    output = []
    allowed = {int(r["id"]) for r in csvin(ROOT/"audit/core-callables.csv") if r["manifest"]=="U"}
    for stage, trial in enumerate(("primary2","primary3","primary4")):
        source = LAB/"qualification"/trial/"U"
        # The old arm.sh was edited while the intermediate worker ran.
        # Its parent shell failed after the completed Python checks and
        # before event extraction. This is never an admitted timing job.
        recovered = trial == "primary3"
        if recovered:
            source = LAB/"qualification/engineering_recovery/U"
        target = ROOT/"raw"/"engineering"/trial
        if not target.exists():
            package(source,target)
        if recovered:
            card = (target/"card.log").read_text()
            assert "syntax error" in card and "No running processes found" in card and "SUCCESS " not in card
        else:
            validate_card(target)
        data, checks = parse(target,"qwen","U",0,4,"matrix",2,SHAPES["qwen"])
        device_evidence(target,data)
        opportunities(target,data,allowed)
        for row in data:
            output.append(dict(round=stage,source=trial,wrapper_exit=int(recovered),recovered=recovered,
                               artifact=sha(target/"U.runtime.sha256"),**row))
    csvout(ROOT/"audit/structural-rounds.csv",output)


if __name__=="__main__":
    retain()
