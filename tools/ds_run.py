"""Single-card replay of official attention / rank-local experts with fixed device inputs."""

from pathlib import Path
import os
import sys
import hashlib

import torch

from simpler.task_interface import ArgDirection, CallConfig
from simpler.worker import Worker
from simpler_setup.goldens import deepseek_v4_flash_decode as ds
from simpler_setup.log_config import configure_logging
from simpler_setup.scene_test import ChildMemoryTaskArgs
from deepseek import chip_spec, slots
from trial import DEVICE, LAB, artifact, event, invoke, memory, require_card, series

FIXTURES = LAB / "work/ds"
REFERENCE = LAB / "work/ds-reference"
ROWS = 16  # upstream EXPERT_ROWS_BUDGET
LAYER = 2


def digest(value):
    return hashlib.sha256(memoryview(value.contiguous().view(torch.uint8).numpy())).hexdigest()


def tensor(name):
    return torch.load(FIXTURES / (name + ".pt"), mmap=True, weights_only=True)


def route(case):
    # Actual tensors recorded at the pre-dispatch cut. Keep rank-0 hits for
    # native. Stress maps are explicit inputs, never results of a gate claim.
    raw = torch.load(REFERENCE / "routing-seed.pt", weights_only=True)
    r = ds.N_LOCAL
    x = torch.zeros(r, ROWS, ds.D, dtype=torch.int8)
    scale = torch.zeros(r, ROWS)
    weight = torch.zeros_like(scale)
    count = torch.zeros(r, 1, dtype=torch.int32)
    flat = [(i, j, int(e)) for i, seq in enumerate(raw["ids"]) for j, e in enumerate(seq)]
    if case == "native":
        items = [(i, j, e) for i, j, e in flat if e < r]
    else:
        width = int(case)
        assert 0 <= width <= r
        # Distribute real routes over the requested local experts. A token
        # never visits one expert twice. Keep at most the official top-k.
        items = [(i, j, (i * min(width, ds.TOPK) + j) % width)
                 for i, j, e in flat if j < width]
    for i, j, e in items:
        row = int(count[e, 0])
        assert row < ROWS
        x[e, row].copy_(raw["xq"][i])
        scale[e, row] = raw["scale"][i, 0]
        weight[e, row] = raw["weights"][i, j]
        count[e, 0] += 1
    return dict(local_x=x, local_scale=scale, local_weight=weight, recv_count_out=count)


def exports(key):
    layers = ds.FWD_NUM_LAYERS if key == "stack" else LAYER + 1
    result = dict(states=torch.full(((layers + 1) * ds.T, ds.HC_MULT, ds.D), float("nan")))
    if key == "local":
        result["shared_out"] = torch.full((ds.T, ds.D), float("nan"), dtype=torch.bfloat16)
        result["expert_out"] = torch.full((ds.N_LOCAL, ROWS, ds.D), float("nan"), dtype=torch.bfloat16)
    if key == "routing":
        result.update(xq=torch.full((ds.T, ds.D), -128, dtype=torch.int8),
                      scale=torch.full((ds.T, 1), float("nan")),
                      ids=torch.full((ds.T, ds.TOPK), -1, dtype=torch.int32),
                      weights=torch.full((ds.T, ds.TOPK), float("nan")))
    return result


