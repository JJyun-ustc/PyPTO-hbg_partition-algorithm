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

#include "host_build_graph/host/prg/archive.h"
#include "host_build_graph/host/prg/templates.h"

#include <cstring>
#include "common/unified_log.h"
#include "host_build_graph/host/graph_cache.h"
#include "host_build_graph/host/prg/recipe.h"
#include "host_build_graph/host/prg/order_audit.h"

namespace simpler::hbg::prg {

void Signature::begin() {
    cursor_ = 0;
    difference_ = 0;
    changed_ = "-";
    region("header");
    equal_ = !fields_.empty();
    // Keep the prior fingerprint until an exact comparison misses.
}

void Signature::append(const void *data, size_t length) {
    if (!length) return;
    const auto *src = static_cast<const unsigned char *>(data);
    if (fields_.size() < cursor_ + length) {
        fields_.resize(cursor_ + length);
        equal_ = false;
    }
    if (std::memcmp(fields_.data() + cursor_, src, length) != 0) {
        if (equal_) {
            size_t i = 0;
            while (i < length && fields_[cursor_ + i] == src[i]) ++i;
            difference_ = 1 + cursor_ + i - start_;
            changed_ = region_;
        }
        equal_ = false;
        std::memcpy(fields_.data() + cursor_, src, length);
    }
    cursor_ += length;
}

bool Signature::finish() {
    const bool hit = equal_ && fields_.size() == cursor_;
    fields_.resize(cursor_);
    if (!hit) {
        digest_ = graph_hash_bytes(graph_const_hash_impl("prg", Program::VERSION), fields_.data(), cursor_);
    }
    return hit;
}

namespace {

struct Body {
    const Graph *graph{};
    const DefinitionEffects *effects{};
    const GraphBoundaryTensorMatch *boundary{};
};

void sign_tensor(Signature &key, const TensorData &t) {
    key.add(t.buffer.addr);
    key.add(t.buffer.size);
    key.add(t.owner_task_id);
    key.add(t.start_offset);
    key.add(t.version);
    key.add(t.dtype);
    key.add(t.manual_dep);
    key.add(t.address_space);
    key.add(t.ndims);
    key.append(t.shapes, sizeof(t.shapes[0]) * t.ndims);
    key.append(t.strides, sizeof(t.strides[0]) * t.ndims);
}

void sign_effects(Signature &key, const Effects &effects) {
    key.add(effects.manual);
    key.add(effects.external_predicate);
    key.add(effects.tags);
    key.add(effects.waits);
}

bool sign(Archive &archive, const ChipTaskArgs &arguments, SharedMemoryHeader &sm, uint32_t count, const GraphHostState &state,
          Body *bodies, Topology topology, Level level, uint64_t generation) {
    auto &key = archive.signature;
    key.begin();
    key.add(level);
    key.add(topology);
    key.add(generation);
    key.add(count);
    key.add(archive.capture.used);
    key.region("leases");
    key.add(arguments.tensor_count());
    for (int32_t i = 0; i < arguments.tensor_count(); ++i) {
        const auto &t = arguments.tensor(i).ref();
        key.add(t.address_space);
        if (t.address_space == AddressSpace::DEVICE) {
            key.add(t.buffer.addr);
            key.add(t.buffer.size);
        }
    }
    if (archive.capture.used != state.definitions.size()) return false;
    for (size_t i = 0; i < archive.capture.used; ++i) {
        const auto &effects = archive.capture.definitions[i];
        auto it = state.definitions.find(effects.key);
        if (it == state.definitions.end()) return false;
        const auto &record = it->second;
        const Graph *graph = graph_record_definition(state, record);
        if (!graph || graph->graph_key != effects.key || graph->total_bytes != record.bytes ||
            graph->task_count <= 0 || graph->task_count > SUB_TASK_MAX_NUM ||
            effects.rows.size() != static_cast<size_t>(graph->task_count) ||
            record.boundary_match_info.tensors.size() != static_cast<size_t>(graph->boundary_tensor_count)) return false;
        bodies[i] = {graph, &effects, record.boundary_match_info.tensors.data()};
        key.region("definition");
        key.add(record.bytes);
        key.add(effects.key);
        if (archive.capture.generation) {
            // A revision names the immutable image, effects and checked boundary
            // as a unit. The slot cannot replace one without a new revision.
            key.add(effects.revision);
        } else {
            // Legacy modules issue only per-call ordinals and must re-record.
            key.append(graph, record.bytes);
            key.region("effects");
            for (const Effects &entry : effects.rows) sign_effects(key, entry);
            for (const auto &boundary : record.boundary_match_info.tensors) key.add(boundary.tag);
        }
    }
    size_t uploads = 0;
    for (uint32_t i = 0; i < count; ++i) {
        ChipTaskSlotState &slot = sm.tasks.get_slot_state_by_task_id(i);
        const TaskDescriptor &desc = slot.to_descriptor();
        TaskPayload &args = slot.to_payload();
        if (desc.task_id != TaskId::make_global(i) || args.tensor_count < 0 || args.fanin_count < 0) return false;
        slot.ed_flags = 0;
        key.region("submission");
        key.add(slot.task_kind);
        key.add(slot.active_mask.raw());
        key.add(slot.task_attrs.raw());
        key.add(slot.logical_block_num);
        key.add(desc.kernel_id);
        key.region("arena");
        key.add(reinterpret_cast<uintptr_t>(desc.packed_buffer_base));
        key.add(reinterpret_cast<uintptr_t>(desc.packed_buffer_end));
        key.region("boundary");
        key.add(args.tensor_count);
        if (slot.task_kind == TaskKind::GRAPH && archive.capture.generation) {
            // Shape, strides, kind, access mode, extent, alias partition and
            // relative displacement are already established on submission.
            // Payload scalars are always copied into the current run.
            if (args.tensor_count > GRAPH_MAX_TENSOR_ARGS) return false;
            struct Relocation { uint64_t base, offset, producer; };
            Relocation rows[GRAPH_MAX_TENSOR_ARGS];
            for (int32_t j = 0; j < args.tensor_count; ++j) {
                const auto &t = args.tensor_data()[j];
                if (t.address_space != AddressSpace::DEVICE) return false;
                rows[j] = {t.buffer.addr, t.start_offset, TaskId::to_uint64(t.owner_task_id)};
            }
            key.append(rows, sizeof(rows[0]) * args.tensor_count);
        } else {
            for (int32_t j = 0; j < args.tensor_count; ++j) {
                const auto &t = args.tensor_data()[j];
                if (t.ndims > MAX_TENSOR_DIMS || t.address_space != AddressSpace::DEVICE) return false;
                sign_tensor(key, t);
            }
        }
        key.region("dependencies");
        key.add(args.fanin_count);
        if (args.fanin_count) key.append(args.fanin_data(), sizeof(int32_t) * args.fanin_count);
        if (slot.task_kind == TaskKind::GRAPH) {
            if (uploads >= state.pending_uploads.size()) return false;
            const auto &pending = state.pending_uploads[uploads++];
            if (pending.outer_slot != &slot) return false;
            key.add(pending.graph_key);
            key.add(pending.explicit_wait);
        } else {
            if (archive.capture.outer.size() <= i) return false;
            sign_effects(key, archive.capture.outer[i]);
            if (slot.task_attrs.has_predicate()) {
                key.add(args.predicate.addr);
                key.add(args.predicate.op);
                key.add(args.predicate.elem_size);
                key.add(args.predicate.target);
            }
        }
    }
    return uploads == state.pending_uploads.size();
}

bool operation(Compiler &c, uint32_t node, LaneMask lanes, TaskAttrs attrs, int32_t blocks) {
    if (!lanes.is_valid() || blocks < 1 || blocks > INT16_MAX) return c.reject("invalid block shape");
    Operation &op = c.operations[node];
    op.resource = lanes.is_empty() ? Resource::Control :
                  lanes.is_mix() ? Resource::Mixed : lanes.has_aic() ? Resource::Cube : Resource::Vector;
    op.lanes = lanes.raw();
    op.blocks = blocks;
    op.sync = !lanes.is_empty() && attrs.requires_sync_start();
    return true;
}

struct Binding {
    TaskPayload &args;
    uint64_t base;
    uint64_t span;
    const Body *body;

