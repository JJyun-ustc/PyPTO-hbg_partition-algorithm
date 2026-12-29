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
#include <array>
#include <bitset>
#include <cstdint>
#include <limits>
#include <tuple>
#include <vector>

#include "host_build_graph/host/elastic_model.h"

namespace simpler::hbg::elastic::planning {

constexpr uint8_t kClusters = 24;
constexpr uint8_t kVectors = 2 * kClusters;
constexpr uint32_t kMaxTime = std::numeric_limits<uint32_t>::max();
constexpr uint16_t kNoTask = std::numeric_limits<uint16_t>::max();

inline uint32_t ceil_ratio(uint64_t total, uint32_t units) {
    return static_cast<uint32_t>((total + units - 1) / units);
}

struct Machine {
    uint8_t owners;

    uint8_t capacity(uint8_t owner, Lane lane) const {
        const int clusters = kClusters / owners + (owner < kClusters % owners);
        return static_cast<uint8_t>(lane == Lane::Vector ? 2 * clusters : clusters);
    }

    // One simultaneous block per participating core, or per complete cluster for MIX.
    uint32_t staging_width(Lane lane, uint16_t blocks) const {
        for (uint32_t slots = 1; slots <= kVectors; ++slots) {
            uint32_t assigned = 0;
            for (uint8_t s = 0; s < owners; ++s) assigned += std::min<uint32_t>(slots, capacity(s, lane));
            if (assigned >= blocks) return slots;
        }
        return 0;
    }
};

inline bool gang(const Node &node) { return node.sync_start; }

// A tick represents one S issue opportunity. The defaults are relative estimates;
// cost overrides them in the same units. Readiness always comes from a completion.
inline uint32_t cost(const Node &node) {
    if (node.hint.cost != 0) return node.hint.cost;
    if (node.lane == Lane::Cube) {
        switch (node.hint.role) {
        case Role::Output:
        case Role::ProjectQ:
        case Role::ProjectK:
        case Role::ProjectV: return 4;
        default: break;
        }
    }
    if (node.lane == Lane::Vector) {
        switch (node.hint.role) {
        case Role::SeedQ:
        case Role::SeedKV:
        case Role::InitAttention:
        case Role::Rms:
        case Role::Cast:
        case Role::Residual:
        case Role::Silu: return 1;
        case Role::InitMlp: return 5;
        default: break;
        }
    }
    switch (node.lane) {
    case Lane::Cube: return 8;
    case Lane::Vector: return 6;
    case Lane::Mix: return 59;
    case Lane::Control: return 1;
    }
    return 0;
}

inline bool projection(Role role) {
    return role == Role::ProjectQ || role == Role::ProjectK || role == Role::ProjectV;
}

enum class Channel : uint8_t { Data, Storage, Boundary, Gate };

struct Edge {
    uint16_t src;
    uint16_t dst;
    uint8_t distance;  // Tokens in shell coordinates, including any retiming.
    Channel channel;
    // Independent specification in logical layer coordinates. Physical
    // allocation fences, the outer gate and artificial vertices have no layer.
    uint8_t logical{UINT8_MAX};
};

inline uint8_t original_delay(const Hint &src, const Hint &dst) {
    if (src.cut == UINT8_MAX || dst.cut == UINT8_MAX) return UINT8_MAX;
    if (src.role == Role::Residual && (init_role(dst.role) || projection(dst.role))) return 1;
    if (attention_role(src.role) && (dst.role == Role::SeedQ || dst.role == Role::SeedKV)) return 1;
    return 0;
}

using TaskSet = std::bitset<kMaxTasks>;

struct Flow {
    std::vector<Edge> edges;
    std::vector<std::vector<uint16_t>> next;
    std::vector<uint16_t> order;
    std::vector<uint32_t> latency;
    std::vector<uint32_t> earliest;  // cycle-ratio certificate, including ENTRY and EXIT
    std::vector<uint32_t> release;
    std::vector<uint32_t> tail;
    std::vector<uint16_t> critical;
    uint32_t rec_mii{0};
    uint32_t res_mii{0};
    uint32_t window_mii{0};
    uint32_t upper{0};
    uint32_t storage_bytes{0};
    uint32_t blocks{0};
    uint8_t regions{0};

