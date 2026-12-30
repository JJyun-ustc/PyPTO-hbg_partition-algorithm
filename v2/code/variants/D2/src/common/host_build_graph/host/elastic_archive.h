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
#include <cstddef>
#include <cstring>
#include <mutex>

#include "host_build_graph/graph.h"
#include "host_build_graph/host/release_policy.h"
#include "host_build_graph/host/graph_boundary_match.h"

namespace simpler::hbg::elastic {

// One slot belongs to one function and one fixed configuration in the
// orchestration DSO. It dies with that DSO. A run-local graph key, a raw
// address, or a digest alone is never sufficient to retrieve a program.
// The boundary is exact except for buffer addresses, rebound on every call.
// New shapes and changes of alias class fall through to ordinary recording.
// A hit bypasses the recorder's sync_start check. Revalidate both capacities
// by identity, even for invocations that will use only the dynamic queues.
// This slot must outlive graph_commit (recording can be asynchronous).
class Archive {
public:
    bool save(const Graph &g, const GraphBoundaryMatchInfo &match, int32_t clusters, int32_t vectors) {
        if (clusters <= 0 || vectors <= 0 || !g.standalone() || g.boundary_scalar_count || g.total_bytes > image_.size() ||
            g.total_bytes < sizeof(Graph) || match.tensors.size() > boundary_.size() ||
            g.boundary_tensor_count != static_cast<int32_t>(match.tensors.size()) ||
            match.phase == Phase::Native || match.phase > Phase::Once) return false;
        const std::lock_guard<std::mutex> lock(mutex_);
        std::memcpy(image_.data(), &g, g.total_bytes);
        size_ = g.total_bytes;
        policy_ = v2::policy_key();
        phase_ = match.phase;
        clusters_ = clusters;
        vectors_ = vectors;
        count_ = g.boundary_tensor_count;
        std::copy(match.tensors.begin(), match.tensors.end(), boundary_.begin());
        return true;
    }

    template <typename Allocate>
    bool restore(
        const GraphTaskArgs &args, uint64_t current_key, GraphBoundaryMatchInfo &match, int32_t clusters,
        int32_t vectors, Allocate allocate
    ) {
        if (args.elastic_phase == Phase::Native || args.scalar_count() || args.has_error() ||
            args.dump_arg_mask() || args.task_timing_slot() != TASK_TIMING_SLOT_NONE) return false;
        const std::lock_guard<std::mutex> lock(mutex_);
        if (policy_ != v2::policy_key() || clusters != clusters_ || vectors != vectors_) return false;
        if (!size_ || args.elastic_phase != phase_ || args.tensor_count() != count_) return false;
        for (int32_t i = 0; i < count_; ++i) {
            const auto &tensor = args.tensor(i).ref();
            if (tensor.ndims > MAX_TENSOR_DIMS || !tensor.buffer.addr || !tensor.buffer.size ||
                tensor.start_offset != boundary_[i].start_offset ||
                !graph_boundary_tensor_matches(boundary_[i], tensor, args.tag(i))) return false;
        }
        if (!graph_boundary_arrangement_matches(boundary_.data(), args)) return false;
        std::byte *dest = allocate(size_);
        std::memcpy(dest, image_.data(), size_);
        reinterpret_cast<Graph *>(dest)->graph_key = current_key;
        match.phase = phase_;
        match.tensors.assign(boundary_.begin(), boundary_.begin() + count_);
        return true;
    }

private:
    std::mutex mutex_;
    uint32_t size_{0};
    int32_t count_{0};
    int32_t clusters_{0};
    int32_t vectors_{0};
    uint32_t policy_{0};
    Phase phase_{Phase::Native};
    std::array<GraphBoundaryTensorMatch, 32> boundary_{};
    alignas(std::max_align_t) std::array<std::byte, 128 * 1024> image_{};
};

}  // namespace simpler::hbg::elastic
