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
#include <cstddef>
#include <iostream>
#include <memory>
#include <thread>

#include "host_build_graph/host/elastic_archive.h"
#include "host_build_graph/host/elastic_compiler.h"
#include "host_build_graph/graph_image_view.h"

using namespace simpler::hbg::elastic;
using HbgTensor = simpler::hbg::Tensor;

static HbgTensor tensor(uint64_t address, uint64_t origin) {
    simpler::hbg::TensorData data{};
    data.buffer.addr = address;
    data.buffer.size = 256;
    data.start_offset = origin;
    data.owner_task_id = TaskId::make_param(0);
    data.extent_elem_cache = 1;
    data.shapes[0] = data.strides[0] = data.ndims = 1;
    data.dtype = DataType::FLOAT32;
    data.is_contiguous = true;
    HbgTensor t{};
    t.init_from(data);
    return t;
}

struct alignas(64) Shell {
    ChipTaskStorage outer{};
    HbgTensor arg{};
    alignas(64) std::byte heap[65536]{};

    Shell(int id, uint64_t addr, uint32_t size) {
        assert(size <= sizeof(heap));
        arg = tensor(addr, 7);
        outer.slot.task_kind = TaskKind::GRAPH;
        outer.task.task_id = TaskId::make_global(id);
        outer.task.graph_definition_offset = sizeof(GraphImageHeader);
        outer.task.packed_buffer_base = heap;
        outer.task.packed_buffer_end = heap + size;
        outer.payload.tensor_count = 1;
        outer.payload.bind_regions(&arg, nullptr, nullptr);
    }
};

static void verify_shared_inputs() {
    Model model{Phase::Once, {}};
    model.nodes.resize(6);
    for (auto &v : model.nodes) v.lane = Lane::Vector;
    model.nodes[3].pred = {0, 1};
    model.nodes[4].pred = {1, 0};
    model.nodes[5].pred = {1, 2};
    std::vector<ir_detail::Row> rows(6);
    std::vector<std::byte> bytes;
    assert(ir_detail::build(model, rows, 0, bytes));
    const auto &ir = *reinterpret_cast<const Ir *>(bytes.data());
    alignas(8) std::byte memory[sizeof(Templates) + sizeof(Point) * 6]{};
    auto *table = new (memory) Templates{};
    table->tasks = 6;
    auto *p = const_cast<Point *>(table->points());
    for (uint16_t i = 0; i < 6; ++i) p[i] = {0, 0, ir.threshold(i), 1};
    p[3].width = 2;
    p[4].width = 0;
    assert(table->valid_joins(ir));
    p[3].width = 3;
    p[5].width = 0;
    assert(!table->valid_joins(ir));  // same degree but a different source
}

