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
#include <cstring>
#include <map>
#include <tuple>
#include <vector>
#include "host_build_graph/release_image.h"
#include "host_build_graph/host/elastic_model.h"
#include "host_build_graph/host/release_policy.h"

namespace simpler::hbg::elastic::v2 {

struct GroupBuilder {
    std::vector<uint16_t> members;
    std::vector<uint16_t> pred;
    std::map<unsigned, uint64_t> masks;
};

inline bool compile_release(const Model &model, const Schedule &schedule, std::vector<std::byte> &binary) {
    using Key = std::tuple<Lane, uint8_t, uint16_t, std::vector<uint16_t>>;
    const auto &h = schedule.header;
    const auto n = model.nodes.size();
    if (n < 2 || n > kMaxTasks || n != h.tasks || model.nodes[0].lane != Lane::Mix ||
        !model.nodes[0].sync_start || !model.nodes[0].pred.empty() || model.nodes[0].blocks != 24 ||
        model.nodes[0].hint.role != Role::PipelinedAttention || binary.size() < sizeof(Header)) return false;
    const char mode = policy();
    std::vector<ArcRow> row(n);
    row[0].group = kNone;
    std::vector<GroupBuilder> builders;
    std::map<Key, uint16_t> index;
    std::vector<std::vector<uint16_t>> outgoing(n);
    uint32_t edges = 0;
    for (uint16_t t = 1; t < n; ++t) {
        const auto &node = model.nodes[t];
        if (node.path != Path::Local || node.lane >= Lane::Mix || node.sync_start ||
            node.pred.empty() || !node.blocks || node.blocks > 16) return false;
        auto pred = node.pred;
        std::sort(pred.begin(), pred.end());
        if (pred.back() >= t || std::adjacent_find(pred.begin(), pred.end()) != pred.end()) return false;
        edges += pred.size();
        const auto inserted = index.emplace(Key{node.lane, node.hint.delta, mode == 'S' ? t : 0, pred},
                                            static_cast<uint16_t>(builders.size()));
        const uint16_t id = inserted.first->second;
        if (inserted.second) {
            builders.emplace_back();
            builders.back().pred = pred;
            for (auto u : pred) outgoing[u].push_back(id);
        }
        builders[id].members.push_back(t);
        row[t].group = id;
    }
    std::vector<uint16_t> targets;
    for (uint16_t t = 0; t < n; ++t) {
        auto &use = outgoing[t];
        if (targets.size() + use.size() > UINT16_MAX) return false;
        row[t].first = static_cast<uint16_t>(targets.size());
        row[t].count = static_cast<uint16_t>(use.size());
        targets.insert(targets.end(), use.begin(), use.end());
    }
    std::vector<Ticket> tickets;
    for (const auto &r : schedule.audit) if (r.task) tickets.push_back(r);
    if (tickets.size() != h.reservation_count || tickets.size() > kMaxTasks * kMaxOwners * kLanes) return false;
    std::sort(tickets.begin(), tickets.end(), [](const Ticket &a, const Ticket &b) {
        return std::tie(a.owner, a.lane, a.start, a.task, a.block) <
               std::tie(b.owner, b.lane, b.start, b.task, b.block);
    });
    std::vector<Block> blocks;
    Release spec{};
    spec.version = kReleaseVersion;
    spec.mode = mode;
    spec.probe = probe();
    for (uint8_t s = 0; s < h.schedulers; ++s) {
        for (uint8_t lane = 0; lane < kLanes; ++lane) {
            auto &stream = spec.streams[s][lane];
            stream.first = static_cast<uint16_t>(blocks.size());
            while (blocks.size() < tickets.size()) {
                const auto &r = tickets[blocks.size()];
                if (r.owner != s || r.lane != static_cast<Lane>(lane)) break;
                if (r.task >= n || r.block >= model.nodes[r.task].blocks || stream.count >= kMaxTasks) return false;
                auto &builder = builders[row[r.task].group];
                const unsigned pc = stream.count++;
                const unsigned key = (s * kLanes + lane) * kWordCount + pc / 64;
                builder.masks[key] |= uint64_t{1} << (pc & 63);
                blocks.push_back({r.task, static_cast<uint8_t>(r.block), r.core});
            }
        }
    }
    if (blocks.size() != tickets.size()) return false;
    std::vector<Group> groups;
    std::vector<uint16_t> members;
    std::vector<Word> posts;
    uint32_t check = 0;
    for (const auto &g : builders) {
        if (g.members.empty() || g.masks.empty() || (mode == 'S' && g.members.size() != 1)) return false;
        groups.push_back({g.members.back(), static_cast<uint16_t>(members.size()),
                          static_cast<uint16_t>(g.members.size()), static_cast<uint16_t>(g.pred.size()),
                          static_cast<uint16_t>(posts.size()), static_cast<uint16_t>(g.masks.size())});
        check += g.pred.size() * g.members.size();
        members.insert(members.end(), g.members.begin(), g.members.end());
        for (const auto &m : g.masks) {
            const auto key = m.first;
            posts.push_back({m.second, static_cast<uint8_t>(key / (kWordCount * kLanes)),
                             static_cast<uint8_t>((key / kWordCount) % kLanes),
                             static_cast<uint8_t>(key % kWordCount), 0, 0});
        }
    }
    if (check != edges || members.size() != n - 1) return false;
    spec.tasks = static_cast<uint16_t>(n);
    spec.groups = static_cast<uint16_t>(groups.size());
    spec.arcs = static_cast<uint16_t>(targets.size());
    spec.posts = static_cast<uint16_t>(posts.size());
    spec.blocks = static_cast<uint16_t>(blocks.size());
    // Geometry is an admission check for this decoder, not an inferred
    // fallback. Change the frontend contract before adding other bodies.
    const bool steady = model.phase == Phase::Steady;
    const bool width1 = fine(mode);
    const uint16_t expected_tasks = (width1 ? 309 : 199) - (steady ? 0 : 20);
    const uint16_t expected_edges = (width1 ? 589 : 479) - (steady ? 0 : 47);
    const uint16_t expected_groups = mode == 'S' ? expected_tasks - 1 : (width1 ? 63 : 52) - (steady ? 0 : 12);
    const uint16_t expected_arcs = mode == 'S' ? expected_edges : (width1 ? 331 : 210) - (steady ? 0 : 26);
    if (spec.tasks != expected_tasks || edges != expected_edges || spec.groups != expected_groups ||
        spec.arcs != expected_arcs || spec.blocks != (steady ? 408 : 333)) {
        std::fprintf(stderr, "[V2] geometry mismatch %c phase=%u n=%u e=%u q=%u a=%u b=%u\n", mode,
                     static_cast<unsigned>(model.phase), spec.tasks, edges, spec.groups, spec.arcs, spec.blocks);
        return false;
    }
    const Layout l(spec);
    const auto start = (binary.size() + 7U) & ~size_t(7);
    if (start + l.size > UINT32_MAX) return false;
    spec.bytes = static_cast<uint32_t>(l.size);
    binary.resize(start + l.size);
    std::byte *out = binary.data() + start;
    std::memcpy(out, &spec, sizeof(spec));
    auto append = [out](size_t offset, const auto &a) {
        if (!a.empty()) std::memcpy(out + offset, a.data(), sizeof(a[0]) * a.size());
    };
    append(l.rows, row);
    append(l.groups, groups);
    append(l.members, members);
    append(l.dst, targets);
    append(l.blocks, blocks);
    append(l.posts, posts);
    Header header;
    std::memcpy(static_cast<void *>(&header), binary.data(), sizeof(header));
    header.release_offset = static_cast<uint32_t>(start);
    header.bytes = static_cast<uint32_t>(binary.size());
    std::memcpy(binary.data(), &header, sizeof(header));
    return true;
}
}  // namespace simpler::hbg::elastic::v2