    uint16_t entry() const { return static_cast<uint16_t>(next.size()); }
    uint16_t exit() const { return static_cast<uint16_t>(next.size() + 1); }
};

// Each connected byte range holds a generation credit until all maximal users
// have retired. Its next writers are the minimal writers in the dependency DAG.
// Explicit same-shell edges remain authoritative for manual atomic reductions.
inline bool storage_channels(const Model &model, const std::vector<TaskSet> &before, Flow &flow) {
    struct Segment {
        uint32_t alias;
        uint64_t begin;
        uint64_t end;
        uint16_t task;
        bool write;
        uint8_t generations;
    };
    std::vector<Segment> segments;
    const auto n = flow.entry();
    for (uint16_t t = 0; t < n; ++t) {
        for (const auto &a : model.nodes[t].accesses) {
            if (a.begin >= a.end || !a.generations || a.generations > 2) return false;
            segments.push_back({a.alias, a.begin, a.end, t, a.write, a.generations});
        }
    }
    if (segments.empty()) return true;
    std::vector<TaskSet> after(n);
    for (auto it = flow.order.rbegin(); it != flow.order.rend(); ++it) {
        for (const auto v : flow.next[*it]) {
            after[*it] |= after[v];
            after[*it].set(v);
        }
    }
    std::sort(segments.begin(), segments.end(), [](const Segment &a, const Segment &b) {
        return std::tie(a.alias, a.begin, a.end) < std::tie(b.alias, b.begin, b.end);
    });
    std::array<std::vector<TaskSet>, 2> reuse{std::vector<TaskSet>(n), std::vector<TaskSet>(n)};
    for (size_t i = 0; i < segments.size();) {
        const auto &first = segments[i];
        uint64_t end = first.end;
        uint8_t generations = first.generations;
        TaskSet users, writers;
        const size_t first_index = i;
        do {
            const auto &seg = segments[i++];
            end = std::max(end, seg.end);
            generations = std::min(generations, seg.generations);
            users.set(seg.task);
            if (seg.write) writers.set(seg.task);
        } while (i < segments.size() && segments[i].alias == first.alias && segments[i].begin < end);
        if (writers.none()) continue;
        // Read-only weights have no generation to reclaim. UINT32_MAX means
        // the union of mutable ranges exceeds the representable byte count.
        const uint64_t length = end - first.begin;
        flow.storage_bytes += static_cast<uint32_t>(std::min<uint64_t>(length, kMaxTime - flow.storage_bytes));
        if (i == first_index + 1) {
            reuse[generations - 1][first.task].set(first.task);
            continue;
        }
        TaskSet acquire;
        for (size_t j = first_index; j < i; ++j) {
            const auto t = segments[j].task;
            if (writers[t] && (before[t] & writers).none()) acquire.set(t);
        }
        for (size_t j = first_index; j < i; ++j) {
            const auto t = segments[j].task;
            if ((after[t] & users).none()) reuse[generations - 1][t] |= acquire;
        }
    }
    for (uint16_t t = 0; t < n; ++t) {
        if (reuse[0][t].none() && reuse[1][t].none()) continue;
        for (uint16_t u = 0; u < n; ++u) {
            if (reuse[0][t][u]) flow.edges.push_back({t, u, 1, Channel::Storage});
            else if (reuse[1][t][u]) flow.edges.push_back({t, u, 2, Channel::Storage});
        }
    }
    return true;
}

inline bool layer_channels(const Model &model, const std::vector<TaskSet> &before, Flow &flow) {
    if (model.phase != Phase::Steady && !(model.phase == Phase::Once && model.nodes.front().hint.cut == 0))
        return true;
    const auto n = flow.entry();
    TaskSet attention, seed_q, seed_kv;
    std::array<TaskSet, 5> residual;
    for (uint16_t t = 0; t < n; ++t) {
        const Hint &h = model.nodes[t].hint;
        if (attention_role(h.role)) attention.set(t);
        if (h.role == Role::SeedQ && h.delta == 1) seed_q.set(t);
        if (h.role == Role::SeedKV && h.delta == 1) seed_kv.set(t);
        if (h.role == Role::Residual && h.band < residual.size()) residual[h.band].set(t);
    }
    for (uint16_t t = 0; t < n; ++t) {
        const Hint &h = model.nodes[t].hint;
        if ((h.role == Role::SeedQ || h.role == Role::SeedKV) && !h.delta && h.cut != UINT8_MAX) {
            for (uint16_t u = 0; u < n; ++u) {
                if (attention[u]) flow.edges.push_back({u, t, 1, Channel::Storage, 1});
            }
        }
        if (seed_q[t] || seed_kv[t]) {
            if (attention.none() || (before[t] & attention) != attention) return false;
            for (uint16_t u = 0; u < n; ++u) {
                if (attention[u]) flow.edges.push_back({u, t, 0, Channel::Storage, 1});
            }
        }
        if (init_role(h.role) && h.delta == 1) {
            if (attention.none() || (before[t] & attention) != attention) return false;
            for (uint16_t u = 0; u < n; ++u) {
                if (attention[u]) flow.edges.push_back({t, u, 1, Channel::Data, 0});
            }
        }
        if (projection(h.role) && h.delta == 1) {
            const auto &seed = h.role == Role::ProjectQ ? seed_q : seed_kv;
            if (h.band >= residual.size() || (before[t] & residual[h.band]).none() || (before[t] & seed).none()) {
                return false;
            }
            for (uint16_t u = 0; u < n; ++u) {
                if (attention[u]) flow.edges.push_back({t, u, 1, Channel::Data, 0});
            }
        }
        if (h.role == Role::Residual) {
            for (uint16_t u = 0; u < n; ++u) {
                const auto &v = model.nodes[u].hint;
                if (init_role(v.role) && v.delta) {
                    if (!before[u][t]) return false;
                    // DCR finishes the next hidden band and the last use of this
                    // MLP arena before a carried initialization overwrites it.
                    const auto channel = v.role == Role::Rms ? Channel::Data : Channel::Storage;
                    flow.edges.push_back({t, u, 0, channel, 1});
                    const uint8_t reuse = v.role == Role::Rms ? 1 : 0;
                    flow.edges.push_back({u, t, static_cast<uint8_t>(1 + reuse), Channel::Storage, reuse});
                } else if ((v.role == Role::InitMlp || v.role == Role::InitAttention) && v.cut != UINT8_MAX) {
                    flow.edges.push_back({t, u, 1, Channel::Storage, 1});
                } else if (projection(v.role) && v.cut != UINT8_MAX) {
                    // DCR writes next_normed. A local full projection needs all
                    // bands, a cyclic slice needs just its own band.
                    if (v.delta && v.band != h.band) continue;
                    if (v.delta && !before[u][t]) return false;
                    if (!v.delta) flow.edges.push_back({t, u, 1, Channel::Data, 1});
                    flow.edges.push_back({u, t, static_cast<uint8_t>(1 + v.delta), Channel::Storage, 1});
                } else if (v.role == Role::Rms || v.role == Role::Join ||
                           (v.role == Role::Cast && (v.band == h.band || v.band == 255))) {
                    flow.edges.push_back({t, u, 1, Channel::Data, 1});
                    // The two hidden-state slots alternate across shells.
                    flow.edges.push_back({u, t, 1, Channel::Storage, 1});
                }
            }
        }
    }
    return true;
}

// With EXIT(k) -> ENTRY(k+1), a longest zero-distance path plus that gate
// realizes a one-token cycle. Feasible potentials for *every* edge give a
// matching upper bound: summing them around any cycle cancels the potentials.
// Thus the exact maximum cycle ratio needs one DAG pass and a certificate check.
inline bool recurrences(const Model &model, Flow &flow) {
    const uint16_t n = flow.entry();
    flow.earliest.resize(n + 2);
    flow.tail.resize(n);
    std::vector<uint16_t> parent(n, kNoTask);
    uint16_t last = kNoTask;
    for (const auto t : flow.order) {
        for (const auto u : model.nodes[t].pred) {
            const uint32_t finish = flow.earliest[u] + flow.latency[u];
            if (finish > flow.earliest[t]) {
                parent[t] = u;
                flow.earliest[t] = finish;
            }
        }
        const uint32_t finish = flow.earliest[t] + flow.latency[t];
        if (finish > flow.rec_mii) {
            flow.rec_mii = finish;
            last = t;
        }
    }
    flow.earliest[flow.exit()] = flow.rec_mii;
    for (const auto &e : flow.edges) {
        const uint64_t finish = static_cast<uint64_t>(flow.earliest[e.src]) + flow.latency[e.src];
        if (finish > flow.earliest[e.dst] + static_cast<uint64_t>(e.distance) * flow.rec_mii) return false;
    }
    for (auto t = last; t != kNoTask; t = parent[t]) flow.critical.push_back(t);
    std::reverse(flow.critical.begin(), flow.critical.end());
    for (auto it = flow.order.rbegin(); it != flow.order.rend(); ++it) {
        uint32_t suffix = 0;
        for (const auto v : flow.next[*it]) suffix = std::max(suffix, flow.tail[v]);
        flow.tail[*it] = suffix + flow.latency[*it];
    }
    return !flow.critical.empty();
}

struct Demand {
    uint64_t cube{0}, vector{0}, issue{0}, resolve{0};

