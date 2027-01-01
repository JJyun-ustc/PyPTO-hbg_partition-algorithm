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

#include <stddef.h>
#include <stdint.h>
#include "host_build_graph/prg/protocol.h"

namespace simpler::hbg::prg {

// Keep the compatibility scheduler's existing power-of-two ring geometry.
inline uint64_t completion_ring_slots(uint32_t tasks) {
    uint64_t slots = 256;
    while (slots < tasks) slots <<= 1;
    return slots;
}

struct Node {
    uint32_t shell;
    uint32_t fanout;
    uint32_t count;
    uint32_t group;
    uint32_t port{UINT32_MAX};
};

struct Shell {
    uint32_t first;
    uint32_t size;
    uint32_t first_group;
    uint32_t groups;
    uint32_t graph;

    uint32_t terminal() const { return first + size - 1; }
};

struct Group {
    Formula members;
    uint32_t shell;
    uint32_t predecessors;
    uint32_t count;
    uint32_t blocks;
    Resource resource;
    bool sync;
    bool predicated;
    bool join;
    bool direct{false};
    uint32_t unique_owner{UINT32_MAX};
};

struct Route {
    uint64_t mask;
    uint32_t first_block;
    uint32_t count;
};

// A reference carries an invocation and an index in an immutable template.
// Only mutable state is addressed in the expanded, per-invocation domain.
struct Ticket {
    uint32_t shell;
    uint32_t index;
};

struct Instance {
    uint32_t node;
    uint32_t group;
    uint32_t outgoing;
    uint32_t incoming;
    uint32_t inputs;
    uint32_t rotation;
    uint32_t patch_begin{};
    uint32_t patch_count{};
};

// The tensor index names an operand in the immutable, validated definition
// pool. Rebase only the buffer, retaining all strides and view offsets.
struct Rebase {
    uint32_t shell;
    uint32_t tensor;
    uint32_t offset;
    uint32_t extent;
    uint64_t source;
};

struct Extra {
    uint32_t group;
    uint32_t count;
};

struct Message {
    Ticket ticket;
    uint32_t next;
    uint32_t offset;
    uint64_t mask;
};

struct Record {
    uint32_t offset;
    uint32_t length;

    bool contains(uint32_t index, uint32_t count) const { return index <= length && count <= length - index; }
};

struct Program {
    static constexpr uint32_t VERSION = 5;
    uint32_t version;
    uint32_t bytes;
    uint32_t workspace;
    uint32_t owners;
    Topology topology;
    Level level;
    Record nodes;
    Record shells;
    Record groups;
    Record fanout;
    Record members;
    Record routes;
    Record instances;
    Record ports;
    Record destinations;
    Record extras;
    Record patches;
    uint64_t symbol_base;
    uint64_t renamed_bytes;
    uint32_t backing;
    uint32_t alignment;
    uint32_t renamed;
    uint32_t escapes;
    uint32_t logical_nodes;
    uint32_t logical_groups;
    uint32_t logical_edges;
    uint32_t templates;
    uint32_t repeated_internal;
    uint32_t internal_live_in;
    uint32_t independent;
    Record definitions;
    uint32_t graphs;
    uint32_t formulas;
    uint32_t cross_edges;
    uint32_t strong_edges;
    uint32_t repaired;
    uint32_t fragments;

    template <typename T>
    const T *section(Record record) const {
        if (record.offset < sizeof(Program) || record.offset > bytes ||
            record.length > (bytes - record.offset) / sizeof(T) || record.offset % alignof(T)) return nullptr;
        return reinterpret_cast<const T *>(reinterpret_cast<const char *>(this) + record.offset);
    }
};

struct View {
    const Program *header;
    const Node *nodes;
    const Shell *shells;
    const Group *groups;
    const uint32_t *edges;
    const uint32_t *indices;
    const Route *routes;
    const Instance *instances;
    const Record *ports;
    const Ticket *destinations;
    const Extra *extras;
    const Rebase *patches;

