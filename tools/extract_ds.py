"""Slice the pinned EP2 orchestration into rank-zero subprograms.

Line ranges below are provenance in the immutable upstream *source file*.
There is no indexing of scheduler nodes. Re-use computations byte for byte.
"""
import hashlib
import json
from pathlib import Path
import re

PACK = Path(__file__).resolve().parents[1]
SOURCE = (PACK / "simpler/examples/a2a3/host_build_graph/deepseek_v4_flash_decode"
          / "kernels/orchestration/decode_fwd_graph.cpp")
SHA = hashlib.sha256(SOURCE.read_bytes()).hexdigest()
assert SHA == "b1ab0447dd7d7b6d3f183775b5758aba084ab2f58d421c9218cba6137e2ace39", "re-audit source spans on upstream update"
LINES = SOURCE.read_text().splitlines(keepends=True)


def src(a, b=None):
    return "".join(LINES[a-1:b or a])


def reference(name, n, parent="args"):
    return f"    const simpler::hbg::Tensor &{name} = {parent}.tensor({n}).ref();\n"


def local_body():
    # Preserve all HC, norm, gate, route_hash (the upstream layer-2 arm),
    # shared and expert tasks. Export the shared and local outputs directly.
    result = "void local_experts(const GraphTaskArgs &args) {\n" + src(1278, 1296)
    exported = ["ext_input_ids", "x_attn_csa_inline721"]
    for line in (1397, 1398, 1399, 1414, 1396, 1798):
        exported.append(re.search(r"&(\w+) =", src(line))[1])
    result += "".join(reference(name, i) for i, name in enumerate(exported, start=19))
    result += src(1313) + "    int32_t nt_inline677__rv_v2 = static_cast<int32_t>(ext_input_ids.shapes[0]);\n"
    result += src(1325, 1363) + src(1376, 1380) + src(1381).split(",")[0] + "\n" + src(1383, 1395)
    result += src(1416, 1588) + "        {\n" + src(1597, 1607) + src(1619, 1714)
    result += src(1792) + src(1800, 2075) + "        }\n    }\n}\n\n"
    assert result.count(".set_predicate(expert_rows_pred)") == 6
    assert "config." not in result
    return result


def local_submit():
    # A single layer of the official repeated routed weights is resident.
    # The rank-0 shard for layer 2 is already selected at fixture creation.
    pre = "    {\n        int32_t csa_layer_inline714 = 2;\n"
    pre += "        auto x_attn_csa_inline721 = state(csa_layer_inline714);\n"
    pre += src(7826, 7904) + src(7992, 8068)
    pre += re.sub(r"(routed_w[123](?:_scale)?)_csa_inline\d+", r"ext_\1", src(8069, 8074))
    pre += src(8075, 8080) + src(8084) + src(8090)
    for name in ("local_x", "local_scale", "local_weight", "recv_count_out"):
        pre += f"        csa_moe_block_args.add_input(ext_{name});\n"
    for name in ("shared_out", "expert_out"):
        pre += f"        csa_moe_block_args.add_inout(ext_{name});\n"
    pre += ("        csa_moe_block_args.add_scalar(csa_layer_inline714);\n"
            "        rt_submit_graph(&local_experts, csa_moe_block_args);\n    }\n")
    return pre


