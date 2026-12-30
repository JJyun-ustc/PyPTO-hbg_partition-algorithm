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

#include "host_build_graph/host/elastic_placement.h"
#include "host_build_graph/host/elastic_schedule_calendar.h"
#include "host_build_graph/host/elastic_schedule_verify.h"
#include "host_build_graph/host/release_match.h"

namespace simpler::hbg::elastic::planning {

struct Slice {
    uint32_t first;
    uint16_t count;
    uint16_t piece;
};

inline void emit_programs(const Model &model, const Flow &flow, Machine machine, Schedule &result) {
    Header &header = result.header;
    header.phase = model.phase;
    header.schedulers = machine.owners;
    header.clusters = kClusters;
    header.tasks = flow.entry();
    header.regions = flow.regions;
    header.storage_bytes = flow.storage_bytes;
    header.rec_mii = flow.rec_mii;
    header.res_mii = flow.res_mii;
    header.window_mii = flow.window_mii;
    header.cycle_cost = flow.rec_mii;
    header.cycle_tokens = 1;
    result.critical_cycle = flow.critical;

    // Blocks of the same firing are interchangeable at placement. Numbering
    // after assignment gives each owner one contiguous, non-overlapping slice.
    auto &tickets = result.audit;
    std::sort(tickets.begin(), tickets.end(), [](const Ticket &a, const Ticket &b) {
        return std::tie(a.task, a.owner, a.start, a.core) < std::tie(b.task, b.owner, b.start, b.core);
    });
    std::array<std::array<std::vector<Slice>, kLanes>, kMaxOwners> slices;
    uint32_t first = 0;
    for (uint16_t t = 0; t < header.tasks; ++t) {
        Place &place = result.places[t];
        place.begin = static_cast<uint16_t>(result.pieces.size());
        place.suffix = flow.tail[t] - flow.latency[t];
        const uint32_t end = first + place.blocks;
        for (uint32_t b = first; b < end; ++b) tickets[b].block = static_cast<uint16_t>(b - first);
        if (place.path == Path::Local) {
            for (uint32_t i = first; i < end;) {
                const uint8_t s = tickets[i].owner;
                const uint32_t begin = i;
                while (i < end && tickets[i].owner == s) ++i;
                const auto piece = static_cast<uint16_t>(result.pieces.size());
                auto &program = slices[s][static_cast<uint8_t>(place.lane)];
                program.push_back({begin, static_cast<uint16_t>(i - begin), piece});
                result.pieces.push_back({0, s, 0});
                place.owner_mask |= static_cast<uint8_t>(1U << s);
                ++place.count;
            }
        }
        first = end;
    }
    for (uint8_t s = 0; s < machine.owners; ++s) {
        for (uint8_t l = 0; l < kLanes; ++l) {
            auto &program = header.programs[s][l];
            auto &entries = slices[s][l];
            std::sort(entries.begin(), entries.end(), [&](const Slice &a, const Slice &b) {
                return tickets[a.first].start < tickets[b.first].start;
            });
            program.start = static_cast<uint16_t>(result.code.size());
            std::array<std::vector<std::pair<uint32_t, int>>, kMaxRegions> changes;
            for (const auto &entry : entries) {
                const Ticket &head = tickets[entry.first];
                const Place &place = result.places[head.task];
                result.pieces[entry.piece].pc = program.count++;
                const auto slack = header.ii - place.finish - place.suffix;
                if (place.hint.delta || slack < head.finish - head.start)
                    program.deadline_regions |= static_cast<uint16_t>(1U << place.region);
                const auto offset = static_cast<uint16_t>(result.reservations.size());
                result.code.push_back({head.task, head.block, entry.count, offset});
                for (uint32_t i = entry.first; i < entry.first + entry.count; ++i) {
                    const Ticket &block = tickets[i];
                    // Stage is the logical layer offset. For logical layer k,
                    // the reservation key is (k - stage) * II + phase.
                    result.reservations.push_back({
                        block.start % header.ii, static_cast<uint16_t>(block.finish - block.start), block.core,
                        place.hint.delta
                    });
                    changes[place.region].emplace_back(block.start, 1);
                    changes[place.region].emplace_back(block.finish, -1);
                }
            }
            for (uint8_t r = 0; r < header.regions; ++r) {
                auto &events = changes[r];
                if (events.empty()) continue;
                std::sort(events.begin(), events.end());
                int peak = 0, live = 0;
                for (const auto &change : events) {
                    live += change.second;
                    peak = std::max(peak, live);
                }
                // Each occupied core in the plan can hide one FIN with a
                // second payload. Do not limit an entire multi-core stream
                // to a single pending instruction. The tracker independently
                // checks physical eligibility and PMU restrictions.
                program.credit[r] = static_cast<uint8_t>(2 * peak);
            }
        }
    }
    header.piece_count = static_cast<uint16_t>(result.pieces.size());
    header.code_count = static_cast<uint16_t>(result.code.size());
    header.reservation_count = static_cast<uint16_t>(result.reservations.size());
}

}  // namespace simpler::hbg::elastic::planning

namespace simpler::hbg::elastic {

inline bool schedule(const Model &model, uint8_t schedulers, Schedule &result) {
    result = Schedule{};
    const planning::Machine machine{schedulers};
    planning::Flow flow;
    if (!planning::build_flow(model, machine, flow)) {
        result.diagnostic = "invalid topology, dependency, generation, retiming or resource demand";
        return false;
    }
    if (!planning::find_period(model, flow, machine, result)) {
        result.diagnostic = "no feasible period through the serial upper bound";
        return false;
    }
    planning::pack_programs(model, flow, machine, result);
    if (v2::release_program(model.phase, model.nodes.front().hint)) {
        Schedule reference = result;
        planning::emit_programs(model, flow, machine, reference);
        if (!planning::replay(model, machine, flow, reference) || !v2::optimize(model, flow, machine, result)) {
            result.diagnostic = "V2 projection or matching certificate failed";
            return false;
        }
    }
    planning::emit_programs(model, flow, machine, result);
    if (!planning::replay(model, machine, flow, result)) {
        result = Schedule{};
        result.diagnostic = "resource, channel or local program replay failed";
        return false;
    }
    result.diagnostic = "verified HSDF channels=" + std::to_string(flow.edges.size()) +
                        " rejected periods=" + std::to_string(result.header.conflicts);
    if (flow.storage_bytes == planning::kMaxTime) result.diagnostic += " mutable bytes saturated";
    return true;
}

}  // namespace simpler::hbg::elastic
