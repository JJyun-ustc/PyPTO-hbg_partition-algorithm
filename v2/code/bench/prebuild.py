"""Record the exact digest the scene loader validated during CPU prebuild."""
import importlib
from pathlib import Path
import runpy
import sys

root = Path(__file__).resolve().parents[1] / 'work'
scene = importlib.import_module("simpler_setup.scene_test")
get = scene.get_or_compile
keys = []
def track(key, compile_fn):
    result = get(key, compile_fn)
    keys.append(key)
    return result
scene.get_or_compile = track
path = Path.cwd() / 'examples/a2a3/host_build_graph/qwen3_14b_decode/main.py'
sys.argv = [str(path), '-p', 'a2a3', '--compile-only', '--compile-workers', '6']
try:
    runpy.run_path(str(path), run_name='__main__')
except SystemExit as exc:
    if exc.code not in (0, None):
        raise
assert len(keys)==1, keys
assert (Path("build/cache/kernels") / keys[0] / "callable.bin").is_file()
(root / 'logs' / (Path.cwd().name + '.artifact')).write_text(keys[0] + '\n')
print("CPU artifact verified", keys[0][:10], flush=True)
