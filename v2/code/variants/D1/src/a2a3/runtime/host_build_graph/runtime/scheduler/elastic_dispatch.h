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

#include "scheduler_context.h"

// Consume one-shot block positions from a verified release set. A helper
// never reads the owner's physical tracker and may only use its own IDLE lanes.
inline void SchedulerContext::dispatch_release(
    int32_t thread_idx, CoreTracker &tracker, GraphExecution &exec, LaneMask &observed,
    bool pmu_active, bool &made_progress, bool &try_pushed
) {
    namespace el = simpler::hbg::elastic;
    using Phase = CoreTracker::DispatchPhase;
    auto &state = *exec.elastic;
    const auto &view = state.view;
    const auto &r = view.release;
    const auto &opt = *r.spec;
    const int owners = view.header->schedulers;
    auto &stats = elastic_stats_[thread_idx];
    auto &own = state.local[thread_idx];
    const bool repair = state.residuals.load(std::memory_order_relaxed) != 0;
    const bool probe = opt.probe;
    PublishHandle handles[CoreTracker::MAX_CLUSTERS * 3];
    for (int pass = 0; pass < (pmu_active ? 1 : 2); ++pass) {
        const Phase phase = pass ? Phase::PENDING : Phase::IDLE;
        int n = 0;
        for (int lane = 1; lane >= 0; --lane) {
            const auto shape = lane == 0 ? ResourceShape::AIC : ResourceShape::AIV;
            auto cores = tracker.get_dispatchable_cores(shape, phase,
                                                        unreserved_mix_lanes(MixPriority::Ready, observed, -1));
            if (!cores.has_value()) continue;
            auto consume = [&](int owner) {
                const bool helper = owner != thread_idx;
                const auto &stream = opt.streams[owner][lane];
                auto &box = state.local[owner].lane[lane];
                for (unsigned word = 0; word * 64 < stream.count && cores.has_value(); ++word) {
                    auto &cell = box.valid[word];
                    uint64_t snapshot = cell.load(std::memory_order_acquire);
                    while (snapshot && cores.has_value()) {
                        const auto start = probe ? get_sys_cnt_aicpu() : 0;
                        const uint64_t wanted = opt.individual() ? snapshot & (uint64_t{0} - snapshot) :
                                                   el::v2::prefix_bits(snapshot, cores.count());
                        const uint64_t won = cell.fetch_and(~wanted, std::memory_order_acq_rel) & wanted;
                        snapshot &= ~wanted;
                        if (probe) {
                            stats.claim_ticks += get_sys_cnt_aicpu() - start;
                            ++stats.attempt_ops;
                            stats.requested += __builtin_popcountll(wanted);
                            stats.lost += __builtin_popcountll(wanted ^ won);
                        }
                        if (won != wanted) ++stats.retries;
                        for (uint64_t items = won; items; items &= items - 1) {
                            const auto &ins = r.block[stream.first + word * 64 + __builtin_ctzll(items)];
                            auto &slot = exec.task_at(ins.task).slot;
                            const auto &p = view.places[ins.task];
                            const int preferred = lane ? 3 * (ins.core / 2) + 1 + ins.core % 2 : 3 * ins.core;
                            int offset;
                            if (!helper && (cores & CoreTracker::BitStates::bit(preferred)).has_value()) {
                                offset = preferred;
                                cores.clear_bit(offset);
                                ++stats.reserved;
                            } else {
                                offset = cores.pop_first();
                                ++stats.relocated;
                            }
                            ++own.outstanding[lane][p.region];
                            const int prepared = prepare_block_for_dispatch(
                                thread_idx, offset, slot, shape, pass != 0, ins.block, &handles[n], false);
                            if (prepared != 1) {
                                sched_->elastic_fault();
                                return false;
                            }
                            ++n;
                            ++stats.accepted;
                            if (pass) ++stats.pending;
                            if (helper) {
                                ++stats.assisted;
                                if (owners == 5 && cluster_of_thread(owner) != cluster_of_thread(thread_idx))
                                    ++stats.cross_domain;
                            }
                            const auto old = slot.to_payload().published_block_count.fetch_add(
                                1, std::memory_order_acq_rel);
                            if (old < 0 || old >= slot.logical_block_num) {
                                sched_->elastic_fault();
                                return false;
                            }
                            if (old + 1 == slot.logical_block_num) exec.store_published(ins.task);
                        }
                    }
                }
                return true;
            };
            if (!consume(thread_idx)) return;
            // Pin the vector anchors and the dense body to their calendars.
            // No peer's wait, slot tracker or publication depends on this hint.
            // The first completed DCR opens only IDLE Cube help for the tail.
            // A missed observation merely leaves work with its legal owner.
            if (pass || pmu_active || !opt.help() || lane != 0 || !repair || !cores.has_value()) continue;
            cores &= tracker.get_dispatchable_cores(shape, phase, unreserved_mix_lanes(MixPriority::Ready, observed, -1));
            if (!cores.has_value()) continue;
            const unsigned turn = stats.peer[lane]++;
            for (int far = 0; far < (owners == 5 ? 2 : 1) && cores.has_value(); ++far) {
                int candidates[el::kMaxOwners];
                unsigned count = 0;
                for (int s = 0; s < owners; ++s) {
                    if (s == thread_idx) continue;
                    const bool remote = owners == 5 && cluster_of_thread(s) != cluster_of_thread(thread_idx);
                    if (remote == static_cast<bool>(far)) candidates[count++] = s;
                }
                if (!count) continue;
                for (unsigned k = 0; k < count && cores.has_value(); ++k)
                    if (!consume(candidates[(turn + k) % count])) return;
            }
        }
        if (n != 0) {
            wmb();
            uint64_t timestamp = 0;
#if SIMPLER_DFX
            if (chip_swimlane_level_ >= ChipSwimlaneLevel::SCHEDULE_TIMING)
                timestamp = get_sys_cnt_aicpu();
#endif
            for (int i = 0; i < n; ++i) publish_subtask_to_core(handles[i], timestamp, thread_idx);
            made_progress = true;
            try_pushed = true;
        }
    }
}

