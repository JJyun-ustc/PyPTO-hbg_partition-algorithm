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

#include <array>
#include <cassert>
#include <iostream>
#include <utility>
#include <vector>

#include "host_build_graph/host/elastic_ir_builder.h"
#include "host_build_graph/host/elastic_schedule.h"

namespace {
using namespace simpler::hbg::elastic;
using Ids = std::vector<uint16_t>;
constexpr uint8_t none = UINT8_MAX;

uint16_t add(Model &m, Hint h, Lane lane, uint16_t count, Ids pred = {}) {
    const auto id = static_cast<uint16_t>(m.nodes.size());
    Node task;
    task.lane = lane;
    task.path = lane == Lane::Mix ? Path::Dynamic : Path::Local;
    task.blocks = count;
    task.hint = h;
    task.pred = std::move(pred);
    task.sync_start = lane == Lane::Mix;
    m.nodes.push_back(std::move(task));
    return id;
}

// Construct an independent model of the generated decoder, including all
// chunk tails. Kernel identities and recording order are irrelevant here.
Model decoder(uint8_t cut, Phase phase) {
    Model m{phase, {}};
    const bool first = phase == Phase::Prologue;
    const bool carry = phase == Phase::Steady;
    const bool ahead_q = (cut & 1) != 0;
    const bool ahead_i = (cut & 2) != 0;
    constexpr std::array<Role, 3> projects{Role::ProjectQ, Role::ProjectK, Role::ProjectV};
    Ids local;
    if (first == ahead_i) {
        for (auto r : {Role::InitMlp, Role::Rms, Role::InitAttention})
            local.push_back(add(m, {r}, Lane::Vector, 1));
    }
    if (first == ahead_q) {
        const auto q = add(m, {Role::SeedQ}, Lane::Vector, 1);
        const auto kv = add(m, {Role::SeedKV}, Lane::Vector, 1);
        for (auto r : projects)
            local.push_back(add(m, {r}, Lane::Cube, r == Role::ProjectQ ? 50 : 10, {r == Role::ProjectQ ? q : kv}));
    }
    if (!first) {
        const auto mix = add(m, {Role::PipelinedAttention}, Lane::Mix, 24, local);
        uint16_t q = 0, kv = 0;
        if (carry && ahead_q) {
            q = add(m, {Role::SeedQ, 1}, Lane::Vector, 1, {mix});
            kv = add(m, {Role::SeedKV, 1}, Lane::Vector, 1, {mix});
        }
        Ids out, cast, silu, dcr;
        for (uint8_t c = 0; c < 5; ++c) out.push_back(add(m, {Role::Output, 0, c}, Lane::Cube, 10, {mix}));
        for (uint8_t c = 0; c < 5; ++c) cast.push_back(add(m, {Role::Cast, 0, c}, Lane::Vector, 1, {out[c]}));
        const auto join = add(m, {Role::Join}, Lane::Vector, 1, out);
        for (uint8_t k = 0; k < 17; k += 3) {
            const auto width = std::min<uint8_t>(3, 17 - k);
            Ids deps{join};
            for (uint8_t c = 0; c < 5; ++c) {
                for (auto r : {Role::Gate, Role::Up})
                    deps.push_back(add(m, {r, 0, c, k}, Lane::Cube, width, {cast[c]}));
            }
            for (uint8_t b = k; b < k + width; ++b)
                silu.push_back(add(m, {Role::Silu, 0, none, b}, Lane::Vector, 1, deps));
        }
        std::array<Ids, 5> parts;
        for (uint8_t c = 0; c < 5; ++c) {
            for (uint8_t k = 0; k < 17; ++k)
                parts[c].push_back(add(m, {Role::Down, 0, c, k}, Lane::Cube, 1, {silu[k]}));
        }
        for (uint8_t c = 0; c < 5; ++c) {
            dcr.push_back(add(m, {Role::Residual, 0, c}, Lane::Vector, 1, parts[c]));
            m.nodes.back().accesses.push_back({1, c * 1024U, (c + 1) * 1024U, true, 2});
        }
        if (carry && ahead_i) {
            for (auto r : {Role::InitMlp, Role::Rms, Role::InitAttention})
                add(m, {r, 1}, Lane::Vector, 1, dcr);
        }
        if (carry && ahead_q) {
            for (auto r : projects) {
                for (uint8_t c = 0; c < 5; ++c) {
                    const auto seed = r == Role::ProjectQ ? q : kv;
                    add(m, {r, 1, c, 0}, Lane::Cube, r == Role::ProjectQ ? 10 : 2, {seed, dcr[c]});
                    m.nodes.back().graph_blocks = {c, 5};
                }
            }
        }
    }
    for (auto &n : m.nodes) n.hint.cut = cut;
    return m;
}

void validate_cut(uint8_t cut, Phase phase) {
    Model m = decoder(cut, phase);
    std::vector<ir_detail::Row> rows(m.nodes.size());
    std::vector<std::byte> binary;
    assert(ir_detail::build(m, rows, 0, binary));
    const auto &ir = *reinterpret_cast<const Ir *>(binary.data());
    const bool steady = phase == Phase::Steady;
    const uint32_t advanced = ((cut & 1) ? 72 : 0) + ((cut & 2) ? 3 : 0);
    if (cut == 3 && steady) {
        assert(ir.task_count == 199 && ir.edge_count == 479);
        assert(ir.threshold(176) == 17 && ir.threshold(198) == 2);
    }
    for (uint8_t s : {3, 5}) {
        planning::Flow flow;
        Schedule p;
        assert(planning::build_flow(m, {s}, flow));
        assert(schedule(m, s, p) && verify_schedule(m, s, p));
        auto bad = p;
        ++bad.places[0].suffix;
        assert(!verify_schedule(m, s, bad));
        uint32_t physical = 0, moved = 0;
        for (const auto &place : p.places) {
            physical += place.blocks * (place.lane == Lane::Mix ? 3 : 1);
            moved += place.hint.delta * place.blocks;
        }
        assert(physical == (phase == Phase::Prologue ? advanced : phase == Phase::Drain ? 480 - advanced : 480));
        assert(moved == (steady ? advanced : 0));
        if (steady && cut == 3) {
            Schedule reference;
            assert(planning::find_period(m, flow, {s}, reference));
            planning::emit_programs(m, flow, {s}, reference);
            assert(verify_schedule(m, s, reference));
            assert(p.header.ii == reference.header.ii && p.saved_pcs > 0);
            assert(reference.code.size() == p.code.size() + p.saved_pcs);
            auto physical_calendar = [](const Schedule &table) {
                using Key = std::tuple<Lane, uint8_t, uint8_t, uint32_t, uint32_t, uint8_t>;
                std::vector<Key> slots;
                for (const auto &b : table.audit)
                    slots.emplace_back(b.lane, b.owner, b.core, b.start, b.finish, table.places[b.task].region);
                std::sort(slots.begin(), slots.end());
                return slots;
            };
            assert(physical_calendar(p) == physical_calendar(reference));
            std::cout << "S=" << int(s) << " II=" << p.header.ii << " pc=" << reference.code.size()
                      << " -> " << p.code.size() << " identical calendar\n";
            assert(std::any_of(flow.edges.begin(), flow.edges.end(), [](const auto &e) {
                return e.channel == planning::Channel::Storage && e.src == 176 && e.dst == 176 && e.distance == 2;
            }));
            auto e = std::find_if(flow.edges.begin(), flow.edges.end(), [](const auto &edge) {
                return edge.src == 176 && edge.dst == 184 && edge.logical == 1;
            });
            assert(e != flow.edges.end() && e->distance == 0);
            e->logical = 0;
            assert(!planning::replay_channels(m, flow, p));
            for (uint8_t owner = 0; owner < s; ++owner) {
                auto &program = p.header.programs[owner][0];
                assert(program.count);
                auto &credit = program.credit[p.places[p.code[program.start].task].region];
                assert(credit != 0);
                --credit;
                assert(!verify_schedule(m, s, p));
                ++credit;
            }
        }
    }
}

void invalid_decode() {
    auto good = decoder(3, Phase::Steady);
    auto m = good;
    m.nodes[24].pred.erase(m.nodes[24].pred.begin());
    assert(m.nodes[24].hint.role == Role::Silu && !ir_detail::valid_decode(m));
    m = good;
    m.nodes.back().graph_blocks = {0, 5};
    Schedule p;
    assert(!ir_detail::valid_decode(m) && !schedule(m, 5, p));
    m = good;
    m.nodes[14].graph_blocks = {0, 2};
    assert(!ir_detail::valid_decode(m) && !schedule(m, 3, p));
    for (auto branch : {Role::Gate, Role::Up, Role::Silu}) {
        m = good;
        for (auto &node : m.nodes) if (node.hint.role == branch) node.hint.role = Role::Ordinary;
        assert(!ir_detail::valid_decode(m));
    }
    m = good;
    m.nodes[181].pred.pop_back();
    assert(!ir_detail::valid_decode(m));
    m = decoder(3, Phase::Prologue);
    m.nodes.back().graph_blocks = {0, 5};
    assert(!ir_detail::valid_decode(m));
    m = decoder(2, Phase::Drain);
    m.nodes[5].pred.clear();
    assert(!ir_detail::valid_decode(m));
    m = decoder(0, Phase::Once);
    m.nodes[0].hint.cut = 1;
    assert(!ir_detail::valid_decode(m));
}

// A different initiation interval changes priorities, not just the header.
void calendar_sensitivity(uint8_t s) {
    Model m{Phase::Steady, {}};
    add(m, {Role::Attention, 0, none, none, 1}, Lane::Mix, 1);
    add(m, {Role::SeedQ, 1, none, none, 1}, Lane::Vector, 1, {0});
    add(m, {Role::Residual, 0, 0, none, 1}, Lane::Vector, 1, {0});
    add(m, {Role::ProjectQ, 1, 0, 0, 1}, Lane::Cube, 1, {1, 2});
    add(m, {Role::Ordinary, 0, none, none, 3}, Lane::Cube, s, {1, 2});
    planning::Flow flow;
    assert(planning::build_flow(m, {s}, flow));
    for (uint32_t ii : {6, 12}) {
        Schedule p;
        planning::Calendar calendar(m, flow, {s}, ii, p);
        assert(calendar.reserve());
        planning::emit_programs(m, flow, {s}, p);
        assert(verify_schedule(m, s, p));
        assert(p.places[3].start == (ii == 6 ? 4U : 3U));
    }
}
}  // namespace

int main() {
    static_assert(priority_key(2, 3, 0, 5, 10) > priority_key(4, 6, 4, 5, 10));
    static_assert(priority_key(2, 3, 0, 5, 16) < priority_key(4, 6, 4, 5, 16));
    static_assert(advance_progress(1, 4, 10) == 5 && advance_progress(10, 3, 10) == 10);
    validate_cut(0, Phase::Once);
    for (uint8_t cut : {1, 2, 3}) {
        for (Phase phase : {Phase::Prologue, Phase::Steady, Phase::Drain}) validate_cut(cut, phase);
    }
    invalid_decode();
    for (uint8_t s : {3, 5}) calendar_sensitivity(s);
    std::cout << "four cuts, 20 schedule replays, 199/479 graph, credit and distance faults, II sensitivity OK\n";
}
