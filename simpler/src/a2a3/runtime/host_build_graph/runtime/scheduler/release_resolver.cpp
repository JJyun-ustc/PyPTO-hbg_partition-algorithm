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

// Fold FIN credits within the exclusive owner. A multi-owner block wave
// performs one acq_rel publication per involved owner, irrespective of its
// number of blocks or lanes. Deferred registrations precede this reduction.
bool Executor::credit(uint32_t thread, ChipTaskSlotState &slot_state) {
    const uint32_t total = slot_state.total_required_subtasks;
    if (total == 1) {
        slot_state.completed_subtasks.store(1, std::memory_order_release);
        return true;
    }
    const auto raw = slot_state.to_descriptor().task_id;
    const uint32_t sid = raw.is_global() ? raw.local_id() : raw.parent_id();
    const uint32_t local = raw.is_global() ? 0 : raw.local_id();
    const auto &n = view_.nodes[view_.node_start(sid) + local];
    const auto &r = view_.placed({sid, n.group}, thread);
    const uint32_t share = r.count * slot_state.active_mask.count();
    const uint32_t offset = view_.shells[sid].first + local;
    uint16_t &done = space_.retired_lanes[size_t(thread) * view_.header->logical_nodes + offset];
    if (++done != share) return false;
    const uint32_t before = slot_state.completed_subtasks.fetch_add(static_cast<int16_t>(share),
                                                                  std::memory_order_acq_rel);
    return before + share == total;
}

// FIN reduces all participating blocks/lanes before entering here. A ready
// word goes straight to the local scheduler or to the remote shape inbox.
// No ordinary completion is copied into a P-thread queue.
bool Executor::complete(uint32_t thread, ChipTaskSlotState &slot_state) {
    const TaskId id = slot_state.to_descriptor().task_id;
    const uint32_t s = id.is_global() ? id.local_id() : id.parent_id();
    if (s >= view_.header->shells.length) return false;
    const auto &shell = view_.shells[s];
    const uint32_t offset = id.is_global() ? 0 : id.local_id();
    if (offset >= shell.size - shell.graph) return false;
    const Ticket node{s, view_.node_start(s) + offset};
    if (&task(node) != &slot_state || !finish(thread, node)) return false;
    return workers_[thread].software.empty() || software(thread);
}

bool Executor::finish(uint32_t thread, Ticket node) {
    auto &work = workers_[thread];
    ++work.complete;
    const uint32_t sid = node.shell;
    const auto &s = view_.shells[sid];
    const bool terminal = node.index + 1 == view_.node_start(sid) + s.size;
    // Distinguish entry into the join from publication of its outgoing
    // messages. A wake emitted by this join cannot count as early.
    if (terminal) __atomic_store_n(&space_.done[sid], uint8_t{1}, __ATOMIC_RELEASE);
    if (!view_.successors(node, [&](Ticket g) { return wake(thread, g); })) return false;
    if (terminal) {
        // The join was proved reachable from every member at compile time.
        // Publish only after the terminal's outgoing messages are complete.
        __atomic_store_n(&space_.done[sid], uint8_t{2}, __ATOMIC_RELEASE);
    }
    return true;
}

bool Executor::wake(uint32_t thread, Ticket id) {
    const auto &g = view_.groups[id.index];
    auto &work = workers_[thread];
    if (g.direct) {
        ++work.direct_debts;
    } else {
        const uint32_t previous = arrive(space_.gates[view_.group_id(id)]);
        if (previous != 1) return previous != 0;
    }
    ++work.issued;
    // Forward a ready, unconditional control point before enqueuing
    // later siblings. One inline hop only. A longer chain is iterative.
    if (g.direct && g.resource == Resource::Control && !g.join && !g.predicated && !work.forwarding) {
        work.forwarding = true;
        const bool ok = finish(thread, {id.shell, view_.member(g, 0)});
        work.forwarding = false;
        return ok;
    }
    if (g.resource == Resource::Control || g.predicated) {
        const uint32_t cell = slot(owners(), id);
        space_.messages[cell].ticket = id;
        if (g.predicated && view_.header->level == Level::Ownership && thread != coordinator()) {
            guarded_.push(space_.messages, cell);
        } else {
            work.software.push(space_.messages, cell);
        }
    } else {
        issue(thread, id, low_bits(g.count));
    }
    return true;
}

