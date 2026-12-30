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
#include <mutex>

#include "host_build_graph/host/elastic_ir_builder.h"
#include "host_build_graph/host/release_policy.h"

namespace simpler::hbg::elastic {

// Cache the immutable graph compiler output only. A binding, predicate,
// OS address, task table, raw input pointer or mutable credit never enters
// the cache. Keys are exact sequences of values, not hashes of padded types.
class ProgramCache {
public:
    using Key = std::vector<uint64_t>;

    static Key signature(const Model &m, const std::vector<ir_detail::Row> &rows, uint16_t scalars) {
        if (rows.size() != m.nodes.size() || m.nodes.empty() || m.nodes.size() > kMaxTasks) return {};
        Key key;
        key.reserve(4 + 96 * rows.size());
        key.push_back(v2::policy_key());
        key.insert(key.end(), {static_cast<uint64_t>(m.phase), scalars, rows.size()});
        for (size_t i = 0; i < rows.size(); ++i) {
            const Node &n = m.nodes[i];
            const auto &row = rows[i];
            key.insert(key.end(), {static_cast<uint64_t>(n.hint.role), n.hint.delta, n.hint.band,
                                   n.hint.tile, n.hint.cost, n.hint.cut, static_cast<uint64_t>(n.lane),
                                   static_cast<uint64_t>(n.path), n.blocks, n.region, n.sync_start,
                                   n.graph_blocks.first, n.graph_blocks.stride,
                                   n.pred.size(), n.accesses.size(), row.tensor_base, row.tensors,
                                   row.predicated, row.variable, row.multi_lane, row.signature.size(), row.args.size()});
            key.insert(key.end(), n.pred.begin(), n.pred.end());
            for (const auto &a : n.accesses) key.insert(key.end(), {a.alias, a.begin, a.end, a.write, a.generations});
            key.insert(key.end(), row.signature.begin(), row.signature.end());
            for (const auto &a : row.args) key.insert(key.end(), {a.value, a.limit});
            if (key.size() > max_words) return {};
        }
        return key;
    }

    bool lookup(const Key &key, std::vector<std::byte> &copy) {
        if (key.empty()) return false;
        std::lock_guard<std::mutex> lock(mutex_);
        for (const auto &e : entries_) {
            if (e.key == key) {
                copy = e.image;
                return true;
            }
        }
        return false;
    }

    void remember(Key &&key, const std::vector<std::byte> &image) {
        if (key.empty() || key.size() > max_words || image.empty() || image.size() > max_bytes) return;
        std::lock_guard<std::mutex> lock(mutex_);
        for (const auto &e : entries_) if (e.key == key) return;
        Entry &e = entries_[hand_];
        e.image = image;
        e.key = std::move(key);
        hand_ = (hand_ + 1) % entries_.size();
    }

private:
    static constexpr size_t max_words = 128 * 1024;
    static constexpr size_t max_bytes = 512 * 1024;
    struct Entry {
        Key key;
        std::vector<std::byte> image;
    };
    std::array<Entry, 8> entries_;
    size_t hand_{0};
    std::mutex mutex_;
};
}  // namespace simpler::hbg::elastic
