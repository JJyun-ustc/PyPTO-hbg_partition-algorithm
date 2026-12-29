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

#include <cstddef>
#include <cstdint>
#include <type_traits>

#include "host_build_graph/elastic_program.h"

namespace simpler::hbg::elastic {

// Values are bit patterns. Unsigned differences represent descending sequences too.
// A scalar's limit is UINT64_MAX for a literal, or the last boundary index for an inherited value.
// A tensor's limit is the largest element origin allowed by its allocation and view geometry.
struct Formula {
    uint64_t base;
    uint64_t minor;
    uint64_t major;
    uint64_t limit;

    uint64_t at(uint16_t ordinal, uint16_t inner) const {
        if (minor == 0 && major == 0) return base;
        return base + minor * (ordinal % inner) + major * (ordinal / inner);
    }
};

struct Family {
    uint32_t tensor_base;  // First member's tensor template in the Definition.
    uint16_t task_base;
    uint16_t task_step;
    uint16_t count;
    uint16_t inner;
    uint16_t parameter_base;  // Tensor formulas followed by scalar formulas.
    uint16_t send_begin;
    uint16_t send_count;
    uint16_t recv_begin;
    uint16_t recv_count;
    uint16_t blocks;
    uint8_t tensors;
    uint8_t scalars;
    uint8_t region;
    Lane lane;
    Path path;
    Role role;
    uint8_t delta;
    uint8_t reserved;

    uint16_t ordinal(uint16_t task) const {
        const uint16_t offset = task - task_base;
        return task_step == 1 ? offset : static_cast<uint16_t>(offset / task_step);
    }

    uint16_t task_at(uint16_t i) const {
        return static_cast<uint16_t>(task_base + static_cast<uint32_t>(i) * task_step);
    }
};

// Each group names width points in a family. Either axis can be the inner axis,
// but their spans must not overlap. The inverse therefore needs no search.
struct Domain {
    uint16_t first;
    uint16_t width;
    uint16_t step;
    uint16_t pitch;

    bool valid(uint16_t groups, uint16_t count) const {
        if (groups == 0 || width == 0 || step == 0 || pitch == 0) return false;
        const uint32_t row = static_cast<uint32_t>(width - 1) * step;
        const uint32_t column = static_cast<uint32_t>(groups - 1) * pitch;
        return (pitch > row || step > column) && static_cast<uint64_t>(first) + row + column < count;
    }

    uint16_t at(uint16_t group, uint16_t member) const {
        return static_cast<uint16_t>(
            first + static_cast<uint32_t>(group) * pitch + static_cast<uint32_t>(member) * step
        );
    }

    int32_t group_of(uint16_t point, uint16_t groups) const {
        if (point < first) return -1;
        const uint32_t offset = point - first;
        if (groups == 1) {
            if (width == 1) return offset == 0 ? 0 : -1;
            return offset % step == 0 && offset / step < width ? 0 : -1;
        }
        if (width == 1) {
            return offset % pitch == 0 && offset / pitch < groups ? static_cast<int32_t>(offset / pitch) : -1;
        }
        if (pitch > static_cast<uint32_t>(width - 1) * step) {
            const uint32_t group = offset / pitch;
            const uint32_t rest = offset % pitch;
            return group < groups && rest % step == 0 && rest / step < width ? static_cast<int32_t>(group) : -1;
        }
        const uint32_t rest = offset % step;
        return offset / step < width && rest % pitch == 0 && rest / pitch < groups ?
                   static_cast<int32_t>(rest / pitch) :
                   -1;
    }
};

// One complete bipartite relation per group. A single logical FIN contributes one
// event to each destination in its group, irrespective of the producer's block count.
struct Relation {
    uint16_t producer;
    uint16_t consumer;
    uint16_t groups;
    Domain source;
    Domain target;
};

// The image is exactly [Ir][Formula][Family][Relation][task family][send ids][receive ids].
// A single immutable image may serve multiple executions. No address or mutable state is stored here.
struct alignas(8) Ir {
    uint32_t total_bytes;
    uint32_t edge_count;
    uint32_t tensor_count;
    uint32_t scalar_count;
    uint16_t task_count;
    uint16_t family_count;
    uint16_t relation_count;
    uint16_t parameter_count;
    uint16_t boundary_scalars;
    uint16_t root_count;
    uint32_t reserved;

    size_t encoded_bytes() const {
        return sizeof(Ir) + sizeof(Formula) * parameter_count + sizeof(Family) * family_count +
               sizeof(Relation) * relation_count + sizeof(uint16_t) * (task_count + 2U * relation_count);
    }

