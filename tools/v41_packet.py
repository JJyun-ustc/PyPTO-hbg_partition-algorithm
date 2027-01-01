"""Generate a multi-request packet solely from the entry direction vector.

All child payloads, single-step functions and orchestration inputs are inherited.
Each step gets a private copy of every mutable tensor. Immutable inputs and
scalar values are shared. No step can feed a later step through those copies.
"""
import sys
from pathlib import Path

from cases import scene
from deepseek import chip_spec
from simpler.task_interface import ArgDirection as D
from trial import LAB

K = 8
BASE = {"attention_burst":"attention_graph","bgemm_burst":"bgemm_graph","local_burst":"local"}


def model(name):
    entry=BASE[name]
    return chip_spec(entry) if entry=="local" else scene(entry.split("_")[0],True)[1]


def packed(signature):
    writes=[j for j,d in enumerate(signature) if d!=D.IN]
    assert writes and all(signature[j] in (D.INOUT,D.OUT) for j in writes)
    return writes,list(signature)+[signature[j] for _ in range(1,K) for j in writes]


def compile_one(name):
    from compile_cases import st, compile_case, capture
    spec=model(name)
    orch=spec["orchestration"]
    signature=orch["signature"]
    writes,combined=packed(signature)
    src=Path(orch["source"])
    prefix="""#define aicpu_orchestration_entry packet_step
#define aicpu_orchestration_config packet_config
"""
    indices=", ".join(str(writes.index(j) if j in writes else -1) for j in range(len(signature)))
    suffix=f"""
#undef aicpu_orchestration_entry
#undef aicpu_orchestration_config
static_assert({len(combined)} <= CHIP_MAX_TENSOR_ARGS);
extern "C" __attribute__((visibility("default")))
OrchestrationConfig aicpu_orchestration_config(const ChipTaskArgs &packet) {{
    auto config = packet_config(packet);
    config.expected_arg_count += {len(combined)-len(signature)};
    return config;
}}
extern "C" __attribute__((visibility("default")))
void aicpu_orchestration_entry(const ChipTaskArgs &packet) {{
    constexpr int write_rank[] = {{ {indices} }};
    for (int step = 0; step < {K}; ++step) {{
        ChipTaskArgs args;
        for (int j = 0; j < {len(signature)}; ++j) {{
            const int i = step && write_rank[j] >= 0
                ? {len(signature)} + (step - 1) * {len(writes)} + write_rank[j] : j;
            args.add_input(packet.tensor(i).ref());
        }}
        for (int j = 0; j < packet.scalar_count(); ++j)
            args.add_scalar(packet.scalar<uint64_t>(j));
        packet_step(args);
    }}
}}
"""
    path=LAB/"build"/(name+".cpp")
    path.write_text(prefix+src.read_text()+suffix)
    orch.update(source=str(path),signature=combined)
    st.get_or_compile=capture
    compile_case(name,spec)
    from kernel_identity import kernel_hashes
    before=list(kernel_hashes("U",BASE[name]))
    after=list(kernel_hashes("U",name))
    assert before and after==[r|dict(manifest=name) for r in before]
    print("SAME CHILDREN",name,len(before),"K",K,"tensors",len(combined),"private",len(writes),flush=True)


if __name__=="__main__":
    for n in sys.argv[1:] or BASE:
        compile_one(n)
