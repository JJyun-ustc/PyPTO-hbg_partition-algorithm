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
#if SIMPLER_DFX
#include "aicpu/chip_swimlane_collector_aicpu.h"
#include "aicpu/pmu_collector_aicpu.h"
#include "aicpu/args_dump_aicpu.h"
#endif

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
    stride_ = program->logical_groups;
    // Expose at least one aggregate wave per hardware lane when most
    // invocations are short. Retain a second tier for pending slots.
    const uint64_t lanes = uint64_t(actual.cubes) + actual.vectors;
    const uint32_t bodies = program->logical_nodes - program->shells.length;
    if (!bodies) return false;
    width_ = static_cast<uint32_t>(std::min<uint64_t>(
        program->graphs, (lanes * program->graphs + bodies - 1) / bodies));
    // A serial chain with several steps can expose only one ready block.
    // Independent root invocations must be able to fill a complete wave,
    // irrespective of the number of sequential operations in each chain.
    width_ = std::max(width_, std::min(program->independent, std::max(actual.cubes, actual.vectors)));
    window_ = static_cast<uint32_t>(std::min<uint64_t>(program->shells.length,
        std::max<uint64_t>(budget_, uint64_t(width_) * 2 + owners())));
    char *storage = reinterpret_cast<char *>(runtime.dev.release_address) + program->bytes;
    return reader().valid() && space_.layout(*program, storage, program->workspace) && space_.size == program->workspace;
}

void Executor::boot() {
    state_ = {};
    const Program &p = *view_.header;
    sync_ = {};
    guarded_ = {};
    for (uint32_t i = 0; i < owners(); ++i) {
        new (&space_.reservations[i]) Reservation{};
        for (auto &q : inbox_[i]) q = {};
    }
    claim_.store(0, std::memory_order_relaxed);
    limit_.store(std::min(window_, p.shells.length), std::memory_order_relaxed);
    grants_.store(0, std::memory_order_relaxed);
    // One shell already fills the exposed lane wave or the entire workload
    // fits the initial participants. No need to keep spare pollers alive.
    if (width_ <= 1 || p.graphs <= budget_) candidates_ = 0;
    covered_.store(false, std::memory_order_relaxed);
    request_.store(0, std::memory_order_relaxed);
    go_.store(0, std::memory_order_relaxed);
    arrived_.store(0, std::memory_order_relaxed);
    LOG_INFO("[PRG-boot] level=%u cubes=%u vectors=%u threads=%u owners=%u candidates=%u graphs=%u",
             static_cast<unsigned>(p.level), p.topology.cubes, p.topology.vectors, budget_, owners(), candidates_, p.graphs);
}

void Executor::initialize(uint32_t thread) {
    workers_[thread] = {};
    if (thread < owners()) {
        std::fill_n(space_.retired_lanes + size_t(thread) * view_.header->logical_nodes,
                    view_.header->logical_nodes, uint16_t{0});
    }
    const uint32_t length = view_.header->shells.length;
    const uint32_t begin = uint64_t(length) * thread / budget_;
    const uint32_t end = uint64_t(length) * (thread + 1) / budget_;
    for (uint32_t i = begin; i < end; ++i) {
        const Shell &shell = view_.shells[i];
        new (&space_.images[i]) Materialized{0, !shell.graph};
        space_.done[i] = 0;
        uint32_t list = EMPTY;
        const uint32_t begin_group = view_.group_start(i);
        for (uint32_t k = shell.groups; k-- > 0;) {
            const uint32_t degree = view_.groups[begin_group + k].predecessors;
            // A non-root in a shared template has a local predecessor,
            // so its last arrival necessarily happens after publication.
            const bool wait = !view_.instances || !degree;
            space_.gates[shell.first_group + k] = degree + wait;
            if (wait) {
                space_.eager[shell.first_group + k] = list;
                list = begin_group + k;
            }
        }
        if (view_.instances) {
            const auto &instance = view_.instances[i];
            for (uint32_t j = 0; j < instance.inputs; ++j) {
                const auto &extra = view_.extras[instance.incoming + j];
                space_.gates[shell.first_group + extra.group - begin_group] += extra.count;
            }
        }
        space_.pending[i] = list;
    }
}

GraphImageView Executor::reader() const {
    const auto *program = view_.header;
    const auto slice = program->definitions;
    return {reinterpret_cast<const std::byte *>(program) + slice.offset, slice.length};
}

