"""Resolve the same upstream build cache used by the official L2 harness."""

import hashlib
import importlib
import sys
from pathlib import Path

from cases import manifest, scene
from trial import LOGS

st = importlib.import_module("simpler_setup.scene_test")
get = st.get_or_compile
keys = []


def capture(key, submit):
    loaded = get(key, submit)
    keys.append(key)
    return loaded


def compile_case(name, spec):
    keys.clear()
    print("Compiling", name, len(spec["incores"]), flush=True)
    key = st.l3_compile_cache_key("hbg.unified", name, name, "a2a3", "host_build_graph")
    st.compile_chip_callable_spec(spec, "a2a3", "host_build_graph", key)
    assert len(keys) == 1
    path = Path("build/cache/kernels") / keys[0] / "callable.bin"
    assert path.is_file()
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    (LOGS / f"{name}.artifact").write_text(keys[0] + "\n")
    (LOGS / f"{name}.sha256").write_text(f"{digest}  {path}\n")
    print("Compiled", name, keys[0][:10], flush=True)


if __name__ == "__main__":
    st.get_or_compile = capture
    for unit in sys.argv[1:]:
        if unit in ("attention", "bgemm"):
            for graph in (False, True):
                case, callable_spec = scene(unit, graph)
                compile_case(manifest(unit, graph), callable_spec)
        elif unit in ("stack", "local", "routing"):
            from deepseek import chip_spec
            compile_case(unit, chip_spec(unit))
        else:
            raise ValueError(unit)
