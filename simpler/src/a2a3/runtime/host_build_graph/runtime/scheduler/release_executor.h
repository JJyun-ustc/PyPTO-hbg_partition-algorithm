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
#include "host_build_graph/prg/image.h"

class SchedulerContext;
class Runtime;
struct ChipTaskSlotState;
struct GraphImageView;

namespace simpler::hbg::prg {

struct alignas(64) WorkerState {
    L0ReadyBuf local[3];
    L0ReadyBuf remote[3];
    L0ReadyBuf software;
    L0ReadyBuf outgoing[PLATFORM_MAX_AICPU_THREADS][3];
    uint64_t dirty{};
    uint32_t publications{};
    uint32_t direct_debts{};
    bool forwarding{};
    uint64_t ticks{};
    uint64_t polls{};
    uint32_t count{};
    uint32_t complete{};
    uint32_t issued{};
    uint32_t skipped{};
    uint32_t predicates{};
    uint32_t overlapping{};
    uint32_t direct{};
    uint32_t sent{};
    uint32_t admitted{};
    uint32_t synchronous{};
};

struct Resolver {
    Adaptive adaptive;
    Cohort cohort;
    L0ReadyBuf sync;
    uint32_t visible{};
    uint32_t retired{};
    uint32_t deferred{};
    uint64_t blocked_ticks{};
    uint64_t busy_ticks{};
    uint64_t previous{};
    uint64_t last_progress{};
};

class Executor {
public:
    bool attach(SchedulerContext &ctx, Runtime &runtime);
    uint32_t owners() const { return view_.header->owners; }
    bool active() const { return view_.header != nullptr; }
    void boot();
    void initialize(uint32_t thread);
    int32_t run(Runtime &runtime, uint32_t thread);
    bool credit(uint32_t thread, ChipTaskSlotState &slot);
    bool complete(uint32_t thread, ChipTaskSlotState &slot);

private:
    SchedulerContext *ctx_{};
    View view_{};
    Workspace space_{};
    uint32_t budget_{};
    uint32_t window_{};
    uint32_t candidates_{};
    uint32_t width_{};
    uint32_t stride_{};
    alignas(64) std::atomic<uint32_t> claim_{0};
    alignas(64) std::atomic<uint32_t> limit_{0};
    alignas(64) std::atomic<uint32_t> grants_{0};
    std::atomic<bool> covered_{false};
    alignas(64) std::atomic<uint32_t> request_{0};
    std::atomic<uint32_t> go_{0};
    std::atomic<uint32_t> arrived_{0};
    Ticket command_{};
    Channel sync_;
    Channel guarded_;
    Channel inbox_[PLATFORM_MAX_AICPU_THREADS][3];
    alignas(64) Resolver state_{};
    WorkerState workers_[PLATFORM_MAX_AICPU_THREADS]{};

    uint32_t coordinator() const { return budget_ - 1; }
    uint32_t slot(uint32_t owner, Ticket g) const { return stride_ * owner + view_.group_id(g); }
    GraphImageView reader() const;
    ChipTaskSlotState &outer(uint32_t shell);
    ChipTaskSlotState &task(Ticket node);
    bool prepare(Runtime &runtime, const GraphImageView &image, uint32_t thread);
    int32_t schedule(Runtime &runtime, uint32_t thread);
    int32_t materialize(Runtime &runtime, uint32_t thread);
    int32_t resolve(Runtime &runtime, uint32_t thread);
    bool observe(uint64_t now);
    bool wake(uint32_t thread, Ticket group);
    bool finish(uint32_t thread, Ticket node);
    bool software(uint32_t thread);
    void issue(uint32_t thread, Ticket group, uint64_t mask);
    void flush(uint32_t thread);
    bool advance();
    bool harvest(Runtime &runtime, uint32_t thread);
    bool reconcile();
};

}  // namespace simpler::hbg::prg
