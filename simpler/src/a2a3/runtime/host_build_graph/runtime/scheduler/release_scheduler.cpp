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

#include "scheduler_context.h"

#include <algorithm>
#include <cstdint>
#include <new>

#include "aicpu/aicpu_device_config.h"
#include "aicpu/device_time.h"
#include "common/memory_barrier.h"
#include "common/unified_log.h"
#include "host_build_graph/device/graph_image_source.h"
#include "host_build_graph/graph_execution.h"
#include "host_build_graph/runtime_core.h"
#include "host_build_graph/runtime_status.h"
#include "runtime.h"
#include "spin_hint.h"

namespace simpler::hbg::prg {


int32_t Executor::schedule(Runtime &runtime, uint32_t owner) {
    const auto image = graph_image_view_for_reader(runtime);
    const Program &p = *view_.header;
    auto &tracker = ctx_->core_trackers_[owner];
    const auto *queue = space_.messages + size_t(p.groups.length) * owner;
    auto &reservation = space_.reservations[owner];
    SchedulerContext::PublishHandle handles[CoreTracker::MAX_CORE_PER_THREAD];
    uint32_t head = 0;
    uint32_t epoch = 0;
    uint32_t offset = 0;
    uint64_t pending = 0;
    int32_t completions = 0;

    auto stage = [&](ChipTaskSlotState &slot, uint32_t start, uint32_t blocks, bool queued,
                     int &size) -> uint32_t {
        const ResourceShape shape = slot.active_mask.to_shape();
        if (queued && shape == ResourceShape::MIX) return 0;
        auto available = shape == ResourceShape::MIX ? tracker.get_mix_running_cluster_offset_states(slot.active_mask) :
                         queued ? tracker.get_pending_core_offset_states(shape) :
                                  tracker.get_idle_core_offset_states(shape);
        uint32_t placed = 0;
        while (available.has_value() && placed < blocks) {
            const int32_t core = available.pop_first();
            size += ctx_->prepare_block_for_dispatch(owner, core, slot, shape, queued, start + placed, handles + size);
            ++placed;
        }
        return placed;
    };
    auto publish = [&](int size) {
        wmb();
        const uint64_t stamp = handles[0].dispatch_timestamp_slot ? get_sys_cnt_aicpu() : 0;
        for (int i = 0; i < size; ++i) ctx_->publish_subtask_to_core(handles[i], stamp, owner);
    };
    while (!ctx_->is_completed()) {
        bool progress = false;
        if (tracker.has_any_running_cores()) {
            int32_t local = 0;
            ctx_->check_running_cores_for_completion(owner, runtime.get_workers(), local, completions, progress);
            if (ctx_->is_completed()) break;
        }
        const uint32_t request = request_.load(std::memory_order_acquire);
        const uint32_t tail = request == epoch ? __atomic_load_n(&space_.tails[owner].size, __ATOMIC_ACQUIRE) :
                                                 reservation.frozen;
        if (head < tail) {
            const Message &message = queue[head];
            const Group &group = view_.groups[message.group];
            const Route &route = view_.route(message.group, owner);
            if (!pending) pending = message.mask;
            int size = 0;
            const uint32_t member = __builtin_ctzll(pending);
            // A capacity-bounded family never mixes block shapes. Consume a
            // whole local ready word against one snapshot of disjoint lanes.
            // Poll FIN before switching tiers. Each selected core appears once,
            // so delayed publication cannot overwrite its previous doorbell.
            if (group.count > 1) {
                auto &first = task(view_.member(group, member));
                const auto shape = first.active_mask.to_shape();
                auto available = shape == ResourceShape::MIX ?
                                     tracker.get_mix_running_cluster_offset_states(first.active_mask) :
                                     tracker.get_idle_core_offset_states(shape);
                const bool queued = shape != ResourceShape::MIX && !available.has_value();
                if (queued) available = tracker.get_pending_core_offset_states(shape);
                while (pending && available.has_value()) {
                    auto &slot = task(view_.member(group, __builtin_ctzll(pending)));
                    const int32_t core = available.pop_first();
                    size += ctx_->prepare_block_for_dispatch(owner, core, slot, shape, queued, 0, handles + size);
                    pending &= pending - 1;
                }
                if (size) publish(size);
                if (!pending) ++head;
                continue;
            }
            auto &slot = task(view_.member(group, member));
            offset += stage(slot, route.first_block + offset, route.count - offset, false, size);
            if (!size && offset < route.count) {
                offset += stage(slot, route.first_block + offset, route.count - offset, true, size);
            }
            if (size) publish(size);
            if (offset == route.count) {
                offset = 0;
                pending &= pending - 1;
                if (!pending) ++head;
            }
            continue;
        }
        if (request != epoch) {
            if (tracker.has_any_running_cores()) continue;
            const uint32_t id = command_;
            const Route &route = view_.route(id, owner);
            auto &slot = task(view_.member(view_.groups[id], 0));
            int size = 0;
            if (head != tail || pending || stage(slot, route.first_block, route.count, false, size) != route.count) {
                ctx_->fail_scheduler(&runtime, owner, SIMPLER_ERROR_REQUIRE_SYNC_START_INVALID);
                return -1;
            }
            wmb();
            __atomic_store_n(&reservation.ready, request, __ATOMIC_RELEASE);
            while (go_.load(std::memory_order_acquire) != request) {
                if (ctx_->is_completed()) return -1;
                SPIN_WAIT_HINT();
            }
            if (size) publish(size);
            epoch = request;
            __atomic_store_n(&reservation.sent, epoch, __ATOMIC_RELEASE);
            continue;
        }
        if (!owner && !tracker.has_any_running_cores() && !grants_.load(std::memory_order_acquire) &&
            prepare(runtime, image, owner)) continue;
        if (!progress) SPIN_WAIT_HINT();
    }
    return completions;
}

}  // namespace simpler::hbg::prg
