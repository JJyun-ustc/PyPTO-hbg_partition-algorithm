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

#include <stdint.h>

namespace simpler::hbg::prg {

enum class Level : uint8_t { Native, Image, Ownership, Release, Adaptive };
enum class Resource : uint8_t { Control, Cube, Vector, Mixed };

struct Topology {
    uint32_t cubes;
    uint32_t vectors;
    uint32_t threads;

    bool complete(uint32_t vectors_per_cluster) const {
        return cubes && threads > 1 && vectors_per_cluster &&
               uint64_t(cubes) * vectors_per_cluster == vectors;
    }

    uint32_t owners(uint32_t tracker_bits) const {
        if (!cubes || !vectors || threads < 2 || vectors % cubes != 0) return 0;
        const uint64_t lanes = uint64_t(vectors / cubes) + 1;
        uint64_t minimum = UINT64_MAX;
        uint32_t chosen = 0;
        for (uint32_t k = 1; k < threads && k <= cubes; ++k) {
            const uint64_t scan = (cubes - 1) / k + 1;
            if (scan * lanes > tracker_bits) continue;
            const uint64_t cost = scan + k * lanes;
            if (cost <= minimum) {
                minimum = cost;
                chosen = k;
            }
        }
        return chosen;
    }

    uint32_t capacity(Resource shape) const {
        if (shape == Resource::Control) return 1;
        return shape == Resource::Vector ? vectors : cubes;
    }
};

// Cluster ordinal, never the physical register number, determines ownership.
struct Partition {
    uint32_t clusters;
    uint32_t owners;
    uint32_t lanes;

    uint32_t count(uint32_t owner) const { return (clusters - 1 - owner) / owners + 1; }
    uint32_t capacity(uint32_t owner) const { return count(owner) * lanes; }
    // Allocate contiguous block IDs proportional to the actual slot count.
    // A shared rounding origin rotates the fractional remainders; the two
    // endpoints stay exactly 0 and blocks. A fitting cohort cannot overflow.
    uint32_t fair_start(uint32_t blocks, uint32_t owner, uint32_t phase) const {
        const uint32_t remainder = clusters % owners;
        const uint64_t prefix = uint64_t(clusters / owners) * owner + (owner < remainder ? owner : remainder);
        return (uint64_t(blocks) * prefix * lanes + phase) / (uint64_t(clusters) * lanes);
    }
    uint32_t share(uint32_t blocks, uint32_t owner) const {
        const uint32_t width = clusters * lanes;
        const uint32_t waves = blocks / width;
        const uint32_t left = blocks % width;
        const uint32_t tail = left / lanes;
        return waves * capacity(owner) + (tail / owners + (owner < tail % owners)) * lanes +
               (owner == tail % owners ? left % lanes : 0);
    }
    uint32_t start(uint32_t blocks, uint32_t owner) const {
        const uint32_t width = clusters * lanes;
        const uint32_t left = blocks % width;
        const uint32_t last = left / lanes;
        const uint32_t extra = clusters % owners;
        const uint32_t tail = last % owners;
        return blocks / width * (clusters / owners * owner + (owner < extra ? owner : extra)) * lanes +
               (last / owners * owner + (owner < tail ? owner : tail)) * lanes + (owner > tail ? left % lanes : 0);
    }
};

struct Formula {
    uint32_t base;
    int32_t outer;
    int32_t inner;
    uint32_t width;

    uint32_t evaluate(uint32_t ordinal) const {
        return static_cast<uint32_t>(
            int64_t(base) + int64_t(ordinal / width) * outer + int64_t(ordinal % width) * inner
        );
    }

    static Formula fit(const uint32_t *data, uint32_t length) {
        if (length == 0) return {};
        for (uint32_t width = 1; width <= length; ++width) {
            const int64_t outer = width < length ? int64_t(data[width]) - data[0] : 0;
            const int64_t inner = width > 1 ? int64_t(data[1]) - data[0] : 0;
            if (outer < INT32_MIN || outer > INT32_MAX || inner < INT32_MIN || inner > INT32_MAX) continue;
            uint32_t i = 0;
            for (; i < length; ++i) {
                const int64_t actual = int64_t(data[0]) + (i / width) * outer + (i % width) * inner;
                if (actual != data[i]) break;
            }
            if (i == length) return {data[0], static_cast<int32_t>(outer), static_cast<int32_t>(inner), width};
        }
        return {};
    }
};

inline uint64_t low_bits(uint32_t count) {
    return count >= sizeof(uint64_t) * 8 ? UINT64_MAX : (uint64_t{1} << count) - 1;
}

struct Adaptive {
    uint64_t service{};
    uint64_t slack{};
    uint32_t changes{};
    uint32_t enabled{};
    int32_t trend{};
    bool started{};
    bool sampled{};

    void start(uint32_t limit, bool hungry) {
        if (started) return;
        started = true;
        if (hungry && limit) {
            enabled = 1;
            ++changes;
        }
    }

    static uint64_t average(uint64_t a, uint64_t b) { return (a & b) + ((a ^ b) >> 1); }

    void observe(uint64_t prep, uint64_t busy, uint32_t limit, bool demand, bool covered) {
        service = sampled ? average(service, prep) : prep;
        slack = sampled ? average(slack, busy) : busy;
        sampled = true;
        started = true;
        const bool high = demand && !covered && service > slack && service - slack > service / 4;
        const bool low = covered || (slack > service && slack - service > slack / 4);
        trend = high ? (trend > 0 ? 2 : 1) : low ? (trend < 0 ? -2 : -1) : 0;
        if (trend == 2 || trend == -2) {
            if (trend > 0 && enabled < limit) {
                ++enabled;
                ++changes;
            } else if (trend < 0 && enabled) {
                --enabled;
                ++changes;
            }
            trend = 0;
        }
    }
};

struct Gate {
    uint32_t remaining;
    enum class State : uint8_t { Waiting, Pending, Issued };
    State state;

    bool arrive() {
        if (!remaining || state != State::Waiting) return false;
        return --remaining == 0;
    }

    bool issue(bool visible) {
        if (remaining || state == State::Issued) return false;
        state = visible ? State::Issued : State::Pending;
        return visible;
    }
};

// Every predecessor publishes its full terminal effects. For a local
// template root one additional arrival publishes the materialized shell.
// The acquire half of each RMW folds the complete release sequence.
inline uint32_t arrive(uint32_t &debt) {
    return __atomic_fetch_sub(&debt, 1u, __ATOMIC_ACQ_REL);
}

enum class Phase : uint8_t { Open, Reserve, Go, Failed };
struct Cohort {
    uint32_t epoch{};
    Phase phase{Phase::Open};

    bool begin() {
        if (phase != Phase::Open || epoch == UINT32_MAX) return false;
        ++epoch;
        phase = Phase::Reserve;
        return true;
    }
    bool advance(uint32_t least_ack) {
        if (least_ack != epoch) return false;
        if (phase == Phase::Reserve) phase = Phase::Go;
        else if (phase == Phase::Go) phase = Phase::Open;
        else return false;
        return true;
    }
    void fail() { phase = Phase::Failed; }
};

}  // namespace simpler::hbg::prg
