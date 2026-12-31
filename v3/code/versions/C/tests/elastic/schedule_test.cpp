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
#include <cstdlib>
#include <iostream>
#include <utility>

#include "host_build_graph/host/elastic_schedule.h"

namespace {

using namespace simpler::hbg::elastic;

void check(bool ok, const char *what) {
    if (ok) return;
    std::cerr << "FAILED " << what << '\n';
    std::exit(EXIT_FAILURE);
}

uint16_t add(
    Model &model, Lane lane, uint16_t blocks = 1, std::vector<uint16_t> pred = {}, Hint hint = {},
    Path path = Path::Local
) {
    const uint16_t id = static_cast<uint16_t>(model.nodes.size());
    Node node;
    node.lane = lane;
    node.blocks = blocks;
    node.pred = std::move(pred);
    node.hint = hint;
    node.path = lane == Lane::Control ? Path::Control : lane == Lane::Mix ? Path::Dynamic : path;
    node.sync_start = lane == Lane::Mix;
    node.region = static_cast<uint8_t>(static_cast<uint8_t>(hint.role) % kMaxRegions);
    model.nodes.push_back(std::move(node));
    return id;
}

Schedule compile(const Model &model, uint8_t schedulers) {
    Schedule plan;
    if (!schedule(model, schedulers, plan)) {
        std::cerr << plan.diagnostic << '\n';
        check(false, "expected a feasible schedule");
    }
    check(verify_schedule(model, schedulers, plan), "independent replay rejected schedule");
    return plan;
}

void window_bound(uint8_t s) {
    Model m{Phase::Once, {}};
    auto first = add(m, Lane::Vector);
    m.nodes[first].hint.cost = 20;
    for (unsigned j = 0; j < 48; ++j) {
        const auto child = add(m, Lane::Cube, 1, {first});
        m.nodes[child].hint.cost = 10;
    }
    auto p = compile(m, s);
    check(p.header.rec_mii == 30 && p.header.res_mii == 20, "fork lower bounds");
    check(p.header.window_mii == 40 && p.places[first].suffix == 20, "all descendants after fork");
    check(p.header.ii >= p.header.window_mii, "window feasibility");
    auto bad = p;
    bad.header.programs[1][0].deadline_regions ^= 1;
    check(!verify_schedule(m, s, bad), "damaged region policy");
    --p.header.window_mii;
    check(!verify_schedule(m, s, p), "incorrect window certificate");
}

void chain(uint8_t s) {
    Model model;
    model.phase = Phase::Once;
    auto a = add(model, Lane::Cube);
    auto b = add(model, Lane::Control, 1, {a});
    auto c = add(model, Lane::Vector, 1, {b});
    model.nodes[a].hint.cost = 7;
    model.nodes[b].hint.cost = 2;
    model.nodes[c].hint.cost = 4;
    model.nodes[a].accesses = {{1, 0, 64, true}, {3, 0, 8192, false}};
    model.nodes[c].accesses = {{1, 32, 96, false}, {2, 0, 16, true}};
    const auto plan = compile(model, s);
    const auto &h = plan.header;
    check(h.rec_mii == 13 && h.ii == 13 && h.span == 13, "latency bound on serial chain");
    check(h.cycle_tokens == 1 && h.cycle_cost == 13, "gate token");
    check(plan.critical_cycle == std::vector<uint16_t>{a, b, c}, "critical path witness");
    check(h.storage_bytes == 112, "union of mutable alias intervals");
    check(plan.places[b].count == 0 && plan.audit[1].owner == s, "P handles controls");
    check(plan.places[b].finish == plan.places[c].start, "completion-to-issue time");
    planning::Flow flow;
    check(planning::build_flow(model, {s}, flow), "chain flow");
    check(std::any_of(flow.edges.begin(), flow.edges.end(), [&](const planning::Edge &e) {
        return e.src == c && e.dst == a && e.channel == planning::Channel::Storage && e.distance == 1;
    }), "read-before-next-write channel");
    auto bad = plan;
    bad.critical_cycle.erase(bad.critical_cycle.begin() + 1);
    check(!verify_schedule(model, s, bad), "missing middle actor");
    bad = plan;
    --bad.header.ii;
    check(!verify_schedule(model, s, bad), "period below recurrence bound");
    bad = plan;
    bad.places[c].start = 0;
    check(!verify_schedule(model, s, bad), "consumer before producer");
    model.nodes[a].pred = {c};
    check(!schedule(model, s, bad), "zero-token cycle");
    check(bad.places.empty() && !bad.diagnostic.empty(), "failure clears previous schedule");
    model.nodes[a].pred.clear();
    model.nodes[b].pred = {a, a};
    check(!schedule(model, s, bad), "duplicate dependency");
    model.nodes[b].pred = {kMaxTasks};
    check(!schedule(model, s, bad), "unknown producer");
}

void geometry(uint8_t s) {
    for (auto lane : {Lane::Cube, Lane::Vector}) {
        Model model;
        model.phase = Phase::Once;
        const uint8_t width = lane == Lane::Cube ? 1 : 2;
        const uint16_t blocks = static_cast<uint16_t>(24 * width);
        add(model, lane, blocks);
        model.nodes[0].hint.cost = 23;
        const auto plan = compile(model, s);
        const auto &p = plan.places.front();
        check(p.count == s && p.owner_mask == (1U << s) - 1, "every owner receives a slice");
        check(plan.reservations.size() == blocks && plan.code.size() == s, "per-block reservations");
        uint32_t total = 0;
        for (uint8_t owner = 0; owner < s; ++owner) {
            const auto &program = plan.header.programs[owner][static_cast<uint8_t>(lane)];
            const auto &op = plan.code[program.start];
            const auto expected = (s == 3 ? 8 : owner == 4 ? 4 : 5) * width;
            check(op.begin == total && op.count == expected, "round-robin cluster ownership");
            check(program.credit[0] == expected * 2, "one pending slot per occupied core");
            total += op.count;
        }
        check(total == blocks, "all blocks covered");
        auto bad = plan;
        --bad.code.back().begin;
        check(!verify_schedule(model, s, bad), "overlapping slice");
        bad = plan;
        bad.reservations.back().core = static_cast<uint8_t>((s == 3 ? 8 : 4) * width);
        bad.audit.back().core = bad.reservations.back().core;
        check(!verify_schedule(model, s, bad), "nonexistent core of last owner");
        bad = plan;
        bad.pieces[1].owner = bad.pieces[0].owner;
        check(!verify_schedule(model, s, bad), "duplicate owner");
        bad = plan;
        bad.header.programs[0][static_cast<uint8_t>(lane)].credit[0] = 0;
        check(!verify_schedule(model, s, bad), "zero credit");
        bad = plan;
        bad.reservations.back().phase = bad.header.ii - 1;
        check(!verify_schedule(model, s, bad), "reservation crossing shell boundary");
    }
}

void pressure(uint8_t s) {
    Model model;
    model.phase = Phase::Once;
    add(model, Lane::Cube, 24);
    add(model, Lane::Cube, 24);
    auto plan = compile(model, s);
    check(plan.header.res_mii == 16, "aggregate Cube work bound");
    check(plan.header.conflicts > 0 && plan.header.ii > 16, "issue pressure rejects short period");
    const auto &program = plan.header.programs[0][0];
    check(program.count == 2, "two sorted program entries");
    auto bad = plan;
    std::swap(bad.code[program.start], bad.code[program.start + 1]);
    check(!verify_schedule(model, s, bad), "unordered local program");
    bad = plan;
    bad.audit[1].core = bad.audit[0].core;
    bad.reservations[1].core = bad.reservations[0].core;
    check(!verify_schedule(model, s, bad), "double booking physical core");
    bad = plan;
    bad.audit[1].start = bad.audit[0].start;
    bad.audit[1].finish = bad.audit[0].finish;
    bad.reservations[1].phase = bad.reservations[0].phase;
    check(!verify_schedule(model, s, bad), "double booking scheduler");
}

void synchronized(uint8_t s) {
    Model model;
    model.phase = Phase::Once;
    auto x = add(model, Lane::Cube);
    auto y = add(model, Lane::Mix, 24, {x});
    auto z = add(model, Lane::Vector, 48, {y}, {}, Path::Dynamic);
    model.nodes[z].sync_start = true;
    auto p = compile(model, s);
    check(p.code.size() == 1 && p.places[y].count == 0 && p.places[z].count == 0, "gang has no local PC");
    check(p.audit.size() == 73, "one MIX ticket per cluster");
    check(p.places[z].start == p.places[y].finish, "P resolution between gangs");
    for (const auto &ticket : p.audit) {
        if (ticket.task == x) continue;
        check(ticket.start == p.places[ticket.task].start, "simultaneous rendezvous");
        check(ticket.finish + 1 == p.places[ticket.task].finish, "cohort completes before P");
    }
    p.audit[1].start++;
    check(!verify_schedule(model, s, p), "misaligned gang");
    model.nodes[y].blocks = 25;
    check(!schedule(model, s, p), "MIX cannot exceed clusters");
    model.nodes[y].sync_start = false;
    auto waves = compile(model, s);
    check(waves.places[y].finish - waves.places[y].start >= 65, "MIX uses two waves without a sync gate");
    model.nodes[y].sync_start = true;
    model.nodes[y].blocks = 24;
    model.nodes[z].blocks = 49;
    check(!schedule(model, s, p), "sync Vector cannot exceed lanes");
    model.nodes[z].sync_start = false;
    compile(model, s);
}

Model decoder(Phase phase) {
    Model m;
    m.phase = phase;
    if (phase == Phase::Prologue) {
        const auto q = add(m, Lane::Vector, 1, {}, {Role::SeedQ});
        const auto kv = add(m, Lane::Vector, 1, {}, {Role::SeedKV});
        add(m, Lane::Cube, 50, {q}, {Role::ProjectQ});
        add(m, Lane::Cube, 10, {kv}, {Role::ProjectK});
        add(m, Lane::Cube, 10, {kv}, {Role::ProjectV});
        return m;
    }
    const auto rms = add(m, Lane::Vector, 1, {}, {Role::Rms});
    const auto attn = add(m, Lane::Mix, 24, {rms}, {Role::Attention});
    uint16_t q = 0, kv = 0;
    if (phase == Phase::Steady) {
        q = add(m, Lane::Vector, 1, {attn}, {Role::SeedQ, 1});
        kv = add(m, Lane::Vector, 1, {attn}, {Role::SeedKV, 1});
    }
    const auto out = add(m, Lane::Cube, 50, {attn});
    std::vector<uint16_t> casts;
    for (uint8_t c = 0; c < 5; ++c) casts.push_back(add(m, Lane::Vector, 1, {out}, {Role::Cast, 0, c}));
    const auto join = add(m, Lane::Vector, 1, casts, {Role::Join});
    std::array<std::vector<uint16_t>, 17> rows;
    for (auto role : {Role::Gate, Role::Up}) {
        for (uint8_t c = 0; c < 5; ++c) {
            const auto spmd = add(m, Lane::Cube, 6, {casts[c]}, {role, 0, c});
            for (uint8_t i = 0; i < 17; ++i) {
                rows[i].push_back(i < 6 ? spmd : add(m, Lane::Cube, 1, {casts[c]}, {role, 0, c, i}));
            }
        }
    }
    std::array<uint16_t, 17> silu{};
    for (uint8_t i = 0; i < 17; ++i) {
        rows[i].push_back(join);
        silu[i] = add(m, Lane::Vector, 1, rows[i], {Role::Silu, 0, i});
    }
    std::array<uint16_t, 5> dcr{};
    for (uint8_t c = 0; c < 5; ++c) {
        std::vector<uint16_t> contributors{casts[c]};
        for (uint8_t i = 0; i < 17; ++i) {
            contributors.push_back(add(m, Lane::Cube, 1, {silu[i]}, {Role::Down, 0, c, i}));
        }
        dcr[c] = add(m, Lane::Vector, 1, contributors, {Role::Residual, 0, c});
        m.nodes[dcr[c]].accesses.push_back({3, uint64_t(c) * 4096, uint64_t(c + 1) * 4096, true});
    }
    if (phase == Phase::Steady) {
        for (uint8_t c = 0; c < 5; ++c) {
            for (auto role : {Role::ProjectQ, Role::ProjectK, Role::ProjectV}) {
                for (uint8_t tile = 0; tile < (role == Role::ProjectQ ? 10 : 2); ++tile) {
                    add(m, Lane::Cube, 1, {dcr[c], role == Role::ProjectQ ? q : kv}, {role, 1, c, tile});
                }
            }
        }
    }
    return m;
}

void retimed(uint8_t s) {
    const auto prologue = compile(decoder(Phase::Prologue), s);
    const auto drain = compile(decoder(Phase::Drain), s);
    check(prologue.reservations.size() == 72, "first projection seeded once");
    for (const auto &r : drain.reservations) check(r.stage == 0, "no speculative final layer");
    auto steady = decoder(Phase::Steady);
    auto plan = compile(steady, s);
    size_t down = 0, dcr = 0, projection = 0, advanced = 0;
    for (const auto &p : plan.places) {
        if (p.hint.role == Role::Down) ++down;
        if (p.hint.role == Role::Residual) ++dcr;
        if (planning::projection(p.hint.role)) ++projection;
    }
    for (const auto &r : plan.reservations) advanced += r.stage;
    check(down == 85 && dcr == 5 && projection == 70 && advanced == 72, "steady-state firing cardinality");
    check(plan.header.storage_bytes == 5 * 4096, "five residual bands");
    check(plan.audit.size() == drain.audit.size() + 72, "retimed work unique to steady state");
    planning::Flow flow;
    check(planning::build_flow(steady, {s}, flow), "retimed flow");
    size_t carried = 0, recycled = 0, joins = 0, reverse_reads = 0;
    for (const auto &e : flow.edges) {
        if (e.channel == planning::Channel::Data && e.distance == 1) {
            ++carried;
            if (steady.nodes[e.dst].hint.role == Role::Join) {
                check(steady.nodes[e.src].hint.role == Role::Residual, "join source must produce a hidden band");
                ++joins;
            }
        }
        if (e.channel == planning::Channel::Storage && e.distance == 1 &&
            steady.nodes[e.src].hint.role == Role::Join && steady.nodes[e.dst].hint.role == Role::Residual) {
            ++reverse_reads;
        }
        if (e.channel == planning::Channel::Storage && e.distance == 0) ++recycled;
    }
    check(joins == 5 && reverse_reads == 5, "full hidden read and reverse slot lifetime");
    check(carried == 70 + 5 + 5 + joins && recycled == 2, "projection, RMS, cast, full join and scratch channels");
    auto bad = plan;
    auto it = std::find_if(bad.reservations.begin(), bad.reservations.end(), [](const auto &r) { return r.stage == 1; });
    check(it != bad.reservations.end(), "next-layer instructions found");
    it->stage = 0;
    check(!verify_schedule(steady, s, bad), "damaged retiming");
    // A later independent column may remain in flight as soon as a complete
    // column releases its next-layer partial products.
    for (auto &n : steady.nodes) {
        if (n.hint.role == Role::Residual && n.hint.band == 4) n.hint.cost = 64;
    }
    plan = compile(steady, s);
    uint32_t first_next = plan.header.ii, last_residual = 0;
    for (const auto &p : plan.places) {
        if (planning::projection(p.hint.role)) first_next = std::min(first_next, p.finish);
        if (p.hint.role == Role::Residual) last_residual = std::max(last_residual, p.finish);
    }
    check(first_next < last_residual, "completed next-layer projection ahead of final residual");
    auto no_band = steady;
    no_band.nodes.back().pred.erase(no_band.nodes.back().pred.begin());
    check(!schedule(no_band, s, bad), "missing band release");
    steady.nodes[2].pred.clear();
    check(!schedule(steady, s, bad), "scratch reused before attention");
    std::cout << "S=" << unsigned(s) << " II=" << plan.header.ii << " rec=" << plan.header.rec_mii
              << " res=" << plan.header.res_mii << " conflicts=" << plan.header.conflicts
              << " first_next=" << first_next << " last_residual=" << last_residual << '\n';
}

void invalid_inputs() {
    Model m;
    m.phase = Phase::Once;
    Schedule plan;
    check(!schedule(m, 3, plan), "empty model");
    add(m, Lane::Cube);
    check(!schedule(m, 4, plan), "unsupported machine");
    m.nodes[0].blocks = 0;
    check(!schedule(m, 5, plan), "empty block range");
    m.nodes[0].blocks = 1;
    m.nodes[0].accesses = {{1, 22, 21, false}};
    check(!schedule(m, 5, plan), "inverted storage range");
    m.nodes[0].accesses = {{1, 0, uint64_t{1} << 33, true}};
    plan = compile(m, 5);
    check(plan.header.storage_bytes == UINT32_MAX, "saturated footprint");
    m.nodes[0].accesses.clear();
    m.nodes[0].region = kMaxRegions;
    check(!schedule(m, 5, plan), "unknown region");
    m.nodes[0].region = 0;
    m.nodes[0].hint.cost = 65535;
    add(m, Lane::Vector, 1, {0});
    check(compile(m, 3).header.span > 65535, "32-bit phase beyond 16-bit latency");
}

}  // namespace

int main() {
    invalid_inputs();
    for (uint8_t s : {3, 5}) {
        chain(s);
        window_bound(s);
        geometry(s);
        pressure(s);
        synchronized(s);
        retimed(s);
    }
    std::cout << "elastic schedule checks passed\n";
    return 0;
}
