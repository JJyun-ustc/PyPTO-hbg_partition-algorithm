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

#include <atomic>

#include "host_build_graph/elastic_image.h"

namespace simpler::hbg::elastic {

constexpr uint16_t kWords = (kMaxTasks + 63) / 64;
constexpr uint32_t kMaterialized = 1U << 16;

// A PC is valid until a local issuer or a helper claims it. An unfinished
// slice publishes its new cursor before setting the valid bit again.
struct Mailbox {
    std::atomic<uint64_t> valid[kWords]{};

    void post(uint16_t pc) {
        valid[pc >> 6].fetch_or(uint64_t{1} << (pc & 63), std::memory_order_release);
    }
    bool take(uint16_t pc) {
        uint64_t bit = uint64_t{1} << (pc & 63);
        return (valid[pc >> 6].fetch_and(~bit, std::memory_order_acq_rel) & bit) != 0;
    }
};

// The physical lifetime of a block ends at FIN. The logical event is
// separate and, for a deferred kernel, includes the external condition.
struct alignas(64) LocalState {
    Mailbox lane[kLanes];
    uint8_t outstanding[kLanes][kMaxRegions]{};
    // One writer per issuer. Both values are priority hints only.
    // Peers never inspect its tracker or its non-atomic credit counters.
    uint32_t progress{0};
    std::atomic<uint32_t> completed{0};
    uint32_t sent{0};
    uint32_t contributions{0};
    uint32_t multicast{0};
    uint32_t routed{0};
    // Only this count may be read at the last sink, before the terminal
    // rendezvous. Its increment strictly precedes every outgoing signal.
    uint32_t retired{0};
};

enum class ExitResult : uint8_t { Wait, Last, Invalid };

// Statically proven output join. Only original sinks write the shared
// countdown. P (deferred completion) and non-issuer paths use a separate
// atomic contribution. Other retire counts are single-writer.
struct ExitJoin {
    std::atomic<uint32_t> remaining{0};
    std::atomic<uint32_t> other{0};

    void record(LocalState *owner) {
        if (owner) ++owner->retired;
        else other.fetch_add(1, std::memory_order_relaxed);
    }

    ExitResult arrive() {
        const auto n = remaining.fetch_sub(1, std::memory_order_acq_rel);
        return !n ? ExitResult::Invalid : n == 1 ? ExitResult::Last : ExitResult::Wait;
    }

    uint32_t total(const LocalState *owners, uint8_t n) const {
        uint32_t count = other.load(std::memory_order_relaxed);
        for (uint8_t i = 0; i < n; ++i) count += owners[i].retired;
        return count;
    }
};

struct State {
    View view;
    LocalState local[kMaxOwners]{};
    std::atomic<uint16_t> next[kMaxTasks * kMaxOwners]{};
    // The winning subscriber owns this shell until the last logical FIN.
    bool local_mode{false};
    bool dynamic_only{false};
    bool reused{false};
    std::atomic<uint16_t> residuals{0};
    std::atomic<uint32_t> projection_early{0};
    std::atomic<uint32_t> projection_done{0};
    std::atomic<uint16_t> local_events{0};
    std::atomic<uint16_t> dynamic_events{0};
    std::atomic<uint16_t> control_events{0};
    std::atomic<uint32_t> emitted{0};
    std::atomic<uint32_t> contributions{0};
    std::atomic<uint32_t> multicast{0};
    uint32_t expected_contributions{0};
    uint32_t followers{0};
    ExitJoin exits{};

    // The legacy PC cursor bank is inactive under the release program.
    // A correctness probe stores issued block masks in [0,518) and samples
    // in [518,518+5*groups). Only the final rendezvous reads the latter.
    static constexpr unsigned probe_first = kMaxTasks + 6U;
    static constexpr unsigned probe_stride = 5U;
    bool probe_payload(uint16_t t, unsigned slot, unsigned b, unsigned index, unsigned extent) {
        if (t >= view.header->tasks || slot >= 3) return false;
        const auto &p = view.places[t];
        if (b >= p.blocks || index != static_cast<unsigned>(p.graph_blocks.index(b)) ||
            extent != static_cast<unsigned>(p.graph_blocks.extent(p.blocks))) return false;
        const bool mix = p.lane == Lane::Mix;
        if ((!mix && (slot != static_cast<unsigned>(p.lane) || b >= 16)) ||
            (mix && (t || b >= 24))) return false;
        const auto pos = mix ? kMaxTasks + 2U * slot + (b >> 4U) : t;
        const uint16_t bit = static_cast<uint16_t>(uint16_t{1} << (b & 15U));
        return (next[pos].fetch_or(bit, std::memory_order_relaxed) & bit) == 0;
    }
    bool probe_covered() const {
        for (unsigned t = 1; t < view.header->tasks; ++t) {
            const auto count = view.places[t].blocks;
            if (count > 16 || next[t].load(std::memory_order_relaxed) != ((1U << count) - 1U)) return false;
        }
        for (unsigned i = 0; i < 6; ++i)
            if (next[kMaxTasks + i].load(std::memory_order_relaxed) != ((i & 1U) ? 255U : 65535U)) return false;
        return true;
    }
    void stamp(uint16_t g, bool bind, uint64_t tick, bool late) {
        const unsigned pos = probe_first + probe_stride * g;
        const unsigned base = pos + (bind ? 2U : 0U);
        next[base].store(static_cast<uint16_t>(tick), std::memory_order_relaxed);
        next[base + 1].store(static_cast<uint16_t>(tick >> 16U), std::memory_order_relaxed);
        if (bind) next[pos + 4].store(late ? 1U : 0U, std::memory_order_relaxed);
    }
    bool late_binding(uint16_t g, uint32_t &elapsed) const {
        const unsigned pos = probe_first + probe_stride * g;
        auto sample = [&](unsigned k) -> uint32_t {
            return static_cast<uint32_t>(next[pos + k].load(std::memory_order_relaxed));
        };
        elapsed = ((sample(3) << 16U) | sample(2)) - ((sample(1) << 16U) | sample(0));
        return sample(4);
    }
    // Updated by one materializer per contiguous preparation slice.
    uint32_t prepared_slices{0};
    std::atomic<uint32_t> probed_posts{0};
    std::atomic<uint64_t> post_ticks{0};

