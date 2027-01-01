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
#include <cstddef>
#include <cstdint>
#include <memory>
#include <memory_resource>
#include <vector>

#include "host_build_graph/host/prg/memory.h"
#include "host_build_graph/prg/image.h"

namespace simpler::hbg::prg {

class Scratch final : public std::pmr::memory_resource {
    struct Page {
        std::unique_ptr<unsigned char[]> data;
        size_t bytes;
    };
    std::vector<Page> pages_;
    size_t current_{};
    size_t used_{};
    size_t high_water_{};

    void *do_allocate(size_t bytes, size_t alignment) override {
        for (;;) {
            if (current_ == pages_.size()) {
                const size_t capacity = std::max(bytes + alignment, pages_.empty() ? sizeof(Program) : pages_.back().bytes * 2);
                pages_.push_back({std::unique_ptr<unsigned char[]>(new unsigned char[capacity]), capacity});
                high_water_ += capacity;
            }
            Page &page = pages_[current_];
            size_t remaining = page.bytes - used_;
            void *base = page.data.get() + used_;
            if (std::align(alignment, bytes, base, remaining)) {
                used_ = page.bytes - remaining + bytes;
                return base;
            }
            ++current_;
            used_ = 0;
        }
    }

    void do_deallocate(void *, size_t, size_t) override {}
    bool do_is_equal(const std::pmr::memory_resource &other) const noexcept override { return this == &other; }

public:
    void reset() { current_ = used_ = 0; }
    size_t capacity() const { return high_water_; }
};

struct Operation {
    Resource resource{Resource::Control};
    uint8_t lanes{};
    uint16_t blocks{1};
    bool sync{};
    bool join{};
    Guard guard{};
};

using Row = std::pmr::vector<uint32_t>;
using Rows = std::pmr::vector<Row>;
using Bytes = std::vector<unsigned char>;

struct Compiler {
    Scratch &scratch;
    Program program{};
    std::pmr::vector<Operation> operations;
    std::pmr::vector<Shell> shells;
    std::pmr::vector<Node> nodes;
    std::pmr::vector<Access> accesses;
    struct RemovedEdge {
        uint32_t source;
        uint32_t target;
    };
    struct Obligation {
        uint32_t from;
        uint32_t to;
        const char *reason;
    };
    std::pmr::vector<Obligation> obligations;
    Rows inputs;
    std::pmr::vector<RemovedEdge> elided;
    std::pmr::vector<Group> groups;
    std::pmr::vector<Route> routes;
    Row members;
    Row flat;
    std::pmr::vector<Instance> instances;
    std::pmr::vector<Record> ports;
    std::pmr::vector<Ticket> destinations;
    std::pmr::vector<Extra> extras;
    std::pmr::vector<Rebase> patches;
    const char *error{};

    explicit Compiler(Scratch &s) :
        scratch(s), operations(&s), shells(&s), nodes(&s), accesses(&s), obligations(&s), inputs(&s),
        elided(&s), groups(&s), routes(&s), members(&s), flat(&s), instances(&s), ports(&s),
        destinations(&s), extras(&s), patches(&s) {}

    bool reject(const char *reason) {
        error = reason;
        return false;
    }

    bool configure(Topology hardware, uint32_t tracker_bits, Level level);
    bool shell(uint32_t size, bool graph);
    bool depend(uint32_t from, uint32_t to, bool strong = false);
    bool liveness();
    void reduce_frontiers();
    bool lower(bool fragment = false);
    bool serialize(Bytes &output);
    bool validate(const View &view, bool audit);
};

}  // namespace simpler::hbg::prg
