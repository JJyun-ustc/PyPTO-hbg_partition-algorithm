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

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <vector>

namespace simpler::host {

// A compatibility launch may use its platform ceiling when ACL cannot
// report limits. Exclusive owners require positive stream measurements.
constexpr bool measured_partition(size_t owners, uint32_t cubes, uint32_t vectors, uint32_t clusters,
                                  uint32_t cube_width, uint32_t vector_width) {
    return !owners || (clusters && cube_width && vector_width && owners <= clusters &&
                       clusters <= cubes / cube_width && clusters <= vectors / vector_width);
}

// The host picks an allowed set first. If it contains the compact set for
// the persistent roles, keep that order for the schedulers and the final
// resolver, inserting surplus participants immediately before the latter.
// Never enlarge the allowed set, even on a machine with disjoint clusters.
// Construction runs once at device admission, outside bind and launch.
inline bool anchor_dispatch_roles(const std::vector<int32_t> &allowed, const std::vector<int32_t> &compact,
                                  std::vector<int32_t> &result) {
    if (compact.size() < 2 || compact.size() > allowed.size()) return false;
    for (auto cpu : compact) {
        if (std::count(compact.begin(), compact.end(), cpu) != 1 ||
            std::count(allowed.begin(), allowed.end(), cpu) != 1) return false;
    }
    for (auto cpu : allowed) {
        if (cpu < 0 || std::count(allowed.begin(), allowed.end(), cpu) != 1) return false;
    }
    result.clear();
    result.reserve(allowed.size());
    result.insert(result.end(), compact.begin(), compact.end() - 1);
    for (auto cpu : allowed) {
        if (std::find(compact.begin(), compact.end(), cpu) == compact.end()) result.push_back(cpu);
    }
    result.push_back(compact.back());
    return result.size() == allowed.size();
}

}  // namespace simpler::host
