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

#include "aicpu_topology_probe.h"
#include "../../../../common/host_build_graph/v3_config.h"

#include <algorithm>

#include "common/unified_log.h"

namespace simpler::a2a3 {

bool resolve_aicpu_cpu_id_base(int64_t phy_die_id, int32_t &out_cpu_id_base) {
    out_cpu_id_base = 0;
    if (phy_die_id < 0 || phy_die_id > 1) {
        LOG_ERROR("a2a3_aicpu_topology_probe: invalid PHY_DIE_ID %lld", static_cast<long long>(phy_die_id));
        return false;
    }
    out_cpu_id_base = static_cast<int32_t>(phy_die_id) * kAicpuCoresPerDie;
    return true;
}

bool compute_allowed_cpus(
    const std::vector<AicpuLogicalCpu> &user_cpus, int32_t active_count, std::vector<int32_t> &out_allowed_cpus
) {
    out_allowed_cpus.clear();
    if (active_count <= 0 || static_cast<int32_t>(user_cpus.size()) < active_count) return false;

    int32_t max_cluster = -1;
    for (const auto &c : user_cpus)
        max_cluster = std::max(max_cluster, c.cluster_id);
    if (max_cluster < 0) return false;

    std::vector<std::vector<int32_t>> buckets(max_cluster + 1);
    for (int32_t i = 0; i < static_cast<int32_t>(user_cpus.size()); ++i) {
        if (user_cpus[i].cluster_id >= 0 && user_cpus[i].cluster_id <= max_cluster) {
            buckets[user_cpus[i].cluster_id].push_back(i);
        }
    }

#if !V3_LEGACY
    // The S,S,S,P quartet is chosen by exactly the same criterion at both widths.
    if(active_count==4 || active_count==6){
        for(int c=max_cluster;c>=0;--c){
            if(buckets[c].size()<4)continue;
            std::vector<int32_t> group,helpers;
            for(int i:buckets[c]) group.push_back(user_cpus[i].cpu_id);
            std::sort(group.begin(),group.end());
            group.resize(4);
            for(const auto &u:user_cpus)
                if(std::find(group.begin(),group.end(),u.cpu_id)==group.end())
                    helpers.push_back(u.cpu_id);
            std::sort(helpers.begin(),helpers.end());
            if(active_count==6 && helpers.size()<2) return false;
            out_allowed_cpus.assign(group.begin(),group.begin()+3);
            if(active_count==6)out_allowed_cpus.insert(out_allowed_cpus.end(),helpers.begin(),helpers.begin()+2);
            out_allowed_cpus.push_back(group[3]);
            LOG_INFO("[V3-affinity] primary=%d active=%d quartet=4 helpers=%d",c,active_count,active_count-4);
            return true;
        }
        return false;
    }
#endif
    // 1. Prefer one single cluster that can hold all active AICPU threads.
    // On the observed 0xfc pool this selects cpu_id 4..7 for active_count=4.
    int32_t chosen_cluster = -1;
    for (int32_t cluster = max_cluster; cluster >= 0; --cluster) {
        if (static_cast<int32_t>(buckets[cluster].size()) >= active_count) {
            chosen_cluster = cluster;
            break;
        }
    }

    if (chosen_cluster >= 0) {
        auto ordered = buckets[chosen_cluster];
        std::sort(ordered.begin(), ordered.end(), [&](int32_t a, int32_t b) {
            return user_cpus[a].cpu_id < user_cpus[b].cpu_id;
        });
        for (int32_t i = 0; i < active_count; ++i) {
            out_allowed_cpus.push_back(user_cpus[ordered[i]].cpu_id);
        }
        return true;
    }

    // 2. Dual-Cluster HDS Role Placement (e.g. 2S in Cluster 0 + 3S1P in Cluster 1 on 0xfc):
    // Anchor the primary cluster (largest capacity, tie-breaking to highest cluster_id, e.g. Cluster 1)
    // at the tail of `out_allowed_cpus` so that the last slot (Global P at index active_count - 1)
    // co-resides with the majority of S threads inside the primary L3 domain.
    // Secondary S threads occupy the leading indices [0 .. secondary_needed - 1], preferring higher
    // cpu_ids furthest from OS core 0.
    int32_t primary_cluster = -1;
    int32_t primary_cap = -1;
    for (int32_t cluster = max_cluster; cluster >= 0; --cluster) {
        int32_t cap = static_cast<int32_t>(buckets[cluster].size());
        if (cap > primary_cap) {
            primary_cap = cap;
            primary_cluster = cluster;
        }
    }

    if (primary_cluster >= 0 && primary_cap >= 2 && primary_cap < active_count) {
        const int32_t primary_take = primary_cap;
        const int32_t secondary_needed = active_count - primary_take;

        std::vector<AicpuLogicalCpu> secondary_pool;
        for (const auto &c : user_cpus) {
            if (c.cluster_id != primary_cluster) {
                secondary_pool.push_back(c);
            }
        }
        if (static_cast<int32_t>(secondary_pool.size()) >= secondary_needed) {
            // Pick highest cpu_ids from secondary pool (furthest from CPU 0), then order ascending.
            std::sort(secondary_pool.begin(), secondary_pool.end(), [](const AicpuLogicalCpu &a, const AicpuLogicalCpu &b) {
                return a.cpu_id > b.cpu_id;
            });
            secondary_pool.resize(secondary_needed);
            std::sort(secondary_pool.begin(), secondary_pool.end(), [](const AicpuLogicalCpu &a, const AicpuLogicalCpu &b) {
                return a.cpu_id < b.cpu_id;
            });

            auto primary_ordered = buckets[primary_cluster];
            std::sort(primary_ordered.begin(), primary_ordered.end(), [&](int32_t a, int32_t b) {
                return user_cpus[a].cpu_id < user_cpus[b].cpu_id;
            });

            for (int32_t i = 0; i < secondary_needed; ++i) {
                out_allowed_cpus.push_back(secondary_pool[i].cpu_id);
            }
            for (int32_t i = 0; i < primary_take; ++i) {
                out_allowed_cpus.push_back(user_cpus[primary_ordered[i]].cpu_id);
            }
            LOG_INFO(
                "A2A3 AICPU: HDS dual-cluster placement — %d secondary S + (%d primary S + 1 global P in cluster %d)",
                secondary_needed, primary_take - 1, primary_cluster
            );
            return true;
        }
    }

    LOG_WARN(
        "A2A3 AICPU: no single cluster holds %d active threads (user_cpus=%zu); "
        "falling back to cross-cluster selection",
        active_count, user_cpus.size()
    );
    std::vector<AicpuLogicalCpu> ordered = user_cpus;
    std::sort(ordered.begin(), ordered.end(), [](const AicpuLogicalCpu &a, const AicpuLogicalCpu &b) {
        return a.cpu_id < b.cpu_id;
    });
    for (int32_t i = 0; i < active_count; ++i) {
        out_allowed_cpus.push_back(ordered[i].cpu_id);
    }
    return true;
}

}  // namespace simpler::a2a3
