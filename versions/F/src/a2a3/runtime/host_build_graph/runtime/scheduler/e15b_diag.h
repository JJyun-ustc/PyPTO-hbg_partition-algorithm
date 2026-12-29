#pragma once
#include <cstdint>
#include "e15b_config.h"

enum class E15BDispatchExtent : uint8_t {
    ORIGINAL = 0,
    ONE_SUCCESSFUL_BATCH = 1,
};

#if HBG_E15B_DIAG_LEVEL >= 1
struct E15BDiagBucket {
    uint64_t both_nonempty{0};
    uint64_t both_gate_pass{0};
    uint64_t both_slot_available{0};
    uint64_t both_eligible{0};
    uint64_t global_first_intent{0};
    uint64_t global_first_attempt{0};
    uint64_t global_first_success{0};
    uint64_t local_first_success{0};
    uint64_t both_failed{0};
    uint64_t advance_armed{0};
    uint64_t advance_attempts{0};
    uint64_t advance_success{0};
    uint64_t advance_blocks{0};
    uint64_t rescue_attempts{0};
    uint64_t rescue_success{0};
    uint64_t rescue_blocks{0};
    uint64_t local_normal_blocks{0};
    uint64_t global_normal_blocks{0};
    uint64_t fallback_after_miss{0};
    uint64_t inactive_reset{0};
    uint64_t cur_service_lag{0};
    uint64_t max_service_lag{0};

    inline void reset() { *this = E15BDiagBucket{}; }
};
#endif

#if HBG_E15B_DIAG_LEVEL >= 2
struct E15BPublishEvent {
    uint64_t ts_cycles;
    int32_t task_id;
    int16_t block_start;
    int16_t block_count;
    uint8_t shape;   // 0=AIC, 1=AIV, 2=MIX
    uint8_t phase;   // 0=IDLE, 1=PENDING
    uint8_t source;  // 0=LOCAL, 1=GLOBAL, 2=STEAL, 3=SYNC
    uint8_t flags;   // bit0=advance, bit1=rescue
};
#endif

struct alignas(64) E15BThreadDiag {
#if HBG_E15B_DIAG_LEVEL >= 1
    // [shape: 0=AIC, 1=AIV][phase: 0=IDLE, 1=PENDING]
    E15BDiagBucket buckets[2][2]{};
    uint16_t cap_aic{0};
    uint16_t cap_aiv{0};
#endif
#if HBG_E15B_DIAG_LEVEL >= 2
    static constexpr uint32_t MAX_EVENTS = 8192;
    uint32_t event_count{0};
    uint32_t dropped_events{0};
    E15BPublishEvent events[MAX_EVENTS]{};

    inline void record_publish(
        uint64_t ts, int32_t tid, int16_t bstart, int16_t bcnt, uint8_t shape, uint8_t phase, uint8_t source,
        uint8_t flags
    ) {
        if (event_count < MAX_EVENTS) {
            events[event_count++] = E15BPublishEvent{ts, tid, bstart, bcnt, shape, phase, source, flags};
        } else {
            dropped_events++;
        }
    }
#endif

    inline void reset(uint16_t aic_cap, uint16_t aiv_cap) {
#if HBG_E15B_DIAG_LEVEL >= 1
        cap_aic = aic_cap;
        cap_aiv = aiv_cap;
        for (int s = 0; s < 2; ++s) {
            for (int p = 0; p < 2; ++p) {
                buckets[s][p].reset();
            }
        }
#else
        (void)aic_cap;
        (void)aiv_cap;
#endif
#if HBG_E15B_DIAG_LEVEL >= 2
        event_count = 0;
        dropped_events = 0;
#endif
    }
};
