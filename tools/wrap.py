"""Extract Graph orchestration units. InCore compilation still names the original files."""

import difflib
import re
from pathlib import Path
from textwrap import dedent, indent

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "simpler/examples/a2a3/host_build_graph"
DEST = ROOT / "workloads"
AUDIT = ROOT / "audit"


def save(name, src, original, transformed):
    DEST.mkdir(exist_ok=True)
    target = DEST / (name + "_graph.cpp")
    target.write_text(transformed)
    patch = difflib.unified_diff(original.splitlines(True), transformed.splitlines(True),
                                 str(src.relative_to(ROOT)), str(target.relative_to(ROOT)))
    (AUDIT / (name + ".patch")).write_text("".join(patch))
    for token in ("rt_submit_aic_task", "rt_submit_aiv_task", "set_dependencies(", "alloc_tensors("):
        assert original.count(token) == transformed.count(token), (token, name)
    assert transformed.count("rt_submit_graph(") == 1


def bgemm():
    src = SRC / "benchmark_bgemm/kernels/orchestration/bgemm_orch.cpp"
    text = src.read_text()
    start = text.index("            CoreTaskArgs params_gemm;")
    end = text.index("            total_add++;", start)
    body = dedent(text[start:end]).replace("total_gemm++;\n", "")
    wrapper = """            GraphTaskArgs boundary;
            boundary.add_input(A_view);
            boundary.add_input(B_view);
            boundary.add_inout(C_view);
            boundary.add_input(ext_config);
            auto k_step = [](const GraphTaskArgs &args) {
                const auto &A_view = args.tensor(0).ref();
                const auto &B_view = args.tensor(1).ref();
                const auto &C_view = args.tensor(2).ref();
                const auto &ext_config = args.tensor(3).ref();
                uint32_t group_shapes[] = {A_view.shapes[0]};
                TensorCreateInfo group_ci(group_shapes, 1, DataType::FLOAT32);
""" + indent(body, " " * 16) + """            };
            rt_submit_graph(+k_step, boundary);
            total_gemm++;
"""
    head = text[:start].replace("    TensorCreateInfo group_ci(group_shapes, 1, DataType::FLOAT32);\n", "")
    save("bgemm", src, text, head + wrapper + text[end:])


def attention():
    src = SRC / "paged_attention_unroll_manual_scope/kernels/orchestration/paged_attention_orch.cpp"
    text = src.read_text()
    shape_start = text.index("    uint32_t oi_shapes")
    shape_end = text.index("#ifdef", shape_start)
    shapes = dedent(text[shape_start:shape_end])
    start = text.index("                TaskOutputTensors alloc_outs")
    end = text.index("\n            }\n            CYCLE_COUNT_LAP(prof_scope_and_loop);", start)
    body = text[start:end]
    body = re.sub(r"(?ms)^#ifdef ENABLE_PROFILING.*?^#endif\n", "", body)
    body = re.sub(r"(?m)^ +CYCLE_COUNT_LAP\(.*?\);\n", "", body)
    assert body.count("b_idx * block_num + bn") == 2
    body = body.replace("b_idx * block_num + bn", "args.scalar(1 + bn / N_UNROLL)")
    body = body.replace("params_sf.add_scalar(scale_value)", "params_sf.add_scalar(args.scalar(0))")
    config = """struct UnrollConfig : simpler::hbg::ConfigBase {
    uint64_t sequence;
    uint64_t block;
    uint64_t hash() const { return simpler::hbg::config_hash(sequence, block); }
    bool operator==(const UnrollConfig &o) const { return sequence == o.sequence && block == o.block; }
};

"""
    wrap = """                GraphTaskArgs boundary;
                boundary.add_input(qi);
                boundary.add_input(key_cache);
                boundary.add_input(value_cache);
                boundary.add_input(block_table);
                boundary.add_inout(out_view);
                boundary.add_scalar(scale_value);
                for (uint64_t bn = 0; bn < bn_this_batch; bn += N_UNROLL) {
                    boundary.add_scalar(b_idx * block_num + bn);
                }
                UnrollConfig config{};
                config.sequence = cur_seq;
                config.block = block_size;
                auto unroll_group = [](const GraphTaskArgs &args, const UnrollConfig &cfg) {
                    const auto &qi = args.tensor(0).ref();
                    const auto &key_cache = args.tensor(1).ref();
                    const auto &value_cache = args.tensor(2).ref();
                    const auto &block_table = args.tensor(3).ref();
                    const auto &out_view = args.tensor(4).ref();
                    const auto data_type = qi.dtype;
                    const uint64_t q_tile = qi.shapes[0];
                    const uint64_t head_dim = qi.shapes[1];
                    const uint64_t cur_seq = cfg.sequence;
                    const uint64_t block_size = cfg.block;
                    const uint64_t bn_this_batch = (cur_seq + block_size - 1) / block_size;
""" + indent(shapes, " " * 20) + """                    SIMPLER_SCOPE(ScopeMode::MANUAL) {
""" + indent(dedent(body), " " * 24) + """
                    }
                };
                rt_submit_graph(+unroll_group, boundary, config);"""
    head = text[:shape_start] + text[shape_end:start]
    head = head.replace('extern "C" {', config + 'extern "C" {')
    save("attention", src, text, head + wrap + text[end:])


if __name__ == "__main__":
    bgemm()
    attention()
