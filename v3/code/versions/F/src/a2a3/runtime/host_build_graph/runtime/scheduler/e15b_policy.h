#pragma once
#include <cstdint>
#include <limits>
#include "e15b_config.h"

enum class E15BAdvanceState : uint8_t {
    NORMAL = 0,
    ARMED = 1,
    ADVANCED = 2,
};

enum class E15BPressureHint : uint8_t {
    UNKNOWN = 0,
    BALANCED = 1,
    C0_LIGHT = 2,
    C1_LIGHT = 3,
};

enum class E15BPreferReason : uint8_t {
    NONE = 0,
    ADVANCE = 1,
    RESCUE = 2,
};

struct E15BShapeState {
    uint32_t local_since_global{0};
    uint16_t capacity{0};
    uint16_t advance_threshold{0};
    uint16_t rescue_threshold{0};
    E15BAdvanceState state{E15BAdvanceState::NORMAL};
    uint8_t inactive_streak{0};

    static inline uint32_t sat_add(uint32_t a, uint32_t b) {
        const uint32_t mx = std::numeric_limits<uint32_t>::max();
        return (a > mx - b) ? mx : (a + b);
    }

    static inline uint16_t compute_advance_threshold(
        uint16_t cap, E15BPressureHint hint, int32_t cluster,
        uint32_t mult_num = HBG_E15B_ADVANCE_MULT_NUM, uint32_t mult_den = HBG_E15B_ADVANCE_MULT_DEN
    ) {
        if (cap == 0) return 0;
        const uint32_t q = cap;
        const bool is_light =
            (hint == E15BPressureHint::C0_LIGHT && cluster == 0) ||
            (hint == E15BPressureHint::C1_LIGHT && cluster == 1);
        const bool is_heavy =
            (hint == E15BPressureHint::C0_LIGHT && cluster == 1) ||
            (hint == E15BPressureHint::C1_LIGHT && cluster == 0);
        uint32_t thr = 0;
        if (is_light) {
            thr = (q + 1U) / 2U;  // ceil(Q/2)
        } else if (is_heavy) {
            thr = 2U * q;         // 2Q
        } else {
            thr = (q * mult_num + mult_den - 1U) / mult_den;
        }
        if (thr == 0U) thr = 1U;
        if (thr > 65535U) thr = 65535U;
        return static_cast<uint16_t>(thr);
    }

    inline void init(
        int32_t cap, E15BPressureHint hint = E15BPressureHint::UNKNOWN, int32_t cluster = 0,
        uint32_t adv_num = HBG_E15B_ADVANCE_MULT_NUM, uint32_t adv_den = HBG_E15B_ADVANCE_MULT_DEN,
        uint32_t rsc_mult = HBG_E15B_RESCUE_MULT
    ) {
        local_since_global = 0;
        state = E15BAdvanceState::NORMAL;
        inactive_streak = 0;
        if (cap <= 0) {
            capacity = 0;
            advance_threshold = 0;
            rescue_threshold = 0;
            return;
        }
        capacity = static_cast<uint16_t>(cap > 65535 ? 65535 : cap);
        advance_threshold = compute_advance_threshold(capacity, hint, cluster, adv_num, adv_den);
        const uint32_t rsc = static_cast<uint32_t>(capacity) * rsc_mult;
        rescue_threshold = static_cast<uint16_t>(rsc > 65535U ? 65535U : (rsc == 0U ? 1U : rsc));
    }

    inline void reset_cycle() {
        local_since_global = 0;
        state = E15BAdvanceState::NORMAL;
        inactive_streak = 0;
    }

    // Returns true if state transitioned NORMAL -> ARMED
    inline bool on_local_publish(uint32_t blocks, bool competing) {
        if (capacity == 0 || !competing || blocks == 0) return false;
        inactive_streak = 0;
        local_since_global = sat_add(local_since_global, blocks);
        if (state == E15BAdvanceState::NORMAL && local_since_global >= advance_threshold) {
            state = E15BAdvanceState::ARMED;
            return true;
        }
        return false;
    }

    inline E15BPreferReason prefer_global(bool both_eligible) const {
        if (capacity == 0 || !both_eligible) return E15BPreferReason::NONE;
        if (state == E15BAdvanceState::ARMED) return E15BPreferReason::ADVANCE;
        if (state == E15BAdvanceState::ADVANCED && local_since_global >= rescue_threshold) {
            return E15BPreferReason::RESCUE;
        }
        return E15BPreferReason::NONE;
    }

    inline void on_global_publish(uint32_t blocks, bool single_sided = false) {
        if (capacity == 0 || blocks == 0) return;
        state = E15BAdvanceState::ADVANCED;
        local_since_global = 0;
        if (!single_sided) inactive_streak = 0;
    }

    // Section 7.4: Exit competition cycle after 2 consecutive valid opportunities where one side is empty
    // and the other side actually received service. Returns true if cycle was reset.
    inline bool on_single_sided_serviced() {
        if (capacity == 0) return false;
        if (state == E15BAdvanceState::NORMAL && local_since_global == 0) {
            inactive_streak = 0;
            return false;
        }
        if (++inactive_streak >= 2U) {
            reset_cycle();
            return true;
        }
        return false;
    }

    // Section 7.4: Both queues confirmed empty -> exit competition cycle.
    inline bool on_both_empty() {
        if (state == E15BAdvanceState::NORMAL && local_since_global == 0 && inactive_streak == 0) return false;
        reset_cycle();
        return true;
    }
};

struct alignas(64) E15BThreadPolicy {
    E15BShapeState aic;
    E15BShapeState aiv;

    inline void init(
        int32_t aic_cap, int32_t aiv_cap,
        E15BPressureHint aic_hint = E15BPressureHint::UNKNOWN,
        E15BPressureHint aiv_hint = E15BPressureHint::UNKNOWN,
        int32_t cluster = 0
    ) {
        aic.init(aic_cap, aic_hint, cluster);
        aiv.init(aiv_cap, aiv_hint, cluster);
    }

    inline E15BShapeState &for_shape(int si) { return (si == 0) ? aic : aiv; }
    inline const E15BShapeState &for_shape(int si) const { return (si == 0) ? aic : aiv; }
};
