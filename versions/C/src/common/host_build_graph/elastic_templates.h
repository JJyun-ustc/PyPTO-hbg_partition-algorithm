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

#include "host_build_graph/elastic_image.h"
#include "host_build_graph/graph.h"

namespace simpler::hbg::elastic {

// A point names disjoint destinations in this invocation's payload pools.
// All kernel metadata, tensor geometries and argument formulas live once
// per family. Only the launch slice can vary from one place to the next.
struct Point {
    uint32_t tensors;
    uint32_t scalars;
    uint16_t threshold;  // Logical indegree, including on a multicast follower.
    uint16_t width;  // 1 for a single point, W at a shared join, 0 for its W-1 followers.
};

struct Templates {
    uint32_t bytes;
    uint32_t tensor_count;
    uint16_t families;
    uint16_t tasks;
    uint16_t roots;
    uint16_t exits;  // Logical sinks, including isolated roots. Recounted from the forward IR.

    const SubTaskDefinition *kernels() const {
        return reinterpret_cast<const SubTaskDefinition *>(this + 1);
    }
    const TensorData *tensors() const { return reinterpret_cast<const TensorData *>(kernels() + families); }
    const Point *points() const { return reinterpret_cast<const Point *>(tensors() + tensor_count); }
    const uint16_t *entries() const { return reinterpret_cast<const uint16_t *>(points() + tasks); }
    uint64_t size() const {
        return sizeof(Templates) + sizeof(SubTaskDefinition) * families + sizeof(TensorData) * tensor_count +
               sizeof(Point) * tasks + sizeof(uint16_t) * roots;
    }

    // The compact family tensor offset indexes templates. After expansion
    // the offsets instead index the execution's unshared argument pools.
    SubTaskDefinition task(const View &v, uint16_t t) const {
        auto result = kernels()[v.ir->family_ids()[t]];
        result.tensor_offset = static_cast<int32_t>(points()[t].tensors);
        result.scalar_offset = static_cast<int32_t>(points()[t].scalars);
        result.graph_blocks = v.places[t].graph_blocks;
        return result;
    }

    // The producer sends one signal to each join. All consumers still wait
    // for their own argument binding. Verify membership from the inverse IR
    // mappings, independently of the recorder that chose the groups.
    bool valid_joins(const Ir &ir) const {
        for (uint16_t t = 0; t < tasks;) {
            const Point &head = points()[t];
            if (!head.width || head.width > tasks - t) return false;
            if (head.width > 1) {
                const auto &f = ir.family(t);
                if (head.threshold < 2 || f.path != Path::Local) return false;
                uint64_t bits[(kMaxTasks + 63) / 64]{};
                ir.predecessors(t, [&](uint16_t u) { bits[u >> 6] |= uint64_t{1} << (u & 63); });
                for (uint16_t j = 1; j < head.width; ++j) {
                    const Point &p = points()[t + j];
                    const auto &g = ir.family(t + j);
                    if (p.width || p.threshold != head.threshold || f.region != g.region ||
                        f.delta != g.delta || g.path != Path::Local) return false;
                    bool same = true;
                    ir.predecessors(t + j, [&](uint16_t u) {
                        if (!(bits[u >> 6] & (uint64_t{1} << (u & 63)))) same = false;
                    });
                    if (!same) return false;
                }
            }
            t += head.width;
        }
        return true;
    }

    bool valid(const View &v, uint32_t boundary) const {
        const Ir &ir = *v.ir;
        if (size() != bytes || families != ir.family_count || tasks != ir.task_count ||
            roots != ir.root_count || !exits || exits > tasks || tensor_count > ir.tensor_count) return false;
        uint32_t first = 0;
        for (uint16_t k = 0; k < families; ++k) {
            const auto &f = ir.families()[k];
            const auto &op = kernels()[k];
            if (op.tensor_count != f.tensors || op.scalar_count != f.scalars ||
                op.tensor_offset != static_cast<int32_t>(first) || first + f.tensors > tensor_count ||
                op.logical_block_num != f.blocks || op.total_output_size || op.predicate_slot || op.ed_flags ||
                op.scalar_offset || op.hds_plan || !op.active_mask.is_valid() ||
                op.total_required_subtasks != op.logical_block_num * op.active_mask.count()) return false;
            for (uint8_t j = 0; j < f.tensors; ++j) {
                const auto &a = tensors()[first++];
                const auto &formula = ir.parameters()[f.parameter_base + j];
                if (a.owner_task_id.space() != TaskId::Space::PARAM || a.owner_task_id.local_id() < 0 ||
                    static_cast<uint32_t>(a.owner_task_id.local_id()) >= boundary || a.buffer.addr ||
                    a.start_offset != formula.base || !a.ndims || a.ndims > MAX_TENSOR_DIMS) return false;
            }
        }
        if (first != tensor_count) return false;
        uint32_t nt = 0, ns = 0, nr = 0, sinks = 0;
        for (uint16_t t = 0; t < tasks; ++t) {
            const auto &p = points()[t];
            const auto &f = ir.family(t);
            if (p.tensors != nt || p.scalars != ns || p.threshold != ir.threshold(t)) return false;
            if (!p.threshold && (nr == roots || entries()[nr++] != t)) return false;
            bool internal = false;
            ir.successors(t, [&](uint16_t) { internal = true; });
            sinks += !internal;
            nt += f.tensors;
            ns += f.scalars;
        }
        return nt == ir.tensor_count && ns == ir.scalar_count && nr == roots && sinks == exits && valid_joins(ir);
    }
};

static_assert(sizeof(Templates) == 16 && sizeof(Point) == 12);
static_assert(alignof(SubTaskDefinition) <= 8 && alignof(TensorData) <= 8);

inline const Templates *templates(const Image &image) {
    const auto *table = section<Templates>(&image, image.template_offset, 1, image.bytes, sizeof(Image));
    if (!table || table->bytes != image.bytes - image.template_offset || table->bytes != table->size()) return nullptr;
    return table;
}

inline const Templates *templates(const View &v) {
    if (!v.source || !v.source->template_offset) return nullptr;
    return reinterpret_cast<const Templates *>(reinterpret_cast<const uint8_t *>(v.source) + v.source->template_offset);
}

}  // namespace simpler::hbg::elastic
