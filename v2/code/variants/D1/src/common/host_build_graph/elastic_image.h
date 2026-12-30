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

#include "host_build_graph/elastic_program.h"
#include "host_build_graph/elastic_ir.h"
#include "host_build_graph/release_image.h"

namespace simpler::hbg::elastic {

// The image contains one shared relation program and a schedule for each
// supported machine. Offsets address bytes in the owning object.
struct Image {
    uint32_t bytes;
    uint32_t ir_offset;
    uint32_t ir_bytes;
    uint32_t schedule_offset[2];
    uint32_t check;
    // Nonzero when this image also owns a standalone family template table.
    uint32_t template_offset;
};
static_assert(std::is_trivially_copyable_v<Image> && std::is_standard_layout_v<Image>);

constexpr uint32_t kImageLimit = 4U * 1024 * 1024;

inline uint32_t checksum(const void *address, uint32_t bytes) {
    const auto *p = static_cast<const unsigned char *>(address);
    uint32_t result = 2166136261U;
    for (uint32_t i = 0; i < bytes; ++i) {
        if (i < offsetof(Image, check) || i >= offsetof(Image, check) + sizeof(uint32_t))
            result = (result ^ p[i]) * 16777619U;
    }
    return result;
}

template <typename T>
inline const T *section(const void *base, uint32_t offset, uint32_t count, uint32_t bytes, uint32_t minimum) {
    if (offset < minimum || offset > bytes || count > (bytes - offset) / sizeof(T) || offset % alignof(T))
        return nullptr;
    return reinterpret_cast<const T *>(static_cast<const uint8_t *>(base) + offset);
}

inline uint16_t lane_capacity(uint8_t owner, uint8_t lane, uint8_t schedulers) {
    return static_cast<uint16_t>(((24 + schedulers - 1 - owner) / schedulers) * (lane + 1));
}

struct View {
    v2::ReleaseView release{};
    const Image *source{nullptr};
    const Ir *ir{nullptr};
    const Header *header{nullptr};
    const Place *places{nullptr};
    const Piece *pieces{nullptr};
    const Instruction *code{nullptr};
    const Reservation *reserve{nullptr};
    uint32_t projection_blocks{0};
    uint32_t local_blocks{0};
    uint16_t residual_mask{0};

    const Instruction &at(uint8_t owner, uint8_t lane, uint16_t pc) const {
        return code[header->programs[owner][lane].start + pc];
    }

