"""Uniform official scene selections and extended parameter sweeps."""

import copy

from trial import EXAMPLES, WORKLOADS, load_module


def scene(suite, wrapped):
    if suite == "attention":
        name = "paged_attention_unroll_manual_scope"
        source = EXAMPLES / name / f"test_{name}.py"
        cls = load_module("official_attention", source).TestPagedAttentionUnrollManualScopeHostBuildGraph
    elif suite == "bgemm":
        name = "benchmark_bgemm"
        source = EXAMPLES / name / f"test_{name}.py"
        cls = load_module("official_bgemm", source).TestBenchmarkBgemmHostBuildGraph
    else:
        raise ValueError(suite)
    spec = copy.deepcopy(cls.CALLABLE)
    if wrapped:
        spec["orchestration"]["source"] = str(WORKLOADS / f"{suite}_graph.cpp")
    return cls, spec


def pa_params(cls, case):
    index = {"short": 4, "many": 0, "wide": 1, "head256": 2, "ragged": 1, "long": 1}[case]
    params = dict(cls.CASES[index]["params"], child_memory=True)
    if case == "ragged":
        lengths = [127, 4096, 4097, 8100, 8192, 9201, 12288, 16361] * 3
        params.update(batch=len(lengths), context_lens_list=lengths, context_len=max(lengths))
    if case == "long":
        params.update(batch=8, context_len=32768)
    return params


def bg_params(case):
    tile, k, groups, loop = map(int, case.split("x"))
    assert tile in [16, 32, 64, 128] and k > 0 and groups > 0 and loop > 0
    return dict(incore_data_size=tile, grid_k=k, matmul_add_task_num=k * groups, incore_loop=loop)


def manifest(suite, wrapped):
    return suite + ("_graph" if wrapped else "_flat")