// One forwarding step is allowed. Further fences, joins and skipped tiles
// use a work list whose stack requirement is independent of chain length.
bool Executor::software(uint32_t thread) {
    WorkerState &work = workers_[thread];
    auto &queue = work.software;
    while (!queue.empty()) {
        const Ticket id = space_.messages[queue.pop(space_.messages)].ticket;
        const Group &group = view_.groups[id.index];
        if (group.resource == Resource::Control) {
            if (!finish(thread, {id.shell, view_.member(group, 0)})) return false;
            continue;
        }
        rmb();
        uint64_t mask = low_bits(group.count);
        work.predicates += group.count;
        for (uint32_t i = 0; i < group.count; ++i) {
            const Ticket item{id.shell, view_.member(group, i)};
            if (!task(item).to_payload().predicate.pass()) {
                mask &= ~(uint64_t{1} << i);
                ++work.skipped;
                if (!finish(thread, item)) return false;
            }
        }
        if (mask) issue(thread, id, mask);
    }
    return true;
}

void Executor::issue(uint32_t thread, Ticket id, uint64_t word) {
    const Group &g = view_.groups[id.index];
    auto &work = workers_[thread];
    if (id.shell && view_.shells[id.shell].graph && view_.shells[id.shell - 1].graph &&
        !__atomic_load_n(&space_.done[id.shell - 1], __ATOMIC_ACQUIRE)) work.overlapping += __builtin_popcountll(word);
    if (g.sync) {
        // P chooses one epoch for the indivisible multi-owner operation.
        const uint32_t cell = slot(owners(), id);
        space_.messages[cell].ticket = id;
        sync_.push(space_.messages, cell);
        return;
    }
    const unsigned lane = static_cast<unsigned>(g.resource) - 1;
    auto deliver = [&](uint32_t k, uint64_t selected) {
        const uint32_t cell = slot(k, id);
        space_.messages[cell] = {id, EMPTY, 0, selected};
        if (k == thread) {
            work.local[lane].push(space_.messages, cell);
            ++work.direct;
        } else {
            // Preserve per-sender order while amortizing the remote CAS
            // over all lanes harvested in this scheduling turn.
            work.outgoing[k][lane].prepend(space_.messages, cell);
            work.dirty |= uint64_t{1} << (3 * k + lane);
            ++work.sent;
        }
    };
    const uint32_t owner = view_.unique(id);
    if (owner != EMPTY) {
        deliver(owner, word);
    } else {
        for (uint32_t k = 0; k < owners(); ++k) {
            const uint64_t selected = view_.placed(id, k).mask & word;
            if (selected) deliver(k, selected);
        }
    }
}

void Executor::flush(uint32_t thread) {
    static_assert(3 * PLATFORM_MAX_AICPU_THREADS <= 64);
    auto &sender = workers_[thread];
    for (uint64_t active = sender.dirty; active; active &= active - 1) {
        unsigned bit = __builtin_ctzll(active);
        sender.outgoing[bit / 3][bit % 3].publish(inbox_[bit / 3][bit % 3], space_.messages);
        ++sender.publications;
    }
    sender.dirty = 0;
}

bool Executor::advance() {
    auto &cohort = state_.cohort;
    if (cohort.phase == Phase::Open) {
        state_.sync.take(sync_, space_.messages);
        if (state_.sync.empty() || !cohort.begin()) return false;
        command_ = space_.messages[state_.sync.pop(space_.messages)].ticket;
        arrived_.store(0, std::memory_order_relaxed);
        request_.store(cohort.epoch, std::memory_order_release);
        return true;
    }
    const bool reserving = cohort.phase == Phase::Reserve;
    if (reserving && go_.load(std::memory_order_acquire) != cohort.epoch) return false;
    for (uint32_t k = 0; k < owners(); ++k) {
        const auto &ack = space_.reservations[k];
        const uint32_t epoch = __atomic_load_n(reserving ? &ack.ready : &ack.sent, __ATOMIC_ACQUIRE);
        if (epoch != cohort.epoch) return false;
    }
    if (!cohort.advance(cohort.epoch)) return false;
    return true;
}