    void add(const Demand &other) {
        cube += other.cube;
        vector += other.vector;
        issue += other.issue;
        resolve += other.resolve;
    }

    uint32_t bound(Machine machine) const {
        return std::max({ceil_ratio(cube, kClusters), ceil_ratio(vector, kVectors),
                         ceil_ratio(issue, machine.owners), static_cast<uint32_t>(resolve)});
    }
};

// All strict ancestors must finish before a task starts. All strict
// descendants must fit after it. Both sets include shared descendants
// only once even at a reconverging join. Apply their resource bounds
// to release dates and to the suffix protected by each PC's deadline.
// This is a separate bound from the cycle ratio of the token graph.
inline void bound_windows(
    const Model &model, Machine machine, const std::vector<TaskSet> &before,
    const std::vector<Demand> &work, Flow &flow
) {
    flow.release = flow.earliest;
    std::vector<Demand> after(flow.entry());
    for (auto t : flow.order) {
        Demand prefix;
        for (uint16_t u = 0; u < flow.entry(); ++u) {
            if (!before[t][u]) continue;
            prefix.add(work[u]);
            after[u].add(work[t]);
        }
        auto &release = flow.release[t];
        release = std::max(release, prefix.bound(machine));
        for (auto u : model.nodes[t].pred)
            release = std::max(release, flow.release[u] + flow.latency[u]);
    }
    for (auto it = flow.order.rbegin(); it != flow.order.rend(); ++it) {
        uint32_t suffix = after[*it].bound(machine);
        for (auto v : flow.next[*it]) suffix = std::max(suffix, flow.tail[v]);
        flow.tail[*it] = suffix + flow.latency[*it];
        flow.window_mii = std::max(flow.window_mii, flow.release[*it] + flow.tail[*it]);
    }
}

inline bool build_flow(const Model &model, Machine machine, Flow &flow) {
    if (machine.owners != 3 && machine.owners != 5) return false;
    if (model.phase <= Phase::Native || model.phase > Phase::Once || model.nodes.empty() ||
        model.nodes.size() > kMaxTasks) return false;
    const auto n = static_cast<uint16_t>(model.nodes.size());
    flow.next.resize(n);
    flow.latency.resize(n + 2);
    std::vector<uint16_t> degree(n);
    uint64_t serial = 0;
    Demand total;
    std::vector<Demand> work(n);
    for (uint16_t t = 0; t < n; ++t) {
        const Node &node = model.nodes[t];
        if (node.lane > Lane::Control || node.path > Path::Control || node.hint.role > Role::Join ||
            node.region >= kMaxRegions || node.blocks == 0 || node.hint.delta > 1 ||
            (node.hint.delta != 0 && model.phase != Phase::Steady) ||
            (node.lane == Lane::Control) != (node.path == Path::Control) ||
            ((gang(node) || node.lane == Lane::Mix) && node.path != Path::Dynamic)) return false;
        if (!node.graph_blocks.valid(node.blocks, node.sync_start || node.lane == Lane::Mix ||
                                                 node.lane == Lane::Control) ||
            !valid_projection(node.hint, node.graph_blocks, node.blocks)) return false;
        flow.blocks += node.blocks;
        if (flow.blocks > kNoTask) return false;
        flow.regions = std::max(flow.regions, static_cast<uint8_t>(node.region + 1));
        const uint32_t ticks = cost(node);
        if (node.lane == Lane::Control) {
            if (node.blocks != 1) return false;
            flow.latency[t] = ticks;
            work[t].resolve = ticks;
            serial += ticks;
        } else {
            const uint32_t lanes = node.lane == Lane::Vector ? kVectors : kClusters;
            const uint32_t p = node.path == Path::Dynamic ? 1U : 0U;
            const uint32_t staging = gang(node) ? machine.staging_width(node.lane, node.blocks) :
                                                 ceil_ratio(node.blocks, machine.owners);
            if (staging == 0) return false;
            const uint32_t held = ticks + (gang(node) ? staging - 1 : 0);
            flow.latency[t] = std::max(ticks * ceil_ratio(node.blocks, lanes), ticks + staging - 1) + p;
            if (node.lane != Lane::Vector) work[t].cube = static_cast<uint64_t>(held) * node.blocks;
            if (node.lane != Lane::Cube) {
                work[t].vector = static_cast<uint64_t>(held) * node.blocks * (node.lane == Lane::Mix ? 2 : 1);
            }
            work[t].issue = node.blocks;
            work[t].resolve = p;
            serial += static_cast<uint64_t>(ticks) * node.blocks + p;
        }
        total.add(work[t]);
        TaskSet seen;
        for (const uint16_t u : node.pred) {
            if (u >= n || u == t || seen[u]) return false;
            seen.set(u);
            ++degree[t];
            flow.next[u].push_back(t);
            const auto logical = original_delay(model.nodes[u].hint, node.hint);
            flow.edges.push_back({u, t, 0, Channel::Data, logical});
        }
        if (degree[t] == 0) {
            flow.order.push_back(t);
            flow.edges.push_back({flow.entry(), t, 0, Channel::Boundary});
        }
    }
    if (serial >= kMaxTime) return false;
    flow.upper = static_cast<uint32_t>(serial);
    flow.res_mii = total.bound(machine);
    std::vector<TaskSet> before(n);
    for (size_t i = 0; i < flow.order.size(); ++i) {
        const uint16_t u = flow.order[i];
        if (flow.next[u].empty()) flow.edges.push_back({u, flow.exit(), 0, Channel::Boundary});
        for (uint16_t v : flow.next[u]) {
            before[v] |= before[u];
            before[v].set(u);
            if (--degree[v] == 0) flow.order.push_back(v);
        }
    }
    if (flow.order.size() != n) return false;
    flow.edges.push_back({flow.exit(), flow.entry(), 1, Channel::Gate});
    if (!layer_channels(model, before, flow) || !storage_channels(model, before, flow) || !recurrences(model, flow))
        return false;
    bound_windows(model, machine, before, work, flow);
    return flow.window_mii <= flow.upper;
}

}  // namespace simpler::hbg::elastic::planning