    bool resolve(const TensorData &t, Geometry &geometry, bool &external, bool &writable) const {
        if (t.ndims > MAX_TENSOR_DIMS) return false;
        geometry = {t.buffer.addr, t.buffer.size, t.start_offset, get_element_size(t.dtype), t.shapes, t.strides, t.ndims};
        const TaskId owner = t.owner_task_id;
        writable = false;
        external = false;
        if (!body) {
            external = geometry.address < HEAP_VIRTUAL_BASE;
        } else if (owner.space() == TaskId::Space::PARAM) {
            const int32_t param = owner.local_id();
            if (param < 0 || param >= args.tensor_count || t.buffer.addr || !body->boundary) return false;
            const TensorData &actual = args.tensor_data()[param];
            if (t.dtype != actual.dtype || t.buffer.size != actual.buffer.size ||
                !add_checked(t.start_offset, actual.start_offset, geometry.offset)) return false;
            geometry.address = actual.buffer.addr;
            writable = body->boundary[param].tag != TensorArgType::INPUT;
            external = geometry.address < HEAP_VIRTUAL_BASE;
        } else if (owner.space() == TaskId::Space::SUB_TASK) {
            if (geometry.address > span || geometry.bytes > span - geometry.address ||
                !add_checked(base, geometry.address, geometry.address)) return false;
        } else {
            return false;
        }
        return true;
    }
};

bool record_access(Compiler &c, const Binding &binding, const TensorData &t, uint32_t node, TensorArgType tag,
                   bool manual, uint32_t argument = UINT32_MAX, uint32_t tensor = UINT32_MAX) {
    Geometry geometry{};
    bool external, writable, dense;
    Region region{};
    if (!binding.resolve(t, geometry, external, writable) || !geometry.envelope(region, dense)) {
        return c.reject("invalid byte relocation or storage extent");
    }
    if (region.empty() || c.operations[node].resource == Resource::Control) return true;
    const bool cooperative = manual || t.manual_dep || tag == TensorArgType::NO_DEP;
    const bool write = tag != TensorArgType::INPUT || (writable && cooperative);
    const bool read = tag != TensorArgType::OUTPUT && tag != TensorArgType::OUTPUT_EXISTING;
    const bool initialized = external && read;
    if (binding.body && t.owner_task_id.space() == TaskId::Space::PARAM) argument = t.owner_task_id.local_id();
    c.accesses.push_back({region, node, read, write, cooperative, dense, initialized, false, argument, tensor,
                          tag == TensorArgType::OUTPUT || tag == TensorArgType::OUTPUT_EXISTING,
                          tag == TensorArgType::NO_DEP});
    return true;
}

bool add_predicate(Compiler &c, uint32_t id, uint64_t address, uint8_t width, uint8_t op, int64_t target,
                   bool initialized) {
    uint64_t end;
    if (!address || !width || width > sizeof(int64_t) || (width & (width - 1)) || (address & (width - 1)) || !op ||
        op > static_cast<uint8_t>(PredicateOp::LE) || !add_checked(address, width, end)) {
        return c.reject("invalid predicate operand");
    }
    const Region operand{address, end};
    c.operations[id].guard = {operand, target, op};
    c.accesses.push_back({operand, id, true, false, false, true, initialized, true});
    return true;
}

bool add_owner(Compiler &c, TaskId producer, uint32_t shell, uint32_t node) {
    if (!producer.is_valid()) return true;
    if (!producer.is_global() || producer.local_id() < 0 || uint32_t(producer.local_id()) >= shell) {
        return c.reject("parameter points outside the submitted prefix");
    }
    return c.depend(c.shells[producer.local_id()].terminal(), node, true);
}

bool record_body(Compiler &c, const Binding &binding, uint32_t shell, bool template_only = false) {
    TaskPayload &args = binding.args;
    const Body &body = *binding.body;
    const Graph &graph = *body.graph;
    const auto *tasks = graph_definition_array<SubTaskDefinition>(graph, graph.off_sub_tasks, graph.task_count);
    const auto *offsets = graph_definition_array<int32_t>(graph, graph.off_fanin_offsets, graph.task_count + 1);
    const auto *fanin = graph_definition_array<uint16_t>(graph, graph.off_fanin_indices, graph.edge_count);
    const auto *tensors = graph_definition_array<TensorData>(graph, graph.off_tensors, graph.tensor_arg_count);
    const auto *predicates = graph_definition_array<GraphPredicate>(graph, graph.off_predicates, graph.predicate_count);
    if (!tasks || !offsets || offsets[0] || offsets[graph.task_count] != graph.edge_count ||
        (graph.edge_count && !fanin) || (graph.tensor_arg_count && !tensors) ||
        (graph.predicate_count && !predicates) || graph.boundary_tensor_count != args.tensor_count ||
        graph.boundary_scalar_count != args.scalar_count) return c.reject("corrupt definition sections");
    const uint32_t first = c.shells[shell].first;
    for (int32_t i = 0; i < graph.task_count; ++i) {
        const SubTaskDefinition &t = tasks[i];
        const uint32_t node = first + i;
        const auto &effects = body.effects->rows[i];
        const TaskAttrs attrs(t.task_attrs);
        if (!operation(c, node, t.active_mask, attrs, t.logical_block_num)) return false;
        if (offsets[i] > offsets[i + 1] || offsets[i + 1] > graph.edge_count ||
            t.tensor_offset < 0 || t.tensor_count < 0 || t.tensor_count > MAX_TENSOR_ARGS ||
            t.tensor_offset > graph.tensor_arg_count - t.tensor_count ||
            t.predicate_slot > graph.predicate_count || (t.predicate_slot != 0) != attrs.has_predicate()) {
            return c.reject("out-of-range definition row");
        }
        for (int32_t p = offsets[i]; p < offsets[i + 1]; ++p) {
            if (!c.depend(first + fanin[p], node, true)) return false;
        }
        for (int32_t p = 0; !template_only && p < args.tensor_count; ++p) {
            if (effects.waits_for(p) && !add_owner(c, args.tensor_data()[p].owner_task_id, shell, node)) return false;
        }
        if (t.predicate_slot) {
            const auto &pred = predicates[t.predicate_slot - 1];
            Geometry geometry{};
            Region extent{};
            uint64_t delta, address;
            bool external, writable, dense;
            if (!binding.resolve(pred.operand, geometry, external, writable) || !geometry.envelope(extent, dense) ||
                pred.elem_size != geometry.element || !mul_checked(pred.elem_offset, pred.elem_size, delta) ||
                !add_checked(extent.begin, delta, address) || address >= extent.end || pred.elem_size > extent.end - address) {
                return c.reject("predicate exceeds storage");
            }
            if (!add_predicate(c, node, address, pred.elem_size, pred.op, pred.target, external)) return false;
        }
        for (int32_t j = 0; j < t.tensor_count; ++j) {
            if (!record_access(c, binding, tensors[t.tensor_offset + j], node, effects.tags[j], effects.manual,
                               UINT32_MAX, static_cast<uint32_t>(t.tensor_offset + j))) {
                return false;
            }
        }
    }
    return true;
}

// No storage may appear during linking without an entry lease or a
// checked, still-live allocation in this submitted prefix. Distinct views
// of one range remain in the same byte coordinate system.
bool leased(const ChipTaskArgs &entry, uint64_t address, uint64_t bytes) {
    uint64_t end;
    if (!address || !add_checked(address, bytes, end) || end > HEAP_VIRTUAL_BASE) return false;
    for (int32_t i = 0; i < entry.tensor_count(); ++i) {
        const auto &t = entry.tensor(i).ref();
        if (t.address_space != AddressSpace::DEVICE || !t.buffer.addr) continue;
        uint64_t limit;
        if (add_checked(t.buffer.addr, t.buffer.size, limit) && limit <= HEAP_VIRTUAL_BASE &&
            Region{t.buffer.addr, limit}.covers({address, end})) return true;
    }
    return false;
}

bool bound_storage(const ChipTaskArgs &entry, const AllocationLedger &ledger, const TensorData &arg, uint32_t current) {
    const auto owner = arg.owner_task_id;
    if (owner.is_valid() && (!owner.is_global() || owner.local_id() < 0 ||
                             static_cast<uint32_t>(owner.local_id()) >= current)) return false;
    if (arg.buffer.addr < HEAP_VIRTUAL_BASE) return leased(entry, arg.buffer.addr, arg.buffer.size);
    return ledger.contains(arg.buffer.addr, arg.buffer.size);
}

bool instantiate(Compiler &c, TemplateLink &link, const Binding &binding, ChipTaskSlotState &slot,
                 uint32_t shell, const Effects *outer) {
    const auto &args = binding.args;
    const auto *body = binding.body;
    Parameter params[GRAPH_MAX_TENSOR_ARGS];
    if (args.tensor_count > GRAPH_MAX_TENSOR_ARGS || slot.task_attrs.has_predicate()) return false;
    for (int32_t j = 0; j < args.tensor_count; ++j) {
        const auto &t = args.tensor_data()[j];
        uint64_t end = 0, shift = 0, first = 0;
        if (!add_checked(t.buffer.addr, t.buffer.size, end) ||
            !mul_checked(t.start_offset, get_element_size(t.dtype), shift) ||
            !add_checked(t.buffer.addr, shift, first) || first > end) return false;
        params[j] = {{t.buffer.addr, end}, first, t.buffer.addr >= HEAP_VIRTUAL_BASE};
        // Partially aliased distinct buffers take the full interval path.
        for (int32_t k = 0; k < j; ++k) {
            if (params[k].allocation.intersects(params[j].allocation) &&
                !(params[k].allocation == params[j].allocation)) return false;
        }
    }
    const uint64_t handle = body ? body->graph->graph_key : 0;
    uint32_t index = body ? link.find(handle) : UINT32_MAX;
    if (index == UINT32_MAX) {
        Compiler local(c.scratch);
        local.program.owners = c.program.owners;
        local.program.level = c.program.level;
        local.program.topology = c.program.topology;
        local.program.version = Program::VERSION;
        if (body) {
            if (!handle || body->graph->predicate_count || !local.shell(body->graph->task_count, true) ||
                !record_body(local, binding, 0, true)) return false;
        } else {
            if (!local.shell(1, false) ||
                !operation(local, 0, slot.active_mask, slot.task_attrs, slot.logical_block_num)) return false;
            for (int32_t j = 0; j < args.tensor_count; ++j) {
                if (!record_access(local, binding, args.tensor_data()[j], 0, outer->tags[j], outer->manual, j)) return false;
            }
        }
        if (!local.liveness() || !local.lower(true) ||
            !link.define(handle, local, params, args.tensor_count, index)) return false;
        if (body) {
            for (uint32_t task = 0; task < body->effects->rows.size(); ++task) {
                const auto &waits = body->effects->rows[task].waits;
                for (uint32_t w = 0; w < waits.size(); ++w) {
                    for (uint64_t bits = waits[w]; bits; bits &= bits - 1) {
                        const uint32_t arg = w * 64 + __builtin_ctzll(bits);
                        if (arg >= static_cast<uint32_t>(args.tensor_count)) return false;
                        link.parameter_wait(index, arg, task);
                    }
                }
            }
        }
    }
    if (!link.instantiate(index, body != nullptr, params, args.tensor_count)) return false;
    for (auto wait : link.at(shell).waits) {
        const auto owner = args.tensor_data()[wait.shell].owner_task_id;
        if (owner.is_valid() && (!owner.is_global() ||
            !link.wait_for(owner.local_id(), shell, wait.index))) return false;
    }
    return true;
}

bool record(Compiler &c, const ChipTaskArgs &entry, SharedMemoryHeader &sm, uint32_t count,
            const GraphHostState &state, const Body *bodies, TemplateLink *link = nullptr) {
    size_t uploads = 0;
    AllocationLedger ledger(&c.scratch);
    const auto &capture = *state.capture;
    for (uint32_t i = 0; i < count; ++i) {
        auto &slot = sm.tasks.get_slot_state_by_task_id(i);
        const auto &descriptor = slot.to_descriptor();
        auto &args = slot.to_payload();
        const auto base = reinterpret_cast<uintptr_t>(descriptor.packed_buffer_base);
        const auto end = reinterpret_cast<uintptr_t>(descriptor.packed_buffer_end);
        if (end < base) return c.reject("invalid allocation");
        if (link) c.program.symbol_base = std::max(c.program.symbol_base, uint64_t(end));
        const bool graph = slot.task_kind == TaskKind::GRAPH;
        if (!graph && args.tensor_count > MAX_TENSOR_ARGS) return c.reject("invalid outer argument count");
        for (int32_t j = 0; j < args.tensor_count; ++j) {
            const auto &arg = args.tensor_data()[j];
            if (!graph && capture.outer[i].tags[j] == TensorArgType::OUTPUT) {
                if (arg.owner_task_id != TaskId::make_global(i) || arg.buffer.addr < HEAP_VIRTUAL_BASE ||
                    !ledger.publish({base, end}, arg.buffer.addr, arg.buffer.size)) {
                    return c.reject("invalid outer allocation");
                }
            } else if (!bound_storage(entry, ledger, arg, i)) {
                LOG_ERROR("PRG: unleased tensor at shell=%u argument=%d kind=%u space=%u owner=%d "
                          "virtual=%d bytes=%llu rank=%u", i, j, static_cast<unsigned>(slot.task_kind),
                          static_cast<unsigned>(arg.owner_task_id.space()), arg.owner_task_id.local_id(),
                          arg.buffer.addr >= HEAP_VIRTUAL_BASE, static_cast<unsigned long long>(arg.buffer.size),
                          static_cast<unsigned>(arg.ndims));
                return c.reject("tensor outside run leases");
            }
        }
        bool strong = !graph || c.program.level == Level::Ownership;
        if (graph) {
            const GraphPendingUpload &upload = state.pending_uploads[uploads++];
            const Body *body = nullptr;
            for (size_t k = 0; k < capture.used; ++k) {
                if (bodies[k].graph->graph_key == upload.graph_key) body = &bodies[k];
            }
            if (!body || body->graph->required_heap > end - base ||
                body->graph->execution_storage_bytes > end - base - body->graph->required_heap) {
                return c.reject("unbound or undersized definition");
            }
            strong |= upload.explicit_wait;
            const Binding binding{args, base, body->graph->required_heap, body};
            if (link) {
                if (!instantiate(c, *link, binding, slot, i, nullptr)) return false;
            } else if (!c.shell(body->graph->task_count, true) || !record_body(c, binding, i)) {
                return false;
            }
        } else if (link) {
            if (!instantiate(c, *link, {args, base, end - base, nullptr}, slot, i, &capture.outer[i])) return false;
        } else {
            if (!c.shell(1, false)) return false;
            const uint32_t node = c.shells.back().first;
            if (!operation(c, node, slot.active_mask, slot.task_attrs, slot.logical_block_num)) return false;
            const auto &effects = capture.outer[i];
            if (slot.task_attrs.has_predicate()) {
                const auto &p = args.predicate;
                if (!(p.addr < HEAP_VIRTUAL_BASE ? leased(entry, p.addr, p.elem_size)
                                                : ledger.contains(p.addr, p.elem_size))) {
                    return c.reject("predicate outside run leases");
                }
                if (!add_predicate(c, node, p.addr, p.elem_size, static_cast<uint8_t>(p.op), p.target,
                                   p.addr < HEAP_VIRTUAL_BASE && effects.external_predicate)) return false;
            }
            for (int32_t j = 0; j < args.tensor_count; ++j) {
                if (!record_access(c, {args, base, end - base, nullptr}, args.tensor_data()[j], node,
                                   effects.tags[j], effects.manual)) return false;
            }
        }
        const Shell &invocation = c.shells[i];
        for (int32_t f = 0; f < args.fanin_count; ++f) {
            const auto source = static_cast<uint32_t>(args.fanin_data()[f]);
            if (source >= i) return c.reject("invalid outer predecessor");
            const auto &prior = c.shells[source];
            bool creator = false;
            for (int32_t j = 0; j < args.tensor_count; ++j) {
                if (args.tensor_data()[j].owner_task_id == TaskId::make_global(source)) creator = true;
            }
            if (!strong && prior.graph && !creator) continue;
            if (link) {
                if (!link->barrier(source, i)) return false;
                continue;
            }
            for (uint32_t node = invocation.first; node <= invocation.terminal() - invocation.graph; ++node) {
                const auto &row = c.inputs[node];
                if (std::any_of(row.begin(), row.end(), [&](uint32_t pred) { return pred >= invocation.first; })) continue;
                if (!c.depend(prior.terminal(), node, true)) return false;
            }
        }
    }
    return true;
}

// Evidence only. Count submitted kernels by actual callable id and lane.
// Predicated occurrences are opportunities, not executed kernels.
void inventory(Compiler &compiler, SharedMemoryHeader &sm, const GraphHostState &state, const Body *bodies) {
    struct Use {
        int32_t kernel;
        uint32_t blocks;
        bool guarded;
    };
    std::pmr::vector<Use> uses(&compiler.scratch);
    auto append = [&](const auto &task, bool guarded) {
        for (int32_t lane = 0; lane < SUBTASK_SLOT_COUNT; ++lane) {
            if (task.active_mask.has(static_cast<SubtaskSlot>(lane))) {
                uses.push_back({task.kernel_id[lane], static_cast<uint32_t>(task.logical_block_num), guarded});
            }
        }
    };
    uint64_t edges = compiler.elided.size(), cross = 0, to_join = 0;
    for (const auto &row : compiler.inputs) edges += row.size();
    for (const Node &n : compiler.nodes) {
        for (uint32_t j = 0; j < n.count; ++j) {
            const auto &g = compiler.groups[compiler.flat[n.fanout + j]];
            cross += g.shell != n.shell;
            to_join += g.join;
        }
    }
    size_t pending = 0;
    for (uint32_t i = 0; i < compiler.shells.size(); ++i) {
        const auto &shell = compiler.shells[i];
        if (shell.graph) {
            const uint64_t key = state.pending_uploads[pending++].graph_key;
            for (size_t d = 0; d < state.capture->used; ++d) {
                const auto &g = *bodies[d].graph;
                if (g.graph_key != key) continue;
                const auto *tasks = graph_definition_array<SubTaskDefinition>(g, g.off_sub_tasks, g.task_count);
                for (int32_t j = 0; j < g.task_count; ++j) append(tasks[j], tasks[j].predicate_slot != 0);
            }
        } else {
            auto &slot = sm.tasks.get_slot_state_by_task_id(i);
            const auto &descriptor = slot.to_descriptor();
            for (int32_t lane = 0; lane < SUBTASK_SLOT_COUNT; ++lane) {
                if (!slot.active_mask.has(static_cast<SubtaskSlot>(lane))) continue;
                uses.push_back({descriptor.kernel_id[lane], static_cast<uint32_t>(slot.logical_block_num),
                                slot.task_attrs.has_predicate()});
            }
        }
    }
    std::sort(uses.begin(), uses.end(), [](const Use &a, const Use &b) { return a.kernel < b.kernel; });
    LOG_INFO("[PRG-audit] raw=%llu encoded=%zu cross_csr=%llu join_csr=%llu lanes=%zu redundant=%zu",
             static_cast<unsigned long long>(edges), compiler.flat.size(), static_cast<unsigned long long>(cross),
             static_cast<unsigned long long>(to_join), uses.size(), compiler.elided.size());
    for (size_t begin = 0; begin < uses.size();) {
        size_t i = begin, guarded = 0;
        uint64_t blocks = 0;
        while (i < uses.size() && uses[i].kernel == uses[begin].kernel) {
            blocks += uses[i].blocks;
            guarded += uses[i].guarded;
            ++i;
        }
        LOG_INFO("[PRG-kernel] id=%d lanes=%zu predicated=%zu blocks=%llu", uses[begin].kernel, i - begin,
                 guarded, static_cast<unsigned long long>(blocks));
        begin = i;
    }
}

}  // namespace

// The immutable Definition carrier travels once in the same slot-owned
// upload as the release program. The mutable workspace starts after the
// aligned end of both. No pointer into a host slot or an AICPU launch
// argument is stored in the image.
bool Archive::frame(const GraphHostState &state) {
    const size_t base = image.size();
    constexpr size_t alignment = GRAPH_DEFINITION_OBJECT_ALIGN;
    static_assert(alignof(Channel) % alignment == 0);
    uint64_t total = 0;
    ReadyQueuePopulations per_definition[GRAPH_MAX_DEFINITIONS]{};
    for (size_t k = 0; k < capture.used; ++k) {
        const auto found = state.definitions.find(capture.definitions[k].key);
        if (found == state.definitions.end()) return false;
        const auto &record = found->second;
        const Graph *g = graph_record_definition(state, record);
        if (!g || g->total_bytes != record.bytes) return false;
        const uint64_t object = sizeof(GraphImageHeader) + uint64_t(g->total_bytes);
        total += (object + alignment - 1) / alignment * alignment;
        if (total + base + alignof(Channel) > UINT32_MAX) return false;
        const auto *tasks = graph_definition_array<SubTaskDefinition>(*g, g->off_sub_tasks, g->task_count);
        if (!tasks) return false;
        for (int32_t i = 0; i < g->task_count; ++i) {
            const LaneMask mask = tasks[i].active_mask;
            per_definition[k].add_task(mask, TaskAttrs(tasks[i].task_attrs),
                                       mask.is_empty() ? TaskKind::DUMMY : TaskKind::KERNEL);
        }
    }
    queues = {};
    for (const auto &u : state.pending_uploads) {
        const auto *effect = capture.find(u.graph_key);
        if (!effect) return false;
        queues.add(per_definition[effect - capture.definitions.data()]);
    }
    const uint64_t rounded = (total + alignof(Channel) - 1) / alignof(Channel) * alignof(Channel);
    image.resize(base + rounded, 0);
    auto *program = reinterpret_cast<Program *>(image.data());
    program->definitions = {static_cast<uint32_t>(base), static_cast<uint32_t>(total)};
    program->bytes = static_cast<uint32_t>(image.size());
    uint32_t cursor = 0;
    for (size_t k = 0; k < capture.used; ++k) {
        const auto &entry = capture.definitions[k];
        const auto &record = state.definitions.find(entry.key)->second;
        GraphImageHeader header{GRAPH_DEFINITION_OBJECT_MAGIC, entry.key, static_cast<uint32_t>(record.bytes)};
        std::memcpy(image.data() + base + cursor, &header, sizeof(header));
        cursor += sizeof(header);
        offsets[k] = cursor;
        std::memcpy(image.data() + base + cursor, graph_record_definition(state, record), record.bytes);
        cursor += record.bytes;
        cursor = (cursor + alignment - 1) / alignment * alignment;
    }
    return total && cursor == total;
}

bool Archive::relocate(const GraphHostState &state) {
    for (const auto &u : state.pending_uploads) {
        const auto *entry = capture.find(u.graph_key);
        if (!entry || !u.outer_slot) return false;
        auto &desc = u.outer_slot->to_descriptor();
        if (reinterpret_cast<uintptr_t>(desc.packed_buffer_base) % alignof(ChipTaskStorage)) return false;
        desc.graph_definition_offset = offsets[entry - capture.definitions.data()];
        u.outer_slot->graph_context = nullptr;
    }
    return true;
}

bool Archive::link(const ChipTaskArgs &entry, SharedMemoryHeader &sm, uint32_t count, const GraphHostState &state, Topology topology,
                   uint32_t tracker_bits, Level level, uint64_t generation, bool audit) {
    error = "invalid recording";
    Body bodies[GRAPH_MAX_DEFINITIONS]{};
    const bool had_plan = valid;
    valid = false;
    if (!sign(*this, entry, sm, count, state, bodies, topology, level, generation)) return false;
    hit = signature.finish() && had_plan && fingerprint == signature.digest() && (!audit || audited);
    if (!hit) {
        for (size_t i = 0; i < capture.used; ++i) {
            if (!valid_recipe(*bodies[i].graph)) {
                error = "invalid definition or inconsistent CSR";
                return false;
            }
        }
        const bool image_only = level == Level::Image;
        if (image_only) {
            // The compatibility scheduler consumes the original recorded CSR.
            // Do not build release groups, routes, gates or owner tables.
            image.assign(sizeof(Program), 0);
            auto &header = *reinterpret_cast<Program *>(image.data());
            header.version = Program::VERSION;
            header.level = level;
            header.graphs = static_cast<uint32_t>(state.pending_uploads.size());
        }
        bool compact = !image_only && capture.generation != 0;
        for (size_t i = 0; i < capture.used; ++i) compact &= bodies[i].graph->predicate_count == 0;
        if (compact) {
            scratch.reset();
            Compiler shared(scratch);
            TemplateLink link(shared, count);
            // Overlapping, independently translated bases and predicate-version
            // dependencies require the per-instance reference lowering.
            if (!shared.configure(topology, tracker_bits, level)) return false;
            compact = record(shared, entry, sm, count, state, bodies, &link) && link.finish();
            if (compact) {
                View packed{};
                if (!shared.serialize(image) ||
                    !packed.attach(reinterpret_cast<const Program *>(image.data()), image.size())) {
                    error = "invalid shared release templates";
                    return false;
                }
                if (audit) {
                    Compiler proof(scratch);
                    View witness{};
                    if (!proof.configure(topology, tracker_bits, level) ||
                        !record(proof, entry, sm, count, state, bodies) ||
                        !replay_relocation(proof, packed) || !recover_templates(proof, packed) || !proof.serialize(audit_image) ||
                        !witness.attach(reinterpret_cast<const Program *>(audit_image.data()), audit_image.size()) ||
                        !capture_order(proof, witness, sm, count, state, level) || !proof.validate(witness, true)) {
                        error = proof.error ? proof.error : "expanded template mismatch";
                        return false;
                    }
                    uint32_t before = shared.program.cross_edges;
                    if (shared.program.renamed) {
                        Compiler baseline(scratch);
                        TemplateLink identical(baseline, count, false);
                        if (!baseline.configure(topology, tracker_bits, level) ||
                            !record(baseline, entry, sm, count, state, bodies, &identical) || !identical.finish()) {
                            error = "invalid unrenamed witness";
                            return false;
                        }
                        before = baseline.program.cross_edges;
                    }
                    LOG_INFO("[PRG-modulo] before=%u after=%u components=%u bytes=%llu backing=%u patches=%u escaped=%u",
                             before, shared.program.cross_edges, shared.program.renamed,
                             static_cast<unsigned long long>(shared.program.renamed_bytes), shared.program.backing,
                             static_cast<uint32_t>(shared.patches.size()), shared.program.escapes);
                    LOG_INFO("[PRG-witness] strong_paths=%zu joins=%u", proof.obligations.size(), proof.program.graphs);
                    inventory(proof, sm, state, bodies);
                }
            }
        }
        if (!image_only && !compact) {
            scratch.reset();
            Compiler compiler(scratch);
            View view{};
            if (!compiler.configure(topology, tracker_bits, level) || !record(compiler, entry, sm, count, state, bodies) ||
                !compiler.liveness() || !compiler.lower() || !compiler.serialize(image) ||
                !view.attach(reinterpret_cast<const Program *>(image.data()), image.size()) ||
                (audit && !capture_order(compiler, view, sm, count, state, level)) || !compiler.validate(view, audit)) {
                if (compiler.error) error = compiler.error;
                return false;
            }
            if (audit) {
                LOG_INFO("[PRG-witness] strong_paths=%zu joins=%u", compiler.obligations.size(), compiler.program.graphs);
                inventory(compiler, sm, state, bodies);
            }
        }
        if (capture.generation) {
            for (size_t i = 0; i < capture.used; ++i) {
                auto &entry = capture.definitions[i];
                if (entry.sealed) continue;
                const auto &record = state.definitions.find(entry.key)->second;
                const auto *bytes = reinterpret_cast<const std::byte *>(bodies[i].graph);
                entry.image.assign(bytes, bytes + record.bytes);
                entry.boundary = record.boundary_match_info;
                entry.storage = record.invocation_storage_bytes;
                entry.sealed = true;
            }
        }
        if (!frame(state)) {
            error = "invalid definition frame";
            return false;
        }
        fingerprint = signature.digest();
        audited = audit;
    }
    if (!relocate(state)) {
        error = "invalid slot relocation";
        return false;
    }
    valid = true;
    error = nullptr;
    return true;
}

}  // namespace simpler::hbg::prg
