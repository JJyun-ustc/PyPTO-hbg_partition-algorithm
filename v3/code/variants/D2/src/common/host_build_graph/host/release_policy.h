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

#include <cstdlib>
#include <cstdio>
#include <string>
#include "host_build_graph/elastic_program.h"

namespace simpler::hbg::elastic::v2 {
// An invocation may not switch policy. Host and orchestration sample the
// same immutable process setting; each runner launches a fresh process.
inline char policy() {
    static const char value = [] {
        const char *p = std::getenv("HBG_V2_MODE");
        if (!p || !*p) return 'B';
        if (!p[1]) {
            for (char c : std::string("BKSGMADTPY")) if (*p == c) return c;
        }
        std::fputs("Invalid HBG_V2_MODE\n", stderr);
        std::abort();
    }();
    return value;
}
inline bool probe() {
    static const bool enabled = std::getenv("HBG_V2_PROBE") != nullptr;
    return enabled;
}
inline uint32_t policy_key() {
    return static_cast<uint8_t>(policy()) | (probe() ? 256U : 0U);
}
inline bool fine(char m) { return m != 'B' && m != 'T'; }
inline bool active(char m) { return m != 'B' && m != 'K'; }
inline bool matching(char m) { return m == 'M' || m == 'D' || m == 'P' || m == 'Y' || m == 'T'; }
inline bool body(Phase p) { return p == Phase::Steady || p == Phase::Drain; }
inline bool release_program(Phase p, Hint first) {
    return body(p) && first.cut == 3 && active(policy());
}
inline const char *audit_dir() {
    static const char *dir = std::getenv("HBG_V2_AUDIT_DIR");
    return dir;
}
// Audit files are separate from the production timing path.
inline FILE *audit_file(const char *fmt, unsigned phase, unsigned owners, unsigned batch = 0) {
    if (!audit_dir()) return nullptr;
    char name[112];
    std::snprintf(name, sizeof(name), fmt, phase, owners, batch);
    auto *f = std::fopen((std::string(audit_dir()) + "/" + name).c_str(), "a");
    if (!f) std::abort();
    return f;
}
}  // namespace simpler::hbg::elastic::v2
