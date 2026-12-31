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

#pragma once

#include <array>

#include "host_build_graph/graph_execution.h"
#include "host_build_graph/host/prg/capture.h"

namespace simpler::hbg::prg {

// The device can use the linked reader CSR without rebuilding the original
// CSR for every invocation. Validate the immutable source once per exact key.
// This is in addition to the run-specific bounds checks at localization.
inline bool valid_recipe(const Graph &g) {
    const int32_t n = g.task_count;
    const int32_t edges = g.edge_count;
    if (n <= 0 || n > SUB_TASK_MAX_NUM || edges < 0 || edges > n * (n - 1) ||
        g.root_count <= 0 || g.root_count > n || g.predicate_count < 0 || g.predicate_count > n ||
        g.boundary_tensor_count < 0 || g.boundary_tensor_count > GRAPH_MAX_TENSOR_ARGS ||
        g.boundary_scalar_count < 0 || g.boundary_scalar_count > GRAPH_MAX_SCALAR_ARGS ||
        g.tensor_arg_count < 0 || g.tensor_arg_count > n * MAX_TENSOR_ARGS ||
        g.scalar_arg_count < 0 || g.scalar_arg_count > n * MAX_SCALAR_ARGS) return false;
    size_t storage = 0;
    if (!graph_execution_storage_bytes(n, g.tensor_arg_count, g.scalar_arg_count, edges, &storage) ||
        storage != g.execution_storage_bytes) return false;
    const auto *tensors = graph_definition_array<TensorData>(g, g.off_tensors, g.tensor_arg_count);
    const auto *tasks = graph_definition_array<SubTaskDefinition>(g, g.off_sub_tasks, n);
    const auto *bases = graph_definition_array<uint64_t>(g, g.off_sub_task_offsets, n);
    const auto *roots = graph_definition_array<uint16_t>(g, g.off_root_indices, g.root_count);
    const auto *in = graph_definition_array<int32_t>(g, g.off_fanin_offsets, n + 1);
    const auto *out = graph_definition_array<int32_t>(g, g.off_fanout_offsets, n + 1);
    const auto *sources = graph_definition_array<uint16_t>(g, g.off_fanin_indices, edges);
    const auto *targets = graph_definition_array<uint16_t>(g, g.off_fanout_indices, edges);
    const auto *inherit = graph_definition_array<GraphScalarInheritance>(
        g, g.off_scalar_inheritance, g.scalar_arg_count);
    if (!tasks || !bases || !roots || !in || !out || in[0] || out[0] || in[n] != edges || out[n] != edges ||
        (edges && (!sources || !targets)) ||
        (g.tensor_arg_count && !tensors) ||
        (g.scalar_arg_count && (!inherit || !graph_definition_array<uint64_t>(g, g.off_scalars, g.scalar_arg_count))) ||
        (g.predicate_count && !graph_definition_array<GraphPredicate>(g, g.off_predicates, g.predicate_count))) {
        return false;
    }
    // A linked materializer may copy the working geometry verbatim. Recheck
    // the canonical fields the compatibility reader derives from shapes.
    for (int32_t i = 0; i < g.tensor_arg_count; ++i) {
        const auto &t = tensors[i];
        if (t.ndims > MAX_TENSOR_DIMS) return false;
        if (!t.is_contiguous || t.start_offset) continue;
        uint64_t stride = 1;
        for (uint32_t axis = t.ndims; axis--;) {
            if (t.strides[axis] != stride) return false;
            stride *= t.shapes[axis];
            if (stride > UINT32_MAX) return false;
        }
        if (t.extent_elem_cache != stride) return false;
    }
    for (int32_t i = 0; i < g.scalar_arg_count; ++i) {
        if (!inherit[i].valid() ||
            (inherit[i].inherited() && inherit[i].boundary_index() >= g.boundary_scalar_count)) return false;
    }
    uint64_t heap = 0;
    int32_t nr = 0, nt = 0, ns = 0, np = 0;
    std::array<int32_t, SUB_TASK_MAX_NUM> cursor{};
    for (int32_t i = 0; i < n; ++i) {
        if (in[i] > in[i + 1] || in[i + 1] > edges || out[i] > out[i + 1] || out[i + 1] > edges) return false;
        if (in[i] == in[i + 1] && (nr >= g.root_count || roots[nr++] != i)) return false;
        cursor[i] = out[i];
        const auto &task = tasks[i];
        const TaskAttrs attrs(task.task_attrs);
        if (task.reserved || (task.ed_flags & ~(ED_FLAG_CANDIDATE | ED_FLAG_TRACKED)) ||
            !task.active_mask.is_valid() || task.logical_block_num <= 0 ||
            task.total_required_subtasks != task.logical_block_num * task.active_mask.count() ||
            task.total_output_size < 0 || bases[i] != heap ||
            task.tensor_count < 0 || task.tensor_count > MAX_TENSOR_ARGS || task.tensor_offset != nt ||
            task.scalar_count < 0 || task.scalar_count > MAX_SCALAR_ARGS || task.scalar_offset != ns ||
            (task.predicate_slot != 0) != attrs.has_predicate() ||
            (task.predicate_slot && task.predicate_slot != ++np) ||
            ((task.ed_flags & ED_FLAG_CANDIDATE) &&
             (in[i] == in[i + 1] || task.predicate_slot || task.active_mask.is_empty()))) return false;
        for (int32_t lane = 0; lane < SUBTASK_SLOT_COUNT; ++lane) {
            if (task.active_mask.has(static_cast<SubtaskSlot>(lane)) !=
                (task.kernel_id[lane] != INVALID_KERNEL_ID)) return false;
        }
        nt += task.tensor_count;
        ns += task.scalar_count;
        heap += CHIP_ALIGN_UP(static_cast<uint64_t>(task.total_output_size), CHIP_ALIGN_SIZE);
        for (int32_t e = in[i]; e < in[i + 1]; ++e) {
            const int32_t j = sources[e];
            if (j >= i || cursor[j] >= out[j + 1] || targets[cursor[j]++] != i) return false;
        }
    }
    return nr == g.root_count && nt == g.tensor_arg_count && ns == g.scalar_arg_count &&
           np == g.predicate_count && heap == g.required_heap;
}

}  // namespace simpler::hbg::prg