def generate(local):
    name = "local" if local else "stack"
    unit = src(1, 1232) + "\n"
    if local:
        unit += local_body()
    else:
        unit += src(2151, 2999) + "\n"
    unit += src(3851, 4521) + "\n" + src(6189, 6192)
    # Graphs see contiguous [T,HC_MULT,D] views of a distinct activation per
    # layer. This allows auditing *every* layer after a single worker.run.
    entry = src(6301, 6327) + src(6339, 6342)
    entry += src(6343).split(",")[0] + "\n" + src(6345, 6355)
    entry += """    uint32_t embedding_offset[] = {0, 0, 0};
    auto x_hc_inline711 = ext_states.view(x_hc_inline711_ci_shapes, embedding_offset);
"""
    entry += src(6362, 6478) + src(6487, 6664) + src(6860, 7025)
    entry += """    auto state = [&](uint32_t layer) {
        uint32_t offsets[] = {(layer + 1) * x_hc_inline711_ci_shapes[0], 0, 0};
        return ext_states.view(x_hc_inline711_ci_shapes, offsets);
    };
    auto x_attn0_inline706 = state(0);
    auto x_attn1_inline694 = state(1);
"""
    entry += src(7221, 7245) + src(7298, 7322).replace("hidden_inline709", "x_attn0_inline706")
    entry += src(7355, 7822)
    if not local:
        entry += src(8098, 8399) + src(8657, 8659)
        entry += """        submit_csa_attn_block(
            csa_layer_inline714, loop_i_inline712, state(csa_layer_inline714), state(csa_layer_inline714 - 1));
        submit_hca_attn_block(
            hca_layer_inline704, loop_i_inline712, state(hca_layer_inline704), state(csa_layer_inline714));
    }
    submit_csa_attn_block(42, 20, state(42), state(41));
"""
    else:
        entry += "    submit_csa_attn_block(2, 0, state(2), state(1));\n" + local_submit()
    entry += "}\n\n" + src(8878)
    slots = {v: int(i) for v, i in re.findall(r"&ext_(\w+) = orch_args.tensor\((\d+)\)", src(6193, 6284))}
    tensors = {v: i for v, i in slots.items() if f"ext_{v}" in entry and i <= 68}
    tensors["states"] = "x"
    if local:
        tensors.update(local_x="i", local_scale="i", local_weight="i", recv_count_out="i",
                       shared_out="x", expert_out="x")
    unit = unit.replace(".expected_arg_count = 106", f".expected_arg_count = {len(tensors)}")
    unit += "".join(reference("ext_" + v, i, "orch_args") for i, v in enumerate(tensors))
    unit += entry
    missing = set(re.findall(r"\bext_(\w+)", unit)) - tensors.keys()
    assert not missing, missing
    assert all(x not in unit for x in ("dispatch_push", "combine_wait", "comm_config", "signal_clear"))
    (PACK / f"workloads/{name}.cpp").write_text(unit)
    result = {"upstream": str(SOURCE.relative_to(PACK)), "sha256": SHA, "slots": tensors}
    (PACK / f"workloads/{name}.json").write_text(json.dumps(result, indent=2) + "\n")
    print(name, len(tensors), "arguments", len(unit), "bytes")


def emit_routing():
    # Fixture acquisition only. Stop at the rank-local head immediately
    # before the EP2 dispatch and expose the four real payloads to the host.
    template = (PACK / "workloads/local.cpp").read_text()
    cut = template.index("        for (int64_t mt_inline2667")
    result = template[:cut]
    tensors = json.loads((PACK / "workloads/local.json").read_text())["slots"]
    original = len(tensors)
    tensors = {k: v for k, v in tensors.items()
               if (isinstance(v, int) and v not in range(45, 57)) or k == "states"}
    pos = result.index("    const simpler::hbg::Tensor &routed_w1_csa", result.index("void local_experts"))
    names = ["ext_input_ids", "x_attn_csa_inline721"]
    for k in (1387, 1388, 1389, 1390):
        names.append(re.search(r"&(\w+) =", src(k))[1])
    result = result[:pos] + "".join(reference(v, i) for i, v in enumerate(names, 7)) + result[result.index(src(1313), pos):]
    result = result.replace(src(1334, 1343), "")
    refs = src(1384, 1386) + src(1391, 1395)
    refs = re.sub(r"get_ref\((\d+)\)", lambda m: "get_ref(%d)" % (int(m[1]) - (4 if int(m[1]) >= 7 else 0)), refs)
    result = result[:result.index(src(1376))] + src(1376) + ",".join(src(1377).split(",")[:3]) + ",\n"
    result += src(1379, 1380) + src(1381).split(",")[0] + "\n" + src(1383) + refs
    result += template[template.index(src(1416), template.index("void local_experts")):cut]
    result += "    }\n}\n\n" + template[template.index("void swa_attn_block("):]
    result = result[:result.index(src(7992))] + result[result.index(src(8061)):]
    cut = result.index("        csa_moe_block_args.add_input(ext_routed_w1)")
    tail = result.index("        csa_moe_block_args.add_scalar", cut)
    submit = src(8084) + src(8090)
    for name in ("xq", "scale", "ids", "weights"):
        tensors[name] = "x"
        submit += f"        csa_moe_block_args.add_inout(ext_{name});\n"
    result = result[:cut] + submit + result[tail:]
    cut = result.index(src(6192)) + len(src(6192))
    args = "".join(reference("ext_" + v, i, "orch_args") for i, v in enumerate(tensors))
    result = result[:cut] + args + result[result.index(src(6301)):]
    result = result.replace(f".expected_arg_count = {original}", f".expected_arg_count = {len(tensors)}")
    result = result.replace("local_experts", "dispatch_payload")
    assert not set(re.findall(r"\bext_(\w+)", result)) - tensors.keys()
    assert not re.search(r"rt_submit_aic_task\(186", result)
    (PACK / "workloads/routing.cpp").write_text(result)
    info = {"upstream": str(SOURCE.relative_to(PACK)), "sha256": SHA, "slots": tensors}
    (PACK / "workloads/routing.json").write_text(json.dumps(info, indent=2) + "\n")
    print("routing payloads (no timing)", len(tensors))


if __name__ == "__main__":
    generate(False)
    generate(True)
    emit_routing()
