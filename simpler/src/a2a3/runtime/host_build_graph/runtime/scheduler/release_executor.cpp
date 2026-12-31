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


bool Executor::attach(SchedulerContext &ctx, Runtime &runtime) {
    ctx_ = &ctx;
    view_ = {};
    space_ = {};
    if (!runtime.dev.release_bytes) return runtime.dev.release_address == 0;

    const auto *program = reinterpret_cast<const Program *>(runtime.dev.release_address);
    if (runtime.dev.release_address % alignof(Channel) || !view_.attach(program, runtime.dev.release_bytes) ||
        program->bytes != runtime.dev.release_bytes || program->workspace != runtime.dev.release_workspace ||
        program->bytes % alignof(Channel) ||
        program->shells.length != static_cast<uint32_t>(runtime.dev.host_total_tasks)) return false;
    const Topology actual{static_cast<uint32_t>(ctx.aic_count_), static_cast<uint32_t>(ctx.aiv_count_),
                          static_cast<uint32_t>(ctx.aicpu_thread_num_)};
    const Topology expected = program->topology;
    if (!actual.complete(PLATFORM_AIV_CORES_PER_BLOCKDIM) || actual.cubes != expected.cubes ||
        actual.vectors != expected.vectors || actual.threads != expected.threads ||
        actual.owners(CoreTracker::MAX_CORE_PER_THREAD) != program->owners) return false;
    budget_ = actual.threads;
    candidates_ = program->level == Level::Adaptive ? budget_ - 1 - owners() : 0;
    window_ = budget_;
    char *storage = reinterpret_cast<char *>(runtime.dev.release_address) + program->bytes;
    return space_.layout(*program, storage, program->workspace) && space_.size == program->workspace;
}

void Executor::boot() {
    state_ = {};
    const Program &p = *view_.header;
    const uint64_t capacity = uint64_t(p.nodes.length) + 1;
    for (uint32_t owner = 0; owner < owners(); ++owner) {
        new (&space_.tails[owner]) Channel{};
        new (&space_.reservations[owner]) Reservation{};
        auto **ring = reinterpret_cast<ChipTaskSlotState **>(space_.completions + owner * capacity);
        ctx_->sp_queues_[owner].attach(ring, capacity);
    }
    claim_.store(0, std::memory_order_relaxed);
    limit_.store(std::min(window_, p.shells.length), std::memory_order_relaxed);
    grants_.store(0, std::memory_order_relaxed);
    request_.store(0, std::memory_order_relaxed);
    go_.store(0, std::memory_order_relaxed);
    LOG_INFO("[PRG-boot] level=%u cubes=%u vectors=%u threads=%u owners=%u candidates=%u graphs=%u",
             static_cast<unsigned>(p.level), p.topology.cubes, p.topology.vectors, budget_, owners(), candidates_, p.graphs);
}

void Executor::initialize(uint32_t thread) {
    stats_[thread] = {};
    const uint32_t length = view_.header->shells.length;
    const uint32_t begin = uint64_t(length) * thread / budget_;
    const uint32_t end = uint64_t(length) * (thread + 1) / budget_;
    for (uint32_t i = begin; i < end; ++i) {
        const Shell &shell = view_.shells[i];
        new (&space_.images[i]) Materialized{0, !shell.graph};
        uint32_t list = UINT32_MAX;
        for (uint32_t g = shell.first_group + shell.groups; g-- > shell.first_group;) {
            const uint32_t remaining = view_.groups[g].predecessors;
            new (&space_.gates[g]) Gate{remaining, remaining ? Gate::State::Waiting : Gate::State::Pending};
            if (!remaining) {
                space_.eager[g] = list;
                list = g;
            }
        }
        space_.pending[i] = list;
        for (uint32_t n = shell.first; n <= shell.terminal(); ++n) space_.done[n] = 0;
    }
}

ChipTaskSlotState &Executor::outer(uint32_t shell) {
    return ctx_->sched_->sm_header->tasks.get_slot_state_by_task_id(static_cast<int32_t>(shell));
}

ChipTaskSlotState &Executor::task(uint32_t node) {
    const uint32_t index = view_.nodes[node].shell;
    const Shell &shell = view_.shells[index];
    auto &slot = outer(index);
    if (!shell.graph || shell.terminal() == node) return slot;
    return graph_execution_from_outer_slot(slot)->task_at(node - shell.first).slot;
}

bool Executor::prepare(Runtime &runtime, const GraphImageView &image, uint32_t thread) {
    const uint32_t limit = limit_.load(std::memory_order_acquire);
    uint32_t cursor = claim_.load(std::memory_order_relaxed);
    while (cursor < limit) {
        if (!claim_.compare_exchange_weak(cursor, cursor + 1, std::memory_order_relaxed)) continue;
        if (!view_.shells[cursor].graph) {
            ++cursor;
            continue;
        }
        const uint64_t start = get_sys_cnt_aicpu();
        auto &slot = outer(cursor);
        auto *body = graph_execution_localize(slot, image, true);
        if (!body || uint32_t(body->task_count) + 1 != view_.shells[cursor].size ||
            graph_execution_materialize_slice(slot, *body, image, body->task_count) != GraphMaterializeResult::MATERIALIZED) {
            LOG_ERROR("PRG: failed to materialize invocation %u", cursor);
            ctx_->fail_scheduler(&runtime, thread, SIMPLER_ERROR_INVALID_ARGS);
            return false;
        }
        auto &published = space_.images[cursor];
        const uint64_t elapsed = get_sys_cnt_aicpu() - start;
        stats_[thread].ticks += elapsed;
        ++stats_[thread].count;
        published.ticks = elapsed;
        __atomic_store_n(&published.visible, 1u, __ATOMIC_RELEASE);
        return true;
    }
    return false;
}

int32_t Executor::materialize(Runtime &runtime, uint32_t thread) {
    // Non-adaptive surplus participants already initialized their disjoint
    // metadata slice. They own no cores. Retire through the usual terminal
    // latch, leaving cleanup to the last participant.
    if (!candidates_) return 0;
    const auto image = graph_image_view_for_reader(runtime);
    const uint32_t rank = thread - owners();
    uint64_t polls = 0;
    while (!ctx_->is_completed()) {
        if (rank < grants_.load(std::memory_order_acquire) && prepare(runtime, image, thread)) continue;
        ++polls;
#if defined(__aarch64__)
        // A hint only. No event source is needed for error or shutdown.
        __asm__ volatile("yield" ::: "memory");
#else
        SPIN_WAIT_HINT();
#endif
    }
    stats_[thread].polls = polls;
    return stats_[thread].count;
}

int32_t Executor::run(Runtime &runtime, uint32_t thread) {
    LOG_INFO("[PRG-enter] tid=%u cpu=%d role=%s", thread, runtime.get_aicpu_allowed_cpus()[thread],
             thread < owners() ? "S" : thread == budget_ - 1 ? "P" : "M");
    const int32_t rc = thread < owners() ? schedule(runtime, thread) :
                       thread == budget_ - 1 ? resolve(runtime, thread) : materialize(runtime, thread);
    LOG_INFO("[PRG-worker] tid=%u tasks=%d prepared=%u ticks=%llu polls=%llu", thread, rc, stats_[thread].count,
             static_cast<unsigned long long>(stats_[thread].ticks), static_cast<unsigned long long>(stats_[thread].polls));
    return rc;
}

}  // namespace simpler::hbg::prg