ChipTaskSlotState &Executor::outer(uint32_t shell) {
    return ctx_->sched_->sm_header->tasks.get_slot_state_by_task_id(static_cast<int32_t>(shell));
}

ChipTaskSlotState &Executor::task(Ticket node) {
    const auto &shell = view_.shells[node.shell];
    auto &slot = outer(node.shell);
    const uint32_t offset = node.index - view_.node_start(node.shell);
    if (!shell.graph || offset + 1 == shell.size) return slot;
    return graph_execution_from_outer_slot(slot)->task_at(offset).slot;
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
        if (view_.header->patches.length &&
            !view_.relocate(cursor, body->task_tensor_pool, body->consumed_tensor_args, space_.backing)) {
            LOG_ERROR("PRG: invalid scratch relocation at invocation %u", cursor);
            ctx_->fail_scheduler(&runtime, thread, SIMPLER_ERROR_INVALID_ARGS);
            return false;
        }
        auto &published = space_.images[cursor];
        const uint64_t elapsed = get_sys_cnt_aicpu() - start;
        workers_[thread].ticks += elapsed;
        ++workers_[thread].count;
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
    if (!candidates_ || view_.header->graphs <= budget_) return 0;
    const auto image = reader();
    const uint32_t rank = thread - owners();
    uint64_t polls = 0;
    while (!ctx_->is_completed()) {
        if (covered_.load(std::memory_order_acquire)) break;
        if (rank < grants_.load(std::memory_order_acquire) && prepare(runtime, image, thread)) continue;
        if (claim_.load(std::memory_order_relaxed) >= view_.header->shells.length) break;
        ++polls;
#if defined(__aarch64__)
        // A hint only. No event source is needed for error or shutdown.
        __asm__ volatile("yield" ::: "memory");
#else
        SPIN_WAIT_HINT();
#endif
    }
    workers_[thread].polls = polls;
    return workers_[thread].count;
}

int32_t Executor::run(Runtime &runtime, uint32_t thread) {
#if SIMPLER_DFX
    auto &tracing = ctx_->sched_chip_swimlane_[thread];
    tracing.reset();
    tracing.chip_swimlane_enabled = ctx_->chip_swimlane_level_ != ChipSwimlaneLevel::DISABLED;
#endif
    LOG_INFO("[PRG-enter] tid=%u cpu=%d role=%s", thread, runtime.get_aicpu_allowed_cpus()[thread],
             thread < owners() ? "S" : thread == budget_ - 1 ? "P" : "M");
    const int32_t rc = thread < owners() ? schedule(runtime, thread) :
                       thread == budget_ - 1 ? resolve(runtime, thread) : materialize(runtime, thread);
#if SIMPLER_DFX
    // Finish publication of each owned core's diagnostic buffer before
    // returning the reader lease. This is also required at task level 1.
    if (thread < owners()) {
        auto &tracker = ctx_->core_trackers_[thread];
        if (tracing.chip_swimlane_enabled) {
            chip_swimlane_aicpu_flush(thread, tracker.core_ids(), tracker.core_num());
            if (ctx_->chip_swimlane_level_ >= ChipSwimlaneLevel::SCHED_PHASES) {
                chip_swimlane_aicpu_flush_sched_phase_buffer(thread);
            }
        }
        if (is_dump_args_enabled()) {
            dump_args_flush(thread);
            dump_args_close_run(thread);
        }
        if (is_pmu_enabled()) pmu_aicpu_flush_buffers(thread, tracker.core_ids(), tracker.core_num());
    }
#endif
    const auto &w = workers_[thread];
    LOG_INFO("[PRG-batch] tid=%u publishes=%u single=%u", thread, w.publications, w.direct_debts);
    LOG_INFO("[PRG-local] tid=%u direct=%u remote=%u admitted=%u sync_blocks=%u complete=%u groups=%u",
             thread, w.direct, w.sent, w.admitted, w.synchronous, w.complete, w.issued);
    LOG_INFO("[PRG-worker] tid=%u tasks=%d prepared=%u ticks=%llu polls=%llu", thread, rc, workers_[thread].count,
             static_cast<unsigned long long>(workers_[thread].ticks), static_cast<unsigned long long>(workers_[thread].polls));
    return rc;
}

}  // namespace simpler::hbg::prg
