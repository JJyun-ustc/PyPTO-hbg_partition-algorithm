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
#include <cstdint>

#include "host_build_graph/elastic_program.h"

namespace simpler::hbg::elastic {

// A group is a cut of actors that may be advanced together. Group zero is
// pinned. An edge u -> v with delay d links u(i) to v(i+d). A retiming moves
// v(i) to shell i-shift[v], so its new delay is d+shift[u]-shift[v].
struct Actor {
    uint16_t ticks{0};
    uint8_t group{0};
};
struct Arc {
    uint16_t from{0};
    uint16_t to{0};
    uint8_t delay{0};
};
struct Frame {
    Phase phase{Phase::Native};
    uint32_t current{0};
    uint32_t next{0};
    bool has_current{false};
    bool has_next{false};
};

struct Pipeline {
    uint32_t bound{UINT32_MAX};
    uint32_t serial_bound{UINT32_MAX};
    uint16_t mask{0};
    uint16_t legal{0};
    constexpr bool advanced(uint8_t group) const {
        return group && group <= 8 && (mask & (1U << (group - 1))) != 0;
    }
    constexpr uint64_t shells(uint32_t iterations) const {
        return iterations && legal ? static_cast<uint64_t>(iterations) + (mask != 0) : 0;
    }
    constexpr Frame frame(uint64_t index, uint32_t iterations) const {
        if (index >= shells(iterations)) return {};
        if (!mask) {
            const auto i = static_cast<uint32_t>(index);
            // Even a non-advanced body consumes gamma for its successor.
            return {Phase::Once, i, i + 1 < iterations ? i + 1 : i, true, false};
        }
        if (!index) return {Phase::Prologue, 0, 0, false, true};
        const auto i = static_cast<uint32_t>(index - 1);
        const bool advance = index < iterations;
        return {advance ? Phase::Steady : Phase::Drain, i, advance ? i + 1 : i, true, advance};
    }
};

// Exhaustive one-step group retiming for a small loop synopsis. Rank legal
// cuts by their zero-delay critical path (including user-supplied resource
// bounds). The full graph subsequently undergoes independent MRT replay.
template <size_t N, size_t M>
constexpr Pipeline retime(
    const std::array<Actor, N> &nodes, const std::array<Arc, M> &edges, uint16_t required = UINT16_MAX
) {
    static_assert(N > 0 && N <= kMaxTasks);
    Pipeline result{};
    uint8_t groups = 0;
    unsigned used = 0;
    for (const auto &v : nodes) {
        if (!v.ticks || v.group > 8) return {};
        if (v.group > groups) groups = v.group;
        if (v.group) used |= 1U << (v.group - 1);
    }
    for (uint16_t mask = 0; mask < (1U << groups); ++mask) {
        if (mask & ~used) continue;
        auto shift = [&](uint16_t t) {
            return nodes[t].group && (mask & (1U << (nodes[t].group - 1))) ? 1 : 0;
        };
        bool viable = true;
        std::array<uint16_t, N> fanin{};
        for (const auto &e : edges) {
            if (e.from >= N || e.to >= N) return {};
            const int d = e.delay + shift(e.from) - shift(e.to);
            if (d < 0) viable = false;
            if (!d) ++fanin[e.to];
        }
        if (!viable) continue;
        std::array<uint16_t, N> queue{};
        std::array<uint32_t, N> ready{};
        uint16_t count = 0;
        uint32_t span = 0;
        for (uint16_t t = 0; t < N; ++t)
            if (!fanin[t]) queue[count++] = t;
        for (uint16_t q = 0; q < count; ++q) {
            const uint16_t t = queue[q];
            const uint32_t finish = ready[t] + nodes[t].ticks;
            if (span < finish) span = finish;
            for (const auto &e : edges) {
                if (e.from != t || e.delay + shift(e.from) != shift(e.to)) continue;
                if (ready[e.to] < finish) ready[e.to] = finish;
                if (!--fanin[e.to]) queue[count++] = e.to;
            }
        }
        if (count != N) continue;
        ++result.legal;
        if (!mask) result.serial_bound = span;
        if ((required == UINT16_MAX || required == mask) && span < result.bound) {
            result.bound = span;
            result.mask = mask;
        }
    }
    return result.bound < UINT32_MAX ? result : Pipeline{};
}

// A producer column is the residue class of the original grid index.
// Reject irregular ready sets and unproved concurrent writes. Only emit
// ranges if each is an arithmetic progression and their union is the grid.
template <size_t Blocks, size_t Bands>
struct CyclicCover {
    static_assert(Bands > 0 && Bands <= UINT8_MAX && Blocks <= INT16_MAX && Blocks % Bands == 0);
    std::array<BlockMap, Bands> map{};
    bool valid{false};
    static constexpr uint16_t count = Blocks / Bands;
};

template <size_t Blocks, size_t Bands, class ReadyClass>
constexpr CyclicCover<Blocks, Bands> coalesce(ReadyClass ready, bool disjoint_or_atomic) {
    CyclicCover<Blocks, Bands> result;
    if (!disjoint_or_atomic || !Blocks) return result;
    std::array<uint16_t, Bands> seen{};
    for (uint16_t b = 0; b < Blocks; ++b) {
        const size_t c = ready(b);
        if (c >= Bands) return {};
        if (!seen[c]) {
            if (b >= Bands) return {};
            result.map[c] = {static_cast<uint8_t>(b), static_cast<uint8_t>(Bands)};
        }
        if (result.map[c].index(seen[c]++) != b) return {};
    }
    for (const auto n : seen) if (n != result.count) return {};
    result.valid = true;
    return result;
}

}  // namespace simpler::hbg::elastic
