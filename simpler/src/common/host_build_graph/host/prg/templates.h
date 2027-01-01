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
#include <memory_resource>
#include <tuple>

#include "host_build_graph/host/prg/modulo.h"

namespace simpler::hbg::prg {

// Translation contracts use byte coordinates. All members of one alias
// partition translate together. A view may move on the next invocation.
struct Parameter {
    Region allocation;
    uint64_t origin;
    bool internal{};
};

struct FrontierFace {
    uint32_t argument;
    Region relative;
    Record first, first_write, last_read, last_write;
    bool writes;
    bool live_in;
};

struct Endpoint {
    uint64_t address;
    uint32_t id;
    bool opening;

    bool operator<(const Endpoint &o) const {
        return std::tie(address, opening, id) < std::tie(o.address, o.opening, o.id);
    }
};

struct Schema {
    uint64_t handle{};
    uint32_t node{}, group{}, size{}, count{}, formulas{}, local_edges{}, repairs{}, strong{};
    uint32_t ports{};
    Rows parents;
    std::pmr::vector<uint64_t> ancestors;
    Row roots;
    Row boundary_nodes;
    std::pmr::vector<FrontierFace> faces;
    std::pmr::vector<Ticket> waits;
    std::pmr::vector<Operand> operands;

    explicit Schema(Scratch &pool) : parents(&pool), ancestors(&pool), roots(&pool), boundary_nodes(&pool), faces(&pool), waits(&pool), operands(&pool) {}
};

class TemplateLink {
    struct Slice {
        Region bounds;
        uint32_t shell;
        const FrontierFace *face;
    };
    struct Dependency {
        Ticket from, to;
        bool operator<(const Dependency &o) const {
            return std::tie(from.shell, from.index, to.shell, to.index) <
                   std::tie(o.from.shell, o.from.index, o.to.shell, o.to.index);
        }
        bool operator==(const Dependency &o) const {
            return from.shell == o.from.shell && from.index == o.from.index &&
                   to.shell == o.to.shell && to.index == o.to.index;
        }
    };
    struct Touch {
        uint32_t task;
        bool read{}, write{}, definite{};
    };

    Compiler &out_;
    Scratch &pool_;
    std::pmr::vector<Schema> schemas_;
    Row binding_;
    std::pmr::vector<Slice> slices_;
    std::pmr::vector<Dependency> links_;
    struct Relation {
        uint32_t source;
        uint32_t target;
        uint32_t previous;
        uint32_t words;
        uint64_t *bits;
    };
    Modulo modulo_;
    Row heads_;
    std::pmr::vector<Relation> relations_;

    // Obligations from the same two instances share one compact relation.
    // Repeated byte fragments set a bit, rather than growing a list of edges.
    void require(Ticket from, Ticket to) {
        const auto &src = schema(from.shell);
        const auto &dst = schema(to.shell);
        uint32_t &head = heads_[to.shell];
        uint32_t id = head;
        while (id != EMPTY && relations_[id].source != from.shell) id = relations_[id].previous;
        if (id == EMPTY) {
            const uint32_t words = (src.size + 63) / 64;
            const size_t n = size_t(words) * dst.count;
            auto *bits = static_cast<uint64_t *>(pool_.allocate(n * sizeof(uint64_t), alignof(uint64_t)));
            std::fill_n(bits, n, 0);
            id = static_cast<uint32_t>(relations_.size());
            relations_.push_back({from.shell, to.shell, head, words, bits});
            head = id;
        }
        auto &edge = relations_[id];
        const uint32_t u = from.index - src.node;
        edge.bits[size_t(to.index - dst.group) * edge.words + u / 64] |= uint64_t{1} << (u % 64);
    }

