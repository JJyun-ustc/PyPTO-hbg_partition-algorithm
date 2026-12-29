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

#include <cassert>
#include <iostream>
#include <memory>

#include "host_build_graph/host/elastic_compiler.h"
#include "host_build_graph/host/elastic_decode_layout.h"
#include "host_build_graph/host/orchestration/graph_config.h"

using namespace simpler::hbg::elastic;

static simpler::hbg::Tensor view_at(uint64_t offset, DataType type) {
    simpler::hbg::TensorData data{};
    data.buffer.addr = 0x1000;
    data.buffer.size = 256;
    data.owner_task_id = TaskId::invalid();
    data.start_offset = offset;
    data.extent_elem_cache = 1;
    data.shapes[0] = 1;
    data.strides[0] = 1;
    data.ndims = 1;
    data.dtype = type;
    data.is_contiguous = true;
    simpler::hbg::Tensor t{};
    t.init_from(data);
    return t;
}

static void alias_case() {
    auto a = view_at(0, DataType::FLOAT32);
    auto b = view_at(2, DataType::BFLOAT16);
    GraphBoundaryTensorMatch tensors[] = {
        graph_boundary_tensor_match_of(a, TensorArgType::INPUT),
        graph_boundary_tensor_match_of(b, TensorArgType::INPUT)
    };
    auto x = view_at(2, DataType::FLOAT32);
    auto y = view_at(4, DataType::BFLOAT16);
    GraphTaskArgs args;
    args.add_input(x, y);
    assert(!graph_boundary_arrangement_matches(tensors, args));
    y.start_offset = 6;
    assert(graph_boundary_arrangement_matches(tensors, args));
    ChipTensorMapEntry e{};
    e.dtype = DataType::FLOAT32;
    e.buffer_addr = x.buffer.addr;
    e.start_offset = 2;
    e.ndims = 1;
    e.shapes[0] = 1;
    e.strides[0] = 1;
    e.extent_elem_cache = 1;
    y.start_offset = 4;
    assert(e.check_overlap(y) == OverlapStatus::OTHER);
    simpler::hbg::clear_config_registry();
    const simpler::hbg::DefaultConfig config;
    const auto key = simpler::hbg::retain_config(17, config);
    const auto new_key = simpler::hbg::retain_config(17, config, Phase::Once);
    assert(key != new_key && key == simpler::hbg::retain_config(17, config, Phase::Native));
    assert(new_key == simpler::hbg::retain_config(17, config, Phase::Once));
    simpler::hbg::clear_config_registry();
}

static void fixed_inputs() {
    constexpr auto layout = qwen_decode_layout();
    static_assert(layout[5].columns == 128 && layout[6].columns == 128);
    static_assert(layout[8].rows == 688 && layout[12].rows == 28180480);
    for (const auto &expected : layout) {
        auto t = view_at(1, expected.type);
        t.ndims = expected.columns ? 2 : 1;
        t.shapes[0] = expected.rows;
        t.strides[0] = expected.columns ? expected.columns : 1;
        t.shapes[1] = expected.columns;
        t.strides[1] = 1;
        t.buffer.size = (static_cast<uint64_t>(expected.rows) * t.strides[0] + 1) * get_element_size(expected.type);
        assert(expected.matches(t));
        --t.buffer.size;
        assert(!expected.matches(t));
        ++t.buffer.size;
        t.start_offset = UINT64_MAX;
        assert(!expected.matches(t));
        t.start_offset = 1;
        ++t.strides[0];
        assert(!expected.matches(t));
        --t.strides[0];
        --t.shapes[t.ndims - 1];
        if (t.ndims == 2) --t.strides[0];
        assert(!expected.matches(t));  // In particular, FP32[40,127] Q/K norm.
    }
}

int main() {
    fixed_inputs();
    alias_case();
    auto rec = std::make_unique<GraphRecording>();
    auto boundary = std::make_unique<GraphBoundary>();
    boundary->params.elastic_phase = Phase::Steady;
    rec->boundary = boundary.get();
    rec->task_count = 3;
    rec->tasks.resize(3);
    rec->task_access.resize(3);
    rec->internal_fanins = {0,1};
    for (int i = 0; i < 3; ++i) {
        auto &t = rec->tasks[i];
        t.reset();
        t.fanin_offset = i == 2 ? 1 : 0;
        t.fanin_count = i == 0 ? 0 : 1;
        t.kernel_ids.fill(INVALID_KERNEL_ID);
        const SubtaskSlot lane = i == 2 ? SubtaskSlot::AIC : SubtaskSlot::AIV0;
        t.active_mask.activate(lane);
        t.kernel_ids[static_cast<int>(lane)] = i;
        if (i == 0) {
            t.active_mask.activate(SubtaskSlot::AIV1);
            t.kernel_ids[static_cast<int>(SubtaskSlot::AIV1)] = i;
        }
        t.total_required_subtasks = t.active_mask.count();
    }
    Model m;
    std::vector<std::byte> ir;
    assert(lower(*rec, m, ir));
    assert(m.nodes.front().lane == Lane::Mix && m.nodes.front().path == Path::Dynamic);
    std::vector<std::byte> original;
    assert(build_program(*rec, original));
    std::vector<std::byte> cached;
    assert(build_program(*rec, cached) && cached == original);
    for (uint8_t s : {3,5}) {
        View v{};
        const auto &im = *reinterpret_cast<const Image *>(cached.data());
        assert(v.bind(im, cached.size(), 3, s));
        assert(v.projection_blocks == 0 && v.residual_mask == 0);
        assert(!v.bind(im, cached.size()-1, 3, s));
        assert(!v.bind(im, cached.size(), 3, 4));
        auto corrupt = cached;
        corrupt.back() ^= std::byte{1};
        assert(!v.bind(*reinterpret_cast<const Image *>(corrupt.data()), corrupt.size(), 3, s));
    }
    Graph definition{};
    rec->task_access[0].hint.cut = 3;
    assert(!compile_graph(*rec, definition, cached));
    assert(cached.empty());
    rec->task_access[0].hint.cut = UINT8_MAX;
    rec->tasks[2].graph_blocks = {4, 3};
    assert(!build_program(*rec, cached));
    assert(compile_graph(*rec, definition, cached) && cached.empty());
    rec->tasks[2].graph_blocks = {};
    rec->internal_fanins[1] = 2;
    assert(!build_program(*rec, cached));
    std::cout << "host bind, phase identity, mixed-width alias, dual-AIV, generic steady, cache and image faults OK\n";
}