def snapshot(worker, child, key, shape, mode, outputs, feeds, index, deep):
    data = {}
    count = feeds.get("recv_count_out")
    for name, original in outputs.items():
        actual = torch.empty_like(original)
        worker.copy_from(actual, child.buffers[name])
        if name == "expert_out":
            active = count.flatten() > 0
            valid = torch.arange(ROWS) < count
            untouched = actual[~active].view(torch.int16)
            assert torch.equal(untouched, original[~active].view(torch.int16)), "skipped expert wrote output"
            assert torch.isfinite(actual[valid]).all()
            assert torch.all(actual[valid].abs().float().sum(-1) > 0)
            event("skip_check", shape=shape, n_unchanged=untouched.numel(), valid_rows=int(valid.sum()),
                  active=int(active.sum()), skipped=int((~active).sum()), checked=index)
            actual = actual[active]
        if name == "states":
            actual = actual.view(-1, ds.T, ds.HC_MULT, ds.D)
            norms = actual.float().abs().amax(dim=(1, 2, 3))
            assert torch.isfinite(norms).all() and torch.all(norms > 0), (name, norms)
            event("states", layers=len(norms) - 1, embedding=norms[0].item(), first=norms[1].item(), last=norms[-1].item())
        assert torch.isfinite(actual).all(), name
        if name == "shared_out":
            assert torch.all(actual.abs().float().sum(-1) > 0)
        data[name] = actual
    if key == "routing":
        ids = tensor("input_ids")
        assert torch.equal(data["ids"], tensor("tid2eid")[LAYER * ds.VOCAB + ids]), data["ids"]
        assert torch.all(data["scale"] > 0) and torch.all(data["weights"] > 0)
        assert torch.all(data["xq"] != -128) and torch.all(data["xq"].abs().amax(-1) > 0)
    if deep:
        for name, d in child.directions.items():
            if d == ArgDirection.INOUT and name not in outputs:
                original = tensor(name)
                actual = torch.empty_like(original)
                worker.copy_from(actual, child.buffers[name])
                assert torch.isfinite(actual).all(), name
                changed = (original != actual).sum().item()
                event("state_change", name=name, changed=changed, size=actual.numel(), hash=digest(actual))
                data[name] = digest(actual)
    path = REFERENCE / f"{key}-{shape}.pt"
    if mode == "ref" and not index:
        assert os.environ["HBG_OPT_LEVEL"] == "0"
        assert not path.exists(), f"expected a fresh reference directory: {path}"
        torch.save(data, path)
        event("reference", source="native-hbg", case=shape, hashes={k:digest(v) for k,v in data.items()
                                                                  if isinstance(v,torch.Tensor)})
        return
    ref = torch.load(path, weights_only=True)
    for name, actual in data.items():
        if isinstance(actual, str):
            event("state_match", name=name, matched=actual == ref[name], shape=shape)
            assert actual == ref[name], name
            continue
        expected = ref[name]
        assert actual.shape == expected.shape
        err = (actual.float() - expected.float()).abs()
        maximum = err.max().item() if err.numel() else 0
        same = int((actual == expected).sum())
        ok = same == err.numel()
        event("check", name=name, shape=shape, n=err.numel(), exact=same, maximum=maximum, passed=ok, index=index)
        assert ok, (name, same, err.numel(), maximum)


def exercise(worker, handle, key, shapes, threads, mode, rounds):
    outs = exports(key)
    config = CallConfig()
    config.aicpu_thread_num = threads
    sig = chip_spec(key)["orchestration"]["signature"]
    fields = slots(key)
    with ChildMemoryTaskArgs(worker) as child:
        initial = route(shapes[0]) if key == "local" else {}
        buffers = outs | initial
        size = 0
        for name, d in zip(fields, sig):
            value = buffers[name] if name in buffers else tensor(name)
            child.add(name, value, d)
            size += value.nbytes
            del value
        memory(worker, "uploaded")
        args = child.build_args(expected_count=len(sig))
        deep = mode in ("ref", "gold", "audit", "matrix")
        for j, shape in enumerate(shapes):
            feeds = route(shape) if key == "local" else {}
            event("case", workload=key, shape=shape, threads=threads, rounds=rounds, mode=mode,
                  tensors=len(sig), resident_bytes=size, seed=1234, label="U", level=os.getenv("HBG_OPT_LEVEL"))
            if feeds:
                counts = feeds["recv_count_out"].flatten()
                event("routing", active=int((counts > 0).sum()), distribution=counts.tolist(), size=int(counts.sum()))
                for name, host in feeds.items():
                    worker.copy_to(child.buffers[name], host)
            for ordinal, i in enumerate(series(mode, rounds, "U", threads, config, registration=handle)):
                if (ordinal and (deep or not i)) or (not ordinal and j):
                    for name, d in child.directions.items():
                        if d == ArgDirection.INOUT and name not in outs:
                            worker.copy_to(child.buffers[name], tensor(name))
                for name, value in outs.items():
                    worker.copy_to(child.buffers[name], value)
                invoke(worker, handle, args, config, i)
                if deep or i + 1 == rounds:
                    snapshot(worker, child, key, shape, mode, outs, feeds, i, deep)
            memory(worker, "after")
            event("pass", shape=shape, rounds=rounds)


def run(label, shapes, threads, mode, rounds, key):
    require_card()
    assert label == "U"
    REFERENCE.mkdir(exist_ok=True)
    if key == "routing":
        assert mode == "ref" and shapes == "seed"
    if key == "stack":
        assert shapes == "all"
    configure_logging("info" if mode in ("ref", "gold", "audit", "matrix") else "timing")
    worker = Worker(level=2, platform="a2a3", runtime="host_build_graph", device_id=DEVICE)
    handle = worker.register(artifact(key))
    worker.init()
    try:
        memory(worker, "before")
        exercise(worker, handle, key, shapes.split(","), int(threads), mode, int(rounds))
    finally:
        worker.close()


if __name__ == "__main__":
    run(*sys.argv[1:])
