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

#include <map>

#include "host_build_graph/host/elastic_schedule_graph.h"

namespace simpler::hbg::elastic::planning {

// A PC is a (task, S) pair. Parallel list scheduling can make a 3-block
// reduction broadcast to three issuers. Exchange only the labels of fixed
// MRT reservations, keeping the lane, region, duration, S and core intact.
// Equal successor sets imply a common deadline and no mutual dependencies.
// Process latest releases first: admissible ticket sets are nested, so taking
// any currently eligible slot cannot strand a later choice.
inline void pack_group(
    const Model &model, Machine machine, const std::vector<uint16_t> &tasks,
    std::vector<std::vector<size_t>> &slots, Schedule &plan
) {
    using Job = std::tuple<uint32_t, uint16_t, uint16_t, unsigned>;
    std::vector<Job> jobs;
    std::vector<size_t> order;
    unsigned old_count = 0;
    for (auto t : tasks) {
        uint32_t release = 0;
        unsigned preferred = 0;
        for (auto u : model.nodes[t].pred) {
            if (plan.places[u].finish < release) continue;
            if (plan.places[u].finish > release) preferred = 0;
            release = plan.places[u].finish;
            for (auto i : slots[u]) preferred |= 1U << plan.audit[i].owner;
        }
        jobs.emplace_back(release, model.nodes[t].blocks, t, preferred);
        unsigned mask = 0;
        for (auto i : slots[t]) {
            order.push_back(i);
            mask |= 1U << plan.audit[i].owner;
        }
        old_count += __builtin_popcount(mask);
    }
    if (old_count == tasks.size()) return;
    std::sort(jobs.rbegin(), jobs.rend());
    std::sort(order.begin(), order.end(), [&](size_t a, size_t b) {
        return plan.audit[a].start < plan.audit[b].start;
    });
    std::array<std::vector<size_t>, kMaxOwners> free;
    std::vector<std::pair<size_t, uint16_t>> labels;
    size_t end = order.size();
    unsigned new_count = 0;
    for (auto [release, need, t, preferred] : jobs) {
        while (end && plan.audit[order[end - 1]].start >= release) {
            const auto i = order[--end];
            free[plan.audit[i].owner].push_back(i);
        }
        while (need) {
            unsigned best = 0;
            uint8_t owner = 0;
            for (uint8_t s = 0; s < machine.owners; ++s) {
                const unsigned available = static_cast<unsigned>(free[s].size());
                if (!available) continue;
                // Prefer a complete fit, then the least remaining space.
                // On a tie keep the last producer's event local.
                const unsigned fit = available >= need ? 2U * kNoTask - available : available;
                const unsigned score = 2 * fit + ((preferred >> s) & 1U);
                if (score > best) {
                    owner = s;
                    best = score;
                }
            }
            if (!best || ++new_count >= old_count) return;
            auto &bucket = free[owner];
            while (need && !bucket.empty()) {
                labels.emplace_back(bucket.back(), t);
                bucket.pop_back();
                --need;
            }
        }
    }
    for (auto t : tasks) {
        slots[t].clear();
        plan.places[t].start = kMaxTime;
        plan.places[t].finish = 0;
    }
    for (auto [i, t] : labels) {
        Ticket &use = plan.audit[i];
        use.task = t;
        slots[t].push_back(i);
        auto &p = plan.places[t];
        p.start = std::min(p.start, use.start);
        p.finish = std::max(p.finish, use.finish);
    }
    plan.saved_pcs += old_count - new_count;
}

inline void pack_programs(const Model &model, const Flow &flow, Machine machine, Schedule &plan) {
    using Key = std::tuple<uint8_t, uint8_t, uint32_t, std::vector<uint16_t>>;
    std::map<Key, std::vector<uint16_t>> groups;
    std::vector<std::vector<size_t>> slots(model.nodes.size());
    for (uint16_t t = 0; t < model.nodes.size(); ++t) {
        const auto &n = model.nodes[t];
        if (n.hint.cut == UINT8_MAX || n.path != Path::Local || n.lane != Lane::Cube || n.blocks <= 1)
            continue;
        groups[{n.region, n.hint.delta, cost(n), flow.next[t]}].push_back(t);
    }
    if (groups.empty()) return;
    for (size_t i = 0; i < plan.audit.size(); ++i) slots[plan.audit[i].task].push_back(i);
    for (const auto &entry : groups) {
        if (entry.second.size() > 1) pack_group(model, machine, entry.second, slots, plan);
    }
}

}  // namespace simpler::hbg::elastic::planning
