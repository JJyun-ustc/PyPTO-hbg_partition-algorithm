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

#include "host_build_graph/host/prg/archive.h"
#include "host_build_graph/host/prg/recipe.h"

namespace simpler::hbg::prg {

// Compute proof obligations from the submitted stream, never from the
// compiler's chosen inputs, removed edges, grouping or local root selection.
// Called only for a full verification bind after valid_recipe has checked
// both CSR directions. The final image must imply all the recovered paths.
inline bool capture_order(Compiler &c, const View &view, SharedMemoryHeader &sm, uint32_t count,
                          const GraphHostState &state, Level level) {
    if (view.header->shells.length != count || !state.capture) return c.reject("missing order witness");
    size_t upload = 0;
    uint32_t next = 0;
    for (uint32_t i = 0; i < count; ++i) {
        auto &slot = sm.tasks.get_slot_state_by_task_id(i);
        const Shell &s = view.shells[i];
        const bool graph = slot.task_kind == TaskKind::GRAPH;
        auto &args = slot.to_payload();
        if (s.first != next || s.graph != graph || !s.size ||
            !view.header->nodes.contains(s.first, s.size)) return c.reject("invalid submitted shell");
        next += s.size;
        bool explicit_barrier = false;
        if (graph) {
            if (upload >= state.pending_uploads.size()) return c.reject("missing recorded upload");
            const auto &u = state.pending_uploads[upload++];
            const auto definition = state.definitions.find(u.graph_key);
            const auto *effects = state.capture->find(u.graph_key);
            if (u.outer_slot != &slot || definition == state.definitions.end() || !effects)
                return c.reject("missing source definition");
            const Graph *g = graph_record_definition(state, definition->second);
            if (!g || s.size != static_cast<uint32_t>(g->task_count) + 1 ||
                effects->rows.size() + 1 != s.size || g->boundary_tensor_count != args.tensor_count)
                return c.reject("source definition geometry mismatch");
            explicit_barrier = u.explicit_wait;
            // Re-read outgoing adjacency. Lowering walks incoming rows.
            const auto *offsets = graph_definition_array<int32_t>(*g, g->off_fanout_offsets, g->task_count + 1);
            const auto *targets = graph_definition_array<uint16_t>(*g, g->off_fanout_indices, g->edge_count);
            if (!offsets || (g->edge_count && !targets)) return c.reject("missing definition order");
            for (int32_t j = 0; j < g->task_count; ++j) {
                const uint32_t member = s.first + j;
                for (int32_t k = offsets[j]; k < offsets[j + 1]; ++k) {
                    c.obligations.push_back({member, s.first + targets[k], "definition path missing"});
                }
                // Resolve explicit PARAM dependencies through *this* instance,
                // even when all operand bytes are disjoint.
                const auto &bits = effects->rows[j].waits;
                for (size_t w = 0; w < bits.size(); ++w) {
                    for (uint64_t pending = bits[w]; pending; pending &= pending - 1) {
                        const size_t p = w * 64 + __builtin_ctzll(pending);
                        if (p >= static_cast<size_t>(args.tensor_count)) return c.reject("PARAM outside the boundary");
                        const TaskId actual = args.tensor_data()[p].owner_task_id;
                        if (!actual.is_valid()) continue;
                        if (!actual.is_global() || actual.local_id() < 0 || uint32_t(actual.local_id()) >= i)
                            return c.reject("PARAM owner outside submitted prefix");
                        c.obligations.push_back({view.shells[actual.local_id()].terminal(), member,
                                                 "instance PARAM order missing"});
                    }
                }
            }
        } else if (s.size != 1) {
            return c.reject("outer task shape mismatch");
        }
        for (int32_t f = 0; f < args.fanin_count; ++f) {
            const uint32_t predecessor = args.fanin_data()[f];
            if (predecessor >= i) return c.reject("invalid original outer edge");
            bool owns_parameter = false;
            for (int32_t j = 0; j < args.tensor_count; ++j) {
                owns_parameter |= args.tensor_data()[j].owner_task_id == TaskId::make_global(predecessor);
            }
            const bool data_only = graph && !explicit_barrier && !owns_parameter &&
                                   sm.tasks.get_slot_state_by_task_id(predecessor).task_kind == TaskKind::GRAPH;
            if (data_only && level != Level::Ownership) continue;
            // Require order at every real node, not just the roots chosen by
            // lowering. Transitivity allows the compiler to remove redundancy.
            for (uint32_t j = 0; j < s.size - s.graph; ++j) {
                c.obligations.push_back({view.shells[predecessor].terminal(), s.first + j,
                                         "strong outer order missing"});
            }
        }
    }
    return (next == view.header->nodes.length && upload == state.pending_uploads.size()) ||
           c.reject("missing submitted tasks");
}

}  // namespace simpler::hbg::prg
