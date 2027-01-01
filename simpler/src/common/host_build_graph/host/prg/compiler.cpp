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

#include <cstring>

namespace simpler::hbg::prg {

bool Compiler::configure(Topology hardware, uint32_t tracker_bits, Level level) {
    program.version = Program::VERSION;
    program.level = level;
    program.topology = hardware;
    program.owners = hardware.owners(tracker_bits);
    return program.owners != 0 || reject("no feasible exclusive partition");
}

bool Compiler::shell(uint32_t size, bool graph) {
    const uint32_t first = static_cast<uint32_t>(nodes.size());
    if (!size || uint64_t(size) + first + graph > INT32_MAX) return reject("invalid invocation size");
    const uint32_t count = size + graph;
    const uint32_t outer = static_cast<uint32_t>(shells.size());
    shells.push_back({first, count, 0, 0, graph});
    operations.resize(first + count);
    nodes.resize(first + count, Node{outer, 0, 0, 0});
    inputs.resize(first + count);
    if (graph) {
        ++program.graphs;
        const uint32_t join = first + size;
        operations[join].join = true;
        inputs[join].reserve(size);
        for (uint32_t i = first; i < join; ++i) inputs[join].push_back(i);
    }
    return true;
}

bool Compiler::depend(uint32_t from, uint32_t to, bool strong) {
    if (from >= to || to >= nodes.size()) return reject("backward or dangling dependency");
    Row &row = inputs[to];
    if (std::find(row.begin(), row.end(), from) == row.end()) {
        row.push_back(from);
        if (strong) ++program.strong_edges;
        if (nodes[from].shell != nodes[to].shell) ++program.cross_edges;
    }
    return true;
}

namespace {
struct Family {
    uint32_t representative;
    uint32_t capacity;
    uint32_t size;
    uint32_t first;
    uint32_t last;
};

uint32_t bucket(Resource resource) { return static_cast<uint32_t>(resource); }
}  // namespace

// A row may include redundant edges from different byte fragments, an
// explicit wait or the implicit join. Process in topological order. For
// each destination, inspect its direct predecessors latest-first. An
// earlier predecessor already reached from a retained one is redundant.
// Walk only the current and preceding shell. Stopping the search sooner
// can leave more edges but can never remove a required path.
void Compiler::reduce_frontiers() {
    Row visited(nodes.size(), 0, &scratch);
    Row stack(&scratch);
    for (uint32_t target = 0; target < inputs.size(); ++target) {
        auto &row = inputs[target];
        if (row.size() < 2) continue;
        const auto shell = nodes[target].shell;
        const uint32_t low = std::max(row.front(), shells[shell ? shell - 1 : shell].first);
        size_t next = row.size();
        for (size_t k = row.size(); k > 0; --k) {
            const uint32_t src = row[k - 1];
            if (visited[src] == target + 1) {
                elided.push_back({src, target});
                continue;
            }
            row[--next] = src;
            if (k == 1 || src <= low) continue;
            stack.push_back(src);
            while (!stack.empty()) {
                const uint32_t id = stack.back();
                stack.pop_back();
                const auto &prior = inputs[id];
                for (auto from = prior.rbegin(); from != prior.rend() && *from >= low; ++from) {
                    if (visited[*from] == target + 1) continue;
                    visited[*from] = target + 1;
                    if (*from != low) stack.push_back(*from);
                }
            }
        }
        if (next) row.erase(row.begin(), row.begin() + next);
    }
}

bool Compiler::lower(bool fragment) {
    const Topology &hardware = program.topology;
    const uint32_t owners = program.owners;
    if (owners == 0 || (!fragment && program.graphs == 0)) return reject("missing partition or graph");
    for (auto &row : inputs) std::sort(row.begin(), row.end());
    // A template pays for local reachability once. Removing redundant
    // local predecessors is safe even when all outer barriers are retained.
    if (fragment || program.level >= Level::Release) reduce_frontiers();
    const uint32_t word = sizeof(uint64_t) * 8;
    uint32_t cursor[static_cast<uint32_t>(Resource::Mixed) + 1]{};
    Row next(nodes.size(), 0, &scratch);
    Row children(nodes.size(), 0, &scratch);
    Row home(nodes.size(), UINT32_MAX, &scratch);
    for (uint32_t target = 0; target < nodes.size(); ++target) {
        if (!operations[target].join) for (auto u : inputs[target]) ++children[u];
    }
    Row ids(&scratch);
    ids.reserve(word);
    std::pmr::vector<Family> families(&scratch);
    groups.reserve(nodes.size());
    routes.reserve(nodes.size() * owners);
    for (Shell &invocation : shells) {
        families.clear();
        for (uint32_t id = invocation.first; id <= invocation.terminal(); ++id) {
            auto &row = inputs[id];
            const Operation &op = operations[id];
            const uint32_t capacity = hardware.capacity(op.resource);
            if (!op.blocks || (op.sync && op.blocks > capacity)) return reject("infeasible synchronous launch");
            const bool batch = program.level >= Level::Release && !op.sync && op.blocks == 1 && !op.join;
            const uint32_t limit = batch ? std::min(capacity, word) : 1;
            Family *family = nullptr;
            if (limit > 1) {
                for (auto it = families.rbegin(); it != families.rend(); ++it) {
                    if (it->size == it->capacity) continue;
                    const Operation &other = operations[it->representative];
                    if (other.lanes == op.lanes && other.resource == op.resource &&
                        other.guard.present() == op.guard.present() && inputs[it->representative] == row) {
                        family = &*it;
                        break;
                    }
                }
            }
            if (!family) {
                families.push_back({id, limit, 1, id, id});
            } else {
                next[family->last] = id;
                family->last = id;
                ++family->size;
            }
        }
        invocation.first_group = static_cast<uint32_t>(groups.size());
        invocation.groups = static_cast<uint32_t>(families.size());
        for (const Family &family : families) {
            ids.clear();
            const Operation &op = operations[family.first];
            for (uint32_t i = family.first;; i = next[i]) {
                ids.push_back(i);
                nodes[i].group = static_cast<uint32_t>(groups.size());
                if (i == family.last) break;
            }
            Formula formula = Formula::fit(ids.data(), family.size);
            if (formula.width == 0) {
                formula.base = static_cast<uint32_t>(members.size());
                members.insert(members.end(), ids.begin(), ids.end());
            } else if (family.size > 1) {
                ++program.formulas;
            }
            const uint32_t degree = static_cast<uint32_t>(inputs[family.first].size());
            groups.push_back({formula, nodes[family.first].shell, degree, family.size, op.blocks,
                              op.resource, op.sync, op.guard.present(), op.join});
            const uint32_t lanes = op.resource == Resource::Vector ? hardware.vectors / hardware.cubes : 1;
            const Partition partition{hardware.cubes, owners, lanes};
            const size_t start = routes.size();
            routes.resize(start + owners);
            if (op.resource != Resource::Control) {
                if (op.blocks == 1 && !op.sync) {
                    uint32_t &ordinal = cursor[bucket(op.resource)];
                    for (uint32_t i = 0; i < family.size; ++i) {
                        // Preserve affinity only along an actual single-user
                        // chain. A fan-out wave still stripes over all owners.
                        const auto &row = inputs[ids[i]];
                        uint32_t owner = (ordinal % hardware.cubes) % owners;
                        if (family.size == 1 && row.size() == 1 && children[row[0]] == 1 &&
                            home[row[0]] != UINT32_MAX && nodes[row[0]].shell == nodes[ids[i]].shell) {
                            owner = home[row[0]];
                        }
                        home[ids[i]] = owner;
                        if (family.size == 1) groups.back().unique_owner = owner;
                        Route &route = routes[start + owner];
                        route.mask |= uint64_t{1} << i;
                        route.count = 1;
                        ordinal = (ordinal + 1) % hardware.capacity(op.resource);
                    }
                } else {
                    uint32_t &phase = cursor[bucket(op.resource)];
                    const uint32_t available = hardware.capacity(op.resource);
                    for (uint32_t owner = 0; owner < owners; ++owner) {
                        const uint32_t begin = partition.fair_start(op.blocks, owner, phase);
                        const uint32_t blocks = partition.fair_start(op.blocks, owner + 1, phase) - begin;
                        routes[start + owner] = {blocks ? uint64_t{1} : 0, begin, blocks};
                    }
                    phase = (phase + partition.capacity(0)) % available;
                }
            }
            for (uint32_t pred : inputs[family.first]) ++nodes[pred].count;
        }
    }
    uint64_t total = 0;
    for (Node &node : nodes) {
        if (total + node.count > UINT32_MAX) return reject("fanout overflow");
        node.fanout = static_cast<uint32_t>(total);
        total += node.count;
        node.count = 0;
    }
    flat.resize(total);
    for (uint32_t g = 0; g < groups.size(); ++g) {
        const Formula &form = groups[g].members;
        const uint32_t first = form.width ? form.base : members[form.base];
        for (uint32_t pred : inputs[first]) {
            Node &src = nodes[pred];
            flat[src.fanout + src.count++] = g;
        }
    }
    return true;
}

bool Compiler::serialize(Bytes &output) {
    size_t cursor = sizeof(Program);
    auto reserve = [&cursor](const auto &data, Record &out) {
        using T = typename std::decay_t<decltype(data)>::value_type;
        constexpr size_t align = alignof(T);
        cursor = (cursor + align - 1) & ~(align - 1);
        if (cursor > UINT32_MAX || data.size() > (UINT32_MAX - cursor) / sizeof(T)) return false;
        out = {static_cast<uint32_t>(cursor), static_cast<uint32_t>(data.size())};
        cursor += sizeof(T) * data.size();
        return true;
    };
    if (!reserve(nodes, program.nodes) || !reserve(shells, program.shells) || !reserve(groups, program.groups) ||
        !reserve(flat, program.fanout) || !reserve(members, program.members) || !reserve(routes, program.routes) ||
        !reserve(instances, program.instances) || !reserve(ports, program.ports) ||
        !reserve(destinations, program.destinations) || !reserve(extras, program.extras) ||
        !reserve(patches, program.patches)) {
        return reject("release image exceeds offset domain");
    }
    if (instances.empty()) {
        program.logical_nodes = program.nodes.length;
        program.logical_groups = program.groups.length;
        program.logical_edges = program.fanout.length;
    }
    Workspace work{};
    if (!work.layout(program, nullptr, UINT32_MAX) || cursor > UINT32_MAX - alignof(Channel)) {
        return reject("release workspace overflow");
    }
    program.workspace = static_cast<uint32_t>(work.size);
    program.bytes = static_cast<uint32_t>((cursor + alignof(Channel) - 1) & ~(alignof(Channel) - 1));
    output.resize(program.bytes);
    std::memcpy(output.data(), &program, sizeof(program));
    auto emit = [&output](const auto &data, Record out) {
        if (!data.empty()) std::memcpy(output.data() + out.offset, data.data(), data.size() * sizeof(data[0]));
    };
    emit(nodes, program.nodes);
    emit(shells, program.shells);
    emit(groups, program.groups);
    emit(flat, program.fanout);
    emit(members, program.members);
    emit(routes, program.routes);
    emit(instances, program.instances);
    emit(ports, program.ports);
    emit(destinations, program.destinations);
    emit(extras, program.extras);
    emit(patches, program.patches);
    return true;
}

}  // namespace simpler::hbg::prg
