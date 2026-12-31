/*
 * Copyright (c) PyPTO Contributors.
 * This program is free software, you can redistribute it and/or modify it under the terms and conditions of
 * CANN Open Software License Agreement Version 2.0 (the "License").
 * Please refer to the License for details. You may not use this file except in compliance with the License.
 * THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED,
 * INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY, OR FITNESS FOR A PARTICULAR PURPOSE.
 * See LICENSE in the root of the software repository for the full text of the License.
 * -----------------------------------------------------------------------------------------------------------
 */

#include "runtime.h"
#include "orchestration_api.h"
#include "host_build_graph/host/elastic_pipeline.h"
#include "host_build_graph/host/elastic_archive.h"
#include "host_build_graph/host/elastic_decode_layout.h"
#include "host_build_graph/host/release_policy.h"

#include <algorithm>
#include <array>
#include <cstdint>

namespace {

namespace el = simpler::hbg::elastic;
using HbgTensor = simpler::hbg::Tensor;
using simpler::hbg::elastic::Phase;
using simpler::hbg::elastic::Role;

constexpr uint64_t kScratchAlignmentBytes = 1024;
constexpr uint32_t kBfloat16ScratchElements = 524288;
constexpr uint32_t kFloat32ScratchElements = 918016;
constexpr uint32_t kLayers = 40;
constexpr uint32_t kBatch = 16;
constexpr uint32_t kHidden = 5120;
constexpr uint32_t kIntermediate = 17408;
constexpr uint32_t kKvWidth = 1024;
constexpr uint32_t kCacheRowsPerPage = 128 * 8;
constexpr uint32_t kBandWidth = 1024;
constexpr uint32_t kProjectionWidth = 512;
constexpr int32_t kNextWeightIndex = 22;
constexpr uint8_t kBands = kHidden / kBandWidth;
constexpr uint8_t kDownSplits = kIntermediate / kBandWidth;
constexpr std::array<int32_t, 3> kProjectionKernels{6, 9, 10};
constexpr std::array<Role, 3> kProjectionRoles{Role::ProjectQ, Role::ProjectK, Role::ProjectV};
constexpr std::array<uint8_t, 3> kProjectionTiles{
    kHidden / kProjectionWidth, kKvWidth / kProjectionWidth, kKvWidth / kProjectionWidth
};

static_assert(kBands == 5 && kDownSplits == 17);
static_assert(kBands * kBandWidth == kHidden && kDownSplits * kBandWidth == kIntermediate);
static_assert(kProjectionTiles[0] * kProjectionWidth == kHidden && kProjectionTiles[1] * kProjectionWidth == kKvWidth);
static_assert(kProjectionTiles[2] * kProjectionWidth == kKvWidth);
static_assert(kBfloat16ScratchElements == kBatch * (3 * kHidden + kIntermediate));
static_assert(
    kFloat32ScratchElements ==
    kBatch * (4 * kHidden + 2 * kKvWidth + 2 * kIntermediate) + 2 * kScratchAlignmentBytes / sizeof(float)
);

// Profile-informed loop synopsis. Ticks here are rounded us. For each
// ready band the projected tail includes the suffix resource lower bound
// ceil(remaining blocks / 24) * 22. Per-block calendars are solved later.
constexpr el::Pipeline decode_pipeline(uint16_t required = UINT16_MAX) {
    constexpr uint16_t attention = 0, ff = 1, init = 2, seed = 3, residual = 4, projection = residual + kBands;
    std::array<el::Actor, 4 + 2 * kBands> nodes{};
    std::array<el::Arc, 4 + 5 * kBands> edges{};
    nodes[attention] = {295, 0};
    nodes[ff] = {430, 0};
    nodes[init] = {25, 2};
    nodes[seed] = {3, 1};
    size_t e = 0;
    edges[e++] = {attention, ff, 0};
    edges[e++] = {attention, seed, 1};
    edges[e++] = {init, attention, 0};
    edges[e++] = {attention, init, 1};
    for (uint16_t c = 0; c < kBands; ++c) {
        const auto d = static_cast<uint16_t>(residual + c);
        const auto q = static_cast<uint16_t>(projection + c);
        nodes[d] = {static_cast<uint16_t>(11 * (c + 1)), 0};
        nodes[q] = {static_cast<uint16_t>(22 * ((14 * (kBands - c) + 23) / 24)), 1};
        edges[e++] = {ff, d, 0};
        edges[e++] = {d, init, 1};
        edges[e++] = {d, q, 1};
        edges[e++] = {seed, q, 0};
        edges[e++] = {q, attention, 0};
    }
    return el::retime(nodes, edges, required);
}
constexpr auto kPipeline = decode_pipeline();
static_assert(kPipeline.legal == 4 && kPipeline.mask < 4);
constexpr bool kProjectAhead = kPipeline.advanced(1);
constexpr bool kInitAhead = kPipeline.advanced(2);
constexpr auto input_band = [](uint16_t b) { return b % kBands; };
constexpr auto q_cover = el::coalesce<kBands * kProjectionTiles[0], kBands>(input_band, true);
constexpr auto kv_cover = el::coalesce<kBands * kProjectionTiles[1], kBands>(input_band, true);
static_assert(q_cover.valid && kv_cover.valid && kProjectionTiles[1] == kProjectionTiles[2]);

// Fixed, rounded A2/A3 calibration from the warm 40-layer chip traces.
// One issue opportunity approximates 1 us. The table is a scheduling hint.
// It is not a timeout or a substitute for a hardware completion.
constexpr el::Hint decode_hint(Role role, uint8_t delta = 0, uint8_t band = 255, uint8_t tile = 255) {
    uint16_t cost = 4;
    switch (role) {
    case Role::Gate:
    case Role::Up: cost = 40; break;
    case Role::Down: cost = 37; break;
    case Role::PipelinedAttention: cost = 292; break;
    case Role::ProjectQ:
    case Role::ProjectK:
    case Role::ProjectV:
    case Role::Output: cost = 21; break;
    case Role::InitMlp: cost = 24; break;
    case Role::Join: cost = 15; break;
    case Role::Cast:
    case Role::Silu: cost = 5; break;
    default: break;
    }
    return {role, delta, band, tile, cost, static_cast<uint8_t>(kPipeline.mask)};
}

struct DecodeConfig final : simpler::hbg::ConfigBase {
    explicit DecodeConfig(Phase phase) :
        phase(phase) {}