    const Formula *parameters() const { return reinterpret_cast<const Formula *>(this + 1); }
    const Family *families() const { return reinterpret_cast<const Family *>(parameters() + parameter_count); }
    const Relation *relations() const { return reinterpret_cast<const Relation *>(families() + family_count); }
    const uint16_t *family_ids() const { return reinterpret_cast<const uint16_t *>(relations() + relation_count); }
    const uint16_t *sends() const { return family_ids() + task_count; }
    const uint16_t *receives() const { return sends() + relation_count; }
    const Family &family(uint16_t task) const { return families()[family_ids()[task]]; }

    bool valid_arguments(uint16_t task, int32_t tensors, int32_t scalars) const {
        if (task >= task_count) return false;
        const Family &f = family(task);
        return tensors == f.tensors && scalars == f.scalars;
    }

    uint32_t tensor_source(uint16_t task, uint16_t arg) const {
        if (task >= task_count) return UINT32_MAX;
        const Family &f = family(task);
        return arg < f.tensors ? f.tensor_base + arg : UINT32_MAX;
    }

    template <class T>
    bool apply_tensor(uint16_t task, uint16_t arg, T &record) const {
        if (task >= task_count) return false;
        const Family &f = family(task);
        if (arg >= f.tensors) return false;
        const Formula &origin = parameters()[f.parameter_base + arg];
        const uint64_t value = origin.at(f.ordinal(task), f.inner);
        if (value > origin.limit || record.start_offset != origin.base) return false;
        record.start_offset = value;
        return true;
    }

    bool scalar(uint16_t task, uint16_t arg, const uint64_t *boundary, int32_t count, uint64_t *out) const {
        if (task >= task_count || out == nullptr || count != boundary_scalars) return false;
        const Family &f = family(task);
        if (arg >= f.scalars) return false;
        const Formula &expr = parameters()[f.parameter_base + f.tensors + arg];
        const uint64_t value = expr.at(f.ordinal(task), f.inner);
        if (expr.limit == UINT64_MAX) {
            *out = value;
        } else {
            if (boundary == nullptr || value >= boundary_scalars) return false;
            *out = boundary[value];
        }
        return true;
    }

    uint16_t threshold(uint16_t task) const {
        const Family &f = family(task);
        const uint16_t ordinal = f.ordinal(task);
        uint32_t count = 0;
        for (uint16_t i = 0; i < f.recv_count; ++i) {
            const Relation &r = relations()[receives()[f.recv_begin + i]];
            if (r.target.group_of(ordinal, r.groups) >= 0) count += r.source.width;
        }
        return static_cast<uint16_t>(count);
    }

    template <class F>
    void successors(uint16_t task, F emit) const {
        visit<true>(task, emit);
    }

    template <class F>
    void predecessors(uint16_t task, F emit) const {
        visit<false>(task, emit);
    }

    bool valid(uint32_t bytes, uint16_t tasks) const {
        if (bytes < sizeof(Ir) || total_bytes != bytes || bytes != encoded_bytes() || reserved != 0 ||
            tasks == 0 || tasks > kMaxTasks || task_count != tasks || family_count == 0 || family_count > tasks ||
            edge_count > static_cast<uint32_t>(tasks) * (tasks - 1) / 2 || relation_count > edge_count ||
            root_count == 0 || root_count > tasks) {
            return false;
        }
        if (!valid_families()) return false;
        uint64_t edges = 0;
        for (uint32_t i = 0; i < relation_count; ++i) {
            const Relation &r = relations()[i];
            if (r.producer >= family_count || r.consumer >= family_count ||
                !r.source.valid(r.groups, families()[r.producer].count) ||
                !r.target.valid(r.groups, families()[r.consumer].count)) {
                return false;
            }
            edges += static_cast<uint64_t>(r.groups) * r.source.width * r.target.width;
        }
        if (edges != edge_count) return false;
        uint32_t incoming = 0;
        uint32_t outgoing = 0;
        uint32_t tensor = 0;
        uint16_t roots = 0;
        for (uint16_t i = 0; i < tasks; ++i) {
            const Family &f = family(i);
            if (f.task_base == i && f.tensor_base != tensor) return false;
            tensor += f.tensors;
            const uint32_t before = incoming;
            if (!valid_row<false>(i, incoming) || !valid_row<true>(i, outgoing)) return false;
            if (incoming - before != threshold(i)) return false;
            if (before == incoming) ++roots;
        }
        return incoming == edge_count && outgoing == edge_count && roots == root_count;
    }

private:
    template <bool Forward, class F>
    void visit(uint16_t task, F &emit) const {
        const Family &f = family(task);
        const uint16_t ordinal = f.ordinal(task);
        const uint16_t *ids = Forward ? sends() + f.send_begin : receives() + f.recv_begin;
        const uint16_t count = Forward ? f.send_count : f.recv_count;
        for (uint32_t i = 0; i < count; ++i) {
            const Relation &r = relations()[ids[i]];
            const Domain &from = Forward ? r.source : r.target;
            const int32_t g = from.group_of(ordinal, r.groups);
            if (g < 0) continue;
            const Domain &to = Forward ? r.target : r.source;
            const Family &other = families()[Forward ? r.consumer : r.producer];
            for (uint16_t j = 0; j < to.width; ++j) {
                emit(other.task_at(to.at(static_cast<uint16_t>(g), j)));
            }
        }
    }