    template <class Tensor>
    bool relocate(uint32_t sid, Tensor *pool, uint32_t count, uint8_t *storage) const {
        if (!header->patches.length) return true;
        if (sid >= header->instances.length || !storage) return false;
        const auto &inst = instances[sid];
        if (!header->patches.contains(inst.patch_begin, inst.patch_count)) return false;
        const uintptr_t mask = header->alignment - 1;
        const uintptr_t dest = (reinterpret_cast<uintptr_t>(storage) + mask) & ~mask;
        for (uint32_t i = 0; i < inst.patch_count; ++i) {
            const auto &p = patches[inst.patch_begin + i];
            if (!pool || p.shell != sid || p.tensor >= count || p.offset > header->backing ||
                p.extent > header->backing - p.offset || pool[p.tensor].buffer.size != p.extent) return false;
            pool[p.tensor].buffer.addr = dest + p.offset;
        }
        return true;
    }

    bool attach(const Program *program, size_t available) {
        if (!program || available < sizeof(Program) || program->version != Program::VERSION ||
            program->bytes < sizeof(Program) || program->bytes > available ||
            program->owners == 0 || !program->graphs || program->shells.length < program->graphs ||
            uint64_t(program->owners) * program->groups.length != program->routes.length) return false;
        if (program->definitions.length && !program->section<unsigned char>(program->definitions)) return false;
        header = program;
        patches = program->section<Rebase>(program->patches);
        if (program->patches.length && (!patches || !program->instances.length || !program->backing ||
            !program->alignment || (program->alignment & (program->alignment - 1)) ||
            program->level < Level::Release)) return false;
        nodes = program->section<Node>(program->nodes);
        shells = program->section<Shell>(program->shells);
        groups = program->section<Group>(program->groups);
        edges = program->section<uint32_t>(program->fanout);
        indices = program->section<uint32_t>(program->members);
        routes = program->section<Route>(program->routes);
        instances = program->instances.length ? program->section<Instance>(program->instances) : nullptr;
        if (program->instances.length) {
            ports = program->section<Record>(program->ports);
            destinations = program->section<Ticket>(program->destinations);
            extras = program->section<Extra>(program->extras);
            if (!instances || !ports || !destinations || !extras ||
                program->instances.length != program->shells.length) return false;
        } else if (program->logical_nodes != program->nodes.length ||
                   program->logical_groups != program->groups.length) return false;
        return nodes && shells && groups && edges && indices && routes;
    }

    uint32_t member(const Group &group, uint32_t ordinal) const {
        return group.members.width ? group.members.evaluate(ordinal) : indices[group.members.base + ordinal];
    }

    uint32_t node_start(uint32_t shell) const {
        return instances ? instances[shell].node : shells[shell].first;
    }
    uint32_t group_start(uint32_t shell) const {
        return instances ? instances[shell].group : shells[shell].first_group;
    }
    uint32_t node_id(Ticket t) const { return shells[t.shell].first + (t.index - node_start(t.shell)); }
    uint32_t group_id(Ticket t) const { return shells[t.shell].first_group + (t.index - group_start(t.shell)); }
    template <typename Visit>
    bool successors(Ticket source, Visit visit) const {
        const Node &n = nodes[source.index];
        for (uint32_t j = 0; j < n.count; ++j) {
            const uint32_t target = edges[n.fanout + j];
            if (!visit(Ticket{instances ? source.shell : groups[target].shell, target})) return false;
        }
        if (instances && n.port != UINT32_MAX) {
            const Record &span = ports[instances[source.shell].outgoing + n.port];
            for (uint32_t j = 0; j < span.length; ++j) {
                if (!visit(destinations[span.offset + j])) return false;
            }
        }
        return true;
    }
    uint32_t unique(Ticket g) const {
        uint32_t local = groups[g.index].unique_owner;
        if (instances && local != UINT32_MAX) {
            local += instances[g.shell].rotation;
            if (local >= header->owners) local -= header->owners;
        }
        return local;
    }
    const Route &placed(Ticket g, uint32_t owner) const {
        if (instances && groups[g.index].blocks == 1 && !groups[g.index].sync) {
            const uint32_t rotation = instances[g.shell].rotation;
            owner = owner < rotation ? owner + header->owners - rotation : owner - rotation;
        }
        return route(g.index, owner);
    }