    Phase phase;
    uint8_t cut{static_cast<uint8_t>(kPipeline.mask)};
    uint32_t policy{el::v2::policy_key()};
    uint64_t hash() const {
        return simpler::hbg::config_hash((policy << 16U) | (static_cast<uint32_t>(phase) << 8U) | cut);
    }
    bool operator==(const DecodeConfig &other) const { return phase == other.phase && cut == other.cut && policy == other.policy; }
};

// Each phase identifies exactly one function in this DSO. kPipeline and
// kernel layouts are compile-time constants and this boundary has no scalars.
void bind_program(GraphTaskArgs &args, Phase phase) {
    static std::array<el::Archive, 4> archives;
    always_assert(phase != Phase::Native && phase <= Phase::Once);
    args.elastic_phase = phase;
    args.archive = &archives[static_cast<uint8_t>(phase) - 1];
}

class ScratchArena {
public:
    explicit ScratchArena(const simpler::hbg::Tensor &storage) :
        storage_(storage) {}

    simpler::hbg::Tensor allocate(const TensorCreateInfo &create_info) {
        always_assert(create_info.dtype == storage_.dtype);
        const uint64_t element_size = get_element_size(storage_.dtype);
        const uint64_t alignment = kScratchAlignmentBytes / element_size;
        cursor_ = (cursor_ + alignment - 1) / alignment * alignment;
        const uint64_t tensor_elements = create_info.buffer_size_bytes() / element_size;
        const uint64_t aligned_elements = (tensor_elements + alignment - 1) / alignment * alignment;
        always_assert((cursor_ + aligned_elements) * element_size <= storage_.buffer.size);

        simpler::hbg::Tensor tensor;
        init_tensor_from_create_info(
            tensor, create_info, reinterpret_cast<void *>(static_cast<uintptr_t>(storage_.buffer.addr)),
            storage_.buffer.size
        );
        tensor.owner_task_id = storage_.owner_task_id;
        tensor.start_offset = storage_.start_offset + cursor_;
        cursor_ += aligned_elements;
        return tensor;
    }

private:
    const simpler::hbg::Tensor &storage_;
    uint64_t cursor_{0};
};

HbgTensor layer_view(const HbgTensor &tensor, uint32_t layer, uint32_t rows) {
    const uint32_t offsets[2] = {layer * rows, 0};
    const uint32_t shapes[2] = {rows, tensor.shapes[1]};
    return tensor.view(shapes, offsets);
}

// Compare each *actual* external view to the independent source identity.
// This includes layers whose compiled, address-free template was reused.
bool checked_slice(const HbgTensor &actual, const HbgTensor &src, unsigned layer, unsigned rows) {
    return layer < kLayers && actual.buffer.addr == src.buffer.addr &&
           actual.start_offset == src.start_offset + static_cast<uint64_t>(layer) * rows * src.strides[0] &&
           actual.ndims == 2 && actual.dtype == src.dtype && actual.shapes[0] == rows &&
           actual.shapes[1] == src.shapes[1] && actual.strides[0] == src.strides[0] &&
           actual.strides[1] == src.strides[1] && actual.strides[1] == 1;
}

// Both Graph bodies reserve the aligned row of RMS reciprocals ahead of the FP32 accumulators.
struct ProjectionScratch {
    explicit ProjectionScratch(ScratchArena &arena) {
        const uint32_t rms_shape[] = {kBatch, 1};
        const uint32_t q_shape[] = {kBatch, kHidden};
        const uint32_t kv_shape[] = {kBatch, kKvWidth};
        inv_rms = arena.allocate(TensorCreateInfo(rms_shape, 2, DataType::FLOAT32));
        output[0] = arena.allocate(TensorCreateInfo(q_shape, 2, DataType::FLOAT32));
        output[1] = arena.allocate(TensorCreateInfo(kv_shape, 2, DataType::FLOAT32));
        output[2] = arena.allocate(TensorCreateInfo(kv_shape, 2, DataType::FLOAT32));
    }

