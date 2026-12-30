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

// c++ -std=c++17 -O2 -Wall -Wextra -Werror -Isrc/common tests/elastic/ir_test.cpp -o ir_test

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <utility>
#include <vector>

#include "host_build_graph/host/elastic_ir_builder.h"

namespace {

using namespace simpler::hbg::elastic;
using ir_detail::Row;

void require(bool value, const char *reason) {
    if (!value) throw std::runtime_error(reason);
}

struct Fixture {
    Model model;
    std::vector<Row> rows;
    std::vector<std::byte> data;
    uint32_t tensor_count{0};

    explicit Fixture(Phase phase = Phase::Once) { model.phase = phase; }

    uint16_t add(Hint hint, Lane lane, std::vector<uint16_t> pred = {}, uint16_t blocks = 1, Row row = {}) {
        const auto id = static_cast<uint16_t>(rows.size());
        Node n;
        n.hint = hint;
        n.lane = lane;
        n.blocks = blocks;
        n.sync_start = lane == Lane::Mix;
        n.pred = std::move(pred);
        model.nodes.push_back(std::move(n));
        row.tensor_base = tensor_count;
        tensor_count += row.tensors;
        rows.push_back(std::move(row));
        return id;
    }

    bool compile(uint16_t inherited = 0) { return ir_detail::build(model, rows, inherited, data); }

    const Ir &image() const { return *reinterpret_cast<const Ir *>(data.data()); }
};

struct Decode : Fixture {
    uint16_t attention{};
    std::array<uint16_t, 17> silu{};
    std::array<uint16_t, 5> residual{};
    std::array<uint16_t, 85> down{};
    std::array<uint16_t, 3> project{};
    uint16_t first_gate{};

