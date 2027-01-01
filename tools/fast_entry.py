"""Use the original workload, formal runner and oracle for every measured arm."""
import json
import os
from pathlib import Path
import sys
import time

from simpler.worker import Worker
from simpler_setup.log_config import configure_logging
from trial import DEVICE, EXAMPLES, Comparison, artifact, event, load_module, require_card


def run(path):
    require_card()
    spec = json.loads(path.read_text())
    label, mode, dose = spec["label"], spec["mode"], spec["rounds"]
    assert label in ("U","O","F","C","D2","ZW2")
    assert mode in ("matrix","timing","alloc")
    assert (mode == "matrix") == bool(os.getenv("HBG_VERIFY_ORDER"))
    assert (mode == "alloc") == bool(os.getenv("HBG_HEAP_DIAGNOSTIC"))
    configure_logging("info" if mode == "matrix" else "timing")
    worker = Worker(level=2, platform="a2a3", runtime="host_build_graph", device_id=DEVICE)
    prepared = []
    registered = set()
    for segment in spec["segments"]:
        suite = segment["suite"]
        name = label if suite == "qwen" else suite
        assert label == "U" or suite == "qwen"
        code = artifact(name)
        # The L2 registry deduplicates handles by callable digest. A second
        # live reference would keep the first registration's cache alive.
        prepared.append((code, None if name in registered else worker.register(code)))
        registered.add(name)
    worker.init()
    try:
        for position, (seg, (binary, handle)) in enumerate(zip(spec["segments"], prepared, strict=True)):
            if handle is None:
                handle = worker.register(binary)
            name, shapes = seg["suite"], seg["shapes"]
            sequence = seg["sequence"]
            event("start_segment", **seg, time_ns=time.monotonic_ns())
            if mode == "timing" or spec.get("protocol") == "v41":
                handle = Comparison(worker, binary, handle, sequence)
            first, budget = sequence[0]
            if label == "U":
                os.environ["HBG_OPT_LEVEL"] = str(first)
            if name.endswith("_burst"):
                from v41_burst import exercise
                exercise(worker, handle, name, shapes, budget, mode, dose)
            elif name == "qwen":
                from qwen import exercise
                entry = load_module("official_qwen", EXAMPLES / "qwen3_14b_decode/main.py")
                driver = entry._load_tmr_driver()
                model = driver._chip_spec(entry.ORCHESTRATION_SOURCE, "aicpu_orchestration_entry")
                signature = model["orchestration"]["signature"]
                params = driver.param_specs(driver.N_LAYERS)
                assert len(model["incores"]) == 37 and len(signature) == len(params)
                for shape in shapes:
                    exercise(worker, handle, driver, params, signature, label, shape, budget, mode, dose, mode=="matrix")
            elif name in ("stack","local"):
                import ds_run
                ds_run.exercise(worker, handle, name, shapes, budget, mode, dose)
            else:
                import operators
                family, form = name.split("_")
                cls, call = operators.scene(family, form == "graph")
                for shape in shapes:
                    operators.exercise(worker, handle, cls(), call, name, shape, budget, mode, dose)
            if any(next_seg["suite"] == name for next_seg in spec["segments"][position + 1:]):
                worker.unregister(handle.current if isinstance(handle, Comparison) else handle)
            event("end_segment", suite=name, time_ns=time.monotonic_ns())
    finally:
        worker.close()


if __name__ == "__main__":
    run(Path(sys.argv[1]))