    // For a target group, all its local predecessors already imply their
    // incoming requirements. For a new requirement u -> g, u also implies
    // every strict ancestor of u. Walk producers latest first, marking the
    // precise closure actually covered by the retained edges.
    void minimize() {
        std::pmr::vector<uint64_t> covered(&pool_);
        for (const Relation &edge : relations_) {
            const Schema &src = schema(edge.source), &dst = schema(edge.target);
            const uint32_t width = edge.words;
            for (uint32_t g = 0; g < dst.count; ++g) {
                covered.assign(width, 0);
                for (uint32_t predecessor : dst.parents[g]) {
                    for (uint32_t j = 0; j < width; ++j) {
                        covered[j] |= edge.bits[size_t(predecessor) * width + j];
                    }
                }
                uint64_t *row = edge.bits + size_t(g) * width;
                for (uint32_t j = width; j-- > 0;) {
                    while (uint64_t unmet = row[j] & ~covered[j]) {
                        const uint32_t bit = 63u - static_cast<uint32_t>(__builtin_clzll(unmet));
                        const uint32_t v = j * 64 + bit;
                        links_.push_back({node(edge.source, v), {edge.target, dst.group + g}});
                        covered[j] |= uint64_t{1} << bit;
                        const uint64_t *prior = src.ancestors.data() + size_t(v) * width;
                        for (uint32_t k = 0; k <= j; ++k) covered[k] |= prior[k];
                    }
                }
                std::copy(covered.begin(), covered.end(), row);
            }
        }
    }


