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
#include <cstdint>
#include <memory_resource>
#include <vector>
#include <limits>

namespace simpler::hbg::prg {

inline bool add_checked(uint64_t a, uint64_t b, uint64_t &out) {
    if (b > UINT64_MAX - a) return false;
    out = a + b;
    return true;
}

inline bool mul_checked(uint64_t a, uint64_t b, uint64_t &out) {
    if (a && b > UINT64_MAX / a) return false;
    out = a * b;
    return true;
}

struct Region {
    uint64_t begin{};
    uint64_t end{};

    bool empty() const { return begin >= end; }
    bool intersects(Region other) const { return begin < other.end && other.begin < end && !empty() && !other.empty(); }
    bool covers(Region other) const { return begin <= other.begin && end >= other.end; }
    bool operator==(Region other) const { return begin == other.begin && end == other.end; }
};

// Allocation identity and producer identity are independent. An existing
// output may be overwritten by later tasks without acquiring new storage.
// Only fresh, bounded outer outputs enter this monotonically growing list.
// Graph-local scratch and gaps between two outputs cannot escape as leases.
class AllocationLedger {
    std::pmr::vector<Region> buffers_;

public:
    explicit AllocationLedger(std::pmr::memory_resource *resource) : buffers_(resource) {}

    bool publish(Region packed, uint64_t address, uint64_t bytes) {
        uint64_t end;
        if (!address || !add_checked(address, bytes, end) || !packed.covers({address, end})) return false;
        if (!bytes) return true;
        if (!buffers_.empty() && address < buffers_.back().end) return false;
        buffers_.push_back({address, end});
        return true;
    }

    bool contains(uint64_t address, uint64_t bytes) const {
        uint64_t end;
        if (!address || !add_checked(address, bytes, end)) return false;
        const auto next = std::upper_bound(buffers_.begin(), buffers_.end(), address,
                                           [](uint64_t a, Region b) { return a < b.begin; });
        return next != buffers_.begin() && (next - 1)->covers({address, end});
    }
};

struct Geometry {
    uint64_t address;
    uint64_t bytes;
    uint64_t offset;
    uint64_t element;
    const uint32_t *shape;
    const uint32_t *stride;
    uint32_t rank;

    bool envelope(Region &region, bool &dense) const {
        region = {};
        dense = false;
        uint64_t limit = 0;
        if (!element || !address || !add_checked(address, bytes, limit)) return false;
        for (uint32_t axis = 0; axis < rank; ++axis) {
            if (!shape[axis]) return true;
        }
        uint64_t span = 1;
        dense = true;
        for (uint32_t axis = rank; axis-- > 0;) {
            uint64_t delta;
            if (!stride[axis]) return false;
            if (shape[axis] > 1 && span != stride[axis]) dense = false;
            if (!mul_checked(shape[axis] - 1, stride[axis], delta) || !add_checked(span, delta, span)) return false;
        }
        uint64_t start = 0;
        return mul_checked(element, offset, start) && add_checked(address, start, region.begin) &&
               mul_checked(span, element, span) && add_checked(region.begin, span, region.end) && region.end <= limit;
    }
};

struct Guard {
    Region operand{};
    int64_t target{};
    uint8_t op{};

    bool present() const { return !operand.empty(); }
    bool implies(const Guard &definition, bool same_version) const {
        if (!definition.present()) return true;
        return same_version && operand == definition.operand && target == definition.target && op == definition.op;
    }
};

struct Access {
    Region region;
    uint32_t node;
    bool read;
    bool write;
    bool cooperative;
    bool dense;
    bool initialized;
    bool predicate;
    uint32_t origin{UINT32_MAX};
    uint32_t tensor{UINT32_MAX};
    bool pure_output{};
    bool opaque{};

    bool conflict(const Access &b) const {
        return node != b.node && (write || b.write) && region.intersects(b.region);
    }

    bool authorized_pair(const Access &b) const {
        return !predicate && !b.predicate && cooperative && b.cooperative;
    }
};

}  // namespace simpler::hbg::prg
