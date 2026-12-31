"""Fixed balanced, blocked, interleaved design. No access to outcome data."""
import collections
import json
import random
from pathlib import Path

from evidence import ROOT, SHAPES, csvout, insist

SEED = int.from_bytes(b"HBG4", "big")
BLOCKS = 8
WARM = 5
STEADY = 101
ROUNDS = 1 + WARM + STEADY
BUDGETS = [4, 6]
HISTORY = ["O", "F", "C", "D2", "ZW2"]


def name(label, level, threads, suite):
    version = label if label != "U" else "U-O" + str(level)
    if suite.endswith("_flat"):
        version = "Flat"
    return version + "-" + str(threads) + "T"


def arms(family):
    if family == "qwen":
        for label in HISTORY:
            for budget in ([4] if label == "O" else BUDGETS):
                yield family, label, 0, budget
    wrapped = family in ("attention","bgemm")
    if wrapped:
        for budget in BUDGETS:
            yield family+"_flat", "U", 0, budget
    for level in range(4):
        for budget in BUDGETS:
            yield family+("_graph" if wrapped else ""), "U", level, budget


def cost(shape):
    t, k, g, loop = map(int,shape.split("x"))
    return t*t*k*g*loop


def strata():
    for family in ("qwen","stack","local"):
        yield family, family, list(SHAPES[family])
    for op in ("attention","bgemm"):
        assert SHAPES[op+"_graph"] == SHAPES[op+"_flat"]
    yield "attention", "attention", list(SHAPES["attention_graph"])
    # Keep the longest three K sweeps in separate processes. No measured
    # time enters the partition or the placement of a treatment.
    ordered = sorted(SHAPES["bgemm_graph"],key=cost,reverse=True)
    for i in range(3):
        yield f"bgemm-{i+1}", "bgemm", ordered[i::3]


def plan():
    rng = random.Random(SEED)
    packs = list(strata())
    for _, _, shapes in packs:
        rng.shuffle(shapes)
    ordinal = 0
    for pair in range(BLOCKS//2):
        jobs = packs[:]
        rng.shuffle(jobs)
        orders = {}
        for key, family, _ in jobs:
            order = list(arms(family))
            rng.shuffle(order)
            orders[key] = order
        for flip in range(2):
            block = 1 + pair*2 + flip
            for key, family, shapes in jobs[::1-2*flip]:
                n = len(shapes)
                shift = (block-1) % n
                selection = shapes[shift:] + shapes[:shift]
                if (block-1)//n % 2:
                    selection = selection[:1]+selection[:0:-1]
                for arm_idx, (suite,label,level,threads) in enumerate(orders[key][::1-2*flip],1):
                    ordinal += 1
                    yield dict(job=ordinal, block=block, pair=pair+1, reverse=flip, stratum=key,
                               family=family, order=arm_idx, suite=suite,
                               arm=name(label,level,threads,suite), label=label, level=level,
                               threads=threads, shapes=",".join(selection), cold=1, warmup=WARM,
                               steady=STEADY, rounds=ROUNDS)


def validate(data):
    assert BLOCKS % 2 == 0 and STEADY >= 100
    seen, first, orders = collections.Counter(), collections.Counter(), collections.defaultdict(list)
    for j, r in enumerate(data,1):
        insist(r["job"]==j, "job id")
        orders[r["block"],r["stratum"]].append(r["arm"])
        for i,shape in enumerate(r["shapes"].split(",")):
            cell = (r["family"],shape,r["arm"])
            seen[cell] += 1
            first[cell] += int(not i)
    planned = set()
    for key,family,shapes in strata():
        for suite,label,level,t in arms(family):
            for shape in shapes:
                planned.add((family,shape,name(label,level,t,suite)))
        for b in range(1,BLOCKS+1,2):
            insist(orders[b,key] == orders[b+1,key][::-1], "unmatched reverse order")
    insist(set(seen)==planned and set(seen.values()) == {BLOCKS}, "cell mismatch")
    insist(min(first.values()) >= 1, "one process-first cold invocation required in full schedule")
    return len(seen)


if __name__ == "__main__":
    data = list(plan())
    cells = validate(data)
    csvout(ROOT / "study/plan.csv",data)
    print(len(data),"workers",cells,"cells",cells*BLOCKS*ROUNDS,"calls")