// The two command streams use independent credits. A stalled instruction
// keeps its valid bit. Claims are taken only when there is physical space.
inline void SchedulerContext::dispatch_elastic(
    int32_t thread_idx, CoreTracker &tracker, GraphExecution &exec, LaneMask &observed,
    bool pmu_active, bool &made_progress, bool &try_pushed
) {
    namespace el = simpler::hbg::elastic;
    using Phase = CoreTracker::DispatchPhase;
    auto &state = *exec.elastic;
    const auto &view = state.view;
    if (view.release.spec) {
        dispatch_release(thread_idx, tracker, exec, observed, pmu_active, made_progress, try_pushed);
        return;
    }
    const auto &plan = *view.header;
    auto &stats = elastic_stats_[thread_idx];
    auto &own = state.local[thread_idx];
    PublishHandle handles[CoreTracker::MAX_CLUSTERS * 3];
    uint32_t progress = own.progress;
    // FINs advance a virtual frontier. A stale observation only changes
    // priority. It is never a source of data readiness or credit.
    const bool repair = state.residuals.load(std::memory_order_relaxed) != 0;
    progress = std::max(progress, own.completed.load(std::memory_order_relaxed));
    if (repair || (++stats.sample & 3U) == 0) {
        for (uint8_t s = 0; s < plan.schedulers; ++s)
            progress = std::max(progress, state.local[s].completed.load(std::memory_order_relaxed));
    }
    auto first_due = [&](int lane) -> uint64_t {
        const auto &program = plan.programs[thread_idx][lane];
        const auto &box = own.lane[lane];
        for (int word = 0; word * 64 < program.count; ++word) {
            auto bits = box.valid[word].load(std::memory_order_acquire);
            while (bits) {
                const auto index = program.start + 64 * word + __builtin_ctzll(bits);
                bits &= bits - 1;
                const auto &ins = view.code[index];
                const auto next = state.next[index].load(std::memory_order_relaxed);
                if (next >= ins.count) continue;
                const auto &r = view.reserve[ins.reservation + next];
                const auto &p = view.places[ins.task];
                return el::priority_key(r.phase, p.finish, p.suffix, progress, plan.ii);
            }
        }
        return UINT64_MAX;
    };
    const auto cube_due = first_due(0);
    const auto vector_due = first_due(1);
    const int first_lane = cube_due <= vector_due ? 0 : 1;
    const bool idle_program = cube_due == UINT64_MAX && vector_due == UINT64_MAX;
    // Once a carried column is live, a late reservation on one owner can
    // delay the next shell. Idle peers may inspect all remaining streams.
    if (idle_program && !repair && (++stats.idle_turns & 3U) != 0) return;

    for (int pass = 0; pass < (pmu_active ? 1 : 2); ++pass) {
        const Phase phase = pass ? Phase::PENDING : Phase::IDLE;
        int n = 0;
        for (int column = 0; column < 2; ++column) {
            const int lane = first_lane ^ column;
            const ResourceShape shape = lane == 0 ? ResourceShape::AIC : ResourceShape::AIV;
            const auto allowed = unreserved_mix_lanes(MixPriority::Ready, observed, -1);
            auto cores = tracker.get_dispatchable_cores(shape, phase, allowed);
            if (!cores.has_value()) continue;
            auto consume = [&](int owner) {
                const bool assisting = thread_idx != owner;
                const auto &program = plan.programs[owner][lane];
                auto &box = state.local[owner].lane[lane];
                for (int word = 0; word * 64 < program.count && cores.has_value(); ++word) {
                    uint64_t bits = box.valid[word].load(std::memory_order_acquire);
                    while (bits && cores.has_value()) {
                        // The compiler marks regions whose reservations have
                        // little slack or carry work. Only such heads merge
                        // up to three alternatives; loose ones issue in order.
                        // Blocked PCs retain their valid bit in the mailbox.
                        uint64_t scan = bits;
                        uint64_t best = UINT64_MAX, second = UINT64_MAX;
                        uint32_t earliest = UINT32_MAX;
                        uint16_t selected = 0;
                        int pc = -1;
                        int candidates = 0;
                        while (scan && candidates < 3) {
                            const int bit = __builtin_ctzll(scan);
                            scan &= scan - 1;
                            const int i = program.start + word * 64 + bit;
                            const auto &op = view.code[i];
                            const auto &p = view.places[op.task];
                            const auto limit = plan.programs[thread_idx][lane].credit[p.region];
                            const auto pos = state.next[i].load(std::memory_order_relaxed);
                            if (pos >= op.count || own.outstanding[lane][p.region] >= limit) {
                                if (limit && pos < op.count) ++stats.backpressure;
                                bits &= ~(uint64_t{1} << bit);
                                continue;
                            }
                            const auto phase = view.reserve[op.reservation + pos].phase;
                            const auto rank = el::priority_key(phase, p.finish, p.suffix, progress, plan.ii);
                            earliest = std::min(earliest, phase);
                            if (rank < best) {
                                second = best;
                                best = rank;
                                selected = pos;
                                pc = word * 64 + bit;
                            } else {
                                second = std::min(rank, second);
                            }
                            ++candidates;
                            if (candidates == 1 && !(program.deadline_regions & (1U << p.region))) break;
                        }
                        if (pc < 0) break;
                        bits &= ~(uint64_t{1} << (pc & 63));
                        const auto &ins = view.code[program.start + pc];
                        const auto &place = view.places[ins.task];
                        auto &used = own.outstanding[lane][place.region];
                        const int limit = plan.programs[thread_idx][lane].credit[place.region];
                        // Rank was a hint. Only the winner can consume the
                        // re-read cursor or republish the remaining range.
                        if (!box.take(pc)) {
                            ++stats.retries;
                            continue;
                        }
                        auto &cursor = state.next[program.start + pc];
                        uint16_t next = cursor.load(std::memory_order_relaxed);
                        if (next >= ins.count) {
                            sched_->elastic_fault();
                            return;
                        }
                        // Count overtakes once at selection, never subsequent
                        // blocks of the same instruction or stale snapshots.
                        if (el::overtook(candidates, next, selected, best, view.reserve[ins.reservation + next].phase,
                                         earliest)) ++stats.promoted;
                        auto &slot = exec.task_at(ins.task).slot;
                        const int available = std::min<int>(limit - used, cores.count());
                        int count = std::min<int>(available, ins.count - next);
                        if (count > 1 && second <= UINT32_MAX) {
                            count = 1;
                            ++stats.split;
                        }
                        for (int i = 0; i < count; ++i) {
                            const auto &r = view.reserve[ins.reservation + next];
                            const auto rank = el::priority_key(r.phase, place.finish, place.suffix, progress, plan.ii);
                            if (rank <= UINT32_MAX) ++stats.overdue;
                            progress = el::advance_progress(progress, r.phase, plan.ii);
                            const int preferred = lane == 0 ? 3 * r.core : 3 * (r.core / 2) + 1 + r.core % 2;
                            int offset;
                            if (!assisting && (cores & CoreTracker::BitStates::bit(preferred)).has_value()) {
                                offset = preferred;
                                cores.clear_bit(offset);
                                ++stats.reserved;
                            } else {
                                offset = cores.pop_first();
                                ++stats.relocated;
                            }
                            ++used;
                            n += prepare_block_for_dispatch(
                                thread_idx, offset, slot, shape, pass != 0, ins.begin + next, &handles[n], false
                            );
                            ++next;
                        }
                        stats.accepted += count;
                        if (pass) stats.pending += count;
                        if (assisting) {
                            stats.assisted += count;
                            if (sched_->dual_cluster_enabled &&
                                cluster_of_thread(owner) != cluster_of_thread(thread_idx)) stats.cross_domain += count;
                        }
                        const int16_t before = slot.to_payload().published_block_count.fetch_add(
                            static_cast<int16_t>(count), std::memory_order_acq_rel
                        );
                        if (before + count == slot.logical_block_num) exec.store_published(ins.task);
                        if (before < 0 || before + count > slot.logical_block_num) sched_->elastic_fault();
                        cursor.store(next, std::memory_order_relaxed);
                        if (next != ins.count) {
                            box.post(pc);
                            if (used < limit) bits |= uint64_t{1} << (pc & 63);
                        }
                    }
                }
            };
            consume(thread_idx);
            if (pass == 0 && cores.has_value() && !pmu_active) {
                // A remote MIX may have appeared while local blocks were prepared.
                cores &= tracker.get_dispatchable_cores(shape, phase,
                                                        unreserved_mix_lanes(MixPriority::Ready, observed, -1));
                const int peers = plan.schedulers - 1;
                const int start = stats.peer[lane]++ % peers;
                const int budget = repair && lane == 0 ? peers : 1;
                for (int j = 0; j < budget && cores.has_value(); ++j) {
                    const int peer = (thread_idx + 1 + (start + j) % peers) % plan.schedulers;
                    consume(peer);
                }
            }
        }
        if (n != 0) {
            wmb();
            uint64_t timestamp = 0;
#if SIMPLER_DFX
            if (chip_swimlane_level_ >= ChipSwimlaneLevel::SCHEDULE_TIMING)
                timestamp = get_sys_cnt_aicpu();
#endif
            for (int i = 0; i < n; ++i) publish_subtask_to_core(handles[i], timestamp, thread_idx);
            made_progress = true;
            try_pushed = true;
        }
        if (idle_program) break;
    }
    own.progress = progress;
}
