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

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <map>
#include <tuple>
#include <utility>
#include <vector>

#include "host_build_graph/elastic_ir.h"
#include "host_build_graph/host/elastic_ir_contract.h"
#include "host_build_graph/host/elastic_model.h"

namespace simpler::hbg::elastic::ir_detail {

struct Argument {
    uint64_t value;
    uint64_t limit;
};

struct Row {
    // Equal signatures prove that all tensor fields other than the element origin,
    // all kernel slots, and the access contract agree. The signature stays on the host.
    std::vector<uint64_t> signature;
    std::vector<Argument> args;
    uint32_t tensor_base{0};
    uint8_t tensors{0};
    bool predicated{false};
    bool variable{false};
    bool multi_lane{false};
};

inline bool partition(Model &model, const std::vector<Row> &rows) {
    const size_t size = model.nodes.size();
    if (size == 0 || size > kMaxTasks || size != rows.size()) return false;
    std::vector<unsigned> depth(size);
    std::map<std::pair<unsigned, Path>, uint8_t> regions;
    for (size_t i = 0; i < size; ++i) {
        Node &v = model.nodes[i];
        if (v.blocks == 0 || v.lane > Lane::Control || v.hint.role > Role::Join || v.hint.delta > 1) return false;
        const bool control = v.lane == Lane::Control;
        if (control && (v.blocks != 1 || v.sync_start || rows[i].predicated)) return false;
        if ((model.phase != Phase::Once || v.hint.cut != UINT8_MAX) && v.hint.role != Role::Ordinary &&
            rows[i].predicated) return false;
        bool inherits = false;
        for (uint16_t u : v.pred) {
            if (u >= i) return false;
            inherits |= model.nodes[u].path == Path::Dynamic;
        }
        // An unconditional AND join or explicit fence consumes all outstanding input
        // events. The first stable operation beyond that boundary can own a local PC.
        const bool join = v.pred.size() >= 2 || v.hint.role == Role::Join ||
                          v.hint.role == Role::Output || v.hint.role == Role::SeedQ || v.hint.role == Role::SeedKV;
        const bool dynamic = v.lane == Lane::Mix || v.sync_start || rows[i].predicated || rows[i].multi_lane ||
                             rows[i].variable || v.blocks > (v.lane == Lane::Cube ? 24 : 48) || (inherits && !join);
        v.path = control ? Path::Control : (dynamic ? Path::Dynamic : Path::Local);
        for (uint16_t u : v.pred) {
            const bool wide_join = v.pred.size() >= 8 && model.nodes[u].pred.size() < 8;
            const bool cut = model.nodes[u].path != v.path || (join && inherits) || wide_join;
            depth[i] = std::max(depth[i], depth[u] + (cut ? 1U : 0U));
        }
        const auto key = std::make_pair(depth[i], v.path);
        const auto entry = regions.emplace(key, static_cast<uint8_t>(regions.size()));
        if (regions.size() > kMaxRegions) return false;
        v.region = entry.first->second;
    }
    return true;
}

struct Tables {
    Ir header{};
    std::vector<Formula> parameters;
    std::vector<Family> families;
    std::vector<Relation> relations;
    std::vector<uint16_t> ids;
    std::vector<uint16_t> send;
    std::vector<uint16_t> recv;
};

inline uint64_t field(const Model &model, const std::vector<Row> &rows, uint16_t task, size_t index) {
    const auto &args = rows[task].args;
    if (index < args.size()) return args[index].value;
    return index == args.size() ? model.nodes[task].hint.band : model.nodes[task].hint.tile;
}

// First fit a line. Its first discontinuity is the candidate inner extent of
// a rectangular loop. A short final row is legal. Any further mismatch starts a new family.
inline size_t fit(
    const Model &model, const std::vector<Row> &rows, const uint16_t *ids, size_t length, size_t inner,
    std::vector<Formula> &formulas
) {
    const Row &first = rows[ids[0]];
    formulas.resize(first.args.size());
    size_t matched = length;
    for (size_t j = 0; j < first.args.size() + 2; ++j) {
        auto value = [&](size_t i) { return field(model, rows, ids[i], j); };
        const uint64_t base = value(0);
        const Formula f{base, inner > 1 ? value(1) - base : 0, length > inner ? value(inner) - base : 0,
                        j < first.args.size() ? first.args[j].limit : UINT64_MAX};
        if (j < first.args.size()) formulas[j] = f;
        for (size_t i = 0; i < matched; ++i) {
            if (f.at(static_cast<uint16_t>(i), static_cast<uint16_t>(inner)) != value(i)) {
                matched = i;
                break;
            }
        }
    }
    return matched;
}

inline bool make_families(const Model &model, const std::vector<Row> &rows, Tables &out) {
    std::map<std::vector<uint64_t>, std::vector<uint16_t>> classes;
    out.ids.resize(rows.size());
    for (uint16_t i = 0; i < rows.size(); ++i) {
        const Node &n = model.nodes[i];
        const Row &row = rows[i];
        if (row.args.size() < row.tensors || row.args.size() - row.tensors > UINT8_MAX ||
            row.tensor_base != out.header.tensor_count) {
            return false;
        }
        out.header.tensor_count += row.tensors;
        out.header.scalar_count += static_cast<uint32_t>(row.args.size() - row.tensors);
        if (n.pred.empty()) ++out.header.root_count;
        auto key = row.signature;
        key.push_back(static_cast<uint64_t>(n.hint.role));
        key.push_back(n.hint.delta);
        key.push_back(n.hint.cost);
        key.push_back(n.hint.cut);
        key.push_back(n.blocks);
        key.push_back(static_cast<uint64_t>(n.lane));
        key.push_back(static_cast<uint64_t>(n.path));
        key.push_back(n.region);
        key.push_back(n.sync_start);
        key.push_back(row.predicated);
        key.push_back(row.tensors);
        key.push_back(row.args.size());
        for (const Argument &a : row.args) {
            if (a.value > a.limit) return false;
            key.push_back(a.limit);
        }
        // Delimit a variable-length structural signature and a variable-length argument list.
        key.push_back(row.signature.size());
        classes[std::move(key)].push_back(i);
    }

    std::vector<Formula> formulas;
    for (const auto &entry : classes) {
        const auto &members = entry.second;
        size_t pos = 0;
        while (pos < members.size()) {
            const uint16_t *ids = members.data() + pos;
            const size_t remaining = members.size() - pos;
            const uint16_t step = remaining == 1 ? 1 : ids[1] - ids[0];
            size_t length = 1;
            while (length < remaining && ids[length] - ids[length - 1] == step) ++length;
            const size_t inner = fit(model, rows, ids, length, length, formulas);
            if (inner < length) length = fit(model, rows, ids, length, inner, formulas);
            if (inner == 0 || length < inner || out.parameters.size() + formulas.size() > UINT16_MAX) return false;

            const Row &first = rows[ids[0]];
            const Node &node = model.nodes[ids[0]];
            Family f{};
            f.tensor_base = first.tensor_base;
            f.task_base = ids[0];
            f.task_step = step;
            f.count = static_cast<uint16_t>(length);
            f.inner = static_cast<uint16_t>(inner);
            f.parameter_base = static_cast<uint16_t>(out.parameters.size());
            f.blocks = node.blocks;
            f.tensors = first.tensors;
            f.scalars = static_cast<uint8_t>(first.args.size() - first.tensors);
            f.region = node.region;
            f.lane = node.lane;
            f.path = node.path;
            f.role = node.hint.role;
            f.delta = node.hint.delta;
            for (size_t i = 0; i < length; ++i) out.ids[ids[i]] = static_cast<uint16_t>(out.families.size());
            out.families.push_back(f);
            out.parameters.insert(out.parameters.end(), formulas.begin(), formulas.end());
            pos += length;
        }
    }
    return true;
}

using Edge = std::pair<uint16_t, uint16_t>;
using Run = std::tuple<uint16_t, uint16_t, uint16_t>;  // first, width, step

template <class F>
inline void runs(const std::vector<uint16_t> &indices, F emit) {
    for (size_t i = 0; i < indices.size();) {
        const uint16_t step = i + 1 == indices.size() ? 1 : indices[i + 1] - indices[i];
        size_t end = i + 1;
        while (end < indices.size() && indices[end] - indices[end - 1] == step) ++end;
        emit(Run{indices[i], static_cast<uint16_t>(end - i), step});
        i = end;
    }
}

inline Domain domain(const Run &run) { return {std::get<0>(run), std::get<1>(run), std::get<2>(run), 1}; }

inline bool merge_group(Relation &a, const Relation &b, uint16_t producers, uint16_t consumers) {
    if (a.source.width != b.source.width || a.source.step != b.source.step || a.target.width != b.target.width ||
        a.target.step != b.target.step || a.source.first >= b.source.first || a.target.first >= b.target.first) {
        return false;
    }
    Relation candidate = a;
    if (a.groups == 1) {
        candidate.source.pitch = b.source.first - a.source.first;
        candidate.target.pitch = b.target.first - a.target.first;
    }
    ++candidate.groups;
    if (!candidate.source.valid(candidate.groups, producers) || !candidate.target.valid(candidate.groups, consumers) ||
        candidate.source.at(a.groups, 0) != b.source.first || candidate.target.at(a.groups, 0) != b.target.first) {
        return false;
    }
    a = candidate;
    return true;
}

// Identical target runs constitute a reduction (or rectangular broadcast).
// Factoring their affine translations recovers grouped reductions and transposed fanout.
inline bool encode_pair(uint16_t producer, uint16_t consumer, std::vector<Edge> &edges, Tables &out) {
    std::sort(edges.begin(), edges.end());
    if (std::adjacent_find(edges.begin(), edges.end()) != edges.end()) return false;
    std::map<Run, std::vector<uint16_t>> by_target;
    std::vector<uint16_t> points;
    for (size_t i = 0; i < edges.size();) {
        const uint16_t from = edges[i].first;
        points.clear();
        while (i < edges.size() && edges[i].first == from) points.push_back(edges[i++].second);
        runs(points, [&](const Run &run) { by_target[run].push_back(from); });
    }

    std::vector<Relation> rectangles;
    for (const auto &entry : by_target) {
        runs(entry.second, [&](const Run &run) {
            rectangles.push_back({producer, consumer, 1, domain(run), domain(entry.first)});
        });
    }
    auto key = [](const Relation &r) {
        return std::make_tuple(
            r.source.width, r.target.width, r.source.step, r.target.step, r.source.first, r.target.first
        );
    };
    std::sort(rectangles.begin(), rectangles.end(), [&](const Relation &a, const Relation &b) { return key(a) < key(b); });
    const size_t start = out.relations.size();
    for (const Relation &r : rectangles) {
        if (out.relations.size() != start &&
            merge_group(out.relations.back(), r, out.families[producer].count, out.families[consumer].count)) {
            continue;
        }
        if (out.relations.size() == UINT16_MAX) return false;
        out.relations.push_back(r);
    }
    return true;
}

inline bool make_relations(const Model &model, Tables &out) {
    std::map<Edge, std::vector<Edge>> pairs;
    for (uint16_t v = 0; v < model.nodes.size(); ++v) {
        const uint16_t dst = out.ids[v];
        for (uint16_t u : model.nodes[v].pred) {
            const uint16_t src = out.ids[u];
            pairs[{src, dst}].emplace_back(out.families[src].ordinal(u), out.families[dst].ordinal(v));
            ++out.header.edge_count;
        }
    }
    for (auto &p : pairs) {
        if (!encode_pair(p.first.first, p.first.second, p.second, out)) return false;
    }
    std::vector<std::vector<uint16_t>> incoming(out.families.size());
    std::vector<std::vector<uint16_t>> outgoing(out.families.size());
    for (size_t r = 0; r < out.relations.size(); ++r) {
        const Relation &edge = out.relations[r];
        outgoing[edge.producer].push_back(static_cast<uint16_t>(r));
        incoming[edge.consumer].push_back(static_cast<uint16_t>(r));
    }
    for (size_t i = 0; i < out.families.size(); ++i) {
        Family &f = out.families[i];
        f.send_begin = static_cast<uint16_t>(out.send.size());
        f.recv_begin = static_cast<uint16_t>(out.recv.size());
        f.send_count = static_cast<uint16_t>(outgoing[i].size());
        f.recv_count = static_cast<uint16_t>(incoming[i].size());
        out.send.insert(out.send.end(), outgoing[i].begin(), outgoing[i].end());
        out.recv.insert(out.recv.end(), incoming[i].begin(), incoming[i].end());
    }
    return true;
}

inline bool serialize(Tables &out, std::vector<std::byte> &bytes) {
    Ir &ir = out.header;
    ir.task_count = static_cast<uint16_t>(out.ids.size());
    ir.family_count = static_cast<uint16_t>(out.families.size());
    ir.relation_count = static_cast<uint16_t>(out.relations.size());
    ir.parameter_count = static_cast<uint16_t>(out.parameters.size());
    ir.total_bytes = static_cast<uint32_t>(ir.encoded_bytes());
    bytes.resize(ir.total_bytes);
    std::memcpy(bytes.data(), &ir, sizeof(Ir));
    size_t cursor = sizeof(Ir);
    auto append = [&](const auto &section) {
        const size_t len = section.size() * sizeof(*section.data());
        if (len > 0) std::memcpy(bytes.data() + cursor, section.data(), len);
        cursor += len;
    };
    append(out.parameters);
    append(out.families);
    append(out.relations);
    append(out.ids);
    append(out.send);
    append(out.recv);
    return cursor == bytes.size();
}

// Compare the serialized decoder to both directions of the original graph. Multiplicity
// matters: two events from one producer cannot substitute for a missing contribution.
inline bool verify(const Model &model, const std::vector<Row> &rows, const std::vector<std::byte> &bytes) {
    if (bytes.size() < sizeof(Ir) || bytes.size() > UINT32_MAX) return false;
    const auto &ir = *reinterpret_cast<const Ir *>(bytes.data());
    if (!ir.valid(static_cast<uint32_t>(bytes.size()), static_cast<uint16_t>(rows.size()))) return false;
    std::vector<std::vector<uint16_t>> outgoing(rows.size());
    std::vector<uint64_t> boundary(ir.boundary_scalars);
    for (size_t i = 0; i < boundary.size(); ++i) boundary[i] = UINT64_MAX - i;
    for (uint16_t task = 0; task < rows.size(); ++task) {
        const Row &row = rows[task];
        const Family &f = ir.family(task);
        const Node &n = model.nodes[task];
        if (!ir.valid_arguments(task, row.tensors, static_cast<int32_t>(row.args.size() - row.tensors)) ||
            rows[f.task_base].signature != row.signature || f.role != n.hint.role || f.delta != n.hint.delta ||
            f.region != n.region || f.path != n.path || f.blocks != n.blocks || f.lane != n.lane) {
            return false;
        }
        for (uint16_t j = 0; j < row.args.size(); ++j) {
            const Argument &arg = row.args[j];
            const Formula &p = ir.parameters()[f.parameter_base + j];
            if (p.limit != arg.limit || p.at(f.ordinal(task), f.inner) != arg.value) return false;
            if (j < row.tensors) {
                const Row &base = rows[f.task_base];
                struct Origin {
                    uint64_t start_offset;
                } record{base.args[j].value};
                if (ir.tensor_source(task, j) != base.tensor_base + j || !ir.apply_tensor(task, j, record) ||
                    record.start_offset != arg.value) {
                    return false;
                }
            } else {
                uint64_t value = 0;
                if (!ir.scalar(task, j - row.tensors, boundary.data(), ir.boundary_scalars, &value) ||
                    value != (arg.limit == UINT64_MAX ? arg.value : boundary[arg.value])) {
                    return false;
                }
            }
        }
        for (uint16_t u : n.pred) outgoing[u].push_back(task);
    }
    std::vector<uint16_t> actual;
    for (uint16_t task = 0; task < rows.size(); ++task) {
        auto expected = model.nodes[task].pred;
        std::sort(expected.begin(), expected.end());
        actual.clear();
        ir.predecessors(task, [&](uint16_t u) { actual.push_back(u); });
        std::sort(actual.begin(), actual.end());
        if (actual != expected || ir.threshold(task) != expected.size()) return false;
        actual.clear();
        ir.successors(task, [&](uint16_t v) { actual.push_back(v); });
        std::sort(actual.begin(), actual.end());
        if (actual != outgoing[task]) return false;
    }
    return true;
}

inline bool build(Model &model, const std::vector<Row> &rows, uint16_t boundary_scalars, std::vector<std::byte> &bytes) {
    bytes.clear();
    if (!partition(model, rows) || !valid_decode(model)) return false;
    Tables out;
    out.header.boundary_scalars = boundary_scalars;
    if (!make_families(model, rows, out) || !make_relations(model, out) || !serialize(out, bytes) ||
        !verify(model, rows, bytes)) {
        bytes.clear();
        return false;
    }
    return true;
}

}  // namespace simpler::hbg::elastic::ir_detail
