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
#include <tuple>
#include "host_build_graph/host/prg/compiler.h"
#include "utils/device_arena.h"

namespace simpler::hbg::prg {

// A descriptor is indivisible, even when the byte sweep split its footprint
// into many faces. Consecutive but disjoint descriptors do NOT alias.
struct Operand {
    Region relative;
    uint32_t argument, tensor;
    bool opaque;
};

class Modulo {
    struct Part {
        Region bounds, allocation;
        uint32_t shell, index;
        bool operand, live, escape;
    };
    Compiler &out_;
    std::pmr::vector<Part> parts_;
    bool enabled_;
    // Preserve buffer.size and start_offset, even for nonzero-origin views.
    // A single alternate backing suffices for disjoint components of one
    // allocation. The original buffer is colour zero.
    Region previous_{};
    uint32_t reserve_{};

    bool reserve(Region allocation) {
        auto &p = out_.program;
        if (previous_ == allocation) return true;
        constexpr uint64_t a = DeviceArena::kDefaultBaseAlign;
        const uint64_t offset = (uint64_t(p.backing) + a - 1) / a * a + allocation.begin % a;
        const uint64_t bytes = allocation.end - allocation.begin;
        uint64_t limit;
        if (offset > UINT32_MAX || bytes > UINT32_MAX - offset ||
            !add_checked(p.symbol_base, offset + bytes, limit)) return false;
        previous_ = allocation;
        reserve_ = static_cast<uint32_t>(offset);
        p.backing = static_cast<uint32_t>(offset + bytes);
        p.alignment = a;
        return true;
    }

public:
    explicit Modulo(Compiler &out, bool enabled) : out_(out), parts_(&out.scratch), enabled_(enabled) {}

    void add(Region span, Region allocation, uint32_t shell, uint32_t id, bool operand, bool live, bool escape) {
        out_.program.symbol_base = std::max(out_.program.symbol_base, allocation.end);
        parts_.push_back({span, allocation, shell, id, operand, live, escape});
    }

    template <typename Slices>
    bool run(Slices &slices) {
        auto &p = out_.program;
        auto &patches = out_.patches;
        std::sort(parts_.begin(), parts_.end(), [](const Part &x, const Part &y) {
            return x.bounds.begin < y.bounds.begin;
        });
        for (size_t i = 0, j; i < parts_.size(); i = j) {
            const auto &first = parts_[i];
            Region span = first.bounds;
            bool live = false, escape = false, reused = false;
            uint32_t colours = 0;
            size_t operands = 0;
            // Intersect the local kill proof with the complete, translated
            // alias closure. No straddling descriptor may be split or lost.
            for (j = i; j < parts_.size() && parts_[j].bounds.begin < span.end; ++j) {
                const auto &x = parts_[j];
                span.end = std::max(span.end, x.bounds.end);
                live |= x.live;
                escape |= x.escape || !(x.allocation == first.allocation);
                reused |= x.shell != first.shell;
                colours |= 1u << (x.shell % 2);
                operands += x.operand;
            }
            if (!reused) continue;
            ++p.repeated_internal;
            p.internal_live_in += live;
            p.escapes += escape;
            if (!enabled_ || p.level < Level::Release || live || escape || colours != 3 ||
                !operands || !reserve(first.allocation)) continue;
            ++p.renamed;
            p.renamed_bytes += span.end - span.begin;
            for (size_t k = i; k < j; ++k) {
                const auto &x = parts_[k];
                if (x.shell % 2 == 0) continue;
                if (x.operand) {
                    if (patches.size() == UINT32_MAX) return false;
                    patches.push_back({x.shell, x.index, reserve_,
                        static_cast<uint32_t>(x.allocation.end - x.allocation.begin), x.allocation.begin});
                } else {
                    const uint64_t base = p.symbol_base + reserve_;
                    slices[x.index].bounds = {base + (x.bounds.begin - x.allocation.begin),
                                              base + (x.bounds.end - x.allocation.begin)};
                }
            }
        }
        std::sort(patches.begin(), patches.end(), [](const Rebase &x, const Rebase &y) {
            return std::tie(x.shell, x.tensor) < std::tie(y.shell, y.tensor);
        });
        for (uint32_t i = 0; i < patches.size(); ++i) {
            const auto &x = patches[i];
            auto &b = out_.instances[x.shell];
            if (!b.patch_count) b.patch_begin = i;
            else if (patches[i - 1].tensor == x.tensor) return false;
            ++b.patch_count;
        }
        return true;
    }
};

// Re-read every uncompressed operand and project exactly the serialized
// patch list. The independent verifier checks conflicts in this new domain.
inline bool replay_relocation(Compiler &expanded, const View &v) {
    const auto &p = *v.header;
    uint32_t cursor = 0;
    for (auto &a : expanded.accesses) {
        if (cursor == p.patches.length || a.tensor == UINT32_MAX) continue;
        const uint32_t sid = expanded.nodes[a.node].shell;
        const auto &patch = v.patches[cursor];
        if (sid != patch.shell || a.tensor != patch.tensor) continue;
        if (sid % 2 == 0 || a.origin == UINT32_MAX || a.opaque || a.region.begin < patch.source ||
            a.region.end - patch.source > patch.extent || patch.offset > p.backing ||
            patch.extent > p.backing - patch.offset) return false;
        const uint64_t dest = p.symbol_base + patch.offset;
        a.region = {dest + (a.region.begin - patch.source), dest + (a.region.end - patch.source)};
        ++cursor;
    }
    return cursor == p.patches.length;
}

}  // namespace simpler::hbg::prg
