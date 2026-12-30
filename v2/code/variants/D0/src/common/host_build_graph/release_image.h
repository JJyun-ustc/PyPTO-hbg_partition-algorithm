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

#include "host_build_graph/elastic_ir.h"

namespace simpler::hbg::elastic::v2 {

// Execution image for the two closed Qwen bodies. Every position, group,
// member and fanout index is relative to a single verified schedule.
constexpr uint32_t kReleaseVersion = 0x52530201U;
constexpr uint16_t kNone = UINT16_MAX;
constexpr uint16_t kWordCount = (kMaxTasks + 63) / 64;

struct Stream { uint16_t first, count; };
struct ArcRow { uint16_t group, first, count; };
struct Group {
    uint16_t last, first, members, degree, post, words;
};
struct Block { uint16_t task; uint8_t block, core; };
struct Word {
    uint64_t bits;
    uint8_t owner, lane, word, pad;
    uint32_t reserved;
};
struct Release {
    uint32_t version, bytes;
    uint16_t groups, blocks, arcs, posts, tasks;
    char mode;
    uint8_t probe;
    Stream streams[kMaxOwners][kLanes];

    bool help() const { return mode == 'D' || mode == 'T' || mode == 'P' || mode == 'A'; }
    bool force_dynamic() const { return mode == 'Y'; }
    bool individual() const { return mode == 'P'; }
    bool valid_mode() const {
        return help() || force_dynamic() || mode == 'G' || mode == 'S' || mode == 'M';
    }
};
static_assert(sizeof(Word) == 16 && sizeof(Block) == 4 && sizeof(Group) == 12);
static_assert(std::is_trivially_copyable_v<Release> && alignof(Release) <= 8);

// Original schedule sections are checked separately. This section is packed
// in canonical order, with no embedded pointers or client-supplied offsets.
struct Layout {
    size_t size{sizeof(Release)};
    template <typename T> size_t take(size_t count) {
        static_assert(alignof(T) <= 8);
        const size_t offset = (size + 7U) & ~size_t(7);
        size = offset + count * sizeof(T);
        return offset;
    }
    size_t rows, groups, members, dst, blocks, posts;
    explicit Layout(const Release &r) :
        rows(take<ArcRow>(r.tasks)), groups(take<Group>(r.groups)),
        members(take<uint16_t>(r.tasks ? r.tasks - 1 : 0)), dst(take<uint16_t>(r.arcs)),
        blocks(take<Block>(r.blocks)), posts(take<Word>(r.posts)) {}
};

inline bool mark(uint64_t *bits, unsigned index) {
    const uint64_t bit = uint64_t{1} << (index & 63U);
    auto &word = bits[index >> 6];
    if (word & bit) return false;
    word |= bit;
    return true;
}

struct ReleaseView {
    const Release *spec{};
    const ArcRow *row{};
    const Group *groups{};
    const uint16_t *members{};
    const uint16_t *dst{};
    const Block *block{};
    const Word *post{};

    // An entry appears at the restriction of the original ticket order to
    // this owner and lane. A repeated ticket would repeat the issue phase.
    template <class Plan> bool check_blocks(const Plan &p) const {
        uint32_t pos = 0;
        for (uint8_t s = 0; s < kMaxOwners; ++s) {
            for (uint8_t lane = 0; lane < kLanes; ++lane) {
                const auto &stream = spec->streams[s][lane];
                if (s >= p.header->schedulers) {
                    if (stream.count || stream.first) return false;
                    continue;
                }
                if (stream.first != pos || stream.count > kMaxTasks || pos + stream.count > spec->blocks)
                    return false;
                uint32_t last = 0;
                for (uint16_t pc = 0; pc < stream.count; ++pc) {
                    const Block &b = block[pos++];
                    if (b.task == 0 || b.task >= spec->tasks) return false;
                    const Place &v = p.places[b.task];
                    if (v.lane != static_cast<Lane>(lane) || b.block >= v.blocks) return false;
                    bool found = false;
                    for (uint8_t x = 0; x < v.count; ++x) {
                        const auto &part = p.pieces[v.begin + x];
                        if (part.owner != s) continue;
                        const auto &op = p.at(s, lane, part.pc);
                        if (b.block < op.begin || b.block >= op.begin + op.count) return false;
                        const auto &r = p.reserve[op.reservation + b.block - op.begin];
                        if (r.core != b.core || (pc && r.phase <= last)) return false;
                        last = r.phase;
                        found = true;
                        break;
                    }
                    if (!found) return false;
                }
            }
        }
        return pos == spec->blocks && pos == p.local_blocks;
    }