    HbgTensor inv_rms;
    std::array<HbgTensor, 3> output;
};

using ProjectionSeeds = std::array<TaskId, 3>;
using ResidualTasks = std::array<TaskId, kBands>;
using DownTasks = std::array<TaskId, kBands * kDownSplits>;

ProjectionSeeds submit_seeds(const ProjectionScratch &scratch, TaskId last_reader) {
    const uint8_t delta = last_reader.is_valid() ? 1 : 0;
    CoreTaskArgs q;
    q.elastic = decode_hint(Role::SeedQ, delta);
    q.add_inout(scratch.output[0]);
    if (last_reader.is_valid()) q.set_dependencies(&last_reader, 1);
    q.set_allow_early_resolve(true);
    const TaskId q_id = rt_submit_aiv_task(5, q).task_id();

    CoreTaskArgs kv;
    kv.elastic = decode_hint(Role::SeedKV, delta);
    kv.add_inout(scratch.output[1], scratch.output[2]);
    if (last_reader.is_valid()) kv.set_dependencies(&last_reader, 1);
    const TaskId kv_id = rt_submit_aiv_task(7, kv).task_id();
    return {q_id, kv_id, kv_id};
}

// Exactly the same scratch partition is bound in prologue, steady and drain.
// MIX reads each group from the preceding shell or its own local prefix.
// The arena prefix can be recycled only after the corresponding last reader.
struct Prefix {
    Prefix(ScratchArena &bf16, ScratchArena &fp32) : projection(fp32) {
        const uint32_t query_shape[] = {kBatch * kHidden / 128, 128};
        const uint32_t hidden_shape[] = {kBatch, kHidden};
        const uint32_t ff_shape[] = {kBatch, kIntermediate};
        query = bf16.allocate(TensorCreateInfo(query_shape, 2, DataType::BFLOAT16));
        attention = bf16.allocate(TensorCreateInfo(hidden_shape, 2, DataType::BFLOAT16));
        down = fp32.allocate(TensorCreateInfo(hidden_shape, 2, DataType::FLOAT32));
        gate = fp32.allocate(TensorCreateInfo(ff_shape, 2, DataType::FLOAT32));
        up = fp32.allocate(TensorCreateInfo(ff_shape, 2, DataType::FLOAT32));
        output = fp32.allocate(TensorCreateInfo(hidden_shape, 2, DataType::FLOAT32));
    }
    ProjectionScratch projection;
    HbgTensor query, attention, down, gate, up, output;
};

using PrefixTasks = std::array<TaskId, 3>;

PrefixTasks prime(const Prefix &buf, const HbgTensor &hidden, const ResidualTasks *after = nullptr) {
    const uint8_t delta = after ? 1 : 0;
    CoreTaskArgs attn, rms, mlp;
    attn.elastic = decode_hint(Role::InitAttention, delta);
    rms.elastic = decode_hint(Role::Rms, delta);
    mlp.elastic = decode_hint(Role::InitMlp, delta);
    attn.add_inout(buf.attention);
    rms.add_input(hidden);
    rms.add_inout(buf.projection.inv_rms);
    mlp.add_inout(buf.down, buf.gate, buf.up, buf.output);
    for (auto *task : {&attn, &rms, &mlp}) {
        if (after) task->set_dependencies(after->data(), kBands);
        task->set_allow_early_resolve(true);
    }
    return {rt_submit_aiv_task(8, mlp).task_id(), rt_submit_aiv_task(4, rms).task_id(),
            rt_submit_aiv_task(3, attn).task_id()};
}

// Full grids produce the first iteration and any cut with no Q/K/V advance.
PrefixTasks full_projection(
    const ProjectionScratch &scratch, const HbgTensor &normed, const GraphTaskArgs &args, int32_t weight_index
) {
    const ProjectionSeeds seeds = submit_seeds(scratch, TaskId::invalid());
    PrefixTasks tasks{};
    for (uint32_t p = 0; p < kProjectionKernels.size(); ++p) {
        CoreTaskArgs projection;
        projection.elastic = decode_hint(kProjectionRoles[p], 0);
        projection.add_inout(scratch.output[p]);
        projection.add_input(normed, args.tensor(weight_index + p).ref());
        projection.add_scalar(int64_t{0});
        projection.set_dependencies(&seeds[p], 1);
        projection.launch_spec.set_block_num(kBands * kProjectionTiles[p]);
        projection.set_allow_early_resolve(true);
        tasks[p] = rt_submit_aic_task(kProjectionKernels[p], projection).task_id();
    }
    return tasks;
}

void projection_prologue(const GraphTaskArgs &args) {
    ScratchArena fp32(args.tensor(4).ref()), bf16(args.tensor(5).ref());
    const Prefix prefix(bf16, fp32);
    SIMPLER_SCOPE(ScopeMode::MANUAL) {
        if constexpr (kInitAhead) prime(prefix, args.tensor(6).ref());
        if constexpr (kProjectAhead) full_projection(prefix.projection, args.tensor(0).ref(), args, 1);
    }
}

HbgTensor band_view(const HbgTensor &tensor, uint8_t band) {
    const uint32_t start = band * kBandWidth;
    return tensor.slice(1, start, start + kBandWidth);
}

ResidualTasks submit_residuals(
    const HbgTensor &down, const HbgTensor &post, const HbgTensor &hidden, const HbgTensor &gamma,
    const HbgTensor &normed, const DownTasks &contributions
) {
    ResidualTasks ready{};
    for (uint8_t c = 0; c < kBands; ++c) {
        const auto down_band = band_view(down, c);
        const auto post_band = band_view(post, c);
        const auto hidden_band = band_view(hidden, c);
        const auto gamma_band = band_view(gamma, c);
        const auto normed_band = band_view(normed, c);
        CoreTaskArgs residual;
        residual.elastic = decode_hint(Role::Residual, 0, c);
        residual.add_input(down_band, post_band);
        residual.add_inout(hidden_band);
        residual.add_input(gamma_band);
        residual.add_inout(normed_band);
        residual.add_scalar(int64_t{0});
        residual.launch_spec.set_block_num(1);
        residual.set_dependencies(&contributions[c * kDownSplits], kDownSplits);
        residual.set_allow_early_resolve(true);
        ready[c] = rt_submit_aiv_task(35, residual).task_id();
    }
    return ready;
}

void submit_projection_tiles(
    const ProjectionScratch &scratch, const HbgTensor &normed, const GraphTaskArgs &args, const ProjectionSeeds &seeds,
    const ResidualTasks &ready
) {
    for (uint32_t p = 0; p < kProjectionKernels.size(); ++p) {
        const HbgTensor &weight = args.tensor(kNextWeightIndex + p).ref();
        for (uint8_t c = 0; c < kBands; ++c) {
            // One ready event releases a cyclic slice of the original grid.
            // The unmodified kernel sees (5*n+c, 5*N) for local n in [0,N).
            // Its only normed input is band c, and it accumulates atomically.
            const TaskId deps[] = {seeds[p], ready[c]};
            CoreTaskArgs projection;
            projection.elastic = decode_hint(kProjectionRoles[p], 1, c, 0);
            projection.graph_blocks = p == 0 ? q_cover.map[c] : kv_cover.map[c];
            projection.add_inout(scratch.output[p]);
            projection.add_input(normed, weight);
            projection.add_scalar(int64_t{0});
            projection.launch_spec.set_block_num(p == 0 ? q_cover.count : kv_cover.count);
            projection.set_dependencies(deps, 2);
            projection.set_allow_early_resolve(true);
            rt_submit_aic_task(kProjectionKernels[p], projection);
        }
    }
}

}  // namespace