    explicit Decode(Phase phase) : Fixture(phase) {
        const bool prologue = phase == Phase::Prologue;
        const bool drain = phase == Phase::Drain;
        const uint8_t delta = prologue ? 0 : 1;
        if (!prologue) {
            const uint16_t rms = add({Role::Rms}, Lane::Vector);
            attention = add({Role::Attention}, Lane::Mix, {rms}, 24);
        }
        std::array<uint16_t, 3> seeds{};
        if (!drain) {
            std::vector<uint16_t> pred;
            if (!prologue) pred.push_back(attention);
            seeds[0] = add({Role::SeedQ, delta}, Lane::Vector, pred);
            seeds[1] = seeds[2] = add({Role::SeedKV, delta}, Lane::Vector, pred);
        }

        if (!prologue) {
            std::array<uint16_t, 5> cast{};
            for (uint8_t c = 0; c < 5; ++c) cast[c] = add({Role::Cast, 0, c}, Lane::Vector, {attention});
            std::array<std::vector<uint16_t>, 17> branches;
            first_gate = static_cast<uint16_t>(rows.size());
            for (uint8_t k = 0; k < 17; ++k) {
                for (uint8_t c = 0; c < 5; ++c) {
                    branches[k].push_back(add({Role::Gate, 0, c, k}, Lane::Cube, {cast[c]}));
                    branches[k].push_back(add({Role::Up, 0, c, k}, Lane::Cube, {cast[c]}));
                }
            }
            for (uint8_t k = 0; k < 17; ++k) {
                silu[k] = add({Role::Silu, 0, 255, k}, Lane::Vector, branches[k]);
            }
            for (uint8_t c = 0; c < 5; ++c) {
                for (uint8_t k = 0; k < 17; ++k) {
                    Row row;
                    row.args = {{k * 1024U, UINT64_MAX}, {0, UINT64_MAX}, {c * 1024U, UINT64_MAX}};
                    down[c * 17 + k] = add({Role::Down, 0, c, k}, Lane::Cube, {silu[k]}, 1, row);
                }
            }
            for (uint8_t c = 0; c < 5; ++c) {
                std::vector<uint16_t> contributions(down.begin() + c * 17, down.begin() + (c + 1) * 17);
                std::reverse(contributions.begin(), contributions.end());
                Row row;
                row.tensors = 5;
                row.args.assign(5, {c * 1024U, 4096});
                residual[c] = add({Role::Residual, 0, c}, Lane::Vector, std::move(contributions), 1, row);
            }
        }
        if (drain) return;
        constexpr std::array<Role, 3> roles{Role::ProjectQ, Role::ProjectK, Role::ProjectV};
        for (uint8_t p = 0; p < 3; ++p) {
            const uint8_t tiles = p == 0 ? 10 : 2;
            project[p] = static_cast<uint16_t>(rows.size());
            if (prologue) {
                add({roles[p]}, Lane::Cube, {seeds[p]}, 5 * tiles);
                continue;
            }
            const uint32_t stride = tiles * 512U;
            for (uint8_t c = 0; c < 5; ++c) {
                for (uint8_t n = 0; n < tiles; ++n) {
                    Row row;
                    row.tensors = 3;
                    row.args = {{n * 512U, stride - 512U}, {c * 1024U, 4096},
                                {c * 1024U * stride + n * 512U, 5120U * stride}, {0, UINT64_MAX}};
                    add({roles[p], delta, c, n}, Lane::Cube, {seeds[p], residual[c]}, 1, row);
                }
            }
        }
    }
};

void replay(const Ir &ir, bool reverse) {
    std::vector<uint16_t> remaining(ir.task_count);
    std::vector<uint16_t> ready;
    std::vector<bool> done(ir.task_count);
    for (uint16_t i = 0; i < ir.task_count; ++i) {
        remaining[i] = ir.threshold(i);
        if (remaining[i] == 0) ready.push_back(i);
    }
    while (!ready.empty()) {
        auto it = reverse ? std::max_element(ready.begin(), ready.end()) : std::min_element(ready.begin(), ready.end());
        const uint16_t u = *it;
        ready.erase(it);
        require(!done[u], "duplicate dispatch");
        ir.predecessors(u, [&](uint16_t p) { require(done[p], "early release"); });
        done[u] = true;
        ir.successors(u, [&](uint16_t v) {
            require(remaining[v] != 0, "event underflow");
            if (--remaining[v] == 0) ready.push_back(v);
        });
    }
    require(std::all_of(done.begin(), done.end(), [](bool v) { return v; }), "lost event");
}

void decode_cases() {
    for (Phase phase : {Phase::Prologue, Phase::Steady, Phase::Drain}) {
        Decode d(phase);
        require(d.compile(), "decode lowering failed");
        const Ir &ir = d.image();
        replay(ir, false);
        replay(ir, true);
        if (phase == Phase::Prologue) {
            require(ir.family(d.project[0]).blocks == 50 && ir.threshold(d.project[0]) == 1, "SPMD seed gate");
            continue;
        }
        require(ir.relation_count * 3U < ir.edge_count, "regular relations were expanded");
        require(ir.family(d.first_gate).task_step == 2 && ir.family(d.first_gate).count == 85, "interleaved family");
        require(ir.family(d.down[0]).inner == 17 && ir.family(d.down[0]).count == 85, "Down domain");
        require(ir.family(d.attention).path == Path::Dynamic, "MIX must use dynamic path");
        require(ir.family(d.first_gate).path == Path::Dynamic, "uncertainty did not propagate");
        require(ir.family(d.silu[0]).path == Path::Local, "stable join did not cut uncertainty");
        for (uint8_t c = 0; c < 5; ++c) {
            require(ir.threshold(d.residual[c]) == 17, "wrong reduction threshold");
            for (uint8_t k = 0; k < 17; ++k) {
                const uint16_t task = d.down[c * 17 + k];
                uint64_t value = 0;
                require(ir.scalar(task, 0, nullptr, 0, &value) && value == k * 1024U, "wrong K origin");
                require(ir.scalar(task, 2, nullptr, 0, &value) && value == c * 1024U, "wrong N origin");
            }
            if (phase == Phase::Drain) continue;
            for (uint8_t n = 0; n < 10; ++n) {
                const uint16_t task = d.project[0] + c * 10 + n;
                struct Origin {
                    uint64_t start_offset;
                } view{};
                require(ir.apply_tensor(task, 2, view), "weight view reconstruction");
                require(view.start_offset == c * 1024U * 5120U + n * 512U, "incorrect weight tile");
                require(ir.threshold(task) == 2, "projection needs both its seed and residual");
            }
        }
        std::vector<uint16_t> actual;
        ir.successors(d.silu[6], [&](uint16_t t) { actual.push_back(t); });
        std::sort(actual.begin(), actual.end());
        require(actual.size() == 5, "wrong broadcast cardinality");
        for (uint16_t c = 0; c < 5; ++c) require(actual[c] == d.down[c * 17 + 6], "wrong broadcast pitch");
    }
}

void negative_decode() {
    Decode d(Phase::Steady);
    const Model original = d.model;
    d.model.nodes[d.residual[2]].pred.pop_back();
    require(!d.compile() && d.data.empty(), "missing Down contribution accepted");
    d.model = original;
    d.model.nodes[d.down[1]].hint.tile = 0;
    require(!d.compile(), "duplicate tile accepted");
    d.model = original;
    d.model.nodes[d.attention].sync_start = false;
    require(!d.compile(), "missing MIX barrier accepted");
    d.model = original;
    d.model.nodes[d.project[0]].pred.front() = d.attention;
    require(!d.compile(), "missing seed accepted");
    d.model = original;
    d.model.nodes[d.project[1]].pred.back() = d.residual[1];
    require(!d.compile(), "wrong residual accepted");
    d.model = original;
    d.model.nodes[d.project[2]].hint.delta = 0;
    require(!d.compile(), "stale projection epoch accepted");
    d.model = original;
    d.model.nodes[d.first_gate].pred = {d.attention};
    require(!d.compile(), "lost cast dependency accepted");
}

void parameters_and_regions() {
    Fixture f;
    for (uint16_t i = 0; i < 26; ++i) {
        Row row;
        row.args = {{i % 5U, 4}, {UINT64_MAX - i, UINT64_MAX}, {i / 5U, UINT64_MAX}};
        row.variable = true;
        f.add({}, Lane::Vector, {}, 1, row);
    }
    const uint16_t fence = f.add({}, Lane::Control, {0, 1});
    const uint16_t stable = f.add({}, Lane::Cube, {fence}, 6);
    Row predicated;
    predicated.predicated = true;
    const uint16_t guarded = f.add({}, Lane::Vector, {stable}, 1, predicated);
    require(f.compile(5), "ragged loop");
    const Ir &ir = f.image();
    require(ir.family(0).inner == 5 && ir.family(0).count == 26, "ragged tail fragmented");
    require(ir.family(fence).path == Path::Control, "dummy routed to a core");
    require(ir.family(stable).path == Path::Local && ir.family(guarded).path == Path::Dynamic, "region mismatch");
    uint64_t args[5]{2, 3, 4, 5, 6};
    for (uint16_t i = 0; i < 26; ++i) {
        uint64_t value = 0;
        require(ir.scalar(i, 0, args, 5, &value) && value == args[i % 5], "stale inherited scalar");
        require(ir.scalar(i, 1, args, 5, &value) && value == UINT64_MAX - i, "literal bit pattern");
        require(ir.scalar(i, 2, args, 5, &value) && value == i / 5U, "ragged major index");
        ++args[i % 5];
    }
    uint64_t value = 0;
    require(!ir.scalar(0, 0, nullptr, 5, &value) && !ir.scalar(0, 0, args, 4, &value), "missing boundary accepted");
    require(!ir.valid_arguments(0, 0, 2) && ir.tensor_source(0, 0) == UINT32_MAX, "invalid argument index");
    f.model.nodes[stable].pred.push_back(fence);
    require(!f.compile(5), "duplicate edge accepted");
    f.model.nodes[stable].pred = {guarded};
    require(!f.compile(5), "forward reference accepted");
}

void corruption() {
    Decode d(Phase::Steady);
    require(d.compile(), "baseline image");
    const auto valid = [&](const std::vector<std::byte> &copy) {
        const auto &ir = *reinterpret_cast<const Ir *>(copy.data());
        return ir.valid(static_cast<uint32_t>(copy.size()), static_cast<uint16_t>(d.rows.size()));
    };
    auto copy = d.data;
    require(valid(copy), "copy retained a borrowed pointer");
    copy.pop_back();
    require(!valid(copy), "truncated image accepted");
    copy = d.data;
    auto &ir = *reinterpret_cast<Ir *>(copy.data());
    auto *families = const_cast<Family *>(ir.families());
    auto *relations = const_cast<Relation *>(ir.relations());
    auto *params = const_cast<Formula *>(ir.parameters());
    auto *ids = const_cast<uint16_t *>(ir.family_ids());
    const auto saved_family = families[0];
    families[0].inner = 0;
    require(!valid(copy), "zero divisor accepted");
    families[0] = saved_family;
    const auto saved_relation = relations[0];
    relations[0].target.pitch = 0;
    require(!valid(copy), "zero pitch accepted");
    relations[0] = saved_relation;
    const Family &q = ir.family(d.project[0]);
    const auto saved_parameter = params[q.parameter_base];
    params[q.parameter_base].limit = 0;
    require(!valid(copy), "tensor out of bounds accepted");
    params[q.parameter_base] = saved_parameter;
    const auto saved_id = ids[0];
    ids[0] = ir.family_count;
    require(!valid(copy), "invalid family id accepted");
    ids[0] = saved_id;
    require(valid(copy), "restore failed");
    ++ir.edge_count;
    require(!valid(copy), "incorrect multiplicity accepted");
}

void irregular_graphs() {
    // Predetermined sparse/dense and prime-stride cases stress segmentation and inverse mapping.
    for (unsigned modulus : {2U, 3U, 5U, 7U, 11U, 31U}) {
        Fixture f;
        for (uint16_t v = 0; v < 48; ++v) {
            std::vector<uint16_t> pred;
            for (uint16_t u = 0; u < v; ++u) {
                if ((u * 23U + v * 7U + u * v) % modulus < 2) pred.push_back(u);
            }
            f.add({}, Lane::Vector, std::move(pred));
        }
        require(f.compile(), "irregular graph");
        replay(f.image(), true);
    }
}

}  // namespace

int main() {
    decode_cases();
    negative_decode();
    parameters_and_regions();
    corruption();
    irregular_graphs();
    std::cout << "elastic IR checks passed\n";
}