    bool bind(const Image &image, uint32_t bytes, uint16_t tasks, uint8_t schedulers) {
        if (bytes < sizeof(Image) || bytes > kImageLimit || image.bytes != bytes || !tasks || tasks > kMaxTasks ||
            (schedulers != 3 && schedulers != 5) || image.check != checksum(&image, bytes)) return false;
        release = {};
        source = &image;
        if (image.template_offset && (image.template_offset % 8 || image.template_offset >= bytes)) return false;
        if (image.ir_offset % 8 || image.ir_bytes < sizeof(Ir) || image.ir_offset > bytes ||
            image.ir_bytes > bytes - image.ir_offset) return false;
        ir = section<Ir>(&image, image.ir_offset, 1, bytes, sizeof(Image));
        if (!ir || !ir->valid(image.ir_bytes, tasks)) return false;
        const uint32_t offset = image.schedule_offset[schedulers == 5 ? 1 : 0];
        header = section<Header>(&image, offset, 1, bytes, image.ir_offset + image.ir_bytes);
        if (!header || header->bytes < sizeof(Header) || header->bytes > bytes - offset ||
            header->phase == Phase::Native || header->phase > Phase::Once ||
            header->schedulers != schedulers || header->clusters != 24 || header->tasks != tasks ||
            header->regions > kMaxRegions || !header->ii || header->ii < header->rec_mii ||
            header->ii < header->res_mii || header->ii < header->window_mii || header->span > header->ii ||
            header->code_count != header->piece_count ||
            header->code_count > tasks * schedulers) return false;
        const Header &h = *header;
        if (h.layout_version != 0x48424732U || offset % 8) return false;
        places = section<Place>(&h, h.place_offset, tasks, h.bytes, sizeof(Header));
        pieces = section<Piece>(&h, h.piece_offset, h.piece_count, h.bytes, sizeof(Header));
        code = section<Instruction>(&h, h.code_offset, h.code_count, h.bytes, sizeof(Header));
        reserve = section<Reservation>(&h, h.reservation_offset, h.reservation_count, h.bytes, sizeof(Header));
        if (!places || !pieces || !code || !reserve) return false;
        uint16_t deadlines[kMaxOwners][kLanes]{};
        uint32_t program_size = 0;
        for (uint8_t s = 0; s < schedulers; ++s) {
            for (uint8_t l = 0; l < kLanes; ++l) {
                const auto &p = h.programs[s][l];
                if (p.count > kMaxTasks || p.start != program_size || p.start + p.count > h.code_count) return false;
                for (uint8_t r = 0; r < kMaxRegions; ++r)
                    if (p.credit[r] > 2 * lane_capacity(s, l, schedulers)) return false;
                program_size += p.count;
            }
        }
        if (program_size != h.code_count) return false;
        uint32_t used = 0;
        projection_blocks = 0;
        local_blocks = 0;
        residual_mask = 0;
        for (uint16_t t = 0; t < tasks; ++t) {
            const Place &p = places[t];
            const auto &family = ir->family(t);
            if (p.hint.cut != places[0].hint.cut || family.lane != p.lane || family.blocks != p.blocks ||
                family.region != p.region || family.path != p.path || family.role != p.hint.role ||
                family.delta != p.hint.delta || p.start >= p.finish || p.finish > h.ii ||
                p.suffix > h.ii - p.finish) return false;
            if (!p.graph_blocks.valid(p.blocks, p.lane == Lane::Mix || p.lane == Lane::Control) ||
                !valid_projection(p.hint, p.graph_blocks, p.blocks)) return false;
            if (p.lane > Lane::Control || p.path > Path::Control || p.hint.role > Role::Join ||
                p.hint.delta > 1 || p.region >= kMaxRegions || p.count > schedulers ||
                (p.count != 0) != (p.path == Path::Local) || !p.blocks) return false;
            if (h.phase == Phase::Steady) {
                if (p.hint.role == Role::Residual && p.hint.band < 16)
                    residual_mask |= static_cast<uint16_t>(1U << p.hint.band);
                if (p.hint.delta && p.hint.role >= Role::ProjectQ && p.hint.role <= Role::ProjectV) {
                    if (p.hint.band >= 16 || !(residual_mask & (1U << p.hint.band))) return false;
                    projection_blocks += p.blocks;
                }
            }
            if (!p.count) continue;
            local_blocks += p.blocks;
            if (p.begin + p.count > h.piece_count || p.lane >= Lane::Mix) return false;
            uint8_t lane = static_cast<uint8_t>(p.lane);
            uint32_t blocks = 0;
            uint8_t owners = 0;
            for (uint16_t i = 0; i < p.count; ++i) {
                const Piece &piece = pieces[p.begin + i];
                if (piece.owner >= schedulers || (owners & (1U << piece.owner))) return false;
                owners |= 1U << piece.owner;
                const Program &program = h.programs[piece.owner][lane];
                if (piece.pc >= program.count || !program.credit[p.region] ||
                    program.credit[p.region] > 2 * lane_capacity(piece.owner, lane, schedulers)) return false;
                const Instruction &ins = at(piece.owner, lane, piece.pc);
                if (ins.task != t || !ins.count || ins.begin + ins.count > p.blocks ||
                    ins.reservation + ins.count > h.reservation_count) return false;
                for (uint16_t j = 0; j < i; ++j) {
                    const Piece &other = pieces[p.begin + j];
                    const Instruction &prev = at(other.owner, lane, other.pc);
                    if (prev.begin < ins.begin + ins.count && ins.begin < prev.begin + prev.count) return false;
                }
                for (uint16_t b = 0; b < ins.count; ++b) {
                    const Reservation &r = reserve[ins.reservation + b];
                    if (!r.duration || r.phase >= h.ii || r.duration > h.ii - r.phase ||
                        r.stage != p.hint.delta || r.phase < p.start || r.phase + r.duration > p.finish ||
                        r.core >= lane_capacity(piece.owner, lane, schedulers))
                        return false;
                }
                if (p.hint.delta || h.ii - p.finish - p.suffix < reserve[ins.reservation].duration)
                    deadlines[piece.owner][lane] |= static_cast<uint16_t>(1U << p.region);
                blocks += ins.count;
            }
            if (blocks != p.blocks || owners != p.owner_mask) return false;
            used += p.count;
        }
        for (uint8_t s = 0; s < schedulers; ++s)
            for (uint8_t l = 0; l < kLanes; ++l)
                if (deadlines[s][l] != h.programs[s][l].deadline_regions) return false;
        if (used != h.code_count) return false;
        auto pad = [](size_t n) { return (n + 7U) & ~size_t(7); };
        const size_t end = h.reservation_offset + sizeof(Reservation) * h.reservation_count;
        if (h.place_offset != pad(sizeof(Header)) ||
            h.piece_offset != pad(h.place_offset + sizeof(Place) * tasks) ||
            h.code_offset != pad(h.piece_offset + sizeof(Piece) * h.piece_count) ||
            h.reservation_offset != pad(h.code_offset + sizeof(Instruction) * h.code_count)) return false;
        const auto after = schedulers == 3 ? image.schedule_offset[1] :
                           image.template_offset ? image.template_offset : image.bytes;
        if (after > bytes || offset + h.bytes > after || after - offset - h.bytes >= 8) return false;
        return h.release_offset ? h.release_offset == pad(end) && release.bind(*this) : end == h.bytes;
    }
};

}  // namespace simpler::hbg::elastic
