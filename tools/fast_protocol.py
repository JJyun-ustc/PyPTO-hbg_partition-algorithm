"""Frozen admission phases for the short study. No timing-driven resampling."""
from pathlib import Path
import json

from evidence import ROOT, LAB, SHAPES, insist, sha

SHORT = {
    "qwen": ["m"], "stack": ["all"], "local": ["native","32"],
    "attention_graph": ["wide","ragged"], "bgemm_graph": ["128x2x250x1","128x2x250x4"],
}
GRID = [[l,t] for l in range(4) for t in (4,6)]
# Paired budgets follow the reverse level order in the second half.
ORDER = [[1,4],[2,6],[3,4],[0,6],[0,4],[3,6],[2,4],[1,6]]
BUDGETS = [[0,4],[0,6]]
REPRESENTATIVE = ["16x2x4x1","128x1x32x1","128x2x250x1","128x2x250x2",
                  "128x2x250x4","128x2x250x8","128x2x32x32","128x2x32x128"]
# All timings use the original benchmark entry and the same explicit resets.
DRIVERS = ("trial.py","ds_run.py","operators.py","qwen.py","cases.py","deepseek.py","layered.py",
           "env.sh","onboard.sh","fast_arm.sh","fast_entry.py","fast_protocol.py","operator_bytes.py")


def manifests(job):
    label = job["label"]
    return [(label+".qwen" if s["suite"]=="qwen" else s["suite"])+".sha256" for s in job["segments"]]


def grid(label,suite):
    if label=="O":
        return [[0,4]]
    return GRID if label=="U" and not suite.endswith("_flat") else BUDGETS


def job(label,settings,mode,rounds,block=0,reverse=False):
    segments = []
    for i,(suite,shapes) in enumerate(settings.items()):
        choices = grid(label,suite)
        if mode=="timing":
            plan = ORDER if choices==GRID else choices
            if i % 2:
                plan = list(reversed(plan))
            choices = list(reversed(plan)) if reverse else plan
        if mode=="alloc":
            choices = [[3,6]]
        segments.append(dict(suite=suite, shapes=shapes, sequence=choices))
    return dict(label=label,segments=segments,mode=mode,rounds=rounds,block=block)


def plan(phase):
    if phase=="check":
        return [job("U",SHORT,"matrix",1)]
    if phase=="gate":
        jobs=[job("O",{"qwen":["m"]},"timing",29),
              job("U",SHORT,"timing",29),
              job("F",{"qwen":["m"]},"timing",29)]
        jobs[-1]["segments"][0]["sequence"]=[[0,4]]
        return jobs
    if phase=="probe":
        return [job("U",SHORT,"alloc",6)]
    if phase=="expand":
        return [job("U",{"qwen":["s","d","w"],"local":["0","1","4","16"],
                   "attention_graph":[x for x in SHAPES["attention_graph"] if x not in SHORT["attention_graph"]],
                   "attention_flat":SHAPES["attention_flat"],"bgemm_graph":[x for x in REPRESENTATIVE
                                    if x not in SHORT["bgemm_graph"]],"bgemm_flat":REPRESENTATIVE},"matrix",1)]
    if phase=="formal":
        first=[(k,{"qwen":SHAPES["qwen"]}) for k in ("O","F","C","D2","ZW2","U")]
        first.extend(("U",{k:(REPRESENTATIVE if k.startswith("bgemm") else SHAPES[k])})
                     for k in ("stack","local","attention_flat","attention_graph","bgemm_graph","bgemm_flat"))
        return [job(label,settings,"timing",37,b,b==2) for b in (1,2)
                for label,settings in (first if b==1 else first[::-1])]
    raise ValueError(phase)


def cells(spec):
    return sum(len(s["shapes"])*len(s["sequence"]) for s in spec["segments"])


def calls(spec):
    return cells(spec)*spec["rounds"]


def weights():
    result={}
    for s in ("qwen","stack","local","attention_graph","attention_flat","bgemm_graph","bgemm_flat"):
        result[s]=SHAPES[s] if not s.startswith("bgemm") else REPRESENTATIVE
    return result


def validate():
    assert sorted(ORDER)==GRID
    assert sum(cells(j) for j in plan("gate"))==66 and calls(plan("check")[0])==64
    matrix=plan("formal")
    for a,b in zip(matrix[:len(matrix)//2],matrix[len(matrix)//2:][::-1],strict=True):
        assert a["label"]==b["label"] and a["rounds"]==b["rounds"]==37
        for x,y in zip(a["segments"],b["segments"],strict=True):
            assert x["suite"]==y["suite"] and x["shapes"]==y["shapes"]
            assert x["sequence"]==y["sequence"][::-1]
    return sum(cells(j) for j in matrix)//2


if __name__=="__main__":
    print("candidate cells",validate())
    for phase in ("check","gate","probe","expand","formal"):
        jobs=plan(phase)
        print(phase,len(jobs),"processes",sum(cells(j) for j in jobs),"series",sum(calls(j) for j in jobs),"calls")
