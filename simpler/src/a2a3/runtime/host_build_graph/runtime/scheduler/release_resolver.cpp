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


void Executor::expose(uint32_t id) {
    const uint32_t shell = view_.groups[id].shell;
    if (space_.gates[id].issue(shell < state_.visible)) {
        space_.ready[state_.queued++] = id;
    } else {
        space_.eager[id] = space_.pending[shell];
        space_.pending[shell] = id;
    }
}

void Executor::observe(uint64_t now) {
    Resolver &p = state_;
    const uint32_t length = view_.header->shells.length;
    if (p.visible == length) return;
    const uint64_t elapsed = now - p.previous;
    p.previous = now;
    if (p.hardware) {
        p.busy_ticks += elapsed;
    } else if (space_.pending[p.visible] != UINT32_MAX && p.queued == p.consumed) {
        p.blocked_ticks += elapsed;
    }
    uint64_t work = 0;
    uint32_t batch = 0;
    while (p.visible < length) {
        const auto &materialized = space_.images[p.visible];
        if (!__atomic_load_n(&materialized.visible, __ATOMIC_ACQUIRE)) break;
        const uint32_t next = p.visible++;
        if (view_.shells[next].graph) {
            ++batch;
            work += materialized.ticks;
        }
        uint32_t group = space_.pending[next];
        while (group != UINT32_MAX) {
            const uint32_t successor = space_.eager[group];
            expose(group);
            group = successor;
        }
        p.last_progress = now;
    }
    if (batch) {
        const uint32_t limit = limit_.load(std::memory_order_relaxed);
        const bool demand = claim_.load(std::memory_order_relaxed) < limit;
        const bool covered = p.visible >= limit;
        p.adaptive.observe(work / batch, p.busy_ticks / batch, candidates_, demand, covered);
        grants_.store(p.adaptive.enabled, std::memory_order_release);
        p.busy_ticks = 0;
    } else if (!p.adaptive.started && p.visible < length && space_.pending[p.visible] != UINT32_MAX &&
               !p.hardware && p.queued == p.consumed) {
        p.adaptive.start(candidates_, true);
        grants_.store(p.adaptive.enabled, std::memory_order_release);
    }
    if (p.visible == length) grants_.store(0, std::memory_order_release);
}

bool Executor::finish(uint32_t id) {
    if (id >= view_.header->nodes.length || space_.done[id]) return false;
    const Node &node = view_.nodes[id];
    if (space_.gates[node.group].state != Gate::State::Issued) return false;
    space_.done[id] = 1;
    ++state_.completed;
    const Shell &shell = view_.shells[node.shell];
    if (id == shell.terminal()) {
        if (shell.graph) {
            auto *body = graph_execution_from_outer_slot(outer(node.shell));
            body->remaining_tasks.store(0, std::memory_order_relaxed);
            body->retired_tasks.store(body->task_count, std::memory_order_relaxed);
            graph_execution_mark_completed(*body);
        }
        ctx_->sched_->sm_header->tasks.store_completed(node.shell);
        const uint32_t length = view_.header->shells.length;
        while (state_.retired < length && space_.done[view_.shells[state_.retired].terminal()]) ++state_.retired;
        limit_.store(std::min(length, state_.retired + window_), std::memory_order_release);
    }
    for (uint32_t i = 0; i < node.count; ++i) {
        const uint32_t group = view_.edges[node.fanout + i];
        Gate &gate = space_.gates[group];
        if (!gate.remaining) return false;
        if (gate.arrive()) expose(group);
    }
    return true;
}

bool Executor::finish_hardware(ChipTaskSlotState &slot) {
    const TaskId task_id = slot.to_descriptor().task_id;
    const uint32_t parent = task_id.is_global() ? task_id.local_id() : task_id.parent_id();
    if (parent >= view_.header->shells.length || !state_.hardware) return false;
    const Shell &shell = view_.shells[parent];
    const uint32_t id = shell.first + (task_id.is_global() ? 0 : task_id.local_id());
    if (id > shell.terminal() || &task(id) != &slot) return false;
    --state_.hardware;
    return finish(id);
}