    template <class Plan> bool check_groups(const Plan &p) const {
        uint64_t seen[kMaxOwners][kLanes][kWordCount]{};
        uint64_t included[kWordCount]{};
        uint32_t cursor = 0, words = 0, arcs = 0, edges = 0, posted = 0;
        for (uint16_t id = 0; id < spec->groups; ++id) {
            const auto &g = groups[id];
            if (g.first != cursor || !g.members || cursor + g.members >= spec->tasks ||
                !g.last || g.last >= spec->tasks || !g.degree || (spec->mode == 'S' && g.members != 1) ||
                g.post != words || !g.words || words + g.words > spec->posts) return false;
            const auto &v = p.places[g.last];
            if (v.path != Path::Local || v.lane >= Lane::Mix) return false;
            uint16_t previous = 0;
            for (uint16_t j = 0; j < g.members; ++j) {
                const uint16_t t = members[cursor++];
                if (t <= previous || t >= spec->tasks || row[t].group != id || !mark(included, t)) return false;
                const auto &item = p.places[t];
                if (item.lane != v.lane || item.hint.delta != v.hint.delta || item.path != Path::Local ||
                    item.blocks > 16 || p.ir->threshold(t) != g.degree) return false;
                previous = t;
            }
            if (previous != g.last) return false;
            arcs += g.degree;
            edges += static_cast<uint32_t>(g.members) * g.degree;
            int last_key = -1;
            for (uint16_t j = 0; j < g.words; ++j) {
                const Word &w = post[words++];
                if (!w.bits || w.owner >= p.header->schedulers || w.lane != static_cast<uint8_t>(v.lane) ||
                    w.word >= kWordCount || w.pad || w.reserved) return false;
                const int key = (w.owner * kLanes + w.lane) * kWordCount + w.word;
                if (key <= last_key) return false;
                last_key = key;
                auto &known = seen[w.owner][w.lane][w.word];
                if (known & w.bits) return false;
                known |= w.bits;
                const auto &st = spec->streams[w.owner][w.lane];
                for (uint64_t mask = w.bits; mask; mask &= mask - 1) {
                    const unsigned pc = w.word * 64U + __builtin_ctzll(mask);
                    if (pc >= st.count || row[block[st.first + pc].task].group != id) return false;
                    ++posted;
                }
            }
        }
        return cursor + 1 == spec->tasks && words == spec->posts && arcs == spec->arcs &&
               edges == p.ir->edge_count && posted == spec->blocks;
    }

    bool check_arcs(const Ir &ir) const {
        if (row[0].group != kNone || ir.root_count != 1 || ir.threshold(0)) return false;
        uint32_t cursor = 0;
        for (uint16_t u = 0; u < spec->tasks; ++u) {
            const auto &a = row[u];
            if (cursor != a.first || cursor + a.count > spec->arcs) return false;
            uint64_t orig[kWordCount]{}, expanded[kWordCount]{};
            ir.successors(u, [&](uint16_t v) { mark(orig, v); });
            for (uint16_t k = 0; k < a.count; ++k) {
                const uint16_t id = dst[cursor++];
                if (id >= spec->groups) return false;
                const auto &g = groups[id];
                for (uint16_t j = 0; j < g.members; ++j)
                    if (!mark(expanded, members[g.first + j])) return false;
            }
            for (uint16_t k = 0; k < kWordCount; ++k) if (orig[k] != expanded[k]) return false;
        }
        return cursor == spec->arcs;
    }

    template <class Plan> bool bind(const Plan &p) {
        const auto &h = *p.header;
        const size_t off = h.release_offset;
        if (!off || off % 8 || off > h.bytes || h.bytes - off < sizeof(Release) ||
            (h.phase != Phase::Steady && h.phase != Phase::Drain) || !p.source->template_offset ||
            p.places[0].hint.cut != 3 || p.places[0].lane != Lane::Mix || p.places[0].blocks != 24 ||
            p.places[0].hint.role != Role::PipelinedAttention || p.places[0].path != Path::Dynamic)
            return false;
        const auto *ptr = reinterpret_cast<const uint8_t *>(&h) + off;
        spec = reinterpret_cast<const Release *>(ptr);
        if (spec->version != kReleaseVersion || !spec->valid_mode() || spec->probe > 1 ||
            spec->bytes != h.bytes - off || spec->tasks != h.tasks || spec->tasks < 2 ||
            !spec->groups || spec->groups >= spec->tasks || spec->blocks != p.local_blocks ||
            spec->blocks != h.reservation_count || spec->arcs > p.ir->edge_count ||
            !spec->posts || spec->posts > spec->blocks) return false;
        const Layout layout(*spec);
        if (layout.size != spec->bytes) return false;
        row = reinterpret_cast<const ArcRow *>(ptr + layout.rows);
        groups = reinterpret_cast<const Group *>(ptr + layout.groups);
        members = reinterpret_cast<const uint16_t *>(ptr + layout.members);
        dst = reinterpret_cast<const uint16_t *>(ptr + layout.dst);
        block = reinterpret_cast<const Block *>(ptr + layout.blocks);
        post = reinterpret_cast<const Word *>(ptr + layout.posts);
        return check_blocks(p) && check_groups(p) && check_arcs(*p.ir);
    }

    uint32_t initial(uint16_t t) const {
        if (!t) return 1;  // exactly one external activation of MIX
        const auto &g = groups[row[t].group];
        return g.last == t ? g.degree : 0;
    }
};

inline uint64_t prefix_bits(uint64_t bits, unsigned slots) {
    uint64_t rest = bits;
    while (rest && slots) {
        rest &= rest - 1;
        --slots;
    }
    return bits ^ rest;
}
}  // namespace simpler::hbg::elastic::v2
