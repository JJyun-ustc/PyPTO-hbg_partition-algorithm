"""Fixed protocol. The two blocks traverse exactly opposite lists of conditions."""

LEVELS = [[l,t] for l in range(5) for t in (4,6)]
INTERLEAVE = [[1,4],[3,6],[4,4],[2,6],[0,4],[0,6],[2,4],[4,6],[3,4],[1,6]]
PA = ["short","wide","ragged","many"]
BG = ["128x2x250x1","128x2x250x2","128x2x250x4","128x2x32x32"]
LOCAL = ["0","4","32","native"]
BURST = {"bgemm_burst":[BG[0],BG[-1]], "attention_burst":["wide"], "local_burst":["32"]}
BASE = {"qwen":["m"], "stack":["all"], "local":LOCAL,
        "attention_graph":PA,"attention_flat":PA, "bgemm_graph":BG,"bgemm_flat":BG}
PROBE = {"qwen":["m"],"stack":["all"],"local":["32"],"attention_graph":["wide"],"bgemm_graph":[BG[0]]}


def job(label, mode, pairs, block=0):
    segs = []
    for n,(suite,shapes) in enumerate(pairs):
        levels = INTERLEAVE if mode == "timing" else LEVELS
        if label != "U" or suite.endswith("_flat"):
            levels = [[0,4]] if label == "O" else [[0,4],[0,6]]
        elif suite == "qwen" and "m" not in shapes:
            levels = [p for p in levels if p[0] != 1]
        elif suite.endswith("_burst"):
            levels = [p for p in levels if p[0] >= 2]
        if mode == "alloc":
            levels = [[l,6] for l in range(1,5) if not suite.endswith("_burst") or l>=2]
        if n % 2 and mode == "timing":
            levels = levels[::-1]
        segs.append(dict(suite=suite, shapes=shapes, sequence=levels))
    return dict(label=label,mode=mode,block=block,segments=segs,protocol="v41",
                rounds={"timing":29,"matrix":1,"alloc":6}[mode])


def plan(phase):
    if phase == "verify":
        return [job("U","matrix",BASE.items())]
    if phase == "stream":
        return [job("U","matrix",BURST.items())]
    if phase == "probe":
        return [job("U","alloc",(PROBE|BURST).items())]
    assert phase == "study_v41" and sorted(INTERLEAVE)==LEVELS
    forward=[job(k,"timing",[("qwen",["m"])],1) for k in ("O","F","ZW2")]
    forward.append(job("U","timing",[*BASE.items(),("qwen",["s","d","w"]),*BURST.items()],1))
    # Several segments intentionally share an input grid. Never reverse
    # those lists in place, even in a deep copy that preserves aliasing.
    reverse=[]
    for row in reversed(forward):
        segments=[dict(s, sequence=s["sequence"][::-1], shapes=s["shapes"][::-1])
                  for s in reversed(row["segments"])]
        reverse.append(dict(row, block=2, segments=segments))
    before=[x for j in forward for x in conditions(j)]
    after=[x for j in reverse for x in conditions(j)]
    if len(set(before)) != len(before) or len(before) != 209 or after != before[::-1]:
        raise ValueError("study_v41 requires 209 unique cells and their exact reverse")
    return forward+reverse


def manifests(job):
    return sorted({(job["label"]+".qwen" if s["suite"]=="qwen" else s["suite"])+".sha256"
                   for s in job["segments"]})


def conditions(job):
    return [(job["label"],s["suite"],shape,l,t)
            for s in job["segments"] for shape in s["shapes"] for l,t in s["sequence"]]