    // Compute the four antichains once, using the repaired local order.
    // A cooperative incomparable write is never treated as a dominating
    // definition. No read-before-write scratch lease can be renamed.
    bool project(Schema &s, const Compiler &local, const Parameter *params, uint32_t count) {
        const size_t width = (s.size + 63) / 64;
        auto &ancestors = s.ancestors;
        ancestors.resize(s.size * width, 0);
        s.parents.resize(s.count);
        for (uint32_t i = 0; i < s.count; ++i) {
            const auto &f = local.groups[i].members;
            const auto representative = f.width ? f.base : local.members[f.base];
            for (auto p : local.inputs[representative]) {
                uint32_t g = local.nodes[p].group;
                if (g >= i) return false;
                if (s.parents[i].empty() || s.parents[i].back() != g) s.parents[i].push_back(g);
            }
        }
        for (uint32_t v = 0; v < s.size; ++v) {
            auto *bits = ancestors.data() + v * width;
            for (uint32_t u : local.inputs[v]) {
                if (u >= v) return false;
                for (size_t j = 0; j <= u / 64; ++j) bits[j] |= ancestors[u * width + j];
                bits[u / 64] |= uint64_t{1} << (u % 64);
            }
        }
        auto before = [&](uint32_t a, uint32_t b) {
            return (ancestors[b * width + a / 64] >> (a % 64)) & 1;
        };
        std::pmr::vector<Endpoint> events(&pool_);
        events.reserve(2 * local.accesses.size());
        for (uint32_t i = 0; i < local.accesses.size(); ++i) {
            const auto &a = local.accesses[i];
            if (a.origin == UINT32_MAX || a.region.empty()) continue;
            if (a.origin >= count || !params[a.origin].allocation.covers(a.region)) return false;
            const uint64_t origin = params[a.origin].origin;
            if (a.region.begin < origin) return false;
            s.operands.push_back({{a.region.begin - origin, a.region.end - origin}, a.origin, a.tensor,
                                  a.opaque || a.predicate || local.operations[a.node].guard.present()});
            events.push_back({a.region.begin, i, true});
            events.push_back({a.region.end, i, false});
        }
        std::sort(events.begin(), events.end());
        Row active(&pool_);
        std::pmr::vector<Touch> tasks(&pool_);
        for (size_t i = 0; i < events.size();) {
            const uint64_t begin = events[i].address;
            do {
                const Endpoint e = events[i++];
                const auto it = std::lower_bound(active.begin(), active.end(), e.id);
                if (e.opening) active.insert(it, e.id);
                else if (it == active.end() || *it != e.id) return false;
                else active.erase(it);
            } while (i < events.size() && events[i].address == begin);
            if (active.empty() || i == events.size()) continue;
            const uint32_t rep = local.accesses[active.front()].origin;
            const uint64_t base = params[rep].origin;
            if (begin < base) return false;
            FrontierFace face{rep, {begin - base, events[i].address - base}, {}, {}, {}, {}, false, false};
            tasks.clear();
            for (uint32_t a : active) {
                const auto &access = local.accesses[a];
                if (!(params[access.origin].allocation == params[rep].allocation)) return false;
                if (tasks.empty() || tasks.back().task != access.node) tasks.push_back({access.node});
                auto &x = tasks.back();
                x.write |= access.write;
                x.read |= access.read;
                x.definite |= access.pure_output && access.write && access.dense && !access.read &&
                              !access.opaque && !local.operations[access.node].guard.present();
                face.writes |= access.write;
            }
            auto emit = [&](Record &r, auto select) {
                r.offset = static_cast<uint32_t>(s.boundary_nodes.size());
                for (const auto &a : tasks) if (select(a)) s.boundary_nodes.push_back(a.task);
                r.length = static_cast<uint32_t>(s.boundary_nodes.size()) - r.offset;
            };
            emit(face.first, [&](Touch a) {
                for (const auto &b : tasks) if (before(b.task, a.task)) return false;
                return true;
            });
            emit(face.first_write, [&](Touch a) {
                if (!a.write) return false;
                for (const auto &b : tasks) if (b.write && before(b.task, a.task)) return false;
                return true;
            });
            emit(face.last_read, [&](Touch a) {
                if (a.write) return false;
                for (const auto &b : tasks) if (before(a.task, b.task)) return false;
                return true;
            });
            emit(face.last_write, [&](Touch a) {
                if (!a.write) return false;
                for (const auto &b : tasks) if (b.write && before(a.task, b.task)) return false;
                return true;
            });
            // Kill-before-use on this elementary interval. A manual scope
            // changes ordering obligations, never the pure-output contract.
            // The sole minimal writer must strictly precede every other
            // overlapping effect, including all cooperative accumulations.
            face.live_in = true;
            for (const auto &w : tasks) {
                if (!w.definite || w.read) continue;
                bool dominates = true;
                for (const auto &x : tasks) {
                    if (x.task != w.task && !before(w.task, x.task)) dominates = false;
                }
                if (dominates) {
                    face.live_in = false;
                    break;
                }
            }
            s.faces.push_back(face);
        }
        if (out_.program.level == Level::Ownership) {
            // O2 promises whole-invocation ordering for conflicts. Coarsen
            // the actual footprint of each alias class to its hull; widening
            // cannot drop a conflict. Do not form member-pair relations.
            size_t used = 0;
            for (const auto &f : s.faces) {
                const Parameter &operand = params[f.argument];
                if (used) {
                    auto &prior = s.faces[used - 1];
                    const Parameter &first = params[prior.argument];
                    if (first.allocation == operand.allocation) {
                        prior.relative.end = operand.origin + f.relative.end - first.origin;
                        prior.writes |= f.writes;
                        prior.live_in |= f.live_in;
                        continue;
                    }
                }
                s.faces[used++] = f;
            }
            s.faces.resize(used);
        }
        return true;
    }

    const Schema &schema(uint32_t shell) const { return schemas_[binding_[shell]]; }
    Ticket node(uint32_t shell, uint32_t task) const { return {shell, schema(shell).node + task}; }
    Ticket group(Ticket n) const { return {n.shell, out_.nodes[n.index].group}; }

    void connect(Ticket producer, Ticket consumer) {
        if (out_.program.level == Level::Ownership) producer = terminal(producer.shell);
        require(producer, group(consumer));
    }