int main() {
    verify_shared_inputs();
    auto input = tensor(0x8000, 4);
    auto r = std::make_unique<GraphRecording>();
    auto boundary = std::make_unique<GraphBoundary>();
    boundary->params.elastic_phase = Phase::Prologue;
    boundary->params.add_input(input);
    boundary->match_info.phase = Phase::Prologue;
    boundary->match_info.tensors.push_back(graph_boundary_tensor_match_of(input, TensorArgType::INPUT));
    r->boundary = boundary.get();
    r->task_count = r->task_tensor_cursor = 3;
    r->task_tensor_pool = std::make_unique<HbgTensor[]>(3);
    r->tasks.resize(3);
    r->task_access.resize(3);
    const Role roles[] = {Role::Rms, Role::InitMlp, Role::InitAttention};
    for (int i = 0; i < 3; ++i) {
        auto &t = r->tasks[i];
        t.reset();
        t.kernel_ids.fill(INVALID_KERNEL_ID);
        t.kernel_ids[static_cast<int>(SubtaskSlot::AIV0)] = 20 + i;
        t.active_mask.activate(SubtaskSlot::AIV0);
        t.total_required_subtasks = 1;
        t.tensor_offset = i;
        t.tensor_count = 1;
        t.dump_metadata.dump_arg_mask = 1;
        r->task_access[i].hint = {roles[i], 0, 255, 255, 5, 2};
        r->task_tensor_pool[i] = tensor(0x8000, 4 + i);
        r->tensor_tags.push_back(TensorArgType::INPUT);
    }
    Graph graph{};
    graph.task_count = graph.root_count = graph.tensor_arg_count = 3;
    graph.boundary_tensor_count = 1;
    graph.graph_key = 1;
    std::vector<std::byte> program;
    assert(compile_graph(*r, graph, program) && graph.standalone());
    assert(!graph.off_fanin_offsets && !graph.off_sub_tasks && !graph.off_tensors);
    std::vector<std::byte> full(graph.total_bytes);
    std::memcpy(full.data(), &graph, sizeof(graph));
    std::memcpy(full.data() + graph.off_elastic, program.data(), program.size());
    auto archive = std::make_unique<Archive>();
    assert(archive->save(*reinterpret_cast<Graph *>(full.data()), boundary->match_info, 24, 48));
    input.buffer.addr = 0x6000;
    GraphBoundaryMatchInfo match;
    std::vector<std::byte> packed;
    auto allocate = [&](size_t n) {
        packed.resize(n + sizeof(GraphImageHeader));
        return packed.data() + sizeof(GraphImageHeader);
    };
    boundary->params.elastic_phase = Phase::Once;
    assert(!archive->restore(boundary->params, 2, match, 24, 48, allocate));
    boundary->params.elastic_phase = Phase::Prologue;
    input.start_offset++;
    assert(!archive->restore(boundary->params, 2, match, 24, 48, allocate));
    input.start_offset--;
    assert(!archive->restore(boundary->params, 2, match, 16, 48, allocate));
    assert(!archive->restore(boundary->params, 2, match, 24, 32, allocate));
    assert(packed.empty());
    assert(archive->restore(boundary->params, 2, match, 24, 48, allocate));
    auto *d = reinterpret_cast<Graph *>(packed.data() + sizeof(GraphImageHeader));
    assert(d->graph_key == 2);
    auto *h = reinterpret_cast<GraphImageHeader *>(packed.data());
    h->magic = GRAPH_DEFINITION_OBJECT_MAGIC;
    h->graph_key = 2;
    h->definition_bytes = graph.total_bytes;
    const GraphImageView section_view{packed.data(), static_cast<uint32_t>(packed.size())};
    for (uint8_t s : {3, 5, 0}) {
        Reader reader{s};
        auto a = std::make_unique<Shell>(1, 0x1000, graph.execution_storage_bytes);
        auto b = std::make_unique<Shell>(2, 0x2000, graph.execution_storage_bytes);
        auto *x = graph_execution_localize(a->outer.slot, section_view, &reader);
        auto *y = graph_execution_localize(b->outer.slot, section_view, &reader);
        assert(x && y && x->elastic && y->elastic && y->elastic->reused);
        assert(!x->fanin_offsets && !y->fanout_offsets && !x->hds_plans);
        assert(x->elastic->view.source == y->elastic->view.source && x->hds_dep_state != y->hds_dep_state);
        assert(x->elastic->dynamic_only == (s == 0));
        auto bind = [](Shell &shell, GraphExecution &exec) {
            // Intentionally no launch package. All reads must be from the retained template.
            for (int i = 0; i < 3; ++i) {
                const auto status = graph_execution_materialize_slice(shell.outer.slot, exec, {}, 1);
                assert(status == (i < 2 ? GraphMaterializeResult::PENDING : GraphMaterializeResult::MATERIALIZED));
                const auto &payload = exec.task_at(i).payload;
                assert(payload.tensor_count == 1 && payload.dump_metadata.dump_arg_mask == 1);
                assert(payload.tensor_data()->buffer.addr == shell.arg.buffer.addr);
                assert(payload.tensor_data()->start_offset == 7U + i);
            }
        };
        std::thread other(bind, std::ref(*a), std::ref(*x));
        bind(*b, *y);
        other.join();
    }
    for (uint64_t start : std::array<uint64_t, 2>{62, UINT64_MAX}) {
        Reader reader{5};
        auto shifted = std::make_unique<Shell>(4, 0x4000, graph.execution_storage_bytes);
        shifted->arg.start_offset = start;
        auto *exec = graph_execution_localize(shifted->outer.slot, section_view, &reader);
        assert(exec && graph_execution_materialize_slice(shifted->outer.slot, *exec, {}, 3) ==
                           GraphMaterializeResult::INVALID);
    }
    auto *image = reinterpret_cast<Image *>(reinterpret_cast<std::byte *>(d) + d->off_elastic);
    auto *table = templates(*image);
    assert(table && table->tensor_count == 3);
    auto *p = const_cast<Point *>(table->points());
    View checked;
    assert(checked.bind(*image, image->bytes, 3, 5));
    assert(table->exits == 3);
    for (uint16_t count : {0, 1, 2, 4}) {
        const_cast<Templates *>(table)->exits = count;
        assert(!table->valid(checked, 1));
    }
    const_cast<Templates *>(table)->exits = 3;
    p[0].width = 0;
    assert(!table->valid(checked, 1));
    p[0].width = 4;
    assert(!table->valid(checked, 1));
    p[0].width = 2;
    p[1].width = 0;
    assert(!table->valid(checked, 1));  // roots cannot share
    p[0].width = p[1].width = 1;
    assert(table->valid(checked, 1));
    p[1].tensors = 0;  // corrupt an interior destination, keep a valid checksum
    image->check = checksum(image, image->bytes);
    Reader reader{5};
    auto bad = std::make_unique<Shell>(3, 0x3000, graph.execution_storage_bytes);
    assert(!graph_execution_localize(bad->outer.slot, section_view, &reader));
    std::cout << "standalone templates, capacity miss, key rebind, concurrent slices, dynamic fallback and offset rejection OK\n";
}