    bool release_drained(const std::atomic<uint32_t> *gates) const {
        if (!view.release.spec) return true;
        for (unsigned t = 0; t < view.header->tasks; ++t) {
            const auto expected = view.release.initial(t) ? kMaterialized : 0U;
            if (gates[t].load(std::memory_order_relaxed) != expected) return false;
        }
        return !view.release.spec->probe || probe_covered();
    }

    uint32_t notifications() const {
        uint32_t count = multicast.load(std::memory_order_relaxed);
        for (const auto &s : local) count += s.multicast;
        return count;
    }

    uint32_t pulses() const {
        uint32_t count = contributions.load(std::memory_order_relaxed);
        for (const auto &s : local) count += s.contributions;
        return count;
    }

    uint32_t signals() const {
        uint32_t count = emitted.load(std::memory_order_relaxed);
        for (const auto &s : local) count += s.sent;
        return count;
    }
    uint32_t direct_events() const {
        uint32_t count = local_events.load(std::memory_order_relaxed);
        for (const auto &s : local) count += s.routed;
        return count;
    }

    // Only at the cold terminal barrier. No scheduler can still be taking
    // an instruction, writing a credit or posting a cursor at this point.
    bool drained() const {
        if (!view.header || !view.ir) return false;
        const uint32_t direct = direct_events();
        const uint32_t events = direct + dynamic_events.load(std::memory_order_relaxed) +
                                control_events.load(std::memory_order_relaxed);
        if (events != view.ir->task_count || signals() != view.ir->edge_count || pulses() != expected_contributions ||
            notifications() != followers || projection_done.load(std::memory_order_relaxed) != view.projection_blocks ||
            residuals.load(std::memory_order_relaxed) != view.residual_mask) return false;
        if (!local_mode) return direct == 0;
        for (uint8_t s = 0; s < view.header->schedulers; ++s) {
            for (uint8_t l = 0; l < kLanes; ++l) {
                for (const auto &bits : local[s].lane[l].valid)
                    if (bits.load(std::memory_order_relaxed)) return false;
                for (const auto credit : local[s].outstanding[l])
                    if (credit != 0) return false;
            }
        }
        if (view.release.spec) return true;
        for (uint16_t i = 0; i < view.header->code_count; ++i)
            if (next[i].load(std::memory_order_relaxed) != view.code[i].count) return false;
        return true;
    }
};

struct Reader {
    uint8_t schedulers{0};
    uint32_t offset{0};
    View cache{};
};

inline size_t extra_bytes(uint32_t bytes) {
    // The execution arena provides natural alignment. Reserve extra
    // bytes for placing each issuer on its own cache line at bind time.
    return bytes ? sizeof(State) + alignof(State) + bytes : 0;
}

// The initial root count includes a virtual external edge. Exactly one
// arrival observes both materialization and all data contributions.
enum class Arrival : uint8_t { Wait, Ready, Invalid };

inline Arrival bind_slot(std::atomic<uint32_t> &gate) {
    const auto old = gate.fetch_or(kMaterialized, std::memory_order_acq_rel);
    if (old & kMaterialized) return Arrival::Invalid;
    return old == 0 ? Arrival::Ready : Arrival::Wait;
}

inline Arrival contribute(std::atomic<uint32_t> &gate, bool *last = nullptr) {
    if (last) *last = false;
    auto old = gate.load(std::memory_order_relaxed);
    do {
        if ((old & (kMaterialized - 1U)) == 0) return Arrival::Invalid;
    } while (!gate.compare_exchange_weak(old, old - 1U, std::memory_order_acq_rel, std::memory_order_relaxed));
    if (last) *last = (old & (kMaterialized - 1U)) == 1;
    return old == (kMaterialized | 1U) ? Arrival::Ready : Arrival::Wait;
}

// Data fanout belongs to the last producer, including when the leader
// is not bound. Waiting for the leader's Ready result would lose the
// multicast if the final producer arrived before its argument binding.
template <typename Route>
inline uint16_t notify_join(std::atomic<uint32_t> *gates, uint16_t head, uint16_t width, Route route) {
    if (!width) return 0;
    bool last = false;
    const auto signal = contribute(gates[head], &last);
    route(head, signal);
    if (!last) return 1;
    for (uint16_t j = 1; j < width; ++j) route(head + j, contribute(gates[head + j]));
    return width;
}

static_assert(std::is_trivially_destructible_v<State> && alignof(State) == 64);
}  // namespace simpler::hbg::elastic
