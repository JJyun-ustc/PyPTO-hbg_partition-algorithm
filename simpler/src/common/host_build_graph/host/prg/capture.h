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

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <vector>

#include "host_build_graph/graph.h"
#include "host_build_graph/host/graph_boundary_match.h"
#include "host_build_graph/types.h"

namespace simpler::hbg::prg {

struct Effects {
    std::array<TensorArgType, MAX_TENSOR_ARGS> tags{};
    std::array<uint64_t, (GRAPH_MAX_TENSOR_ARGS + 63) / 64> waits{};
    bool manual{};
    bool external_predicate{};

    void record(const CoreTaskArgs &args, bool scope) {
        tags.fill(TensorArgType::INPUT);
        std::copy_n(args.tag_data(), args.tensor_count(), tags.begin());
        waits.fill(0);
        manual = scope;
        const auto &condition = args.predicate();
        external_predicate = condition.op != PredicateOp::NONE && condition.operand.tensor &&
                             !condition.operand.tensor->owner_task_id.is_valid();
    }

    void wait_on(uint32_t index) { waits[index / 64] |= uint64_t{1} << (index % 64); }
    bool waits_for(uint32_t index) const { return (waits[index / 64] >> (index % 64)) & 1; }
};

struct DefinitionEffects {
    uint64_t key{};
    std::vector<Effects> rows;
    // Only an accepted recording is eligible for cross-bind reuse. The byte
    // vector is private to one slot, and is never aliased by device readers.
    std::vector<std::byte> image;
    GraphBoundaryMatchInfo boundary;
    uint64_t storage{};
    uint64_t revision{};
    bool sealed{};

    bool matches(uint64_t handle, const GraphTaskArgs &args) const {
        if (!sealed || key != handle) return false;
        if (image.size() < sizeof(Graph)) return false;
        const auto *body = reinterpret_cast<const Graph *>(image.data());
        if (body->total_bytes != image.size() || body->graph_key != handle ||
            args.tensor_count() != body->boundary_tensor_count ||
            args.scalar_count() != body->boundary_scalar_count ||
            boundary.tensors.size() != static_cast<size_t>(args.tensor_count())) return false;
        for (int32_t i = 0; i < args.tensor_count(); ++i) {
            const auto &t = args.tensor(i).ref();
            if (t.ndims > MAX_TENSOR_DIMS ||
                !graph_boundary_tensor_matches(boundary.tensors[i], t, args.tag(i))) return false;
        }
        return graph_boundary_arrangement_matches(boundary.tensors.data(), args);
    }

    void start(uint64_t value) {
        sealed = false;
        key = value;
        rows.clear();
        if (rows.capacity() < SUB_TASK_MAX_NUM) rows.reserve(SUB_TASK_MAX_NUM);
    }
};

struct Capture {
    std::vector<Effects> outer;
    std::vector<DefinitionEffects> definitions;
    size_t used{};
    uint64_t generation{};
    uint64_t revision{};

    void reset(size_t capacity, uint64_t code = 0) {
        if (!code || generation != code) {
            for (auto &d : definitions) d.sealed = false;
        }
        generation = code;
        definitions.resize(capacity);
        used = 0;
        outer.clear();
    }

    DefinitionEffects *claim(uint64_t key) {
        if (used >= definitions.size()) return nullptr;
        DefinitionEffects *body = &definitions[used++];
        body->start(key);
        if (revision == UINT64_MAX) throw std::overflow_error("definition version exhausted");
        body->revision = ++revision;
        return body;
    }

    const DefinitionEffects *reuse(uint64_t key, const GraphTaskArgs &args) {
        if (!generation || used == definitions.size() || !definitions[used].matches(key, args)) return nullptr;
        return &definitions[used++];
    }

    const DefinitionEffects *find(uint64_t key) const {
        for (size_t i = 0; i < used; ++i) {
            if (definitions[i].key == key) return &definitions[i];
        }
        return nullptr;
    }

    void record(uint32_t index, const CoreTaskArgs &args, bool manual) {
        if (outer.size() <= index) outer.resize(index + 1);
        outer[index].record(args, manual);
    }
};

}  // namespace simpler::hbg::prg