bool Executor::release(uint32_t id) {
    const Group &group = view_.groups[id];
    if (group.resource == Resource::Control) return finish(view_.member(group, 0));
    uint64_t mask = low_bits(group.count);
    if (group.predicated) {
        rmb();
        for (uint32_t j = 0; j < group.count; ++j) {
            const uint32_t node = view_.member(group, j);
            ++state_.predicates;
            if (!task(node).to_payload().predicate.pass()) {
                mask &= ~(uint64_t{1} << j);
                ++state_.skipped;
                if (view_.header->level == Level::Ownership) {
                    // Preserve the native resolver's local dummy queue at O1.
                    // Singleton groups no longer need their visibility link.
                    if (group.count != 1) return false;
                    space_.eager[id] = UINT32_MAX;
                    if (state_.software_tail == UINT32_MAX) state_.software_head = id;
                    else space_.eager[state_.software_tail] = id;
                    state_.software_tail = id;
                } else if (!finish(node)) {
                    return false;
                }
            }
        }
        if (!mask) return true;
    }
    const uint32_t issued = __builtin_popcountll(mask);
    const uint32_t shell = group.shell;
    if (shell && view_.shells[shell].graph && view_.shells[shell - 1].graph &&
        !space_.done[view_.shells[shell - 1].terminal()]) state_.overlapping += issued;
    state_.hardware += issued;
    if (group.sync) {
        if (!state_.cohort.begin()) return false;
        claim_.fetch_or(PAUSED, std::memory_order_acq_rel);
        command_ = id;
        for (uint32_t s = 0; s < owners(); ++s) {
            space_.reservations[s].frozen = __atomic_load_n(&space_.tails[s].size, __ATOMIC_RELAXED);
        }
        request_.store(state_.cohort.epoch, std::memory_order_release);
        return true;
    }
    const size_t capacity = view_.header->groups.length;
    for (uint32_t owner = 0; owner < owners(); ++owner) {
        const uint64_t selected = view_.route(id, owner).mask & mask;
        if (!selected) continue;
        auto &tail = space_.tails[owner].size;
        const uint32_t cursor = __atomic_load_n(&tail, __ATOMIC_RELAXED);
        if (cursor >= capacity) return false;
        space_.messages[owner * capacity + cursor] = {selected, id};
        __atomic_store_n(&tail, cursor + 1, __ATOMIC_RELEASE);
    }
    return true;
}

bool Executor::advance() {
    Cohort &cohort = state_.cohort;
    if (cohort.phase == Phase::Open) return false;
    const bool draining = cohort.phase == Phase::Drain;
    for (uint32_t i = 0; i < owners(); ++i) {
        const Reservation &r = space_.reservations[i];
        const uint32_t ack = __atomic_load_n(draining ? &r.ready : &r.sent, __ATOMIC_ACQUIRE);
        if (ack != cohort.epoch) return false;
    }
    if (!cohort.advance(cohort.epoch)) return false;
    if (draining) go_.store(cohort.epoch, std::memory_order_release);
    else claim_.fetch_and(~PAUSED, std::memory_order_release);
    return true;
}

bool Executor::harvest(Runtime &runtime, uint32_t thread) {
    for (uint32_t owner = 0; owner < owners(); ++owner) {
        while (auto *slot = ctx_->sp_queues_[owner].pop()) {
            if (!finish_hardware(*slot)) return false;
        }
    }
    auto &wait = ctx_->sched_->async_wait_list;
    auto *mailbox = ctx_->rt_->aicore_mailbox;
    if (!mailbox || (!wait.count && !mailbox->has_pending())) return true;
    const AsyncWaitList::Terminal terminal{this, [](void *owner, ChipTaskSlotState &slot) {
        rmb();
        return static_cast<Executor *>(owner)->finish_hardware(slot);
    }};
    const auto result = wait.poll_and_complete<false>(
        mailbox, ctx_->sched_
#if SIMPLER_SCHED_PROFILING
        , thread
#endif
        , &terminal
    );
    if (result.error_code != SIMPLER_ERROR_NONE) {
        ctx_->fail_scheduler(&runtime, thread, result.error_code);
        return false;
    }
    state_.deferred += result.resolved;
    return true;
}

