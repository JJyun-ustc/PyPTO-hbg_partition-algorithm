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

#include "host_build_graph/host/graph_host_state.h"
#include "host_build_graph/host/prg/compiler.h"
#include "host_build_graph/host/ready_queue_sizing.h"
#include "host_build_graph/shared_memory.h"

namespace simpler::hbg::prg {

class Signature {
    Bytes fields_;
    size_t cursor_{};
    bool equal_{};
    size_t difference_{};
    const char *region_{};
    const char *changed_{};
    size_t start_{};
    uint64_t digest_{};

public:
    void begin();
    void region(const char *name) { region_ = name; start_ = cursor_; }
    const char *change() const { return changed_; }
    void append(const void *data, size_t length);
    template <typename T>
    void add(const T &field) {
        static_assert(std::is_trivially_copyable_v<T>);
        append(&field, sizeof(field));
    }
    bool finish();
    size_t difference() const { return difference_; }
    uint64_t digest() const { return digest_; }
};

struct Archive {
    Capture capture;
    Signature signature;
    Scratch scratch;
    Bytes image;
    Bytes audit_image;
    ReadyQueuePopulations queues{};
    std::array<uint32_t, GRAPH_MAX_DEFINITIONS> offsets{};

    bool frame(const GraphHostState &state);
    bool relocate(const GraphHostState &state);
    bool valid{};
    bool hit{};
    bool audited{};
    uint64_t fingerprint{};
    const char *error{};

    bool link(const ChipTaskArgs &entry, SharedMemoryHeader &sm, uint32_t count, const GraphHostState &state, Topology topology,
              uint32_t tracker_bits, Level level, uint64_t generation, bool audit);
};

}  // namespace simpler::hbg::prg
