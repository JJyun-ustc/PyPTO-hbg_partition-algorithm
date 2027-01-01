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

#include "host_build_graph/host/prg/compiler.h"

namespace simpler::hbg::prg {

bool Compiler::validate(const View &view, bool audit) {
    if (view.header->nodes.length != nodes.size() || view.header->shells.length != shells.size() ||
        view.header->groups.length != groups.size()) return reject("section count mismatch");
    Rows reverse(&scratch);
    reverse.resize(groups.size());
    for (uint32_t i = 0; i < nodes.size(); ++i) {
        const Node &node = view.nodes[i];
        if (node.shell >= shells.size() || node.group >= groups.size() ||
            !view.header->fanout.contains(node.fanout, node.count)) return reject("invalid CSR row");
        const Shell &owner = view.shells[node.shell];
        if (!owner.size || !view.header->nodes.contains(owner.first, owner.size) ||
            i < owner.first || i > owner.terminal()) return reject("invalid invocation");
        for (uint32_t j = 0; j < node.count; ++j) {
            const uint32_t target = view.edges[node.fanout + j];
            if (target >= groups.size() || (!reverse[target].empty() && reverse[target].back() == i)) {
                return reject("invalid or duplicate wake");
            }
            reverse[target].push_back(i);
        }
    }
    Row seen(nodes.size(), 0, &scratch);
    const uint32_t owners = program.owners;
    for (uint32_t id = 0; id < groups.size(); ++id) {
        const Group &group = view.groups[id];
        if (!group.count || group.count > sizeof(uint64_t) * 8 ||
            group.predecessors != reverse[id].size() || group.shell >= shells.size() ||
            (!group.members.width && !view.header->members.contains(group.members.base, group.count))) {
            return reject("invalid group");
        }
        if (group.unique_owner != UINT32_MAX &&
            (group.sync || group.count != 1 || group.blocks != 1 || group.unique_owner >= owners ||
             view.route(id, group.unique_owner).mask != 1)) return reject("wrong singleton destination");
        const Shell &shell = view.shells[group.shell];
        if (!view.header->groups.contains(shell.first_group, shell.groups) ||
            id < shell.first_group || id >= shell.first_group + shell.groups) return reject("group outside shell");
        for (uint32_t j = 0; j < group.count; ++j) {
            const uint32_t task = view.member(group, j);
            if (task >= nodes.size() || view.nodes[task].group != id || view.nodes[task].shell != group.shell ||
                seen[task]++ || reverse[id] != inputs[task] || (!reverse[id].empty() && reverse[id].back() >= task)) {
                return reject("loss of order or duplicate membership");
            }
            const Operation &op = operations[task];
            if ((group.count > 1 && (op.sync || op.blocks != 1 ||
                                      op.lanes != operations[view.member(group, 0)].lanes)) ||
                op.sync != group.sync || op.blocks != group.blocks || op.resource != group.resource ||
                op.join != group.join || op.guard.present() != group.predicated) return reject("resource mismatch");
            uint32_t covered = 0;
            for (uint32_t owner = 0; owner < owners; ++owner) {
                const Route &route = view.route(id, owner);
                if (route.mask & ~low_bits(group.count)) return reject("invalid owner mask");
                if (!(route.mask & (uint64_t{1} << j))) continue;
                if (!route.count || route.first_block != covered || route.count > op.blocks - covered) {
                    return reject("overlapping or missing block");
                }
                covered += route.count;
            }
            if (covered != (op.resource == Resource::Control ? 0u : op.blocks)) return reject("incomplete block coverage");
        }
    }
    if (std::find(seen.begin(), seen.end(), 0) != seen.end()) return reject("missing group member");
    if (!audit) return true;

    // Independent of the endpoint sweep and local frontier reduction.
    const size_t words = (nodes.size() + 63) / 64;
    std::pmr::vector<uint64_t> closure(words * nodes.size(), 0, &scratch);
    for (uint32_t i = 0; i < nodes.size(); ++i) {
        auto *to = closure.data() + i * words;
        for (uint32_t from : reverse[view.nodes[i].group]) {
            const auto *src = closure.data() + from * words;
            for (uint32_t w = 0; w <= from / 64; ++w) to[w] |= src[w];
            to[from / 64] |= uint64_t{1} << (from % 64);
        }
    }
    auto implies = [&](uint32_t from, uint32_t to) {
        return from < to && to < nodes.size() &&
               (closure[to * words + from / 64] & (uint64_t{1} << (from % 64)));
    };
    for (const auto &item : obligations) {
        if (!implies(item.from, item.to)) return reject(item.reason);
    }
    // The final shell geometry, not the join input row, specifies who is
    // owed completion. A missing join predecessor must fail even if no
    // explicit edge or data conflict ever mentioned this member.
    for (uint32_t k = 0; k < view.header->shells.length; ++k) {
        const Shell &s = view.shells[k];
        if (!s.graph) continue;
        if (s.size < 2 || !view.header->nodes.contains(s.first, s.size) ||
            !view.groups[view.nodes[s.terminal()].group].join) return reject("missing invocation join");
        for (uint32_t j = s.first; j < s.terminal(); ++j) {
            if (!implies(j, s.terminal())) return reject("incomplete invocation join");
        }
    }
    for (const RemovedEdge &edge : elided) {
        if (edge.source >= edge.target || edge.target >= nodes.size() ||
            !(closure[edge.target * words + edge.source / 64] & (uint64_t{1} << (edge.source % 64)))) {
            return reject("frontier reduction lost a required path");
        }
    }
    for (uint32_t i = 0; i < accesses.size(); ++i) {
        const Access &a = accesses[i];
        for (uint32_t j = i + 1; j < accesses.size(); ++j) {
            const Access &b = accesses[j];
            if (a.node == b.node || (!a.write && !b.write) || a.region.end <= b.region.begin ||
                b.region.end <= a.region.begin || a.region.empty() || b.region.empty()) continue;
            if (view.nodes[a.node].shell == view.nodes[b.node].shell && a.authorized_pair(b)) continue;
            if (!(closure[b.node * words + a.node / 64] & (uint64_t{1} << (a.node % 64)))) {
                return reject("unordered conflicting accesses");
            }
        }
    }
    return true;
}

}  // namespace simpler::hbg::prg