    const Route &route(uint32_t group, uint32_t owner) const { return routes[group * header->owners + owner]; }
};

struct alignas(64) Materialized {
    uint64_t ticks;
    uint32_t visible;
};

// Each ready group owns one cell per recipient for this launch. A cell
// enters a particular inbox at most once, so head indices cannot ABA.
constexpr uint32_t EMPTY = UINT32_MAX;

struct alignas(64) Channel {
    uint32_t head{EMPTY};

    void push(Message *messages, uint32_t id) { publish(messages, id, id); }

    void publish(Message *messages, uint32_t first, uint32_t last) {
        uint32_t previous = __atomic_load_n(&head, __ATOMIC_RELAXED);
        do {
            messages[last].next = previous;
        } while (!__atomic_compare_exchange_n(&head, &previous, first, true, __ATOMIC_ACQ_REL, __ATOMIC_RELAXED));
    }

    uint32_t detach() {
        if (__atomic_load_n(&head, __ATOMIC_RELAXED) == EMPTY) return EMPTY;
        return __atomic_exchange_n(&head, EMPTY, __ATOMIC_ACQUIRE);
    }
};

// Private consumer cursors. An S-side release enters the L0 list directly,
// without modifying the cross-thread publication line.
struct L0ReadyBuf {
    uint32_t first{EMPTY};
    uint32_t last{EMPTY};

    bool empty() const { return first == EMPTY; }
    void push(Message *messages, uint32_t index) {
        messages[index].next = EMPTY;
        if (empty()) first = index;
        else messages[last].next = index;
        last = index;
    }
    void prepend(Message *messages, uint32_t index) {
        messages[index].next = first;
        if (empty()) last = index;
        first = index;
    }
    void publish(Channel &peer, Message *messages) {
        if (empty()) return;
        peer.publish(messages, first, last);
        first = last = EMPTY;
    }
    uint32_t pop(const Message *messages) {
        const uint32_t current = first;
        first = messages[current].next;
        if (empty()) last = EMPTY;
        return current;
    }
    void take(Channel &channel, Message *messages) {
        uint32_t tail = channel.detach();
        if (tail == EMPTY) return;
        uint32_t back = EMPTY;
        for (uint32_t id = tail; id != EMPTY;) {
            uint32_t next = messages[id].next;
            messages[id].next = back;
            back = id;
            id = next;
        }
        if (empty()) first = back;
        else messages[last].next = back;
        last = tail;
    }
};

struct alignas(64) Reservation {
    uint32_t ready;
    uint32_t sent;
};

// Counts are validated by the host. The device replays this layout from its
// own arena base, including process-local completion pointers.
struct Workspace {
    uint32_t *gates{};
    uint16_t *retired_lanes{};
    uint8_t *done{};
    uint32_t *pending{};
    uint32_t *eager{};
    Materialized *images{};
    Reservation *reservations{};
    Message *messages{};
    uint8_t *backing{};
    uint64_t size{};

    template <typename T>
    bool place(char *base, uint64_t capacity, T *&array, uint64_t count) {
        constexpr uint64_t align = alignof(T);
        size = (size + align - 1) & ~(align - 1);
        if (size > capacity || count > (capacity - size) / sizeof(T)) return false;
        if (base) array = reinterpret_cast<T *>(base + size);
        size += count * sizeof(T);
        return true;
    }

    bool layout(const Program &program, char *base, size_t capacity) {
        const uint64_t groups = program.logical_groups;
        const uint64_t owners = program.owners;
        const uint64_t shells = program.shells.length;
        size = 0;
        return groups && groups * (owners + 1) < EMPTY &&
               place(base, capacity, gates, groups) && place(base, capacity, done, shells) &&
               place(base, capacity, retired_lanes, uint64_t(program.logical_nodes) * owners) &&
               place(base, capacity, pending, shells) && place(base, capacity, eager, groups) &&
               place(base, capacity, images, shells) && place(base, capacity, reservations, owners) &&
               place(base, capacity, messages, groups * (owners + 1)) &&
               (!program.backing || place(base, capacity, backing, uint64_t(program.backing) + program.alignment - 1));
    }
};

}  // namespace simpler::hbg::prg
