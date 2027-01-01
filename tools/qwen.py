"""The official 40-layer decode with the four /data/hbg input distributions."""

import os
import sys

import torch

from layered import vary
from trial import DEVICE, EXAMPLES, LAB, artifact, event, invoke, load_module, memory, require_card, series

SHAPES = {"m": (1234, 3500), "s": (2027, 2049), "d": (7301, 2113), "w": (9413, 2057)}


def check(worker, buffers, driver, fixture, index):
    slots = fixture["kv_index"]
    assert slots.numel() == slots.unique().numel()
    for name in ("out", "k_cache", "v_cache"):
        expected = fixture["expected"][name]
        preserved = 0
        if name == "out":
            actual = torch.empty_like(expected)
            worker.copy_from(actual, buffers[name])
        else:
            base = fixture["base"][name]
            layers = torch.empty((driver.N_LAYERS * base.size(0), base.size(1)), dtype=base.dtype)
            worker.copy_from(layers, buffers[name])
            layers = layers.view(driver.N_LAYERS, *base.shape)
            actual = layers[:, slots].contiguous()
            layers[:, slots] = base[slots].unsqueeze(0)
            assert torch.equal(layers.view(torch.int16), base.view(torch.int16).expand_as(layers)), name
            preserved = layers.numel() - actual.numel()
            del layers
        assert actual.shape == expected.shape
        assert torch.isfinite(actual).all() and torch.isfinite(expected).all(), name
        driver._compare_tensor(name, actual, expected)
        errors = (actual.float() - expected.float()).abs()
        event("check", name=name, n=actual.numel(), maximum=errors.max().item(),
              mean=errors.mean().item(), preserved=preserved, index=index, passed=True)


def run(label, shapes, threads, mode, rounds):
    require_card()
    entry = load_module("official_qwen", EXAMPLES / "qwen3_14b_decode/main.py")
    driver = entry._load_tmr_driver()
    golden = mode in ("audit", "gold", "matrix")
    driver.configure_logging("info" if golden else "timing")
    spec = driver._chip_spec(entry.ORCHESTRATION_SOURCE, "aicpu_orchestration_entry")
    assert len(spec["incores"]) == 37
    signature = spec["orchestration"]["signature"]
    params = driver.param_specs(driver.N_LAYERS)
    assert len(signature) == len(params)
    worker = driver.Worker(level=2, platform="a2a3", runtime=entry.RUNTIME, device_id=DEVICE)
    handle = worker.register(artifact(label))
    worker.init()
    try:
        for shape in shapes.split(","):
            exercise(worker, handle, driver, params, signature, label, shape, threads, mode, rounds, golden)
    finally:
        worker.close()


def exercise(worker, handle, driver, params, signature, label, shape, threads, mode, rounds, golden):
    seed, seq = SHAPES[shape]
    fixture = torch.load(LAB / "work" / "tmp" / f"fixture_{seed}_{seq}.pt", weights_only=True, mmap=True)
    assert fixture["seed"] == seed and fixture["seq"] == seq and driver.N_LAYERS == 40
    assert (driver.TestQwen314BDecode.RTOL, driver.TestQwen314BDecode.ATOL) == (0.05, 0.1)
    child = driver.ChildMemoryTaskArgs(worker)
    try:
        memory(worker, "before")
        for desc, direction in zip(params, signature):
            base = fixture["base"][desc.name]
            copies = desc.shape[0] // base.size(0)
            assert copies in (1, driver.N_LAYERS)
            tensor = base if copies == 1 else torch.cat([base] * copies)
            if fixture.get("distinct"):
                vary(desc.name, tensor, fixture["style"])
            assert tuple(tensor.shape) == desc.shape
            child.add(desc.name, tensor, direction)
            del tensor
        memory(worker, "uploaded")
        args = child.build_args(expected_count=len(params))
        config = driver._build_config({}, enable_chip_swimlane=0, dump_args=0, enable_pmu=0,
                                      enable_dep_gen=False, enable_scope_stats=False, output_prefix="")
        if label != "O":
            config.aicpu_thread_num = threads
        else:
            assert threads == 4 and config.aicpu_thread_num in (0, threads)
        event("case", workload="qwen", shape=shape, seq=seq, seed=seed, label=label, mode=mode,
              threads=threads, rounds=rounds, level=os.getenv("HBG_OPT_LEVEL"))
        driver.log_torch_backend_autoload_once()
        for ordinal, i in enumerate(series(mode, rounds, label, threads, config, registration=handle)):
            if golden or (ordinal and not i):
                out = torch.full_like(fixture["expected"]["out"], float("nan")) if golden else fixture["base"]["out"]
                worker.copy_to(child.buffers["out"], out)
                if ordinal:
                    for name in ("k_cache", "v_cache"):
                        worker.copy_to(child.buffers[name], torch.cat([fixture["base"][name]] * driver.N_LAYERS))
            invoke(worker, handle, args, config, i)
            if golden or i + 1 == rounds:
                check(worker, child.buffers, driver, fixture, i)
        memory(worker, "after")
        event("pass", shape=shape, rounds=rounds)
    finally:
        child.release()


if __name__ == "__main__":
    build, distribution, budget, phase, length = sys.argv[1:]
    run(build, distribution, int(budget), phase, int(length))