    // Each interval is translated from a parameter, never an assumed stride
    // between consecutive shells. Sweep equal endpoints in half-open order.
    bool cross_frontiers() {
        std::pmr::vector<Endpoint> events(&pool_);
        events.reserve(slices_.size() * 2);
        for (uint32_t i = 0; i < slices_.size(); ++i) {
            events.push_back({slices_[i].bounds.begin, i, true});
            events.push_back({slices_[i].bounds.end, i, false});
        }
        std::sort(events.begin(), events.end());
        Row active(&pool_);
        std::pmr::vector<Ticket> writers(&pool_), readers(&pool_);
        uint32_t nwrite = 0;
        for (size_t k = 0; k < events.size();) {
            const uint64_t address = events[k].address;
            do {
                const auto &e = events[k++];
                const auto it = std::lower_bound(active.begin(), active.end(), e.id);
                if (e.opening) {
                    active.insert(it, e.id);
                    nwrite += slices_[e.id].face->writes;
                } else {
                    if (it == active.end() || *it != e.id) return false;
                    active.erase(it);
                    nwrite -= slices_[e.id].face->writes;
                }
            } while (k < events.size() && events[k].address == address);
            if (!nwrite || active.size() < 2) continue;
            ++out_.program.fragments;
            if (out_.program.level == Level::Ownership) {
                // Add only shell-level edges in this mode. The previous
                // writer dominates all older writers and earlier readers.
                uint32_t writer = EMPTY;
                size_t read_begin = 0;
                for (size_t j = 0; j < active.size(); ++j) {
                    const auto &now = slices_[active[j]];
                    if (writer != EMPTY && !barrier(writer, now.shell)) return false;
                    if (!now.face->writes) continue;
                    for (size_t r = read_begin; r < j; ++r) {
                        if (!barrier(slices_[active[r]].shell, now.shell)) return false;
                    }
                    writer = now.shell;
                    read_begin = j + 1;
                }
                continue;
            }
            writers.clear();
            readers.clear();
            uint32_t previous = UINT32_MAX;
            for (uint32_t j : active) {
                const Slice &x = slices_[j];
                const uint32_t shell = x.shell;
                if (previous == shell) return false;  // unresolved overlapping translations
                previous = shell;
                const auto &face = *x.face;
                const auto &indices = schema(shell).boundary_nodes;
                auto each = [&](Record list, auto visit) {
                    for (uint32_t i = 0; i < list.length; ++i) visit(node(shell, indices[list.offset + i]));
                };
                if (!writers.empty()) each(face.first, [&](Ticket to) {
                    for (Ticket from : writers) connect(from, to);
                });
                if (face.writes) {
                    if (!readers.empty()) each(face.first_write, [&](Ticket to) {
                        for (Ticket from : readers) connect(from, to);
                    });
                    writers.clear();
                    readers.clear();
                    each(face.last_write, [&](Ticket from) { writers.push_back(from); });
                }
                each(face.last_read, [&](Ticket from) { readers.push_back(from); });
            }
        }
        return true;
    }

