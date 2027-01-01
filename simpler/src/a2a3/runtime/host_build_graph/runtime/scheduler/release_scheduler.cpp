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
#include "lane_reservation.h"
#if SIMPLER_DFX
#include "aicpu/pmu_collector_aicpu.h"
#endif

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
    using Bits = CoreTracker::BitStates;
    const auto image = reader();
    auto &tracker = ctx_->core_trackers_[owner];
    auto &reservation = space_.reservations[owner];
    WorkerState &worker = workers_[owner];
    Message *const messages = space_.messages;
    SchedulerContext::PublishHandle handles[CoreTracker::MAX_CORE_PER_THREAD];
    SchedulerContext::PublishHandle staged[CoreTracker::MAX_CORE_PER_THREAD];
    int staged_count = 0;
    uint32_t epoch = 0, selected = 0;
    bool acknowledged = false;
    LaneReservation lanes{};
    int32_t completions = 0;
#if SIMPLER_DFX
    const bool single_issue = is_pmu_enabled();
#else
    constexpr bool single_issue = false;
#endif

    auto publish = [&](int size) {
        if (!size) return;
        wmb();
        const uint64_t stamp = handles[0].dispatch_timestamp_slot ? get_sys_cnt_aicpu() : 0;
        for (int i = 0; i < size; ++i) ctx_->publish_subtask_to_core(handles[i], stamp, owner);
    };

    auto coordinate = [&](uint32_t request) {
        const Ticket id = command_;
        const Route &route = view_.placed(id, owner);
        const auto &group = view_.groups[id.index];
        auto &work = task({id.shell, view_.member(group, 0)});
        if (selected != request) {
            if (!lanes.select(tracker, work.active_mask, route.count)) return false;
            selected = request;
            acknowledged = false;
        }
        if (!acknowledged && lanes.ready(tracker)) {
            // No COND read or MMIO dispatch is permitted on a staged lane
            // until every owner has committed its payload. The private held
            // mask keeps unrelated normal slots schedulable throughout.
            uint32_t offset = route.first_block;
            staged_count = 0;
            while (lanes.targets.has_value()) {
                const int32_t core = lanes.targets.pop_first();
                staged_count += ctx_->prepare_block_for_dispatch(owner, core, work, work.active_mask.to_shape(),
                                                                  false, offset++, staged + staged_count);
            }
            if (staged_count) wmb();
            __atomic_store_n(&reservation.ready, request, __ATOMIC_RELEASE);
            acknowledged = true;
            if (last_reservation(arrived_, owners())) {
                go_.store(request, std::memory_order_release);
            }
        }
        if (!acknowledged || go_.load(std::memory_order_acquire) != request) return true;
        const uint64_t stamp = staged_count && staged[0].dispatch_timestamp_slot ? get_sys_cnt_aicpu() : 0;
        for (int j = 0; j < staged_count; ++j) ctx_->publish_subtask_to_core(staged[j], stamp, owner);
        acknowledged = false;
        worker.synchronous += route.count;
        lanes.held = {};
        epoch = request;
        __atomic_store_n(&reservation.sent, epoch, __ATOMIC_RELEASE);
        return true;
    };

    auto dispatch = [&](Resource resource, bool pending) {
        const unsigned lane = static_cast<unsigned>(resource) - 1;
        auto &direct = worker.local[lane];
        auto &inbox = worker.remote[lane];
        if (inbox.empty()) inbox.take(inbox_[owner][lane], messages);
        if (direct.empty() && inbox.empty()) return false;
        const bool mix = resource == Resource::Mixed;
        const auto shape = mix ? ResourceShape::MIX :
                           resource == Resource::Cube ? ResourceShape::AIC : ResourceShape::AIV;
        Bits free{};
        if (!mix) {
            free = lanes.available(tracker, shape, pending);
        }
        int n = 0;
        while ((mix || free.has_value()) && (!direct.empty() || !inbox.empty())) {
            // Completion already covered the local gate's entire fan-in.
            // Give L0 precedence within the same hardware service class.
            auto &ready = !direct.empty() ? direct : inbox;
            auto &message = messages[ready.first];
            const Ticket id = message.ticket;
            const auto &group = view_.groups[id.index];
            const auto &route = view_.placed(id, owner);
            if (mix) {
                const auto &first = task({id.shell, view_.member(group, __builtin_ctzll(message.mask))});
                free = lanes.available_mix(tracker, first.active_mask);
            }
            while (free.has_value() && message.mask) {
                const uint32_t ord = __builtin_ctzll(message.mask);
                auto &work = task({id.shell, view_.member(group, ord)});
                const int32_t core = free.pop_first();
                n += ctx_->prepare_block_for_dispatch(owner, core, work, shape, pending,
                                                       route.first_block + message.offset, handles + n);
                if (++message.offset == route.count) {
                    message.offset = 0;
                    message.mask &= message.mask - 1;
                }
            }
            if (message.mask) break;
            ready.pop(messages);
            ++worker.admitted;
        }
        publish(n);
        return n != 0;
    };

    while (!ctx_->is_completed()) {
        bool progress = false;
        if (tracker.has_any_running_cores()) {
            int32_t local = 0;
            ctx_->check_running_cores_for_completion(owner, runtime.get_workers(), local, completions, progress,
                                                      acknowledged ? lanes.held : Bits{});
            if (ctx_->is_completed()) break;
            if (worker.dirty) flush(owner);
        }
        const uint32_t request = request_.load(std::memory_order_acquire);
        if (request != epoch && !coordinate(request)) {
            ctx_->fail_scheduler(&runtime, owner, SIMPLER_ERROR_REQUIRE_SYNC_START_INVALID);
            return -1;
        }
        // Independent shape heads. In particular an unavailable Cube can
        // never prevent the Vector pass, even when that Cube arrived first.
        progress |= dispatch(Resource::Mixed, false);
        progress |= dispatch(Resource::Cube, false);
        progress |= dispatch(Resource::Vector, false);
        if (!single_issue) {
            progress |= dispatch(Resource::Cube, true);
            progress |= dispatch(Resource::Vector, true);
        }
        if (progress) continue;
        // A small, independent graph is useful work for an otherwise idle S.
        // A polling owner never leaves active cores unattended for a long copy.
        if (request == epoch && width_ > owners() && !tracker.has_any_running_cores() &&
            !grants_.load(std::memory_order_acquire) && prepare(runtime, image, owner)) continue;
        SPIN_WAIT_HINT();
    }
    return completions;
}

}  // namespace simpler::hbg::prg