extern "C" {

__attribute__((visibility("default"))) OrchestrationConfig aicpu_orchestration_config(const ChipTaskArgs &orch_args) {
    (void)orch_args;
    return OrchestrationConfig{
        .expected_arg_count = 20,
    };
}

__attribute__((visibility("default"))) void aicpu_orchestration_entry(const ChipTaskArgs &orch_args) {
    // External tensors
    const simpler::hbg::Tensor &ext_hidden_states = orch_args.tensor(0).ref();
    const simpler::hbg::Tensor &ext_input_rms_weight = orch_args.tensor(1).ref();
    const simpler::hbg::Tensor &ext_wq = orch_args.tensor(2).ref();
    const simpler::hbg::Tensor &ext_wk = orch_args.tensor(3).ref();
    const simpler::hbg::Tensor &ext_wv = orch_args.tensor(4).ref();
    const simpler::hbg::Tensor &ext_q_norm_weight = orch_args.tensor(5).ref();
    const simpler::hbg::Tensor &ext_k_norm_weight = orch_args.tensor(6).ref();
    const simpler::hbg::Tensor &ext_seq_lens = orch_args.tensor(7).ref();
    const simpler::hbg::Tensor &ext_block_table = orch_args.tensor(8).ref();
    const simpler::hbg::Tensor &ext_slot_mapping = orch_args.tensor(9).ref();
    const simpler::hbg::Tensor &ext_rope_cos = orch_args.tensor(10).ref();
    const simpler::hbg::Tensor &ext_rope_sin = orch_args.tensor(11).ref();
    const simpler::hbg::Tensor &ext_k_cache = orch_args.tensor(12).ref();
    const simpler::hbg::Tensor &ext_v_cache = orch_args.tensor(13).ref();
    const simpler::hbg::Tensor &ext_wo = orch_args.tensor(14).ref();
    const simpler::hbg::Tensor &ext_w_gate = orch_args.tensor(15).ref();
    const simpler::hbg::Tensor &ext_w_up = orch_args.tensor(16).ref();
    const simpler::hbg::Tensor &ext_w_down = orch_args.tensor(17).ref();
    const simpler::hbg::Tensor &ext_post_rms_weight = orch_args.tensor(18).ref();
    const simpler::hbg::Tensor &ext_out = orch_args.tensor(19).ref();

    constexpr auto inputs = el::qwen_decode_layout();
    for (uint32_t i = 0; i < inputs.size(); ++i) {
        if (!inputs[i].matches(orch_args.tensor(i).ref())) {
            rt_report_fatal(SIMPLER_ERROR_INVALID_ARGS, "Invalid fixed decoder layout at argument %u", i);
            return;
        }
    }
    const uint32_t cache_rows = ext_k_cache.shapes[0] / kLayers;

    SIMPLER_SCOPE() {
        uint32_t pa_metadata_ci_shapes[1] = {27840};
        TensorCreateInfo pa_metadata_ci(pa_metadata_ci_shapes, 1, DataType::UINT8);
        uint32_t pa_workspace_ci_shapes[1] = {66132544};
        TensorCreateInfo pa_workspace_ci(pa_workspace_ci_shapes, 1, DataType::UINT8);
        uint32_t cur_ci_shapes[2] = {16, 5120};
        TensorCreateInfo cur_ci(cur_ci_shapes, 2, DataType::FLOAT32);
        uint32_t normed_ci_shapes[2] = {16, 5120};
        TensorCreateInfo normed_ci(normed_ci_shapes, 2, DataType::BFLOAT16);
        TaskOutputTensors alloc_0 = alloc_tensors(pa_metadata_ci, pa_workspace_ci, cur_ci, normed_ci);
        if (alloc_0.empty()) return;
        const simpler::hbg::Tensor &pa_metadata = alloc_0.get_ref(0);
        const simpler::hbg::Tensor &pa_workspace = alloc_0.get_ref(1);
        const simpler::hbg::Tensor &cur = alloc_0.get_ref(2);
        const simpler::hbg::Tensor &normed = alloc_0.get_ref(3);
        const int32_t pa_num_pages_i32 = static_cast<int32_t>(cache_rows / kCacheRowsPerPage);
        const int32_t pa_max_blocks_i32 = static_cast<int32_t>(ext_block_table.shapes[0] / kBatch);

        // Spmd pa_tiling: paged_attention_tiling_cce
        CoreTaskArgs params_t0;
        params_t0.add_input(ext_seq_lens);
        params_t0.add_output(pa_metadata);
        params_t0.add_scalar(pa_max_blocks_i32);
        params_t0.add_scalar(pa_num_pages_i32);
        params_t0.launch_spec.set_block_num(1);
        params_t0.set_allow_early_resolve(true);
        TaskOutputTensors task_0_outs = rt_submit_aiv_task(0, params_t0);
        TaskId tiling_tid_inline0 = task_0_outs.task_id();
        TaskId pa_tiling_tid = tiling_tid_inline0;
        TaskId prev_out_tid[1];
        for (int64_t __init_i = 0; __init_i < 1; ++__init_i)
            prev_out_tid[__init_i] = TaskId::invalid();

        // Phase-fence barrier 0: dependency-only dummy task
        CoreTaskArgs params_phase_fence_barrier_0;
        TaskOutputTensors phase_fence_barrier_0_outs = rt_submit_dummy_task(params_phase_fence_barrier_0);
        TaskId t = phase_fence_barrier_0_outs.task_id();
        prev_out_tid[0] = t;
        for (int64_t cb0 = 0; cb0 < 16; cb0 += 16) {
            SIMPLER_SCOPE() {
                // Task 1: copy_hidden
                CoreTaskArgs params_t1;
                params_t1.add_output(cur);
                params_t1.add_input(ext_hidden_states);
                params_t1.add_scalar(cb0);
                TaskOutputTensors task_1_outs = rt_submit_aiv_task(1, params_t1);
                TaskId ch_tid = task_1_outs.task_id();
                prev_out_tid[0] = ch_tid;
            }
        }
        TaskId prev_normed_tid[1];
        for (int64_t __init_i = 0; __init_i < 1; ++__init_i)
            prev_normed_tid[__init_i] = TaskId::invalid();
        SIMPLER_SCOPE(ScopeMode::MANUAL) {
            TaskId _submit_deps_buf[1];
            for (int64_t __init_i = 0; __init_i < 1; ++__init_i)
                _submit_deps_buf[__init_i] = TaskId::invalid();
            TaskId t__tmp_v3 = prev_out_tid[0];
            _submit_deps_buf[0] = t__tmp_v3;

            // Spmd x_gamma0_spmd: x_gamma0
            CoreTaskArgs params_t2;
            params_t2.add_output(normed);
            params_t2.add_input(cur);
            params_t2.add_input(ext_input_rms_weight);
            params_t2.launch_spec.set_block_num(5);
            params_t2.set_allow_early_resolve(true);
            TaskId params_t2_deps[1];
            uint32_t params_t2_deps_count = 0;
            if (_submit_deps_buf[0].is_valid()) params_t2_deps[params_t2_deps_count++] = _submit_deps_buf[0];
            params_t2.set_dependencies(params_t2_deps, params_t2_deps_count);
            TaskOutputTensors task_2_outs = rt_submit_aiv_task(2, params_t2);
            TaskId xgamma_tid = task_2_outs.task_id();
            prev_normed_tid[0] = xgamma_tid;
        }
        simpler::hbg::Tensor cur__rv_v7 = cur;
        uint32_t bf16_scratch_shapes[1] = {kBfloat16ScratchElements};
        TensorCreateInfo bf16_scratch_ci(bf16_scratch_shapes, 1, DataType::BFLOAT16);
        uint32_t fp32_scratch_shapes[1] = {kFloat32ScratchElements};
        TensorCreateInfo fp32_scratch_ci(fp32_scratch_shapes, 1, DataType::FLOAT32);
        uint32_t next_hidden_ci_shapes[2] = {16, 5120};
        TensorCreateInfo next_hidden_ci(next_hidden_ci_shapes, 2, DataType::FLOAT32);
        uint32_t next_normed_ci_shapes[2] = {16, 5120};
        TensorCreateInfo next_normed_ci(next_normed_ci_shapes, 2, DataType::BFLOAT16);

        // The shell edge protects both shared arenas. Hidden state alternates between two disjoint slots.
        TaskOutputTensors layer_storage = alloc_tensors(
            next_hidden_ci, next_normed_ci, next_hidden_ci, next_normed_ci, bf16_scratch_ci, fp32_scratch_ci
        );
        if (layer_storage.empty()) return;
        const HbgTensor &bf16_scratch = layer_storage.get_ref(4);
        const HbgTensor &fp32_scratch = layer_storage.get_ref(5);
        TaskId previous_shell = prev_normed_tid[0];
        HbgTensor current_normed = normed;
        for (uint64_t shell = 0; shell < kPipeline.shells(kLayers); ++shell) {
            const auto frame = kPipeline.frame(shell, kLayers);
            if (!frame.has_current) {
                SIMPLER_SCOPE() {
                    const auto wq = layer_view(ext_wq, frame.next, kHidden);
                    const auto wk = layer_view(ext_wk, frame.next, kHidden);
                    const auto wv = layer_view(ext_wv, frame.next, kHidden);
                    GraphTaskArgs prologue;
                    bind_program(prologue, frame.phase);
                    prologue.add_input(normed, wq, wk, wv);
                    prologue.add_inout(fp32_scratch, bf16_scratch);
                    prologue.add_input(cur);
                    if (el::v2::probe()) {
                        always_assert(!shell && frame.next == 0);
                        for (uint32_t i = 0; i < 3; ++i) {
                            always_assert(checked_slice(prologue.tensor(1 + i).ref(), orch_args.tensor(2 + i).ref(),
                                                       0, kHidden));
                        }
                    }
                    prologue.set_dependencies(prev_normed_tid, 1);
                    const auto result = rt_submit_graph(&projection_prologue, prologue, DecodeConfig(frame.phase));
                    if (result.has_error) return;
                    previous_shell = result.task_id;
                }
                continue;
            }
            const uint32_t layer = frame.current;
            SIMPLER_SCOPE() {
                const uint32_t storage_base = (layer % 2) * 2;
                const simpler::hbg::Tensor &next_hidden = layer_storage.get_ref(storage_base);
                const simpler::hbg::Tensor &next_normed = layer_storage.get_ref(storage_base + 1);
                const Phase phase = frame.phase;
                const auto next_input_rms_weight =
                    layer_view(ext_input_rms_weight, frame.next, 1);
                simpler::hbg::Tensor q_norm_w_inline124 = layer_view(ext_q_norm_weight, layer, 1);
                simpler::hbg::Tensor k_norm_w_inline114 = layer_view(ext_k_norm_weight, layer, 1);
                simpler::hbg::Tensor k_cache = layer_view(ext_k_cache, layer, cache_rows);
                simpler::hbg::Tensor v_cache = layer_view(ext_v_cache, layer, cache_rows);
                simpler::hbg::Tensor wo = layer_view(ext_wo, layer, 5120);
                simpler::hbg::Tensor w_gate = layer_view(ext_w_gate, layer, 5120);
                simpler::hbg::Tensor w_up = layer_view(ext_w_up, layer, 5120);
                simpler::hbg::Tensor w_down = layer_view(ext_w_down, layer, 17408);
                simpler::hbg::Tensor post_rms_weight = layer_view(ext_post_rms_weight, layer, 1);

                GraphTaskArgs graph_args;
                bind_program(graph_args, phase);
                graph_args.add_input(cur__rv_v7);
                graph_args.add_inout(next_hidden, next_normed);
                graph_args.add_input(next_input_rms_weight, q_norm_w_inline124, k_norm_w_inline114);
                graph_args.add_input(ext_seq_lens, ext_block_table, ext_slot_mapping, ext_rope_cos, ext_rope_sin);
                graph_args.add_inout(k_cache, v_cache);
                graph_args.add_input(wo, w_gate, w_up, w_down, post_rms_weight);
                graph_args.add_inout(pa_workspace, pa_metadata, bf16_scratch, fp32_scratch);
                always_assert(graph_args.tensor_count() == kNextWeightIndex);
                std::array<HbgTensor, 3> weights{};
                if (!kProjectAhead || frame.has_next) {
                    const uint32_t source = kProjectAhead ? frame.next : layer;
                    weights[0] = layer_view(ext_wq, source, kHidden);
                    weights[1] = layer_view(ext_wk, source, kHidden);
                    weights[2] = layer_view(ext_wv, source, kHidden);
                    graph_args.add_input(weights[0], weights[1], weights[2]);
                    if constexpr (!kProjectAhead) graph_args.add_input(current_normed);
                }
                if (el::v2::probe()) {
                    const unsigned next = std::min(layer + 1, kLayers - 1);
                    always_assert(shell == layer + 1 && frame.next == next);
                    always_assert(frame.has_next == (layer + 1 < kLayers));
                    auto slice = [&](unsigned inner, unsigned outer, unsigned k, unsigned count) {
                        return checked_slice(graph_args.tensor(inner).ref(), orch_args.tensor(outer).ref(), k, count);
                    };
                    always_assert(slice(3, 1, next, 1) && slice(4, 5, layer, 1) && slice(5, 6, layer, 1));
                    always_assert(slice(11, 12, layer, cache_rows) && slice(12, 13, layer, cache_rows));
                    for (unsigned i = 0; i < 5; ++i) {
                        const unsigned rows = i == 4 ? 1 : i == 3 ? kIntermediate : kHidden;
                        always_assert(slice(13 + i, 14 + i, layer, rows));
                    }
                    if (frame.has_next) for (unsigned i = 0; i < 3; ++i)
                        always_assert(slice(22 + i, 2 + i, layer + 1, kHidden));
                    always_assert(storage_base == ((shell - 1) & 1U) * 2U);
                    for (unsigned i = 0; i < 2; ++i) {
                        const auto &x = graph_args.tensor(1 + i).ref();
                        const auto &y = layer_storage.get_ref(storage_base + i);
                        always_assert(x.buffer.addr == y.buffer.addr && x.start_offset == y.start_offset);
                    }
                }
                const TaskId predecessors[] = {previous_shell, pa_tiling_tid};
                graph_args.set_dependencies(predecessors, layer == 0 ? 2 : 1);

                auto layer_definition = [](const GraphTaskArgs &args, const DecodeConfig &config) {
                    const simpler::hbg::Tensor &cur__rv_v7 = args.tensor(0).ref();
                    const simpler::hbg::Tensor &next_hidden = args.tensor(1).ref();
                    const simpler::hbg::Tensor &next_normed = args.tensor(2).ref();
                    const simpler::hbg::Tensor &ext_input_rms_weight = args.tensor(3).ref();
                    const simpler::hbg::Tensor &q_norm_w_inline124 = args.tensor(4).ref();
                    const simpler::hbg::Tensor &k_norm_w_inline114 = args.tensor(5).ref();
                    const simpler::hbg::Tensor &ext_seq_lens = args.tensor(6).ref();
                    const simpler::hbg::Tensor &ext_block_table = args.tensor(7).ref();
                    const simpler::hbg::Tensor &ext_slot_mapping = args.tensor(8).ref();
                    const simpler::hbg::Tensor &ext_rope_cos = args.tensor(9).ref();
                    const simpler::hbg::Tensor &ext_rope_sin = args.tensor(10).ref();
                    const simpler::hbg::Tensor &ext_k_cache = args.tensor(11).ref();
                    const simpler::hbg::Tensor &ext_v_cache = args.tensor(12).ref();
                    const simpler::hbg::Tensor &ext_wo = args.tensor(13).ref();
                    const simpler::hbg::Tensor &ext_w_gate = args.tensor(14).ref();
                    const simpler::hbg::Tensor &ext_w_up = args.tensor(15).ref();
                    const simpler::hbg::Tensor &ext_w_down = args.tensor(16).ref();
                    const simpler::hbg::Tensor &ext_post_rms_weight = args.tensor(17).ref();
                    const simpler::hbg::Tensor &pa_workspace = args.tensor(18).ref();
                    const simpler::hbg::Tensor &pa_metadata = args.tensor(19).ref();
                    const simpler::hbg::Tensor &bf16_scratch = args.tensor(20).ref();
                    const simpler::hbg::Tensor &fp32_scratch = args.tensor(21).ref();
                    ScratchArena bf16_arena(bf16_scratch);
                    ScratchArena fp32_arena(fp32_scratch);

                    constexpr int64_t layer_cache_base_inline193 = 0;

                    uint32_t post_norm_partial_inline118_ci_shapes[2] = {16, 5120};
                    TensorCreateInfo post_norm_partial_inline118_ci(
                        post_norm_partial_inline118_ci_shapes, 2, DataType::FLOAT32
                    );
                    uint32_t mlp_norm_in_inline71_ci_shapes[2] = {16, 5120};
                    TensorCreateInfo mlp_norm_in_inline71_ci(mlp_norm_in_inline71_ci_shapes, 2, DataType::BFLOAT16);
                    uint32_t inv_rms_tile_inline126_ci_shapes[2] = {16, 1};
                    TensorCreateInfo inv_rms_tile_inline126_ci(inv_rms_tile_inline126_ci_shapes, 2, DataType::FLOAT32);
                    uint32_t mlp_tile_inline149_ci_shapes[2] = {16, 17408};
                    TensorCreateInfo mlp_tile_inline149_ci(mlp_tile_inline149_ci_shapes, 2, DataType::BFLOAT16);

                    const Prefix prefix(bf16_arena, fp32_arena);
                    const auto &projection = prefix.projection;
                    const auto &q_tnd_flat_inline127 = prefix.query;
                    const auto &attn_out_inline282 = prefix.attention;
                    const auto &down_acc_all_inline168 = prefix.down;
                    const auto &gate_acc_all_inline203 = prefix.gate;
                    const auto &up_acc_all_inline303 = prefix.up;
                    const auto &attn_proj_fp32_inline220 = prefix.output;
                    simpler::hbg::Tensor post_norm_partial_inline118 =
                        fp32_arena.allocate(post_norm_partial_inline118_ci);
                    simpler::hbg::Tensor mlp_norm_in_inline71 = bf16_arena.allocate(mlp_norm_in_inline71_ci);
                    simpler::hbg::Tensor inv_rms_tile_inline126 = fp32_arena.allocate(inv_rms_tile_inline126_ci);
                    simpler::hbg::Tensor mlp_tile_inline149 = bf16_arena.allocate(mlp_tile_inline149_ci);

                    DownTasks down_tids_inline156{};
                    SIMPLER_SCOPE(ScopeMode::MANUAL) {
                        uint32_t q_tnd_inline191_shapes[3] = {16, 40, 128};
                        simpler::hbg::Tensor q_tnd_inline191 = q_tnd_flat_inline127.reshape(q_tnd_inline191_shapes, 3);
                        uint32_t attn_out_tnd_inline79_shapes[3] = {16, 40, 128};
                        simpler::hbg::Tensor attn_out_tnd_inline79 =
                            attn_out_inline282.reshape(attn_out_tnd_inline79_shapes, 3);
                        int64_t attention_core_num_inline188 = 24;

                        // Group paged_attention_rope_cce: MixedKernels (AIC + AIV lanes)
                        CoreTaskArgs params_t11;
                        params_t11.elastic = decode_hint(Role::PipelinedAttention);
                        params_t11.add_inout(attn_out_tnd_inline79);
                        params_t11.add_inout(q_tnd_inline191);
                        params_t11.add_inout(ext_k_cache);
                        params_t11.add_inout(ext_v_cache);
                        params_t11.add_input(ext_block_table);
                        params_t11.add_inout(pa_workspace);
                        params_t11.add_inout(pa_metadata);
                        params_t11.add_input(projection.output[0], projection.output[1], projection.output[2]);
                        params_t11.add_input(q_norm_w_inline124);
                        params_t11.add_input(k_norm_w_inline114);
                        params_t11.add_input(ext_rope_cos);
                        params_t11.add_input(ext_rope_sin);
                        params_t11.add_input(projection.inv_rms);
                        params_t11.add_input(ext_slot_mapping);
                        params_t11.add_input(ext_seq_lens);
                        params_t11.add_scalar(layer_cache_base_inline193);
                        MixedKernels mixed_11 = {11, 12, 12};
                        params_t11.launch_spec.set_block_num(attention_core_num_inline188);
                        params_t11.launch_spec.set_require_sync_start(true);
                        params_t11.set_allow_early_resolve(true);
                        // A moved group is protected by the shell gate. Local producers
                        // signal MIX directly, including the no-retiming specialization.
                        std::array<TaskId, 6> local{};
                        uint32_t count = 0;
                        if constexpr (!kInitAhead) {
                            for (auto t : prime(prefix, cur__rv_v7)) local[count++] = t;
                        }
                        if constexpr (!kProjectAhead) {
                            const auto &input = args.tensor(kNextWeightIndex + 3).ref();
                            for (auto t : full_projection(projection, input, args, kNextWeightIndex)) local[count++] = t;
                        }
                        if (count) params_t11.set_dependencies(local.data(), count);
                        TaskOutputTensors task_11_outs = rt_submit_task(mixed_11, params_t11);
                        const simpler::hbg::Tensor &attn_out_tnd_inline79__ssa_v1 = attn_out_tnd_inline79;
                        TaskId attn_done_tid_inline78 = task_11_outs.task_id();

                        // All 24 MIX blocks must retire before the shared Q/K/V accumulators can be zeroed.
                        ProjectionSeeds next_seeds{};
                        if (kProjectAhead && config.phase == Phase::Steady) {
                            next_seeds = submit_seeds(projection, attn_done_tid_inline78);
                        }
                        uint32_t attn_out_inline282__ssa_v4_shapes[2] = {16, 5120};
                        simpler::hbg::Tensor attn_out_inline282__ssa_v4 =
                            attn_out_tnd_inline79__ssa_v1.reshape(attn_out_inline282__ssa_v4_shapes, 2);
                        // One O-projection group covers two 512-wide output tiles.
                        // Its completion releases exactly one 1024-wide cast.
                        std::array<TaskId, kBands> out{}, casts{};
                        for (uint8_t c = 0; c < kBands; ++c) {
                            CoreTaskArgs o;
                            o.elastic = decode_hint(Role::Output, 0, c);
                            o.add_input(attn_out_inline282__ssa_v4, ext_wo);
                            o.add_inout(attn_proj_fp32_inline220);
                            o.add_scalar(int64_t{10} * c);
                            o.add_scalar(int64_t{0});
                            o.launch_spec.set_block_num(10);
                            o.set_dependencies(&attn_done_tid_inline78, 1);
                            out[c] = rt_submit_aic_task(14, o).task_id();
                        }
                        for (uint8_t c = 0; c < kBands; ++c) {
                            CoreTaskArgs cast;
                            cast.elastic = decode_hint(Role::Cast, 0, c);
                            cast.add_inout(mlp_norm_in_inline71, post_norm_partial_inline118);
                            cast.add_input(attn_proj_fp32_inline220, cur__rv_v7, ext_post_rms_weight);
                            cast.add_scalar(static_cast<int64_t>(c) * kBandWidth);
                            cast.add_scalar(int64_t{0});
                            cast.set_dependencies(&out[c], 1);
                            casts[c] = rt_submit_aiv_task(15 + c, cast).task_id();
                        }
                        CoreTaskArgs reduce;
                        reduce.elastic = decode_hint(Role::Join);
                        reduce.add_input(attn_proj_fp32_inline220, cur__rv_v7);
                        reduce.add_inout(inv_rms_tile_inline126);
                        reduce.set_dependencies(out.data(), out.size());
                        const TaskId reduce_id = rt_submit_aiv_task(20, reduce).task_id();

                        // Each chunk is bound to a strided view of the original
                        // rows. The generated kernel uses block index * 1024.
                        // Its SPMD kernel, atomic reduction and row pitch are unchanged.
                        const uint8_t chunk = el::v2::fine(static_cast<char>(config.policy & 255U)) ? 1 : 3;
                        std::array<TaskId, kDownSplits> silus{};
                        for (uint8_t k = 0; k < kDownSplits; k += chunk) {
                            const uint8_t count = std::min<uint8_t>(chunk, kDownSplits - k);
                            const uint32_t first = k * kBandWidth;
                            const uint32_t limit = (k + count) * kBandWidth;
                            const auto gate_w = ext_w_gate.slice(1, first, limit);
                            const auto up_w = ext_w_up.slice(1, first, limit);
                            const auto gate = gate_acc_all_inline203.slice(1, first, limit);
                            const auto up = up_acc_all_inline303.slice(1, first, limit);
                            std::array<TaskId, 2 * kBands + 1> deps{};
                            deps[0] = reduce_id;
                            for (uint8_t c = 0; c < kBands; ++c) {
                                for (uint8_t p = 0; p < 2; ++p) {
                                    CoreTaskArgs project;
                                    project.elastic = decode_hint(p ? Role::Up : Role::Gate, 0, c, k);
                                    project.add_input(mlp_norm_in_inline71, p ? up_w : gate_w);
                                    project.add_inout(p ? up : gate);
                                    project.add_scalar(static_cast<int64_t>(c) * kBandWidth);
                                    project.add_scalar(int64_t{0});
                                    project.launch_spec.set_block_num(count);
                                    project.set_dependencies(&casts[c], 1);
                                    deps[1 + 2 * c + p] = rt_submit_aic_task(21 + 2 * c + p, project).task_id();
                                }
                            }
                            for (uint8_t tile = k; tile < k + count; ++tile) {
                                CoreTaskArgs silu;
                                silu.elastic = decode_hint(Role::Silu, 0, 255, tile);
                                silu.add_input(inv_rms_tile_inline126);
                                silu.add_inout(mlp_tile_inline149);
                                silu.add_input(gate_acc_all_inline203, up_acc_all_inline303);
                                silu.add_scalar(static_cast<int64_t>(tile) * kBandWidth);
                                silu.set_dependencies(deps.data(), deps.size());
                                silus[tile] = rt_submit_aiv_task(33, silu).task_id();
                            }
                        }
                        for (uint8_t c = 0; c < kBands; ++c) {
                            for (uint8_t k = 0; k < kDownSplits; ++k) {
                                CoreTaskArgs down;
                                down.elastic = decode_hint(Role::Down, 0, c, k);
                                down.add_input(mlp_tile_inline149, ext_w_down);
                                down.add_inout(down_acc_all_inline168);
                                down.add_scalar(static_cast<int64_t>(k) * kBandWidth);
                                down.add_scalar(int64_t{0});
                                down.add_scalar(static_cast<int64_t>(c) * kBandWidth);
                                down.set_dependencies(&silus[k], 1);
                                down.set_allow_early_resolve(true);
                                down_tids_inline156[c * kDownSplits + k] = rt_submit_aic_task(34, down).task_id();
                            }
                        }
                        const ResidualTasks ready = submit_residuals(
                            down_acc_all_inline168, post_norm_partial_inline118, next_hidden, ext_input_rms_weight,
                            next_normed, down_tids_inline156
                        );
                        if (config.phase == Phase::Steady) {
                            if constexpr (kInitAhead) prime(prefix, next_hidden, &ready);
                            if constexpr (kProjectAhead) {
                                submit_projection_tiles(projection, next_normed, args, next_seeds, ready);
                            }
                        }
                    }
                };
                const auto result = rt_submit_graph(+layer_definition, graph_args, DecodeConfig(phase));
                if (result.has_error) return;
                previous_shell = result.task_id;
                cur__rv_v7 = next_hidden;
                if constexpr (!kProjectAhead) current_normed = next_normed;
            }
        }
        for (int64_t ob0 = 0; ob0 < 16; ob0 += 16) {
            SIMPLER_SCOPE() {
                // Task 35: copy_out
                CoreTaskArgs params_t35;
                params_t35.add_output(ext_out);
                params_t35.add_input(cur__rv_v7);
                params_t35.add_scalar(ob0);
                params_t35.set_dependencies(&previous_shell, 1);
                rt_submit_aiv_task(36, params_t35);
            }
        }
    }
}

}  // extern "C"
