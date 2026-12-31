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

struct Node {
    uint32_t shell;
    uint32_t fanout;
    uint32_t count;
    uint32_t group;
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
};

struct Route {
    uint64_t mask;
    uint32_t first_block;
    uint32_t count;
};

struct Message {
    uint64_t mask;
    uint32_t group;
};

struct Record {
    uint32_t offset;
    uint32_t length;

    bool contains(uint32_t index, uint32_t count) const { return index <= length && count <= length - index; }
};

struct Program {
    static constexpr uint32_t VERSION = 1;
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

    bool attach(const Program *program, size_t available) {
        if (!program || available < sizeof(Program) || program->version != Program::VERSION ||
            program->bytes < sizeof(Program) || program->bytes > available ||
            program->owners == 0 || !program->graphs || program->shells.length < program->graphs ||
            uint64_t(program->owners) * program->groups.length != program->routes.length) return false;
        header = program;
        nodes = program->section<Node>(program->nodes);
        shells = program->section<Shell>(program->shells);
        groups = program->section<Group>(program->groups);
        edges = program->section<uint32_t>(program->fanout);
        indices = program->section<uint32_t>(program->members);
        routes = program->section<Route>(program->routes);
        return nodes && shells && groups && edges && indices && routes;
    }

    uint32_t member(const Group &group, uint32_t ordinal) const {
        return group.members.width ? group.members.evaluate(ordinal) : indices[group.members.base + ordinal];
    }

    const Route &route(uint32_t group, uint32_t owner) const { return routes[group * header->owners + owner]; }
};

struct alignas(64) Materialized {
    uint64_t ticks;
    uint32_t visible;
};

struct alignas(64) Channel {
    uint32_t size;
};

struct alignas(64) Reservation {
    uint32_t frozen;
    uint32_t ready;
    uint32_t sent;
};

// Counts are validated by the host. The device replays this layout from its
// own arena base, including process-local completion pointers.
struct Workspace {
    Gate *gates{};
    uint8_t *done{};
    uint32_t *pending{};
    uint32_t *ready{};
    uint32_t *eager{};
    Materialized *images{};
    Channel *tails{};
    Reservation *reservations{};
    Message *messages{};
    void **completions{};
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
        const uint64_t groups = program.groups.length;
        const uint64_t nodes = program.nodes.length;
        const uint64_t owners = program.owners;
        const uint64_t shells = program.shells.length;
        size = 0;
        return place(base, capacity, gates, groups) && place(base, capacity, done, nodes) &&
               place(base, capacity, pending, shells) && place(base, capacity, ready, groups) &&
               place(base, capacity, eager, groups) && place(base, capacity, images, shells) &&
               place(base, capacity, tails, owners) && place(base, capacity, reservations, owners) &&
               place(base, capacity, messages, groups * owners) &&
               place(base, capacity, completions, (nodes + 1) * owners);
    }
};

}  // namespace simpler::hbg::prg
