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

#include "scheduler_types.h"

namespace simpler::hbg::prg {

// P resets this counter before its release of the next request and
// only after observing all old sent flags. Exactly one arrival per owner.
inline bool last_reservation(std::atomic<uint32_t> &arrivals, uint32_t owners) {
    return arrivals.fetch_add(1, std::memory_order_acq_rel) + 1 == owners;
}

// Reservation is owner-private. Reserve exactly the lane identities in a
// cohort's quota, preferring running-slot availability. Do not wait for
// unrelated lanes, nor count a pending slot as available to a sync launch.
struct LaneReservation {
    using Bits = CoreTracker::BitStates;
    Bits held{};
    Bits targets{};

    bool select(const CoreTracker &tracker, LaneMask lanes, uint32_t need) {
        const auto shape = lanes.to_shape();
        if (shape == ResourceShape::DUMMY) return false;
        const auto clusters = tracker.get_cluster_offset_states();
        const bool mix = shape == ResourceShape::MIX;
        const Bits all = shape == ResourceShape::AIV ? (clusters << 1) | (clusters << 2) : clusters;
        const Bits free = mix ? tracker.get_mix_running_cluster_offset_states(lanes) :
                                tracker.get_idle_core_offset_states(shape);
        held = {};
        targets = {};
        for (Bits set : {free, all & ~free}) {
            while (need && set.has_value()) {
                const int32_t offset = set.pop_first();
                targets |= Bits::bit(offset);
                held |= mix ? tracker.mix_used_cores(offset, lanes) : Bits::bit(offset);
                --need;
            }
        }
        return need == 0;
    }

    bool ready(const CoreTracker &tracker) const {
        return !(tracker.get_all_running_cores() & held).has_value();
    }
    Bits available(const CoreTracker &tracker, ResourceShape shape, bool pending) const {
        return (pending ? tracker.get_pending_core_offset_states(shape) :
                          tracker.get_idle_core_offset_states(shape)) & ~held;
    }
    Bits available_mix(const CoreTracker &tracker, LaneMask lanes) const {
        Bits free = tracker.get_mix_running_cluster_offset_states(lanes);
        if (held.has_value()) {
            Bits scan = free;
            while (scan.has_value()) {
                const int32_t k = scan.pop_first();
                if ((held & tracker.mix_used_cores(k, lanes)).has_value()) free.clear_bit(k);
            }
        }
        return free;
    }
};

}  // namespace simpler::hbg::prg