int32_t Executor::resolve(Runtime &runtime, uint32_t thread) {
    auto &p = state_;
    const Program &image = *view_.header;
    uint64_t timeout = SCHEDULER_TIMEOUT_CYCLES;
    const int32_t override_ms = get_scheduler_timeout_ms();
    if (override_ms > 0) timeout = uint64_t(override_ms) * PLATFORM_PROF_SYS_CNT_FREQ / 1000;
    p.last_progress = p.previous = get_sys_cnt_aicpu();
    while (!ctx_->is_completed()) {
        const uint64_t now = get_sys_cnt_aicpu();
        const uint32_t finished = p.completed;
        observe(now);
        if (!harvest(runtime, thread)) {
            ctx_->fail_scheduler(&runtime, thread, SIMPLER_ERROR_ASYNC_COMPLETION_INVALID);
            return -1;
        }
        if (advance() || finished != p.completed) p.last_progress = now;
        while (p.cohort.phase == Phase::Open && p.consumed != p.queued) {
            const uint32_t next = space_.ready[p.consumed++];
            if (!release(next)) {
                LOG_ERROR("PRG: invalid terminal or queue overflow at group %u", next);
                ctx_->fail_scheduler(&runtime, thread, SIMPLER_ERROR_INVALID_ARGS);
                return -1;
            }
            p.last_progress = now;
        }
        while (p.software_head != UINT32_MAX) {
            const uint32_t id = p.software_head;
            p.software_head = space_.eager[id];
            if (p.software_head == UINT32_MAX) p.software_tail = UINT32_MAX;
            if (!finish(view_.member(view_.groups[id], 0))) {
                ctx_->fail_scheduler(&runtime, thread, SIMPLER_ERROR_INVALID_ARGS);
                return -1;
            }
        }
        if (p.completed == image.nodes.length && p.cohort.phase == Phase::Open) {
            if (p.hardware || p.retired != image.shells.length || p.consumed != image.groups.length) {
                ctx_->fail_scheduler(&runtime, thread, SIMPLER_ERROR_INVALID_ARGS);
                return -1;
            }
            // Every prepared graph was acquired via its visible flag before
            // its nodes could retire. Its writer cannot add another graph.
            if (const auto base = get_platform_phase_base()) {
                auto &entry = device_phase_buffer_header(reinterpret_cast<void *>(base))->scheduler;
                uint32_t background = 0;
                for (uint32_t t = owners(); t + 1 < budget_; ++t) background += stats_[t].count;
                entry.background_graphs = SchedulerActivity::bound(background);
                entry.skipped = SchedulerActivity::bound(p.skipped);
                entry.transitions = SchedulerActivity::bound(p.adaptive.changes);
            }
            ctx_->completed_tasks_.store(p.retired, std::memory_order_relaxed);
            ctx_->completed_.store(true, std::memory_order_release);
            LOG_INFO("[PRG-done] retired=%u complete=%u issued_groups=%u sync=%u predicates=%u skipped=%u "
                     "deferred=%u before_join=%u changes=%u exposed_ticks=%llu prep=%llu slack=%llu",
                     p.retired, p.completed, p.consumed, p.cohort.epoch, p.predicates, p.skipped, p.deferred,
                     p.overlapping, p.adaptive.changes, static_cast<unsigned long long>(p.blocked_ticks),
                     static_cast<unsigned long long>(p.adaptive.service), static_cast<unsigned long long>(p.adaptive.slack));
            return static_cast<int32_t>(p.retired);
        }
        if (now - p.last_progress > timeout) {
            LOG_ERROR("PRG: stalled visible=%u retired=%u issued=%u finished=%u active=%u cohort=%u",
                      p.visible, p.retired, p.consumed, p.completed, p.hardware, static_cast<unsigned>(p.cohort.phase));
            ctx_->fail_scheduler(&runtime, thread, SIMPLER_ERROR_SCHEDULER_TIMEOUT);
            return -1;
        }
        if (ctx_->sched_->sm_header->sched_error_code.load(std::memory_order_acquire) != SIMPLER_ERROR_NONE) {
            ctx_->fail_scheduler(&runtime, thread, SIMPLER_ERROR_INVALID_ARGS);
            return -1;
        }
    }
    return -1;
}

}  // namespace simpler::hbg::prg
