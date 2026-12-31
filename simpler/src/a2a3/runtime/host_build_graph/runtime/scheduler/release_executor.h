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

struct alignas(64) MaterializerStats {
    uint64_t ticks{};
    uint64_t polls{};
    uint32_t count{};
};

struct Resolver {
    Adaptive adaptive;
    Cohort cohort;
    uint32_t visible{};
    uint32_t retired{};
    uint32_t queued{};
    uint32_t consumed{};
    uint32_t completed{};
    uint32_t hardware{};
    uint32_t skipped{};
    uint32_t predicates{};
    uint32_t overlapping{};
    uint32_t deferred{};
    uint32_t software_head{UINT32_MAX};
    uint32_t software_tail{UINT32_MAX};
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

private:
    SchedulerContext *ctx_{};
    View view_{};
    Workspace space_{};
    uint32_t budget_{};
    uint32_t window_{};
    uint32_t candidates_{};

    // Valid invocation indices are non-negative signed 32-bit task ids.
    // A closed cohort sets the high bit in the same word as the claim CAS.
    static constexpr uint32_t PAUSED = uint32_t{1} << 31;
    alignas(64) std::atomic<uint32_t> claim_{0};
    alignas(64) std::atomic<uint32_t> limit_{0};
    // Idle materializers read only the stable permit line and terminal flag.
    alignas(64) std::atomic<uint32_t> grants_{0};
    alignas(64) std::atomic<uint32_t> request_{0};
    std::atomic<uint32_t> go_{0};
    uint32_t command_{};
    alignas(64) Resolver state_{};
    MaterializerStats stats_[PLATFORM_MAX_AICPU_THREADS]{};

    ChipTaskSlotState &outer(uint32_t shell);
    ChipTaskSlotState &task(uint32_t node);
    bool prepare(Runtime &runtime, const GraphImageView &image, uint32_t thread);
    int32_t schedule(Runtime &runtime, uint32_t thread);
    int32_t materialize(Runtime &runtime, uint32_t thread);
    int32_t resolve(Runtime &runtime, uint32_t thread);
    void observe(uint64_t now);
    void expose(uint32_t group);
    bool finish(uint32_t node);
    bool finish_hardware(ChipTaskSlotState &slot);
    bool release(uint32_t group);
    bool advance();
    bool harvest(Runtime &runtime, uint32_t thread);
};

}  // namespace simpler::hbg::prg
