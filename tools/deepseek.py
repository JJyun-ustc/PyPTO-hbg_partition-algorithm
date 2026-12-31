"""Rank-0 subset of the official DeepSeek-V4 Flash decode harvest."""

import ast
import json
from pathlib import Path
from simpler.task_interface import ArgDirection as D
from trial import EXAMPLES, WORKLOADS


def slots(key):
    return json.loads((WORKLOADS / (key + ".json")).read_text())["slots"]


def chip_spec(key):
    # The EP2 worker API is absent in O. Select only pure declarations from
    # the official driver. Never substitute or re-number incore entries.
    here = EXAMPLES.parent / "tensormap_and_ringbuffer/deepseek_v4_flash_decode"
    source = here / "main.py"
    tree = ast.parse(source.read_text())
    selected = [node for node in tree.body
                if (isinstance(node, ast.Assign) and isinstance(node.targets[0], ast.Name)
                    and node.targets[0].id in ("_DIRS", "_ORCH_SIG", "_KERNELS"))
                or (isinstance(node, ast.FunctionDef) and node.name in ("_sig", "_chip_spec"))]
    scope = dict(D=D, Path=Path, HERE=here.resolve())
    exec(compile(ast.Module(selected, []), str(source), "exec"), scope)
    spec = scope["_chip_spec"]("host_build_graph", WORKLOADS / (key + ".cpp"))
    assert len(spec["incores"]) == 368
    orch = spec["orchestration"]
    full = orch["signature"]
    orch["signature"] = [full[i] if isinstance(i, int) else scope["_sig"](i)[0] for i in slots(key).values()]
    return spec