bool Executor::harvest(Runtime &runtime, uint32_t thread) {
    auto &wait = ctx_->sched_->async_wait_list;
    auto *mailbox = ctx_->rt_->aicore_mailbox;
    if (!mailbox || (!wait.count && !mailbox->has_pending())) return true;
    const AsyncWaitList::Terminal terminal{this, [](void *owner, ChipTaskSlotState &slot) {
        rmb();
        auto &executor = *static_cast<Executor *>(owner);
        return executor.complete(executor.coordinator(), slot);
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

bool Executor::observe(uint64_t now) {
    auto &p = state_;
    const uint32_t length = view_.header->shells.length;
    const uint32_t thread = coordinator();
    const uint64_t elapsed = now - p.previous;
    p.previous = now;
    if (p.visible > p.retired) p.busy_ticks += elapsed;
    else if (p.visible < length) p.blocked_ticks += elapsed;

    // A materializer prepares one full immutable definition independently.
    // Acquire its release before removing the synthetic visibility debt on
    // local roots. A successor can then be released by any finishing owner.
    uint64_t work = 0;
    uint32_t batch = 0;
    while (p.visible < length) {
        const uint32_t sid = p.visible;
        const auto &m = space_.images[sid];
        if (!__atomic_load_n(&m.visible, __ATOMIC_ACQUIRE)) break;
        if (view_.shells[sid].graph) {
            ++batch;
            work += m.ticks;
        }
        ++p.visible;
        for (uint32_t g = space_.pending[sid]; g != EMPTY;) {
            const Ticket group{sid, g};
            g = space_.eager[view_.group_id(group)];
            if (!wake(thread, group)) return false;
        }
        p.last_progress = now;
    }
    if (view_.header->level == Level::Ownership) workers_[thread].software.take(guarded_, space_.messages);
    if (!workers_[thread].software.empty() && !software(thread)) return false;
    if (workers_[thread].dirty) flush(thread);

    const uint32_t retired = p.retired;
    while (p.retired < p.visible && __atomic_load_n(&space_.done[p.retired], __ATOMIC_ACQUIRE) == 2) {
        const uint32_t sid = p.retired++;
        if (view_.shells[sid].graph) {
            auto *body = graph_execution_from_outer_slot(outer(sid));
            body->remaining_tasks.store(0, std::memory_order_relaxed);
            body->retired_tasks.store(body->task_count, std::memory_order_relaxed);
            graph_execution_mark_completed(*body);
        }
        ctx_->sched_->sm_header->tasks.store_completed(sid);
    }
    if (retired != p.retired) {
        p.last_progress = now;
        limit_.store(std::min(length, p.retired + window_), std::memory_order_release);
    }

    if (batch && candidates_ && !covered_.load(std::memory_order_relaxed)) {
        const uint32_t limit = limit_.load(std::memory_order_relaxed);
        const bool demand = claim_.load(std::memory_order_relaxed) < limit;
        const bool covered = p.visible >= limit;
        // A wave of ready invocations can hide preparation. Discount time
        // spent producing that wave, especially P's own preparation time.
        const uint64_t service = work / batch;
        const uint64_t busy = p.busy_ticks / batch;
        const uint64_t slack = p.visible - p.retired >= width_ ? busy : busy - std::min(busy, service);
        p.adaptive.observe(service, slack, candidates_, demand, covered);
        p.busy_ticks = 0;
        // P reached the window and has no uncovered service to delegate.
        // This generation can finish on P and idle owners, without polling.
        const bool retire = p.visible == length || (covered && !p.adaptive.enabled && slack >= service);
        const uint32_t grant = retire ? 0 : p.adaptive.enabled;
        if (retire) covered_.store(true, std::memory_order_release);
        if (grants_.load(std::memory_order_relaxed) != grant) grants_.store(grant, std::memory_order_release);
    }
    return true;
}

bool Executor::reconcile() {
    const auto &p = state_;
    uint32_t background = 0, complete = 0, issued = 0, skipped = 0, predicates = 0, early = 0;
    // Every write counted below precedes some shell's completion token or
    // a materializer's visibility token. All of those have now been acquired.
    for (uint32_t t = 0; t < budget_; ++t) {
        const auto &w = workers_[t];
        if (t >= owners() && t != coordinator()) background += w.count;
        complete += w.complete;
        issued += w.issued;
        skipped += w.skipped;
        predicates += w.predicates;
        early += w.overlapping;
    }
    if (complete != view_.header->logical_nodes || issued != view_.header->logical_groups) return false;
    if (const auto base = get_platform_phase_base()) {
        auto &entry = device_phase_buffer_header(reinterpret_cast<void *>(base))->scheduler;
        entry.background_graphs = SchedulerActivity::bound(background);
        entry.skipped = SchedulerActivity::bound(skipped);
        entry.transitions = SchedulerActivity::bound(p.adaptive.changes);
    }
    LOG_INFO("[PRG-done] retired=%u complete=%u issued_groups=%u sync=%u predicates=%u skipped=%u "
             "deferred=%u before_join=%u changes=%u exposed_ticks=%llu prep=%llu slack=%llu",
             p.retired, complete, issued, p.cohort.epoch, predicates, skipped, p.deferred, early,
             p.adaptive.changes, static_cast<unsigned long long>(p.blocked_ticks),
             static_cast<unsigned long long>(p.adaptive.service), static_cast<unsigned long long>(p.adaptive.slack));
    return true;
}

int32_t Executor::resolve(Runtime &runtime, uint32_t thread) {
    const auto image = reader();
    auto &p = state_;
    uint64_t timeout = SCHEDULER_TIMEOUT_CYCLES;
    const int32_t override_ms = get_scheduler_timeout_ms();
    if (override_ms > 0) timeout = uint64_t(override_ms) * PLATFORM_PROF_SYS_CNT_FREQ / 1000;
    p.last_progress = p.previous = get_sys_cnt_aicpu();
    while (!ctx_->is_completed()) {
        const uint64_t now = get_sys_cnt_aicpu();
        if (!harvest(runtime, thread) || !observe(now)) {
            ctx_->fail_scheduler(&runtime, thread, SIMPLER_ERROR_ASYNC_COMPLETION_INVALID);
            return -1;
        }
        if (advance()) p.last_progress = now;
        if (p.retired == view_.header->shells.length && p.cohort.phase == Phase::Open) {
            if (!reconcile()) {
                ctx_->fail_scheduler(&runtime, thread, SIMPLER_ERROR_INVALID_ARGS);
                return -1;
            }
            ctx_->completed_tasks_.store(p.retired, std::memory_order_relaxed);
            ctx_->completed_.store(true, std::memory_order_release);
            return static_cast<int32_t>(p.retired);
        }
        if (now - p.last_progress > timeout) {
            LOG_ERROR("PRG: stalled visible=%u retired=%u cohort=%u", p.visible, p.retired,
                      static_cast<unsigned>(p.cohort.phase));
            ctx_->fail_scheduler(&runtime, thread, SIMPLER_ERROR_SCHEDULER_TIMEOUT);
            return -1;
        }
        if (ctx_->sched_->sm_header->sched_error_code.load(std::memory_order_acquire) != SIMPLER_ERROR_NONE) {
            ctx_->fail_scheduler(&runtime, thread, SIMPLER_ERROR_INVALID_ARGS);
            return -1;
        }
        // P can now spend its slack on upcoming definitions. A pending
        // reservation has precedence. Never wait for an optional materializer.
        if (p.cohort.phase == Phase::Open && prepare(runtime, image, thread)) continue;
        SPIN_WAIT_HINT();
    }
    return -1;
}

}  // namespace simpler::hbg::prg
