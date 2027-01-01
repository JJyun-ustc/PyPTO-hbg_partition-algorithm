"""K independent requests in one orchestration, one Worker.run and one firmware window."""
from types import SimpleNamespace

import torch
from simpler.task_interface import CallConfig
from simpler_setup import TaskArgsBuilder, TensorArg
from simpler_setup.scene_test import ChildMemoryTaskArgs
from v41_packet import K, BASE, model, packed
from trial import event, invoke, memory, series


def private(name, step):
    return f"step{step}_{name}" if step else name


def operator(worker, handle, key, shape, threads, mode, rounds):
    from operators import materialize, scene, st
    from operator_bytes import identity
    family = key.split("_")[0]
    cls, spec = scene(family, True)
    case = cls()
    test, golden, params = materialize(case, family, shape)
    inputs, oracle = identity(test, golden, family)
    event("materials", suite=family, shape=shape, inputs=inputs, golden=oracle)
    fields = [s for s in test.specs if isinstance(s, TensorArg)]
    writes, combined = packed(spec["orchestration"]["signature"])
    output, = [fields[i] for i in writes]
    more = [output._replace(name=private(output.name, t), value=output.value.clone()) for t in range(1, K)]
    scalars = [s for s in test.specs if not isinstance(s, TensorArg)]
    builder = TaskArgsBuilder(*fields, *more, *scalars)
    event("case", workload=family, shape=shape, form="burst", steps=K, rounds=rounds,
          rtol=case.RTOL, atol=case.ATOL, label="U", mode=mode, threads=threads)
    config = case._build_config({"aicpu_thread_num": threads})
    with st._child_memory_args(worker, builder, combined) as child:
        args, names = st._build_l2_ref_args(builder, combined, worker, child_args=child)
        assert names == [private(output.name, t) for t in range(K)]
        original = output.value.clone()
        if family == "attention":
            original.fill_(float("nan"))
        expected = getattr(golden, output.name)
        memory(worker, "uploaded")
        for i in series(mode, rounds, "U", threads, config, registration=handle):
            for name in names:
                worker.copy_to(child.buffers[name], original)
            invoke(worker, handle, args, config, i)
            if mode != "timing" or i + 1 == rounds:
                for t, name in enumerate(names):
                    worker.copy_from(output.value, child.buffers[name])
                    actual = output.value
                    assert actual.shape == expected.shape and torch.isfinite(actual).all()
                    case.compare_outputs(test, golden, [output.name], params)
                    err = (actual.float()-expected.float()).abs()
                    event("check", shape=shape, index=i, step=t, name=output.name, maximum=err.max().item(),
                          mean=err.mean().item(), n=actual.numel(), passed=True)
        memory(worker, "after")
    event("pass", shape=shape, rounds=rounds)


def local(worker, handle, key, shape, threads, mode, rounds):
    from ds_run import exports, route, slots, tensor, snapshot
    base = BASE[key]
    sig = model(key)["orchestration"]["signature"]
    writes, combined = packed(sig)
    fields = list(slots(base))
    outputs, feeds = exports(base), route(shape)
    values = outputs | feeds
    config = CallConfig()
    config.aicpu_thread_num = threads
    event("case", workload=base, shape=shape, form="burst", steps=K, rounds=rounds, threads=threads,
          label="U", mode=mode, tensors=len(combined), copied_fields=len(writes))
    with ChildMemoryTaskArgs(worker) as child:
        views = []
        for t in range(K):
            mapping = {}
            for j, (name, direction) in enumerate(zip(fields, sig, strict=True)):
                alias = private(name, t) if j in writes else name
                if not t or j in writes:
                    child.add(alias, values[name] if name in values else tensor(name), direction)
                mapping[name] = child.buffers[alias]
            views.append(SimpleNamespace(buffers=mapping, directions=dict(zip(fields,sig,strict=True))))
        assert set(outputs) <= {fields[j] for j in writes}
        args = child.build_args(expected_count=len(combined))
        memory(worker, "uploaded")
        for ordinal,i in enumerate(series(mode, rounds, "U", threads, config, registration=handle)):
            for view in views:
                if ordinal and (mode=="matrix" or not i):
                    for j in writes:
                        name = fields[j]
                        if name not in outputs:
                            worker.copy_to(view.buffers[name], tensor(name))
                for name, value in outputs.items():
                    worker.copy_to(view.buffers[name], value)
            invoke(worker, handle, args, config, i)
            if mode == "matrix" or i + 1 == rounds:
                for t, view in enumerate(views):
                    event("step", index=i, step=t)
                    snapshot(worker, view, base, shape, mode, outputs, feeds, i, mode=="matrix")
        memory(worker, "after")
    event("pass", shape=shape, rounds=rounds)


def exercise(worker, handle, key, shapes, threads, mode, rounds):
    for shape in shapes:
        fn = local if BASE[key]=="local" else operator
        fn(worker, handle, key, shape, threads, mode, rounds)
