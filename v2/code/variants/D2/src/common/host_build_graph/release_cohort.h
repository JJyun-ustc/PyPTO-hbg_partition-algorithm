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
#include <cstdint>

namespace simpler::hbg::elastic::cohort {

// Full-width, three-lane ready MIX only. No state is changed by a vote.
// The 63-bit attempt space is shared with the native drain protocol.
constexpr uint64_t yes = uint64_t{1} << 63;
constexpr uint64_t serial = ~yes;
constexpr int width = 24;
constexpr int span(int team, int s) { return (width + team - 1 - s) / team; }
constexpr int block(int team, int s, int ordinal) { return s + team * ordinal; }
constexpr bool eligible(int team, int aic, int aiv, int logical, bool all_lanes,
                        bool local_release, bool early) {
    return (team == 3 || team == 5) && aic == width && aiv == 2 * width && logical == width &&
           all_lanes && local_release && !early;
}

enum class Vote : uint8_t { Launch, Retry, Cancel };

// ACK also certifies availability. A non-root S publishes its entire
// subtree (including negative results) and waits for permission from S0.
// Only S0 advances the generation on a retry. The issue mask is immutable
// while S is in this function and through its own staging operation.
template <typename Stop, typename Pause, typename Claim>
inline Vote agree(std::atomic<uint64_t> *ack, int team, int s, uint64_t epoch, bool ready,
                  Stop stop, Pause pause, Claim claim) {
    for (int child = 2 * s + 1; child < team && child <= 2 * s + 2; ++child) {
        uint64_t word;
        while (((word = ack[child].load(std::memory_order_acquire)) & serial) != epoch) {
            if (stop()) return Vote::Cancel;
            pause();
        }
        ready = ready && (word & yes) != 0;
    }
    if (stop()) return Vote::Cancel;
    if (s != 0) {
        ack[s].store(ready ? (epoch | yes) : epoch, std::memory_order_release);
        while (ack[0].load(std::memory_order_acquire) != (epoch | yes)) {
            if (stop()) return Vote::Cancel;
            pause();
        }
    } else {
        if (!ready) return Vote::Retry;
        if (!claim()) return Vote::Cancel;
        ack[0].store(epoch | yes, std::memory_order_release);
    }
    return Vote::Launch;
}

}  // namespace simpler::hbg::elastic::cohort