    // Each dynamic gate is allocated exactly once, regardless of fan-in.
    // Only nodes with cross-instance consumers pay for an outgoing span.
    bool pack() {
        auto &p = out_.program;
        std::sort(links_.begin(), links_.end());
        links_.erase(std::unique(links_.begin(), links_.end()), links_.end());
        if (links_.size() > UINT32_MAX - p.logical_edges) return false;
        p.cross_edges = static_cast<uint32_t>(links_.size());
        p.logical_edges += p.cross_edges;
        for (const auto &link : links_) {
            if (link.from.shell >= link.to.shell) return false;
            auto &port = out_.nodes[link.from.index].port;
            if (port == UINT32_MAX) port = schemas_[binding_[link.from.shell]].ports++;
        }
        for (uint32_t i = 0; i < binding_.size(); ++i) {
            const uint32_t n = schema(i).ports;
            if (n > UINT32_MAX - out_.ports.size()) return false;
            out_.instances[i].outgoing = static_cast<uint32_t>(out_.ports.size());
            out_.ports.resize(out_.ports.size() + n);
        }
        out_.destinations.reserve(links_.size());
        for (const auto &link : links_) {
            const auto &s = out_.instances[link.from.shell];
            auto &row = out_.ports[s.outgoing + out_.nodes[link.from.index].port];
            if (!row.length) row.offset = static_cast<uint32_t>(out_.destinations.size());
            ++row.length;
            out_.destinations.push_back(link.to);
        }
        std::sort(links_.begin(), links_.end(), [](auto a, auto b) {
            return std::tie(a.to.shell, a.to.index) < std::tie(b.to.shell, b.to.index);
        });
        size_t key = 0;
        for (uint32_t i = 0; i < binding_.size(); ++i) {
            auto &inst = out_.instances[i];
            inst.incoming = static_cast<uint32_t>(out_.extras.size());
            while (key < links_.size() && links_[key].to.shell == i) {
                const uint32_t index = links_[key].to.index;
                size_t next = key + 1;
                while (next < links_.size() && links_[next].to.shell == i && links_[next].to.index == index) ++next;
                if (index < inst.group || index - inst.group >= schema(i).count ||
                    next - key >= UINT32_MAX - out_.groups[index].predecessors) return false;
                out_.groups[index].direct = false;
                out_.extras.push_back({index, static_cast<uint32_t>(next - key)});
                key = next;
            }
            inst.inputs = static_cast<uint32_t>(out_.extras.size()) - inst.incoming;
            p.independent += !inst.inputs && out_.shells[i].graph;
        }
        p.templates = static_cast<uint32_t>(schemas_.size());
        return key == links_.size();
    }

public:
    explicit TemplateLink(Compiler &out, uint32_t shells, bool rename = true) :
        out_(out), pool_(out.scratch), schemas_(&pool_), binding_(&pool_), slices_(&pool_), links_(&pool_),
        modulo_(out, rename), heads_(shells, EMPTY, &pool_), relations_(&pool_) {
        schemas_.reserve(shells);
        binding_.reserve(shells);
        out.instances.reserve(shells);
        out.shells.reserve(shells);
    }

    const Schema &at(uint32_t shell) const { return schema(shell); }
    Ticket terminal(uint32_t s) const { return node(s, schema(s).size - 1); }
    uint32_t find(uint64_t handle) const {
        for (uint32_t i = 0; i < schemas_.size(); ++i) if (schemas_[i].handle == handle) return i;
        return UINT32_MAX;
    }

    // Install immutable local tables once, rebasing only their template indices.
    // The physical vectors grow with the sum of distinct template sizes.
    bool define(uint64_t handle, const Compiler &body, const Parameter *params, uint32_t count,
                uint32_t &index) {
        if (body.shells.size() != 1 || body.groups.empty() ||
            out_.nodes.size() + body.nodes.size() > INT32_MAX ||
            out_.flat.size() + body.flat.size() > UINT32_MAX) return false;
        index = static_cast<uint32_t>(schemas_.size());
        schemas_.emplace_back(pool_);
        auto &s = schemas_.back();
        s.handle = handle;
        s.node = static_cast<uint32_t>(out_.nodes.size());
        s.group = static_cast<uint32_t>(out_.groups.size());
        s.size = static_cast<uint32_t>(body.nodes.size());
        s.count = static_cast<uint32_t>(body.groups.size());
        s.local_edges = static_cast<uint32_t>(body.flat.size());
        s.formulas = body.program.formulas;
        s.repairs = body.program.repaired;
        s.strong = body.program.strong_edges;
        for (Node n : body.nodes) {
            n.fanout += static_cast<uint32_t>(out_.flat.size());
            n.group += s.group;
            out_.nodes.push_back(n);
        }
        for (Group g : body.groups) {
            if (!g.predecessors) s.roots.push_back(static_cast<uint32_t>(out_.groups.size()));
            g.members.base += g.members.width ? s.node : static_cast<uint32_t>(out_.members.size());
            // Only a sole immutable arrival may bypass a gate. Removing
            // eligibility below for any incidence is conservative for all
            // invocations of this shared template.
            g.direct = g.predecessors <= 1;
            out_.groups.push_back(g);
        }
        for (auto x : body.members) out_.members.push_back(s.node + x);
        for (auto g : body.flat) out_.flat.push_back(s.group + g);
        out_.routes.insert(out_.routes.end(), body.routes.begin(), body.routes.end());
        return project(s, body, params, count);
    }

