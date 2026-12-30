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
#include <cstring>
#include <vector>

#include "common/unified_log.h"
#include "host_build_graph/graph_execution.h"
#include "host_build_graph/elastic_templates.h"
#include "host_build_graph/host/elastic_cache.h"
#include "host_build_graph/host/elastic_ir.h"
#include "host_build_graph/host/elastic_schedule.h"
#include "host_build_graph/host/release_emit.h"

namespace simpler::hbg::elastic {

inline uint32_t align_image(size_t size) {
    return static_cast<uint32_t>((size + 7U) & ~size_t(7));
}

template <typename T>
inline uint32_t append_section(std::vector<std::byte> &bytes, const std::vector<T> &items) {
    static_assert(std::is_trivially_copyable_v<T> && alignof(T) <= 8);
    const uint32_t offset = align_image(bytes.size());
    bytes.resize(offset + items.size() * sizeof(T));
    if (!items.empty()) std::memcpy(bytes.data() + offset, items.data(), items.size() * sizeof(T));
    return offset;
}

inline bool encode_schedule(const Schedule &plan, std::vector<std::byte> &result) {
    Header h = plan.header;
    if (plan.places.size() > kMaxTasks || plan.code.size() > kMaxTasks * kMaxOwners ||
        plan.pieces.size() != plan.code.size() || plan.reservations.size() > UINT16_MAX) return false;
    h.tasks = static_cast<uint16_t>(plan.places.size());
    h.piece_count = static_cast<uint16_t>(plan.pieces.size());
    h.code_count = static_cast<uint16_t>(plan.code.size());
    h.reservation_count = static_cast<uint16_t>(plan.reservations.size());
    result.resize(sizeof(Header));
    h.place_offset = append_section(result, plan.places);
    h.piece_offset = append_section(result, plan.pieces);
    h.code_offset = append_section(result, plan.code);
    h.reservation_offset = append_section(result, plan.reservations);
    h.bytes = static_cast<uint32_t>(result.size());
    std::memcpy(result.data(), &h, sizeof(h));
    return true;
}

inline bool emit_templates(
    const GraphRecording &recording, const Ir &ir, std::vector<std::byte> &bytes, Image &image
) {
    // This frontend binds all buffers at the shell boundary. Generic graphs
    // with task-owned outputs or predicates retain the full native sections.
    std::vector<SubTaskDefinition> kernels(ir.family_count);
    std::vector<TensorData> tensors;
    std::vector<Point> bindings;
    std::vector<uint16_t> roots;
    for (uint16_t i = 0; i < ir.family_count; ++i) {
        const auto &f = ir.families()[i];
        const auto &src = recording.tasks[f.task_base];
        auto &op = kernels[i];
        std::copy(src.kernel_ids.begin(), src.kernel_ids.end(), op.kernel_id);
        op.active_mask = src.active_mask;
        auto attrs = src.task_attrs;
        attrs.set_early_resolve(false);
        op.task_attrs = attrs.raw();
        op.logical_block_num = src.logical_block_num;
        op.total_required_subtasks = src.total_required_subtasks;
        op.tensor_count = src.tensor_count;
        op.scalar_count = src.scalar_count;
        op.dump_metadata = src.dump_metadata;
        op.tensor_offset = static_cast<int32_t>(tensors.size());
        const auto *args = recording.task_tensors(src);
        for (uint8_t j = 0; j < f.tensors; ++j) {
            const auto &arg = args[j];
            const auto id = arg.owner_task_id.local_id();
            if (arg.owner_task_id.space() != TaskId::Space::PARAM || id < 0 ||
                id >= recording.bound_boundary().params.tensor_count()) return false;
            const auto &base = recording.bound_boundary().params.tensor(id).ref();
            if (arg.start_offset < base.start_offset) return false;
            TensorData descriptor{};
            descriptor.init_from(arg);
            descriptor.buffer.addr = 0;
            descriptor.start_offset -= base.start_offset;
            tensors.push_back(descriptor);
        }
    }
    for (uint16_t t = 0; t < ir.task_count; ++t) {
        const auto &src = recording.tasks[t];
        if (src.total_output_size || src.predicate_index >= 0 || src.fanin_count != ir.threshold(t)) return false;
        bindings.push_back({static_cast<uint32_t>(src.tensor_offset), static_cast<uint32_t>(src.scalar_offset),
                            static_cast<uint16_t>(src.fanin_count), 1});
        if (!src.fanin_count) roots.push_back(t);
    }
    // The recording supplies the sets, the device will check them using
    // the symbolic inverse maps. Different kernels may wait on the same join.
    for (uint16_t t = 0; t < ir.task_count;) {
        auto &head = bindings[t];
        const auto &family = ir.family(t);
        if (head.threshold >= 2 && family.path == Path::Local) {
            const auto &first = recording.tasks[t];
            const auto begin = recording.internal_fanins.begin() + first.fanin_offset;
            while (t + head.width < ir.task_count) {
                const auto member = static_cast<uint16_t>(t + head.width);
                const auto &f = ir.family(member);
                if (bindings[member].threshold != head.threshold || f.path != Path::Local ||
                    f.region != family.region || f.delta != family.delta) break;
                const auto candidate = recording.internal_fanins.begin() + recording.tasks[member].fanin_offset;
                if (!std::is_permutation(begin, begin + head.threshold, candidate)) break;
                bindings[member].width = 0;
                ++head.width;
            }
        }
        t += head.width;
    }
    Templates table{};
    table.tensor_count = static_cast<uint32_t>(tensors.size());
    table.families = ir.family_count;
    table.tasks = ir.task_count;
    table.roots = static_cast<uint16_t>(roots.size());
    // Every node in a finite DAG reaches a sink. The last sink will own the
    // unique transition to COMPLETED. Compute membership from the recorded
    // input lists, independently of the device's successor enumeration.
    std::array<bool, kMaxTasks> internal{};
    for (uint16_t t = 0; t < table.tasks; ++t) {
        const auto &task = recording.tasks[t];
        for (int32_t k = 0; k < task.fanin_count; ++k) {
            const auto u = recording.internal_fanins[task.fanin_offset + k];
            if (static_cast<uint32_t>(u) >= table.tasks) return false;
            internal[u] = true;
        }
    }
    for (uint16_t t = 0; t < table.tasks; ++t) table.exits += !internal[t];
    if (!table.exits) return false;
    const auto offset = align_image(bytes.size());
    if (offset + table.size() > kImageLimit) return false;
    table.bytes = static_cast<uint32_t>(table.size());
    image.template_offset = offset;
    bytes.resize(offset + table.bytes);
    auto *out = bytes.data() + offset;
    auto copy = [&](const auto *p, size_t n) {
        if (n != 0) std::memcpy(out, p, n * sizeof(*p));
        out += n * sizeof(*p);
    };
    copy(&table, 1);
    copy(kernels.data(), kernels.size());
    copy(tensors.data(), tensors.size());
    copy(bindings.data(), bindings.size());
    copy(roots.data(), roots.size());
    return out == bytes.data() + bytes.size();
}

// Stable diagnostic records, without absolute device addresses. Preserve the
// original coordinates and predecessors before any release-set compression.
inline void audit_recording(const Model &model, const GraphRecording &rec,
                            const std::vector<ir_detail::Row> &rows) {
    auto *f = v2::audit_file("model_%u.tsv", static_cast<unsigned>(model.phase), 0);
    if (!f) return;
    std::fprintf(f, "model\t%zu\t%c\n", model.nodes.size(), v2::policy());
    for (uint16_t t = 0; t < model.nodes.size(); ++t) {
        const auto &v = model.nodes[t];
        const auto &task = rec.tasks[t];
        const auto &r = rows[t];
        std::fprintf(f, "v\t%u\t%u\t%u\t%u\t%u\t%u\t%u\t%u\t%u\t%u\t%u\t%u\t%u\t%u",
                     t, static_cast<unsigned>(v.hint.role), v.hint.band, v.hint.tile, v.hint.delta,
                     static_cast<unsigned>(v.lane), v.blocks, v.graph_blocks.first, v.graph_blocks.stride,
                     v.hint.cost, v.hint.cut, static_cast<unsigned>(v.sync_start),
                     static_cast<unsigned>(v.pred.size()), r.tensors);
        for (int k = 0; k < SUBTASK_SLOT_COUNT; ++k)
            std::fprintf(f, "\t%d", static_cast<int>(task.kernel_ids[k]));
        for (auto u : v.pred) std::fprintf(f, "\t%u", u);
        for (size_t j = r.tensors; j < r.args.size(); ++j)
            std::fprintf(f, "\t%llu", static_cast<unsigned long long>(r.args[j].value));
        std::fputc('\n', f);
        const auto *ts = rec.task_tensors(task);
        for (unsigned j = 0; j < r.tensors; ++j) {
            const auto &a = ts[j];
            std::fprintf(f, "t\t%u\t%u\t%d\t%llu\t%u\t%u\t%u", t, j, a.owner_task_id.local_id(),
                         static_cast<unsigned long long>(r.args[j].value), static_cast<unsigned>(a.dtype),
                         static_cast<unsigned>(rec.tensor_tags[task.tensor_offset + j]), a.ndims);
            for (unsigned k = 0; k < a.ndims; ++k)
                std::fprintf(f, "\t%u\t%u", static_cast<unsigned>(a.shapes[k]), static_cast<unsigned>(a.strides[k]));
            std::fputc('\n', f);
        }
    }
    std::fclose(f);
}

inline void audit_plan(const Schedule &plan, const std::vector<std::byte> &binary) {
    const auto &h = *reinterpret_cast<const Header *>(binary.data());
    auto *f = v2::audit_file("plan_%u_%u.tsv", static_cast<unsigned>(h.phase), h.schedulers);
    if (!f) return;
    std::fprintf(f, "plan\t%u\t%u\t%u\t%u\t%u\t%u\t%u\t%u\t%u\t%u\t%u\n",
                 h.tasks, h.ii, h.rec_mii, h.res_mii, h.window_mii, h.span, h.bytes, h.release_offset,
                 h.code_count, h.reservation_count, h.storage_bytes);
    for (const auto &x : plan.audit)
        std::fprintf(f, "ticket\t%u\t%u\t%u\t%u\t%u\t%u\t%u\n",
                     x.task, x.block, x.start, x.finish, x.owner, x.core, static_cast<unsigned>(x.lane));
    if (h.release_offset) {
        const auto *ptr = binary.data() + h.release_offset;
        const auto &r = *reinterpret_cast<const v2::Release *>(ptr);
        const v2::Layout l(r);
        const auto *groups = reinterpret_cast<const v2::Group *>(ptr + l.groups);
        const auto *members = reinterpret_cast<const uint16_t *>(ptr + l.members);
        const auto *posts = reinterpret_cast<const v2::Word *>(ptr + l.posts);
        for (uint16_t i = 0; i < r.groups; ++i) {
            const auto &g = groups[i];
            std::fprintf(f, "group\t%u\t%u\t%u\t%u", i, g.last, g.degree, g.words);
            for (uint16_t j = 0; j < g.members; ++j) std::fprintf(f, "\t%u", members[g.first + j]);
            std::fputc('\n', f);
            for (uint16_t j = 0; j < g.words; ++j) {
                const auto &p = posts[g.post + j];
                std::fprintf(f, "mask\t%u\t%u\t%u\t%u\t%llu\n", i, p.owner, p.lane, p.word,
                             static_cast<unsigned long long>(p.bits));
            }
        }
    }
    std::fclose(f);
}

inline bool assemble(
    const Model &model, const std::vector<std::byte> &ir, std::vector<std::byte> &bytes,
    const GraphRecording *recording = nullptr
) {
    if (ir.size() > kImageLimit || model.nodes.empty() || model.nodes.size() > kMaxTasks) return false;
    Image image{};
    bytes.resize(sizeof(Image));
    image.ir_offset = append_section(bytes, ir);
    image.ir_bytes = static_cast<uint32_t>(ir.size());
    for (int i = 0; i < 2; ++i) {
        const uint8_t owners = i == 0 ? 3 : 5;
        Schedule plan;
        std::vector<std::byte> binary;
        if (!schedule(model, owners, plan) || !encode_schedule(plan, binary)) {
            LOG_WARN("[Elastic] schedule unavailable phase=%d S=%d reason=%.180s",
                     static_cast<int>(model.phase), owners, plan.diagnostic.c_str());
            return false;
        }
        if (v2::release_program(model.phase, model.nodes.front().hint) &&
            !v2::compile_release(model, plan, binary)) return false;
        if (v2::audit_dir()) audit_plan(plan, binary);
        image.schedule_offset[i] = append_section(bytes, binary);
        const Header &h = plan.header;
        LOG_INFO("[Elastic-plan] phase=%d S=%d tasks=%u II=%u rec=%u res=%u span=%u cycle=%u/%u conflicts=%u "
                 "storage=%u regions=%u pc=%u reservations=%u audit=%u critical=%u saved_pc=%u",
                 static_cast<int>(model.phase), owners, static_cast<unsigned>(model.nodes.size()),
                 h.ii, h.rec_mii, h.res_mii, h.span, h.cycle_cost, h.cycle_tokens, h.conflicts,
                 h.storage_bytes, h.regions, static_cast<unsigned>(plan.code.size()),
                 static_cast<unsigned>(plan.reservations.size()), static_cast<unsigned>(plan.audit.size()),
                 static_cast<unsigned>(plan.critical_cycle.size()), plan.saved_pcs);
    }
    if (model.nodes.front().hint.cut != UINT8_MAX) {
        if (!recording || !emit_templates(*recording, *reinterpret_cast<const Ir *>(ir.data()), bytes, image))
            return false;
    }
    if (bytes.size() > kImageLimit) return false;
    image.bytes = static_cast<uint32_t>(bytes.size());
    std::memcpy(bytes.data(), &image, sizeof(image));
    image.check = checksum(bytes.data(), image.bytes);
    std::memcpy(bytes.data(), &image, sizeof(image));
    View view;
    for (uint8_t owners : {3, 5}) {
        if (!view.bind(*reinterpret_cast<const Image *>(bytes.data()), image.bytes, model.nodes.size(), owners)) {
            LOG_WARN("[Elastic] failed schedule round trip phase=%d S=%d", static_cast<int>(model.phase), owners);
            return false;
        }
    }
    if (image.template_offset) {
        const auto *table = templates(*view.source);
        if (!table || !table->valid(view, recording->bound_boundary().params.tensor_count())) return false;
    }
    LOG_INFO("[Elastic-ir] phase=%d tasks=%u families=%u edges=%u relations=%u params=%u ir_bytes=%u bytes=%u",
             static_cast<int>(model.phase), view.ir->task_count, view.ir->family_count, view.ir->edge_count,
             view.ir->relation_count, view.ir->parameter_count, image.ir_bytes, image.bytes);
    return true;
}

inline bool build_program(const GraphRecording &recording, std::vector<std::byte> &bytes) {
    Model model;
    std::vector<ir_detail::Row> rows;
    if (!ir_detail::extract(recording, model, rows)) return false;
    const auto scalars = static_cast<uint16_t>(recording.bound_boundary().params.scalar_count());
    static ProgramCache cache;
    auto key = ProgramCache::signature(model, rows, scalars);
    if (v2::audit_dir()) audit_recording(model, recording, rows);
    const auto begin = std::chrono::steady_clock::now();
    if (cache.lookup(key, bytes)) {
        LOG_INFO("[Elastic-cache] hit phase=%u bytes=%u", static_cast<unsigned>(model.phase),
                 static_cast<unsigned>(bytes.size()));
        return true;
    }
    // A miss builds independently. No scheduler or compiler callback runs under the cache lock.
    std::vector<std::byte> ir;
    if (!ir_detail::build(model, rows, scalars, ir) || !assemble(model, ir, bytes, &recording)) return false;
    const auto ns = std::chrono::duration_cast<std::chrono::nanoseconds>(
        std::chrono::steady_clock::now() - begin).count();
    LOG_INFO("[V2-compile] phase=%u mode=%c key=%u bytes=%u cached=%u ns=%lld",
             static_cast<unsigned>(model.phase), v2::policy(), static_cast<unsigned>(key.size()),
             static_cast<unsigned>(bytes.size()), static_cast<unsigned>(!key.empty() && bytes.size() <= 512U * 1024U),
             static_cast<long long>(ns));
    cache.remember(std::move(key), bytes);
    return true;
}

// Eligibility is resolved before reserving any image bytes. A legal graph
// without a proof retains the ordinary HBG submission and dependency path.
inline bool compile_graph(const GraphRecording &recording, Graph &definition, std::vector<std::byte> &bytes) {
    const Phase phase = recording.bound_boundary().params.elastic_phase;
    if (phase == Phase::Native) return true;
    // An explicit cut changes dependencies across graph boundaries. A rejected
    // contract cannot safely be executed as an unvalidated native graph.
    bool required = false;
    for (const auto &task : recording.task_access) required |= task.hint.cut != UINT8_MAX;
    GraphExecutionStorageLayout layout{};
    if (!build_program(recording, bytes) ||
        definition.total_bytes > UINT32_MAX - kImageLimit - 8 ||
        !graph_execution_storage_layout(
            definition.task_count, definition.tensor_arg_count, definition.scalar_arg_count, definition.edge_count,
            &layout, static_cast<uint32_t>(bytes.size())
        ) || layout.total_bytes > UINT32_MAX) {
        bytes.clear();
        if (required) return false;
        LOG_WARN("[Elastic] native fallback, phase=%d tasks=%d", static_cast<int>(phase), definition.task_count);
        return true;
    }
    if (required) {
        if (!reinterpret_cast<const Image *>(bytes.data())->template_offset || definition.predicate_count) return false;
        // There are no CSR or per-point argument sections in a standalone program.
        // Generic HBG definitions retain their original layout for native fallback.
        definition.off_fanout_offsets = definition.off_fanout_indices = 0;
        definition.off_fanin_offsets = definition.off_fanin_indices = 0;
        definition.off_root_indices = definition.off_sub_task_offsets = definition.off_sub_tasks = 0;
        definition.off_tensors = definition.off_scalars = definition.off_scalar_inheritance = 0;
        definition.off_predicates = 0;
        definition.required_heap = 0;
        definition.total_bytes = sizeof(Graph);
    }
    definition.off_elastic = align_image(definition.total_bytes);
    definition.elastic_bytes = static_cast<uint32_t>(bytes.size());
    definition.total_bytes = definition.off_elastic + definition.elastic_bytes;
    definition.execution_storage_bytes = static_cast<uint32_t>(layout.total_bytes);
    return true;
}

}  // namespace simpler::hbg::elastic
