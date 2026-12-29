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

#include <array>
#include <cstddef>
#include <cstdint>
#include <map>
#include <tuple>
#include <vector>

#include "host_build_graph/host/elastic_model.h"

namespace simpler::hbg::elastic::ir_detail {

// The decode contract is expressed in logical coordinates, independent of recording
// order, kernel numbers and the number of physical blocks used by a Gate/Up producer.
inline bool valid_decode(const Model &model) {
    if (model.nodes.empty() || model.nodes.size() > kMaxTasks ||
        model.phase == Phase::Native || model.phase > Phase::Once) return false;
    const auto cut = model.nodes.front().hint.cut;
    const bool explicit_cut = cut != UINT8_MAX;
    if (explicit_cut && (cut > 3 || (cut == 0) != (model.phase == Phase::Once))) return false;
    bool marked = explicit_cut;
    bool primed = explicit_cut;
    for (const Node &n : model.nodes) {
        if (n.hint.cut != cut) return false;
        if (!n.graph_blocks.valid(n.blocks, n.sync_start || n.lane == Lane::Mix || n.lane == Lane::Control) ||
            !valid_projection(n.hint, n.graph_blocks, n.blocks)) return false;
        if (n.hint.role == Role::PipelinedAttention || n.hint.role == Role::InitAttention ||
            n.hint.role == Role::InitMlp) primed = true;
        if (n.hint.role != Role::Ordinary && n.hint.role != Role::Join) marked = true;
    }
    if (!marked || (!explicit_cut && model.phase == Phase::Once)) return true;
    const bool advance_project = !explicit_cut || (cut & 1U);
    const bool advance_init = primed && (!explicit_cut || (cut & 2U));

    constexpr uint8_t bands = 5;
    constexpr uint8_t splits = 17;
    constexpr uint8_t none = UINT8_MAX;
    constexpr std::array<Role, 3> projects{Role::ProjectQ, Role::ProjectK, Role::ProjectV};
    constexpr std::array<uint8_t, 3> tiles{10, 2, 2};
    const bool prologue = model.phase == Phase::Prologue;
    const bool drain = model.phase == Phase::Drain;
    const size_t words = (model.nodes.size() + 63) / 64;
    std::vector<uint64_t> ancestors(model.nodes.size() * words);
    using Key = std::tuple<Role, uint8_t, uint8_t>;
    std::map<Key, uint16_t> ids;
    bool have_gate = false;
    bool have_up = false;
    bool have_silu = false;

    for (uint16_t i = 0; i < model.nodes.size(); ++i) {
        const Node &n = model.nodes[i];
        for (uint16_t p : n.pred) {
            if (p >= i) return false;
            ancestors[i * words + p / 64] |= uint64_t{1} << (p % 64);
            for (size_t word = 0; word < words; ++word) {
                ancestors[i * words + word] |= ancestors[p * words + word];
            }
        }
        const Hint &h = n.hint;
        const bool seed = h.role == Role::SeedQ || h.role == Role::SeedKV;
        const bool project = h.role == Role::ProjectQ || h.role == Role::ProjectK || h.role == Role::ProjectV;
        auto place = [&](uint8_t band, uint8_t tile) { return ids.emplace(Key{h.role, band, tile}, i).second; };
        const bool advanced = ((seed || project) && advance_project) || (advance_init && init_role(h.role));
        if (h.delta != (advanced && !prologue ? 1 : 0)) return false;
        if (h.role == Role::Ordinary) {
            if (explicit_cut) return false;
            continue;
        }
        if ((drain && advanced) || (prologue && !advanced)) return false;
        if (h.role == Role::Join) {
            if (primed && (n.lane != Lane::Vector || n.blocks != 1 || !place(none, none))) return false;
            continue;
        }
        if (attention_role(h.role)) {
            if (n.lane != Lane::Mix || !n.sync_start || n.blocks != 24 || !place(none, none)) return false;
        } else if (seed || init_role(h.role)) {
            if (n.lane != Lane::Vector || n.blocks != 1 || !place(none, none)) return false;
        } else if (project) {
            const uint8_t count = h.role == Role::ProjectQ ? tiles[0] : tiles[1];
            if (n.lane != Lane::Cube) return false;
            if (prologue || !advance_project) {
                if (n.blocks != bands * count || !place(none, none)) return false;
            } else {
                if (h.band >= bands || h.tile + n.blocks > count ||
                    (n.blocks != 1 && n.blocks != count)) return false;
                for (uint16_t b = 0; b < n.blocks; ++b) {
                    if (!place(h.band, static_cast<uint8_t>(h.tile + b))) return false;
                }
            }
        } else if (h.role == Role::Output) {
            if (n.lane != Lane::Cube || n.blocks != 10 || h.band >= bands || !place(h.band, none)) return false;
        } else if (h.role == Role::Cast || h.role == Role::Residual) {
            if (n.lane != Lane::Vector || h.band >= bands || n.blocks != 1 || !place(h.band, none)) return false;
        } else if (h.role == Role::Down) {
            if (n.lane != Lane::Cube || h.band >= bands || h.tile >= splits || n.blocks != 1 ||
                !place(h.band, h.tile)) {
                return false;
            }
        } else if (h.role == Role::Gate || h.role == Role::Up) {
            have_gate |= h.role == Role::Gate;
            have_up |= h.role == Role::Up;
            if (n.lane != Lane::Cube || h.band >= bands || h.tile + n.blocks > splits || n.blocks == 0) return false;
            for (uint16_t b = 0; b < n.blocks; ++b) {
                if (!place(h.band, static_cast<uint8_t>(h.tile + b))) return false;
            }
        } else if (h.role == Role::Silu) {
            have_silu = true;
            if (n.lane != Lane::Vector || h.tile >= splits || n.blocks != 1 || !place(none, h.tile)) return false;
        } else {
            return false;
        }
    }

    auto id = [&](Role role, uint8_t band = UINT8_MAX, uint8_t tile = UINT8_MAX) -> uint16_t {
        const auto it = ids.find(Key{role, band, tile});
        return it == ids.end() ? UINT16_MAX : it->second;
    };
    auto reaches = [&](uint16_t from, uint16_t to) {
        return from < to && to < model.nodes.size() &&
               (ancestors[to * words + from / 64] & (uint64_t{1} << (from % 64))) != 0;
    };
    const uint16_t attention = id(primed ? Role::PipelinedAttention : Role::Attention);
    if (primed && (prologue ? advance_init : !(drain && advance_init))) {
        for (const auto role : {Role::Rms, Role::InitAttention, Role::InitMlp}) {
            const auto t = id(role);
            if (t == UINT16_MAX) return false;
            if (!prologue && !advance_init && !reaches(t, attention)) return false;
            if (!prologue && advance_init) {
                for (uint8_t c = 0; c < bands; ++c) if (!reaches(id(Role::Residual, c), t)) return false;
            }
        }
    }
    if (!prologue) {
        if (!primed && !reaches(id(Role::Rms), attention)) return false;
        if (primed) {
            if (id(Role::Attention) != UINT16_MAX || id(Role::Join) == UINT16_MAX ||
                !have_gate || !have_up || !have_silu) return false;
            for (uint8_t k = 0; k < splits; ++k) {
                if (!reaches(id(Role::Join), id(Role::Silu, none, k))) return false;
            }
        }
        for (uint8_t c = 0; c < bands; ++c) {
            const uint16_t cast = id(Role::Cast, c);
            const uint16_t residual = id(Role::Residual, c);
            if (!reaches(attention, cast) || !reaches(cast, residual)) return false;
            if (primed && (!reaches(attention, id(Role::Output, c)) || !reaches(id(Role::Output, c), cast) ||
                           !reaches(id(Role::Output, c), id(Role::Join)))) return false;
            for (uint8_t k = 0; k < splits; ++k) {
                const uint16_t down = id(Role::Down, c, k);
                if (!reaches(down, residual)) return false;
                if (have_silu && !reaches(id(Role::Silu, none, k), down)) return false;
                for (Role branch : {Role::Gate, Role::Up}) {
                    if (branch == Role::Gate ? !have_gate : !have_up) continue;
                    const uint16_t projection = id(branch, c, k);
                    if (!reaches(cast, projection) || (have_silu && !reaches(projection, id(Role::Silu, none, k)))) {
                        return false;
                    }
                }
            }
        }
    }
    if ((drain && advance_project) || (prologue && !advance_project)) return true;
    for (size_t p = 0; p < projects.size(); ++p) {
        const uint16_t seed = id(p == 0 ? Role::SeedQ : Role::SeedKV);
        if (prologue || !advance_project) {
            if (!reaches(seed, id(projects[p]))) return false;
            if (!prologue && !reaches(id(projects[p]), attention)) return false;
            continue;
        }
        if (!reaches(attention, seed)) return false;
        for (uint8_t c = 0; c < bands; ++c) {
            for (uint8_t tile = 0; tile < tiles[p]; ++tile) {
                const uint16_t projection = id(projects[p], c, tile);
                if (!reaches(seed, projection) || !reaches(id(Role::Residual, c), projection)) return false;
            }
        }
    }
    return true;
}

}  // namespace simpler::hbg::elastic::ir_detail