    void parameter_wait(uint32_t schema_id, uint32_t argument, uint32_t member) {
        schemas_[schema_id].waits.push_back({argument, member});
    }

    bool instantiate(uint32_t index, bool graph, const Parameter *params, uint32_t count) {
        auto &p = out_.program;
        const auto &s = schemas_[index];
        if (p.logical_nodes > INT32_MAX - s.size || p.logical_edges > UINT32_MAX - s.local_edges ||
            s.faces.size() > UINT32_MAX - slices_.size()) return false;
        const uint32_t shell = static_cast<uint32_t>(binding_.size());
        binding_.push_back(index);
        out_.shells.push_back({p.logical_nodes, s.size, p.logical_groups, s.count, graph});
        out_.instances.push_back({s.node, s.group, 0, 0, 0, shell % p.owners});
        p.logical_nodes += s.size;
        p.logical_groups += s.count;
        p.logical_edges += s.local_edges;
        p.formulas += s.formulas;
        p.repaired += s.repairs;
        p.strong_edges += s.strong;
        p.graphs += graph;
        for (const auto &a : s.operands) {
            if (a.argument >= count) return false;
            const auto &param = params[a.argument];
            if (!param.internal) continue;
            Region bounds{};
            if (!add_checked(param.origin, a.relative.begin, bounds.begin) ||
                !add_checked(param.origin, a.relative.end, bounds.end) ||
                !param.allocation.covers(bounds)) return false;
            modulo_.add(bounds, param.allocation, shell, a.tensor, true, false,
                        !graph || a.opaque || a.tensor == UINT32_MAX);
        }
        for (const auto &f : s.faces) {
            if (f.argument >= count) return false;
            const auto &param = params[f.argument];
            Region actual{};
            if (!add_checked(param.origin, f.relative.begin, actual.begin) ||
                !add_checked(param.origin, f.relative.end, actual.end) ||
                !param.allocation.covers(actual)) return false;
            if (param.internal) {
                modulo_.add(actual, param.allocation, shell, static_cast<uint32_t>(slices_.size()), false,
                            f.live_in, !graph);
            }
            slices_.push_back({actual, shell, &f});
        }
        return true;
    }

    bool barrier(uint32_t predecessor, uint32_t shell) {
        if (predecessor >= shell) return false;
        const auto &next = schema(shell);
        if (out_.program.level == Level::Ownership) {
            auto &head = heads_[shell];
            for (uint32_t i = head; i != EMPTY; i = relations_[i].previous) {
                if (relations_[i].source == predecessor) return true;
            }
            relations_.push_back({predecessor, shell, head, 0, nullptr});
            head = static_cast<uint32_t>(relations_.size() - 1);
            for (auto g : next.roots) {
                links_.push_back({terminal(predecessor), {shell, g}});
                ++out_.program.strong_edges;
            }
            return true;
        }
        for (auto g : next.roots) {
            require(terminal(predecessor), {shell, g});
            ++out_.program.strong_edges;
        }
        return true;
    }

    bool wait_for(uint32_t predecessor, uint32_t shell, uint32_t member) {
        if (predecessor >= shell || member >= schema(shell).size) return false;
        if (out_.program.level == Level::Ownership) return barrier(predecessor, shell);
        require(terminal(predecessor), group(node(shell, member)));
        ++out_.program.strong_edges;
        return true;
    }

