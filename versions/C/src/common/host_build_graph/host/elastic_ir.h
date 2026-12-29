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

#include <cstddef>
#include <cstdint>
#include <utility>
#include <vector>

#include "host_build_graph/host/elastic_ir_builder.h"
#include "host_build_graph/host/graph_recording.h"

namespace simpler::hbg::elastic {
namespace ir_detail {

// A small strided column tile is a union of row intervals, not the bounding box
// spanning its neighbours. Large views use a conservative interval for storage sizing.
inline void add_access(
    Node &node, const Tensor &tensor, uint32_t alias, uint64_t allocation, uint64_t width, bool write,
    uint8_t generations = 1
) {
    const uint64_t begin = allocation + tensor.start_offset * width;
    if (tensor.ndims == 2 && tensor.strides[1] == 1 && tensor.strides[0] > tensor.shapes[1] &&
        tensor.shapes[0] <= 64) {
        for (uint32_t row = 0; row < tensor.shapes[0]; ++row) {
            const uint64_t first = begin + static_cast<uint64_t>(row) * tensor.strides[0] * width;
            node.accesses.push_back({alias, first, first + tensor.shapes[1] * width, write, generations});
        }
    } else {
        node.accesses.push_back({alias, begin, begin + tensor.extent_elem_cache * width, write, generations});
    }
}

inline bool tensor_argument(
    const GraphRecording &rec, int32_t task, const Tensor &t, TensorArgType tag, Node &node, Row &row
) {
    if (t.ndims == 0 || t.ndims > MAX_TENSOR_DIMS || t.buffer.size == 0) return false;
    const uint64_t width = get_element_size(t.dtype);
    if (width == 0) return false;
    const uint64_t elements = t.buffer.size / width;
    if (t.start_offset >= elements) return false;
    uint64_t extent = 1;
    for (uint8_t d = 0; d < t.ndims; ++d) {
        if (t.strides[d] == 0 || t.shapes[d] == 0) return false;
        const uint64_t span = static_cast<uint64_t>(t.shapes[d] - 1) * t.strides[d];
        if (span > elements - t.start_offset - extent) return false;
        extent += span;
    }
    if (extent != t.extent_elem_cache) return false;

    const TaskId owner = t.owner_task_id;
    const int32_t index = owner.local_id();
    uint64_t origin = 0;
    uint64_t allocation = 0;
    uint32_t alias = 0;
    if (owner.space() == TaskId::Space::PARAM) {
        const auto &boundary = rec.bound_boundary();
        if (index < 0 || index >= boundary.params.tensor_count() ||
            static_cast<size_t>(index) >= boundary.match_info.tensors.size()) {
            return false;
        }
        const Tensor &parameter = boundary.params.tensor(index).ref();
        if (parameter.buffer.addr != t.buffer.addr || parameter.buffer.size != t.buffer.size ||
            parameter.start_offset > t.start_offset) {
            return false;
        }
        origin = parameter.start_offset;
        alias = boundary.match_info.tensors[index].alias_rep;
        if (alias > static_cast<uint32_t>(index)) return false;
    } else if (owner.space() == TaskId::Space::SUB_TASK) {
        if (index < 0 || index > task) return false;
        const RecordedSubTask &producer = rec.tasks[index];
        if (t.buffer.addr < producer.record_packed_base) return false;
        allocation = t.buffer.addr - producer.record_packed_base;
        if (allocation > producer.total_output_size || t.buffer.size > producer.total_output_size - allocation) {
            return false;
        }
        alias = static_cast<uint32_t>(GRAPH_MAX_TENSOR_ARGS + index);
    } else {
        return false;
    }

    // MANUAL and NO_DEP suppress inference. The access set still describes the
    // storage used by the task, but never inserts additional ordering edges.
    // The two output parameters of the decode body are ping-ponged.
    // Only their own alias representatives qualify. Other storage is single-buffered.
    const bool alternate = node.hint.cut != UINT8_MAX && rec.bound_boundary().params.elastic_phase != Phase::Prologue &&
                           owner.space() == TaskId::Space::PARAM && (index == 1 || index == 2) &&
                           alias == static_cast<uint32_t>(index);
    add_access(node, t, alias, allocation, width, tag != TensorArgType::INPUT, alternate ? 2 : 1);
    row.signature.insert(row.signature.end(), {
        static_cast<uint64_t>(tag), TaskId::to_uint64(owner), allocation, t.buffer.size,
        static_cast<uint32_t>(t.version), t.ndims, static_cast<uint64_t>(t.dtype), t.manual_dep, t.is_contiguous,
        static_cast<uint64_t>(t.address_space), extent
    });
    for (uint8_t d = 0; d < t.ndims; ++d) {
        row.signature.push_back(t.shapes[d]);
        row.signature.push_back(t.strides[d]);
    }
    row.args.push_back({t.start_offset - origin, elements - extent - origin});
    return true;
}

inline bool extract(const GraphRecording &rec, Model &model, std::vector<Row> &rows) {
    if (rec.unsupported || rec.boundary == nullptr || rec.task_count <= 0 || rec.task_count > kMaxTasks ||
        static_cast<size_t>(rec.task_count) > rec.tasks.size() ||
        static_cast<size_t>(rec.task_count) != rec.task_access.size() || rec.task_tensor_cursor < 0 ||
        static_cast<size_t>(rec.task_tensor_cursor) > GRAPH_RECORD_TENSOR_POOL_ELEMS ||
        static_cast<size_t>(rec.task_tensor_cursor) != rec.tensor_tags.size() ||
        (rec.task_tensor_cursor != 0 && rec.task_tensor_pool == nullptr) ||
        rec.scalars.size() != rec.scalar_inheritance.size()) {
        return false;
    }
    const auto &boundary = rec.bound_boundary().params;
    model.phase = boundary.elastic_phase;
    if (model.phase == Phase::Native || model.phase > Phase::Once || boundary.scalar_count() < 0 ||
        boundary.scalar_count() > GRAPH_MAX_SCALAR_ARGS || boundary.tensor_count() < 0 ||
        boundary.tensor_count() > GRAPH_MAX_TENSOR_ARGS) {
        return false;
    }

    model.nodes.resize(rec.task_count);
    rows.resize(rec.task_count);
    size_t tensor = 0;
    size_t scalar = 0;
    size_t edge = 0;
    for (int32_t i = 0; i < rec.task_count; ++i) {
        const RecordedSubTask &task = rec.tasks[i];
        if (task.tensor_count < 0 || task.tensor_count > MAX_TENSOR_ARGS ||
            task.scalar_count < 0 || task.scalar_count > MAX_SCALAR_ARGS || task.fanin_count < 0 ||
            task.fanin_count > i || task.tensor_offset != static_cast<int32_t>(tensor) ||
            task.scalar_offset != static_cast<int32_t>(scalar) || task.fanin_offset != static_cast<int32_t>(edge) ||
            tensor + task.tensor_count > rec.tensor_tags.size() || scalar + task.scalar_count > rec.scalars.size() ||
            edge + task.fanin_count > rec.internal_fanins.size() || !task.active_mask.is_valid() ||
            task.logical_block_num <= 0 || task.total_required_subtasks != task.logical_block_num * task.active_mask.count() ||
            task.task_attrs.has_predicate() != (task.predicate_index >= 0) ||
            (task.predicate_index >= 0 && static_cast<size_t>(task.predicate_index) >= rec.predicates.size())) {
            return false;
        }
        Node &node = model.nodes[i];
        Row &row = rows[i];
        node.hint = rec.task_access[i].hint;
        node.blocks = static_cast<uint16_t>(task.logical_block_num);
        node.sync_start = task.task_attrs.requires_sync_start();
        if (attention_role(node.hint.role) && task.active_mask.count() != 3) {
            return false;
        }
        const auto shape = task.active_mask.to_shape();
        node.lane = shape == ResourceShape::AIC ? Lane::Cube :
                    shape == ResourceShape::AIV ? Lane::Vector :
                    shape == ResourceShape::MIX ? Lane::Mix : Lane::Control;
        const auto grid = task.graph_blocks;
        if (!grid.valid(node.blocks, node.sync_start || task.active_mask.count() != 1)) return false;
        if (!valid_projection(node.hint, grid, node.blocks)) return false;
        node.graph_blocks = grid;
        row.predicated = task.task_attrs.has_predicate();
        row.multi_lane = task.active_mask.count() > 1;
        row.tensor_base = static_cast<uint32_t>(tensor);
        row.tensors = static_cast<uint8_t>(task.tensor_count);
        row.signature.reserve(8 + 16 * task.tensor_count);
        row.args.reserve(task.tensor_count + task.scalar_count);
        for (int32_t k = 0; k < SUBTASK_SLOT_COUNT; ++k) {
            if (task.active_mask.has(static_cast<SubtaskSlot>(k)) != (task.kernel_ids[k] != INVALID_KERNEL_ID)) {
                return false;
            }
            row.signature.push_back(static_cast<uint32_t>(task.kernel_ids[k]));
        }
        if (node.hint.cut != UINT8_MAX) {
            row.signature.push_back(task.dump_metadata.dump_arg_mask);
            row.signature.push_back(task.dump_metadata.dump_arg_flags);
            for (auto dtype : task.dump_metadata.scalar_dtypes) row.signature.push_back(dtype);
        }
        row.signature.push_back(grid.stride);
        row.signature.push_back(task.task_attrs.raw());
        row.signature.push_back(rec.task_access[i].manual_scope);
        row.signature.push_back(task.total_output_size);
        row.signature.push_back(task.tensor_count);
        for (int32_t j = 0; j < task.tensor_count; ++j, ++tensor) {
            if (!tensor_argument(rec, i, rec.task_tensor_pool[tensor], rec.tensor_tags[tensor], node, row)) return false;
        }
        for (int32_t j = 0; j < task.scalar_count; ++j, ++scalar) {
            const GraphScalarInheritance &source = rec.scalar_inheritance[scalar];
            if (!source.valid()) return false;
            if (source.inherited()) {
                if (source.boundary_index() >= boundary.scalar_count()) return false;
                row.args.push_back({source.boundary_index(), static_cast<uint64_t>(boundary.scalar_count() - 1)});
                if (node.hint.cost == 0) row.variable = true;
            } else {
                row.args.push_back({rec.scalars[scalar], UINT64_MAX});
            }
        }
        node.pred.reserve(task.fanin_count);
        for (int32_t j = 0; j < task.fanin_count; ++j, ++edge) {
            const int32_t from = rec.internal_fanins[edge];
            if (from < 0 || from >= i) return false;
            node.pred.push_back(static_cast<uint16_t>(from));
        }
    }
    return tensor == rec.tensor_tags.size() && scalar == rec.scalars.size() && edge == rec.internal_fanins.size();
}

}  // namespace ir_detail

inline bool lower(const GraphRecording &recording, Model &model, std::vector<std::byte> &ir) {
    model = {};
    ir.clear();
    Model result;
    std::vector<ir_detail::Row> rows;
    if (!ir_detail::extract(recording, result, rows) ||
        !ir_detail::build(result, rows, static_cast<uint16_t>(recording.bound_boundary().params.scalar_count()), ir)) {
        return false;
    }
    model = std::move(result);
    return true;
}

}  // namespace simpler::hbg::elastic