    template <bool Forward>
    bool valid_row(uint16_t task, uint32_t &edges) const {
        uint64_t seen[(kMaxTasks + 63) / 64]{};
        bool unique = true;
        auto check = [&](uint16_t other) {
            if (other >= task_count || (Forward ? other <= task : other >= task)) {
                unique = false;
                return;
            }
            const uint64_t bit = uint64_t{1} << (other % 64);
            uint64_t &word = seen[other / 64];
            if ((word & bit) != 0) unique = false;
            word |= bit;
            ++edges;
        };
        visit<Forward>(task, check);
        return unique;
    }

    // Sorted unique references, the matching endpoint, and an exact total together
    // prove that each relation is indexed once in each direction.
    bool valid_index(const uint16_t *ids, uint16_t count, uint16_t f, bool forward) const {
        for (uint32_t i = 0; i < count; ++i) {
            if (ids[i] >= relation_count || (i > 0 && ids[i] <= ids[i - 1])) return false;
            const Relation &r = relations()[ids[i]];
            if ((forward ? r.producer : r.consumer) != f) return false;
        }
        return true;
    }

    bool valid_families() const {
        uint32_t tasks = 0;
        uint32_t send = 0;
        uint32_t recv = 0;
        uint32_t params = 0;
        uint32_t tensors = 0;
        uint32_t scalars = 0;
        for (uint16_t id = 0; id < family_count; ++id) {
            const Family &f = families()[id];
            if (f.count == 0 || f.count > task_count || f.task_step == 0 || f.inner == 0 || f.inner > f.count ||
                f.task_base + static_cast<uint32_t>(f.count - 1) * f.task_step >= task_count ||
                f.parameter_base != params || params + f.tensors + f.scalars > parameter_count ||
                f.tensor_base > tensor_count || f.tensors > tensor_count - f.tensor_base ||
                f.send_begin != send || send + f.send_count > relation_count ||
                f.recv_begin != recv || recv + f.recv_count > relation_count ||
                f.region >= kMaxRegions || f.blocks == 0 || f.lane > Lane::Control || f.path > Path::Control ||
                f.role > Role::Join || f.delta > 1 || f.reserved != 0 ||
                (f.lane == Lane::Control) != (f.path == Path::Control) ||
                (f.lane == Lane::Mix && f.path != Path::Dynamic)) {
                return false;
            }
            if (!valid_index(sends() + send, f.send_count, id, true) ||
                !valid_index(receives() + recv, f.recv_count, id, false)) {
                return false;
            }
            for (uint16_t n = 0; n < f.count; ++n) {
                if (family_ids()[f.task_at(n)] != id) return false;
                for (uint16_t j = 0; j < f.tensors + f.scalars; ++j) {
                    const Formula &p = parameters()[params + j];
                    if (p.at(n, f.inner) > p.limit) return false;
                    if (j < f.tensors) {
                        if (p.limit == UINT64_MAX) return false;
                    } else if (p.limit != UINT64_MAX && (boundary_scalars == 0 || p.limit != boundary_scalars - 1U)) {
                        return false;
                    }
                }
            }
            send += f.send_count;
            recv += f.recv_count;
            params += f.tensors + f.scalars;
            tensors += static_cast<uint32_t>(f.count) * f.tensors;
            scalars += static_cast<uint32_t>(f.count) * f.scalars;
            tasks += f.count;
        }
        return tasks == task_count && send == relation_count && recv == relation_count && params == parameter_count &&
               tensors == tensor_count && scalars == scalar_count;
    }
};

static_assert(std::is_trivially_copyable_v<Formula> && std::is_standard_layout_v<Formula>);
static_assert(std::is_trivially_copyable_v<Family> && std::is_standard_layout_v<Family>);
static_assert(std::is_trivially_copyable_v<Domain> && std::is_standard_layout_v<Domain>);
static_assert(std::is_trivially_copyable_v<Relation> && std::is_standard_layout_v<Relation>);
static_assert(std::is_trivially_copyable_v<Ir> && std::is_standard_layout_v<Ir>);
static_assert(sizeof(Ir) == 32 && sizeof(Formula) == 32 && sizeof(Family) == 32 && sizeof(Relation) == 22);
static_assert(alignof(Ir) >= alignof(Formula) && alignof(Formula) >= alignof(Family) &&
              alignof(Family) >= alignof(Relation) && alignof(Relation) >= alignof(uint16_t));

}  // namespace simpler::hbg::elastic
