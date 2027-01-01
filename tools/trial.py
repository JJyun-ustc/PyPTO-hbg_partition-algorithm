"""Common process boundary, input identity and wall clock for all four suites."""

import importlib.util
import json
import os
from pathlib import Path
import sys
import time

import torch
from simpler_setup import scene_test_cache


PACK = Path(os.environ["PACK"])
LAB = Path(os.environ["LAB"])
DEVICE = int(os.environ["TASK_DEVICE"])
EXAMPLES = Path("examples/a2a3/host_build_graph")
WORKLOADS = PACK / "workloads"
LOGS = LAB / "logs"


def require_card():
    if not __debug__:
        raise RuntimeError("Python assertions must be enabled for all correctness and timing checks")
    lock = os.fstat(int(os.environ["HBG_LOCK_FD"]))
    if not os.path.samestat(lock, os.stat("/data/hbg/check.lock")):
        raise RuntimeError("invalid card lock descriptor")
    torch.set_num_threads(4)
    assert Path.cwd().resolve().is_relative_to(LAB)


def load_module(name, source):
    spec = importlib.util.spec_from_file_location(name, source)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module


def event(kind, **fields):
    print("RESULT", json.dumps(dict(event=kind, **fields), sort_keys=True, allow_nan=False), flush=True)


def memory(worker, point):
    snapshot = worker.device_memory_info()
    event("memory", point=point, total=snapshot.total_bytes, used=snapshot.total_bytes - snapshot.free_bytes)


def artifact(manifest):
    key = (LOGS / (manifest + ".artifact")).read_text().strip()
    assert len(key) == 64 and int(key, 16)
    result = scene_test_cache._load(key)
    if result is None:
        raise RuntimeError("Missing CPU prebuild, refusing to compile on card")
    event("callable", key=key, manifest=manifest)
    return result


if os.getenv("HBG_HEAP_DIAGNOSTIC") == "1":
    import ctypes
    watch = ctypes.CDLL(None)
    watch.watch_begin.argtypes, watch.watch_begin.restype = [], None
    watch.watch_end.argtypes, watch.watch_end.restype = [ctypes.c_int], None
else:
    watch = None


class Comparison:
    """One process, separate registrations and native synchronizations per arm.

    The transfer and verification loops remain those of the existing official
    harness. No timed call contains a registration change or an input reset.
    """
    def __init__(self, worker, binary, handle, sequence):
        self.worker = worker
        self.binary = binary
        self.current = handle
        self.sequence = sequence
        self.used = False

    def select(self, rounds, label, config, flat):
        for level, budget in self.sequence:
            if label == "U":
                os.environ["HBG_OPT_LEVEL"] = str(level)
            if self.used:
                self.worker.unregister(self.current)
                self.current = self.worker.register(self.binary)
            self.used = True
            if label != "O":
                config.aicpu_thread_num = budget
            assert not flat or not level
            assert label != "O" or budget == 4
            event("condition", label=label, level=level, threads=budget, rounds=rounds,
                  order_check=bool(os.getenv("HBG_VERIFY_ORDER")) and level >= 2, registration="fresh")
            yield from range(rounds)


def series(mode, rounds, label, threads, config, flat=False, registration=None):
    """A registration has a fixed profile for its entire measured series."""
    if isinstance(registration, Comparison):
        assert mode in ("timing", "matrix", "alloc")
        yield from registration.select(rounds, label, config, flat)
        return
    if mode != "matrix":
        yield from range(rounds)
        return
    budgets = [4] if label == "O" else [4, 6]
    levels = range(4) if label == "U" and not flat else [0]
    for level in levels:
        if label == "U":
            os.environ["HBG_OPT_LEVEL"] = str(level)
        for budget in budgets:
            if label != "O":
                config.aicpu_thread_num = budget
            event("condition", label=label, level=level, threads=budget, rounds=rounds,
                  order_check=bool(os.getenv("HBG_VERIFY_ORDER")) and level != 0)
            yield from range(rounds)


profile = os.getenv("HBG_PROFILE_WITNESS") == "1"


def invoke(worker, handle, args, config, index):
    if isinstance(handle, Comparison):
        handle = handle.current
    if profile:
        before = time.time_ns()
    if watch:
        watch.watch_begin()
    start = time.perf_counter_ns()
    worker.run(handle, args, config)
    elapsed = time.perf_counter_ns() - start
    if profile:
        event("interval", index=index, begin_ns=before, end_ns=time.time_ns())
    if watch:
        watch.watch_end(index)
    event("run", index=index, wall_ns=elapsed)
