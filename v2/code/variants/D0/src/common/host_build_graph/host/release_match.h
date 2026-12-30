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

#include <chrono>
#include <numeric>
#include "host_build_graph/host/elastic_schedule_graph.h"
#include "host_build_graph/host/release_policy.h"

namespace simpler::hbg::elastic::v2 {

using Matrix = std::vector<std::vector<int32_t>>;  // -1 denotes an absent edge
struct Solution {
    std::vector<uint16_t> col;
    std::vector<int64_t> u, v;
    int64_t total{};
};

inline bool certificate(const Matrix &a, const Solution &x) {
    const size_t n = a.size();
    if (n > kMaxTasks || x.col.size() != n || x.u.size() != n || x.v.size() != n) return false;
    std::vector<bool> taken(n);
    int64_t sum = 0, dual = 0;
    constexpr int64_t limit = int64_t{1} << 49;
    for (size_t i = 0; i < n; ++i) {
        if (a[i].size() != n || x.u[i] < -limit || x.u[i] > limit || x.v[i] < -limit || x.v[i] > limit)
            return false;
    }
    for (size_t i = 0; i < n; ++i) {
        const auto j = x.col[i];
        if (j >= n || taken[j] || a[i][j] < 0 || a[i][j] != x.u[i] + x.v[j]) return false;
        for (size_t k = 0; k < n; ++k)
            if (a[i][k] >= 0 && x.u[i] + x.v[k] > a[i][k]) return false;
        taken[j] = true;
        dual += x.u[i] + x.v[i];
        sum += a[i][j];
    }
    return sum == dual && dual == x.total;
}

// Successive shortest augmenting paths. No finite penalty represents a
// forbidden edge. Old slacks stay eligible when the new row lacks an edge.
inline bool solve(const Matrix &a, Solution &x) {
    const size_t n = a.size();
    if (n > kMaxTasks) return false;
    for (const auto &r : a) if (r.size() != n) return false;
    constexpr int64_t inf = std::numeric_limits<int64_t>::max();
    std::vector<int64_t> u(n + 1), v(n + 1), dist(n + 1);
    std::vector<size_t> row(n + 1), pred(n + 1);
    std::vector<uint8_t> used(n + 1);
    for (size_t first = 1; first <= n; ++first) {
        row[0] = first;
        std::fill(dist.begin(), dist.end(), inf);
        std::fill(used.begin(), used.end(), 0);
        size_t col = 0;
        do {
            used[col] = 1;
            const auto i = row[col];
            int64_t delta = inf;
            size_t next = 0;
            for (size_t j = 1; j <= n; ++j) {
                if (used[j]) continue;
                const auto cost = a[i - 1][j - 1];
                if (cost >= 0) {
                    const int64_t reduced = cost - u[i] - v[j];
                    if (reduced < dist[j]) {
                        dist[j] = reduced;
                        pred[j] = col;
                    }
                }
                if (dist[j] < delta) {
                    delta = dist[j];
                    next = j;
                }
            }
            if (delta == inf || delta < 0) return false;
            for (size_t j = 0; j <= n; ++j) {
                if (used[j]) {
                    u[row[j]] += delta;
                    v[j] -= delta;
                } else if (dist[j] != inf) {
                    dist[j] -= delta;
                }
            }
            col = next;
        } while (row[col]);
        do {
            const auto p = pred[col];
            row[col] = row[p];
            col = p;
        } while (col);
    }
    x.u.assign(u.begin() + 1, u.end());
    x.v.assign(v.begin() + 1, v.end());
    x.col.resize(n);
    for (size_t j = 1; j <= n; ++j) x.col[row[j] - 1] = static_cast<uint16_t>(j - 1);
    x.total = -v[0];
    return certificate(a, x);
}

inline bool check_effects(const Model &m, const planning::Flow &flow) {
    std::vector<planning::TaskSet> before(m.nodes.size());
    for (const auto t : flow.order) {
        for (const auto u : m.nodes[t].pred) {
            if (u >= t) return false;
            before[t] |= before[u];
            before[t].set(u);
        }
    }
    const uint16_t n = flow.entry();
    for (const auto &e : flow.edges) {
        if (!e.distance && e.src < n && e.dst < n && !before[e.dst][e.src]) return false;
        if (e.distance > 2) return false;
    }
    return true;
}

inline bool optimize(const Model &model, const planning::Flow &flow, planning::Machine machine, Schedule &result) {
    using namespace planning;
    if (!check_effects(model, flow)) return false;
    if (!matching(policy())) return true;
    const auto n = flow.entry();
    std::vector<uint16_t> loc(n, kNoTask);
    for (uint16_t pos = 0; pos < result.audit.size(); ++pos) {
        const uint16_t t = result.audit[pos].task;
        if (model.nodes[t].blocks == 1) loc[t] = pos;
    }
    std::array<std::vector<uint16_t>, 2> batches;
    TaskSet movable;
    for (uint16_t i = 1; i < n; ++i) {
        const auto &x = model.nodes[i];
        if (x.blocks != 1 || x.lane != Lane::Cube || x.path != Path::Local) continue;
        const auto r = x.hint.role;
        if (r != Role::Gate && r != Role::Up && r != Role::Down) continue;
        if (loc[i] == kNoTask || x.pred.size() != 1 || flow.next[i].size() != 1) return false;
        batches[r == Role::Down].push_back(i);
        movable.set(i);
    }
    for (const auto &e : flow.edges)
        if (!e.distance && e.src < n && e.dst < n && movable[e.src] && movable[e.dst]) return false;
    for (unsigned batch = 0; batch < batches.size(); ++batch) {
        const auto &ids = batches[batch];
        if (ids.empty()) continue;
        const auto begin = std::chrono::steady_clock::now();
        Matrix matrix(ids.size(), std::vector<int32_t>(ids.size(), -1));
        const int64_t rho = batch ? 7 : 5;
        const auto domain = [machine](int s) { return machine.owners == 5 && s >= 2; };
        int64_t baseline = 0;
        for (size_t row = 0; row < ids.size(); ++row) {
            const uint16_t t = ids[row];
            const auto &node = model.nodes[t];
            const auto a = node.pred.front(), b = flow.next[t].front();
            if (loc[a] == kNoTask || loc[b] == kNoTask || model.nodes[a].lane != Lane::Vector ||
                model.nodes[b].lane != Lane::Vector) return false;
            for (size_t j = 0; j < ids.size(); ++j) {
                const auto &ticket = result.audit[loc[ids[j]]];
                if (ticket.finish - ticket.start != cost(node) ||
                    node.region != model.nodes[ids[j]].region || ticket.lane != node.lane) return false;
                if (ticket.start < flow.release[t] || ticket.finish > result.header.ii ||
                    flow.tail[t] - flow.latency[t] > result.header.ii - ticket.finish ||
                    ticket.start < result.places[a].finish || ticket.finish > result.places[b].start) continue;
                auto penalty = [&](uint16_t anchor, int64_t gap) {
                    const auto s = result.audit[loc[anchor]].owner;
                    const int64_t d = s == ticket.owner ? 0 : domain(s) == domain(ticket.owner) ? 1 : 3;
                    return d + std::max<int64_t>(0, rho + d - gap);
                };
                matrix[row][j] = static_cast<int32_t>(penalty(a, ticket.start - result.places[a].finish) +
                                                     penalty(b, result.places[b].start - ticket.finish));
            }
            if (matrix[row][row] < 0) return false;
            baseline += matrix[row][row];
        }
        Solution opt;
        if (!solve(matrix, opt) || opt.total > baseline) return false;
        const auto ns = std::chrono::duration_cast<std::chrono::nanoseconds>(
            std::chrono::steady_clock::now() - begin).count();
        if (auto *f = audit_file("cost_%u_%u_%u.tsv", static_cast<unsigned>(model.phase), machine.owners, batch)) {
            std::fprintf(f, "matrix\t%zu\t%lld\t%lld\t%lld\n", ids.size(),
                         static_cast<long long>(baseline), static_cast<long long>(opt.total), static_cast<long long>(ns));
            for (size_t i = 0; i < ids.size(); ++i) {
                std::fprintf(f, "%u\t%u\t%lld\t%lld", ids[i], opt.col[i],
                             static_cast<long long>(opt.u[i]), static_cast<long long>(opt.v[i]));
                for (auto v : matrix[i]) std::fprintf(f, "\t%d", v);
                std::fputc('\n', f);
            }
            std::fclose(f);
        }
        for (size_t i = 0; i < ids.size(); ++i) {
            const auto task = ids[i];
            auto &ticket = result.audit[loc[ids[opt.col[i]]]];
            ticket.task = task;
            auto &p = result.places[task];
            p.start = ticket.start;
            p.finish = ticket.finish;
        }
    }
    return true;
}
}  // namespace simpler::hbg::elastic::v2
