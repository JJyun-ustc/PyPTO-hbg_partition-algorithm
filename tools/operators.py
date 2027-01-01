"""Unmodified official argument generators, mathematical oracles and L2 Worker API."""

from contextlib import ExitStack
import importlib
import os
import sys

import torch

from simpler.task_interface import TensorTransfer
from simpler.worker import Worker
from simpler_setup import TaskArgsBuilder, TensorArg
from simpler_setup.log_config import configure_logging
from cases import bg_params, pa_params, scene
from trial import DEVICE, artifact, event, invoke, memory, require_card, series

st = importlib.import_module("simpler_setup.scene_test")


def materialize(case, suite, shape):
    params = pa_params(type(case), shape) if suite == "attention" else bg_params(shape)
    torch.manual_seed(1234)
    args = case.generate_args(params)
    resident = []
    for spec in args.specs:
        if isinstance(spec, TensorArg):
            if spec.transfer == TensorTransfer.NONE:
                # Host configuration can share the same CPU storage as the
                # corresponding device input in the upstream BGEMM fixture.
                spec = spec._replace(value=spec.value.clone(), child_memory=False)
            else:
                spec = spec._replace(child_memory=True)
        resident.append(spec)
    args = TaskArgsBuilder(*resident)
    golden = args.clone()
    case.compute_golden(golden, params)
    return args, golden, params


def exercise(worker, handle, case, spec, key, shape, threads, mode, rounds):
    suite, form = key.split("_")
    test, golden, params = materialize(case, suite, shape)
    if mode in ("timing", "matrix"):
        # Check exactly what this process generated, outside every measured call.
        from operator_bytes import identity
        inputs, oracle = identity(test, golden, suite)
        event("materials", suite=suite, shape=shape, inputs=inputs, golden=oracle)
    signature = spec["orchestration"]["signature"]
    assert (case.RTOL, case.ATOL) == (1e-3, 1e-3)
    event("case", workload=suite, shape=shape, form=form, params=params, threads=threads, rounds=rounds,
          rtol=case.RTOL, atol=case.ATOL, label="U", mode=mode, level=os.getenv("HBG_OPT_LEVEL"))
    with ExitStack() as leases:
        # Two simultaneous sets of independently allocated real tensors test
        # exact-key invalidation without changing any kernel or byte extent.
        slots = []
        for _ in range(2 if mode == "alloc" else 1):
            child = leases.enter_context(st._child_memory_args(worker, test, signature))
            args, names = st._build_l2_ref_args(test, signature, worker, child_args=child)
            slots.append((child, args))
        assert names == (["out"] if suite == "attention" else ["C"])
        name = names[0]
        original = getattr(test, name).clone()
        if suite == "attention":
            original.fill_(float("nan"))
        expected = getattr(golden, name)
        config = case._build_config({"aicpu_thread_num": threads})
        memory(worker, "uploaded")
        for i in series(mode, rounds, "U", threads, config, flat=form == "flat", registration=handle):
            child, args = slots[(i // 2) % len(slots)]
            worker.copy_to(child.buffers[name], original)
            invoke(worker, handle, args, config, i)
            if mode in ("gold", "audit", "matrix", "alloc") or i + 1 == rounds:
                child.copy_back(test, names)
                value = getattr(test, name)
                assert value.shape == expected.shape and torch.isfinite(value).all() and torch.isfinite(expected).all()
                case.compare_outputs(test, golden, names, params)
                err = (value.float() - expected.float()).abs()
                event("check", shape=shape, index=i, name=name, maximum=err.max().item(), mean=err.mean().item(),
                      n=value.numel(), passed=True)
        memory(worker, "after")
        event("pass", shape=shape, rounds=rounds)


def run(key, shapes, threads, mode, rounds):
    require_card()
    configure_logging("info" if mode in ("gold", "audit", "matrix") else "timing")
    suite, form = key.split("_")
    cls, spec = scene(suite, form == "graph")
    worker = Worker(level=2, platform="a2a3", runtime="host_build_graph", device_id=DEVICE)
    handle = worker.register(artifact(key))
    worker.init()
    try:
        for shape in shapes.split(","):
            exercise(worker, handle, cls(), spec, key, shape, threads, mode, rounds)
    finally:
        worker.close()


if __name__ == "__main__":
    build, selection, budget, phase, length, label = sys.argv[1:]
    assert build == "U"
    run(label, selection, int(budget), phase, int(length))
