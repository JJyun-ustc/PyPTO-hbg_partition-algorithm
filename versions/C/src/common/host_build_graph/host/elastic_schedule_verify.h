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

#include <utility>

#include "host_build_graph/host/elastic_schedule_graph.h"

namespace simpler::hbg::elastic::planning {

inline bool same_hint(const Hint &a, const Hint &b) {
    return a.role == b.role && a.delta == b.delta && a.band == b.band && a.tile == b.tile && a.cost == b.cost &&
           a.cut == b.cut;
}

inline bool replay_channels(const Model &model, const Flow &flow, const Schedule &plan) {
    const auto &h = plan.header;
    const auto &cycle = plan.critical_cycle;
    if (cycle.empty() || cycle.size() > h.tasks || h.cycle_tokens != 1 || h.cycle_cost != h.rec_mii) return false;
    uint64_t cycle_cost = 0;
    uint16_t previous = kNoTask;
    for (const auto t : cycle) {
        if (t >= h.tasks) return false;
        const auto &pred = model.nodes[t].pred;
        if (previous == kNoTask ? !pred.empty() : std::find(pred.begin(), pred.end(), previous) == pred.end()) {
            return false;
        }
        cycle_cost += flow.latency[t];
        previous = t;
    }
    if (cycle_cost != h.cycle_cost || !flow.next[previous].empty()) return false;
    for (const auto &e : flow.edges) {
        const int64_t finish = e.src < h.tasks ? plan.places[e.src].finish : e.src == flow.exit() ? h.span : 0;
        const int64_t start = e.dst < h.tasks ? plan.places[e.dst].start : e.dst == flow.exit() ? h.span : 0;
        if (finish > start + static_cast<int64_t>(e.distance) * h.ii) return false;
        if (e.logical == UINT8_MAX) continue;
        if (e.src >= h.tasks || e.dst >= h.tasks) return false;
        const int64_t from = plan.places[e.src].hint.delta;
        const int64_t to = plan.places[e.dst].hint.delta;
        // The original delay comes from the role contract, independently of
        // the shell distance. An incorrect retiming can pass physical replay.
        if (e.logical + from - to != e.distance) return false;
        if (finish - from * h.ii > start - to * h.ii + static_cast<int64_t>(e.logical) * h.ii) return false;
    }
    return true;
}

using Interval = std::pair<uint32_t, uint32_t>;

// Replay the emitted reservations on absolute physical coordinates. This
// checker reconstructs parallel lane occupancy without using Calendar state.
inline bool replay_resources(const Model &model, Machine machine, const Schedule &plan) {
    const Header &h = plan.header;
    constexpr size_t kIssueBase = kClusters + kVectors;
    std::vector<std::vector<Interval>> resources(kIssueBase + machine.owners + 1);
    std::array<std::array<std::array<std::vector<Interval>, kMaxRegions>, kLanes>, kMaxOwners> regions;
    size_t index = 0;
    uint32_t span = 0;
    for (uint16_t t = 0; t < h.tasks; ++t) {
        const Node &node = model.nodes[t];
        const Place &p = plan.places[t];
        if (p.path != node.path || p.lane != node.lane || p.blocks != node.blocks || p.region != node.region ||
            p.graph_blocks.first != node.graph_blocks.first || p.graph_blocks.stride != node.graph_blocks.stride ||
            !same_hint(p.hint, node.hint) || p.start >= p.finish || p.finish > h.ii) return false;
        uint32_t start = kMaxTime, finish = 0;
        std::array<uint16_t, kMaxOwners> staged{};
        const bool group = gang(node);
        const uint32_t width = group ? machine.staging_width(node.lane, node.blocks) : 1;
        for (uint32_t b = 0; b < node.blocks; ++b) {
            const Ticket &ticket = plan.audit[index++];
            if (ticket.task != t || ticket.block != b || ticket.lane != p.lane || ticket.start >= ticket.finish ||
                ticket.finish > h.ii || ticket.finish - ticket.start != cost(node) + width - 1) return false;
            const auto s = ticket.owner;
            const auto lane = ticket.lane;
            const auto core = ticket.core;
            start = std::min(start, ticket.start);
            finish = std::max(finish, ticket.finish);
            const Interval use{ticket.start, ticket.finish};
            if (lane == Lane::Control) {
                if (s != machine.owners || core != 0) return false;
                resources.back().push_back(use);
                continue;
            }
            if (s >= machine.owners || (group && ticket.start != p.start)) return false;
            const uint32_t cluster = (lane == Lane::Vector ? core / 2 : core) * machine.owners + s;
            if (cluster >= kClusters) return false;
            if (lane != Lane::Vector) resources[cluster].push_back(use);
            if (lane == Lane::Vector) resources[kClusters + 2 * cluster + core % 2].push_back(use);
            if (lane == Lane::Mix) {
                resources[kClusters + 2 * cluster].push_back(use);
                resources[kClusters + 2 * cluster + 1].push_back(use);
            }
            const uint32_t offset = group ? staged[s]++ : 0;
            if (offset >= width) return false;
            resources[kIssueBase + s].emplace_back(ticket.start + offset, ticket.start + offset + 1);
            if (p.path == Path::Local) regions[s][static_cast<uint8_t>(lane)][p.region].push_back(use);
        }
        if (p.start != start) return false;
        if (node.path == Path::Dynamic) {
            if (p.finish <= finish) return false;
            resources.back().emplace_back(p.finish - 1, p.finish);
        } else if (p.finish != finish) {
            return false;
        }
        span = std::max(span, p.finish);
    }
    if (span != h.span) return false;
    for (auto &uses : resources) {
        std::sort(uses.begin(), uses.end());
        uint32_t free = 0;
        for (const auto &use : uses) {
            if (use.first < free || use.second > h.ii) return false;
            free = use.second;
        }
    }
    for (uint8_t s = 0; s < kMaxOwners; ++s) {
        for (uint8_t l = 0; l < kLanes; ++l) {
            const auto &program = h.programs[s][l];
            for (uint8_t r = 0; r < kMaxRegions; ++r) {
                auto &uses = regions[s][l][r];
                if (uses.empty()) {
                    if (program.credit[r] != 0) return false;
                    continue;
                }
                std::sort(uses.begin(), uses.end());
                std::vector<uint32_t> active;
                size_t peak = 0;
                for (const auto &use : uses) {
                    active.erase(std::remove_if(active.begin(), active.end(), [&](uint32_t end) {
                        return end <= use.first;
                    }), active.end());
                    active.push_back(use.second);
                    peak = std::max(peak, active.size());
                }
                if (program.credit[r] != peak * 2 ||
                    program.credit[r] > 2 * machine.capacity(s, static_cast<Lane>(l))) return false;
            }
        }
    }
    return true;
}

inline bool replay_programs(const Schedule &plan) {
    const Header &h = plan.header;
    size_t code = 0, reservations = 0;
    for (uint8_t s = 0; s < kMaxOwners; ++s) {
        for (uint8_t l = 0; l < kLanes; ++l) {
            const Program &program = h.programs[s][l];
            if (s >= h.schedulers) {
                if (program.count || program.start) return false;
                continue;
            }
            if (program.start != code || code + program.count > h.code_count) return false;
            uint32_t previous_phase = 0;
            uint16_t deadlines = 0;
            for (uint16_t pc = 0; pc < program.count; ++pc) {
                const auto &op = plan.code[code++];
                if (op.task >= h.tasks || !op.count || op.reservation != reservations ||
                    reservations + op.count > h.reservation_count) return false;
                const auto &first = plan.reservations[reservations];
                const auto phase = first.phase;
                const auto &p = plan.places[op.task];
                if (p.hint.delta || h.ii - p.finish - p.suffix < first.duration)
                    deadlines |= static_cast<uint16_t>(1U << p.region);
                if (pc > 0 && phase <= previous_phase) return false;
                previous_phase = phase;
                reservations += op.count;
            }
            if (deadlines != program.deadline_regions) return false;
        }
    }
    if (code != h.code_count || reservations != h.reservation_count) return false;
    std::vector<bool> visited(h.code_count);
    size_t piece = 0, ticket = 0;
    for (uint16_t t = 0; t < h.tasks; ++t) {
        const Place &place = plan.places[t];
        if (place.begin != piece || piece + place.count > h.piece_count || place.count > h.schedulers ||
            (place.path == Path::Local) != (place.count != 0)) return false;
        uint8_t owners = 0;
        uint32_t blocks = 0;
        for (uint8_t i = 0; i < place.count; ++i) {
            const Piece &part = plan.pieces[piece++];
            if (part.owner >= h.schedulers || (owners & (1U << part.owner)) || place.lane >= Lane::Mix) return false;
            owners |= static_cast<uint8_t>(1U << part.owner);
            const Program &program = h.programs[part.owner][static_cast<uint8_t>(place.lane)];
            const auto op_index = program.start + part.pc;
            if (part.pc >= program.count || visited[op_index]) return false;
            visited[op_index] = true;
            const auto &op = plan.code[op_index];
            if (op.task != t || op.begin != blocks || blocks + op.count > place.blocks) return false;
            for (uint16_t j = 0; j < op.count; ++j) {
                const auto &r = plan.reservations[op.reservation + j];
                const auto &use = plan.audit[ticket + blocks + j];
                if (use.owner != part.owner || r.phase != use.start || r.duration != use.finish - use.start ||
                    r.core != use.core || r.stage != place.hint.delta) return false;
                if (j && r.phase <= plan.reservations[op.reservation + j - 1].phase) return false;
            }
            blocks += op.count;
        }
        if (place.owner_mask != owners || (place.path == Path::Local && blocks != place.blocks)) return false;
        ticket += place.blocks;
    }
    return piece == h.piece_count && ticket == plan.audit.size();
}

inline bool replay(const Model &model, Machine machine, const Flow &flow, const Schedule &plan) {
    const Header &h = plan.header;
    if (h.schedulers != machine.owners || h.clusters != kClusters || h.phase != model.phase ||
        h.regions != flow.regions || h.storage_bytes != flow.storage_bytes || h.tasks != model.nodes.size() ||
        h.tasks != plan.places.size() || h.code_count != plan.code.size() || h.piece_count != plan.pieces.size() ||
        h.piece_count != h.code_count || h.reservation_count != plan.reservations.size() ||
        plan.audit.size() != flow.blocks || h.rec_mii != flow.rec_mii || h.res_mii != flow.res_mii ||
        h.window_mii != flow.window_mii || h.ii < h.window_mii || h.ii < std::max(h.rec_mii, h.res_mii) ||
        h.span > h.ii) return false;
    for (uint16_t t = 0; t < h.tasks; ++t) {
        const auto &p = plan.places[t];
        if (p.suffix != flow.tail[t] - flow.latency[t] || p.finish > h.ii || p.suffix > h.ii - p.finish) return false;
    }
    return replay_channels(model, flow, plan) && replay_resources(model, machine, plan) && replay_programs(plan);
}

}  // namespace simpler::hbg::elastic::planning

namespace simpler::hbg::elastic {

inline bool verify_schedule(const Model &model, uint8_t schedulers, const Schedule &plan) {
    const planning::Machine machine{schedulers};
    planning::Flow flow;
    return planning::build_flow(model, machine, flow) && planning::replay(model, machine, flow, plan);
}

}  // namespace simpler::hbg::elastic
