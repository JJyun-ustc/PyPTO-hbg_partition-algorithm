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

#include <cstddef>
#include <cstdint>
#include <type_traits>

namespace simpler::hbg::elastic {

class Archive;
constexpr uint16_t kMaxTasks = 512;
constexpr uint8_t kMaxRegions = 16;
constexpr uint8_t kMaxOwners = 5;
constexpr uint8_t kLanes = 2;

enum class Phase : uint8_t { Native, Prologue, Steady, Drain, Once };
enum class Role : uint8_t {
    Ordinary, SeedQ, SeedKV, ProjectQ, ProjectK, ProjectV, Attention, Rms, Cast, Gate, Up, Silu, Down, Residual,
    PipelinedAttention, InitAttention, InitMlp, Output, Join
};
inline constexpr bool attention_role(Role r) { return r == Role::Attention || r == Role::PipelinedAttention; }
inline constexpr bool init_role(Role r) { return r == Role::Rms || r == Role::InitAttention || r == Role::InitMlp; }
enum class Lane : uint8_t { Cube, Vector, Mix, Control };
enum class Path : uint8_t { Local, Dynamic, Control };

// A2/A3 graph-only cyclic slice of an SPMD launch. Dependencies, credits
// and FIN counts refer to the dense local range. Only kernel-visible indices
// are expanded. A sliced kernel must have no grid-wide synchronization.
struct BlockMap {
    uint8_t first{0};
    uint8_t stride{1};

    constexpr bool valid(int32_t blocks, bool collective) const {
        return blocks > 0 && first < stride && (!collective || stride == 1) && blocks <= INT16_MAX / stride;
    }
    constexpr int32_t index(int32_t local) const { return first + stride * local; }
    constexpr int32_t extent(int32_t blocks) const { return stride * blocks; }
};

struct Hint {
    Role role{Role::Ordinary};
    uint8_t delta{0};
    uint8_t band{255};
    uint8_t tile{255};
    uint16_t cost{0};
    // Decode loop cut carried by every actor. UINT8_MAX denotes generic HBG.
    uint8_t cut{UINT8_MAX};
};

inline constexpr bool valid_projection(const Hint &hint, BlockMap grid, int32_t blocks) {
    if (hint.cut != UINT8_MAX && hint.cut > 3) return false;
    if (hint.delta != 1 || hint.role < Role::ProjectQ || hint.role > Role::ProjectV) {
        return hint.role == Role::Ordinary || (grid.first == 0 && grid.stride == 1);
    }
    const uint8_t span = hint.role == Role::ProjectQ ? 10 : 2;
    if (hint.band >= 5 || hint.tile >= span) return false;
    if (blocks == 1) return grid.first == 0 && grid.stride == 1;
    return blocks == span && !hint.tile && grid.stride == 5 && grid.first == hint.band;
}

struct Program {
    uint16_t start{0};
    uint16_t count{0};
    // Physical blocks accepted before a FIN is needed. Indexed by region.
    uint8_t credit[kMaxRegions]{};
    // A region containing carried work or a tight reservation uses
    // deadline arbitration. Loose, single-stage regions issue in bursts.
    uint16_t deadline_regions{0};
};

struct Header {
    uint32_t ii{0};
    uint32_t rec_mii{0};
    uint32_t res_mii{0};
    uint32_t window_mii{0};
    uint32_t span{0};
    uint32_t conflicts{0};
    uint32_t cycle_cost{0};
    uint32_t cycle_tokens{0};
    uint32_t storage_bytes{0};
    uint16_t tasks{0};
    uint16_t piece_count{0};
    uint16_t code_count{0};
    uint16_t reservation_count{0};
    uint8_t schedulers{0};
    uint8_t clusters{24};
    uint8_t regions{0};
    Phase phase{Phase::Native};
    Program programs[kMaxOwners][kLanes]{};
    // All offsets are relative to this Header; zero release_offset selects the old executor.
    uint32_t place_offset{0};
    uint32_t piece_offset{0};
    uint32_t code_offset{0};
    uint32_t reservation_offset{0};
    uint32_t release_offset{0};
    uint32_t layout_version{0x48424732U};
    uint32_t bytes{0};
};

struct Place {
    uint32_t start{0};
    uint32_t finish{0};
    uint32_t suffix{0};  // Lower bound on remaining work after logical completion.
    uint16_t begin{0};  // First piece in the contiguous producer-to-program map.
    uint8_t count{0};
    uint8_t owner_mask{0};
    Path path{Path::Dynamic};
    Lane lane{Lane::Control};
    uint8_t region{0};
    uint8_t reserved{0};
    Hint hint{};
    uint16_t blocks{0};
    BlockMap graph_blocks{};
};

struct Piece {
    uint16_t pc{0};  // Relative to programs[owner][lane].
    uint8_t owner{0};
    uint8_t reserved{0};
};

struct Instruction {
    uint16_t task{0};
    uint16_t begin{0};
    uint16_t count{0};
    uint16_t reservation{0};  // One reservation per block of the slice.
};

struct Reservation {
    uint32_t phase{0};
    uint16_t duration{0};
    uint8_t core{0};  // Dense local ordinal, prior to the tracker's physical mapping.
    uint8_t stage{0};
};

// A deadline protects the job's remaining dependence chain. Neither the
// appointment nor its deadline is a release condition. A ready, credited
// instruction may issue before both. Progress is measured in virtual ticks.
inline constexpr uint64_t priority_key(
    uint32_t phase, uint32_t finish, uint32_t suffix, uint32_t progress, uint32_t ii
) {
    const uint32_t deadline = phase + (ii - finish - suffix);
    return progress >= deadline ? deadline : ((uint64_t{1} << 32) | phase);
}

inline constexpr bool overtook(
    int candidates, uint16_t next, uint16_t snapshot, uint64_t rank, uint32_t phase, uint32_t first
) {
    return candidates > 1 && next == snapshot && rank <= UINT32_MAX && phase > first;
}

inline constexpr uint32_t advance_progress(uint32_t progress, uint32_t phase, uint32_t ii) {
    return progress >= ii ? ii : (progress < phase ? phase : progress) + 1;
}

static_assert(std::is_trivially_copyable_v<Header> && std::is_standard_layout_v<Header>);
static_assert(sizeof(Place) == 32 && sizeof(Instruction) == 8 && sizeof(Reservation) == 8);
}  // namespace simpler::hbg::elastic