    bool finish() {
        if (!modulo_.run(slices_)) return false;
        if (!cross_frontiers()) return false;
        if (out_.program.level != Level::Ownership) minimize();
        return pack();
    }
};

// Independent audit only. Re-expand the serialized device tables, traversing
// the same ports and owner rotations as the firmware. Orders and byte effects
// come from a second reading of the original, uncompressed submissions.
inline bool recover_templates(Compiler &expanded, const View &packed) {
    const Program &p = *packed.header;
    if (!packed.instances || expanded.nodes.size() != p.logical_nodes ||
        expanded.shells.size() != p.shells.length || expanded.program.owners != p.owners) return false;
    auto &pool = expanded.scratch;
    Rows reverse(&pool);
    reverse.resize(p.logical_groups);
    Row arity(p.logical_groups, 0, &pool);
    expanded.groups.reserve(p.logical_groups);
    expanded.routes.reserve(size_t(p.logical_groups) * p.owners);
    for (uint32_t sid = 0; sid < p.shells.length; ++sid) {
        const auto &s = packed.shells[sid];
        const Instance &b = packed.instances[sid];
        auto &shell = expanded.shells[sid];
        if (s.first != shell.first || s.size != shell.size || s.graph != shell.graph ||
            s.first_group != expanded.groups.size() || b.rotation >= p.owners ||
            !p.nodes.contains(b.node, s.size) || !p.groups.contains(b.group, s.groups) ||
            !p.extras.contains(b.incoming, b.inputs)) return false;
        shell = s;
        for (uint32_t j = 0; j < s.groups; ++j) {
            Ticket g{sid, b.group + j};
            auto family = packed.groups[g.index];
            if (!family.count || family.count > 64 ||
                (!family.members.width && !p.members.contains(family.members.base, family.count))) return false;
            arity[s.first_group + j] = family.predecessors;
            family.shell = sid;
            family.unique_owner = packed.unique(g);
            const uint32_t begin = static_cast<uint32_t>(expanded.members.size());
            for (uint32_t i = 0; i < family.count; ++i) {
                const uint32_t task = packed.member(family, i);
                if (task < b.node || task - b.node >= s.size || packed.nodes[task].group != g.index) return false;
                expanded.members.push_back(s.first + task - b.node);
            }
            family.members = {begin, 0, 0, 0};
            expanded.groups.push_back(family);
            for (uint32_t k = 0; k < p.owners; ++k) expanded.routes.push_back(packed.placed(g, k));
        }
        for (uint32_t j = 0; j < b.inputs; ++j) {
            const Extra &extra = packed.extras[b.incoming + j];
            if (extra.group < b.group || extra.group - b.group >= s.groups) return false;
            arity[s.first_group + extra.group - b.group] += extra.count;
        }
        for (uint32_t j = 0; j < s.size; ++j) {
            const Ticket source{sid, b.node + j};
            const auto &n = packed.nodes[source.index];
            if (!p.fanout.contains(n.fanout, n.count) || n.group < b.group || n.group - b.group >= s.groups) return false;
            if (n.port != UINT32_MAX) {
                if (uint64_t(n.port) + b.outgoing >= p.ports.length) return false;
                const auto &r = packed.ports[b.outgoing + n.port];
                if (!p.destinations.contains(r.offset, r.length)) return false;
            }
            uint32_t id = s.first + j;
            Node &node = expanded.nodes[id];
            node.group = s.first_group + n.group - b.group;
            node.fanout = static_cast<uint32_t>(expanded.flat.size());
            if (!packed.successors(source, [&](Ticket dst) {
                if (dst.shell < sid || dst.shell >= p.shells.length) return false;
                uint32_t start = packed.group_start(dst.shell);
                if (dst.index < start || dst.index - start >= packed.shells[dst.shell].groups) return false;
                uint32_t target = packed.group_id(dst);
                if (target >= reverse.size()) return false;
                reverse[target].push_back(id);
                expanded.flat.push_back(target);
                return true;
            })) return false;
            node.count = static_cast<uint32_t>(expanded.flat.size()) - node.fanout;
        }
    }
    if (expanded.groups.size() != p.logical_groups || expanded.flat.size() != p.logical_edges) return false;
    for (uint32_t g = 0; g < p.logical_groups; ++g) {
        if (arity[g] != reverse[g].size()) return false;
        if (expanded.groups[g].direct) {
            const auto internal = expanded.groups[g].predecessors;
            if (internal > 1 || internal != arity[g]) return false;
        }
        expanded.groups[g].predecessors = arity[g];
    }
    for (uint32_t id = 0; id < p.logical_nodes; ++id) {
        expanded.inputs[id] = reverse[expanded.nodes[id].group];
    }
    return true;
}

}  // namespace simpler::hbg::prg
