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

// CPU-only integration test. Invoke the exact orchestration ELF in the
// registered ChipCallable. Model code is never reimplemented by the test.
// Device tensors are inaccessible virtual reservations of the official extents.
// Only explicit HOST/NONE inputs are readable. No timing here is an NPU result.
#include <dlfcn.h>
#include <sys/mman.h>
#include <cassert>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <iostream>
#include <memory>
#include <vector>

#include "host_build_graph/host/graph_recorder_pool.h"
#include "host_build_graph/graph_image_view.h"
#include "host_build_graph/host/host_tensor_access.h"
#include "host_build_graph/host/orchestrator.h"
#include "host_build_graph/host/orch_ops.h"
#include "host_build_graph/host/prg/archive.h"
#include "host_build_graph/runtime_core.h"
#include "host_build_graph/shared_memory.h"
#include "common/platform_config.h"
#include "task_interface/callable.h"

using namespace simpler::hbg::prg;
using Clock = std::chrono::steady_clock;
static double ms(Clock::time_point start) {
    return std::chrono::duration<double, std::milli>(Clock::now() - start).count();
}
static DataType dtype(const std::string &name) {
    if (name == "FLOAT32") return DataType::FLOAT32;
    if (name == "BFLOAT16") return DataType::BFLOAT16;
    if (name == "INT32") return DataType::INT32;
    if (name == "INT8") return DataType::INT8;
    if (name == "INT64") return DataType::INT64;
    if (name == "UINT8") return DataType::UINT8;
    if (name == "FLOAT16") return DataType::FLOAT16;
    std::cerr << "Unrecognized type " << name << std::endl;
    std::abort();
}
struct Ranges {
    struct Range { void *ptr; size_t bytes; };
    std::vector<Range> entries;
    void *take(size_t bytes, bool host) {
        void *p = mmap(nullptr, bytes, host ? PROT_READ | PROT_WRITE : PROT_NONE, MAP_ANONYMOUS | MAP_PRIVATE, -1, 0);
        assert(p != MAP_FAILED);
        entries.push_back({p, bytes});
        return p;
    }
    ~Ranges() { for (auto r : entries) munmap(r.ptr, r.bytes); }
};

// Export the instantiated PRG of the real host entry for the independent
// clock analysis. Each row denotes an actual member or a terminal join.
static void emit_topology(const std::string &path, const GraphHostState &state,
                          const Program &program, SharedMemoryHeader &sm) {
    View view{};
    assert(view.attach(&program, program.bytes));
    std::ofstream out(path);
    assert(out);
    std::vector<std::vector<uint32_t>> inputs(program.logical_nodes);
    for (uint32_t sid = 0; sid < program.shells.length; ++sid) {
        const auto &s = view.shells[sid];
        for (uint32_t i = 0; i < s.size; ++i) {
            auto edge = [&](Ticket g) {
                const auto &family = view.groups[g.index];
                for (uint32_t b = 0; b < family.count; ++b) {
                    const uint32_t member = view.node_id({g.shell, view.member(family, b)});
                    assert(s.first + i < member && member < inputs.size());
                    inputs[member].push_back(s.first + i);
                }
                return true;
            };
            assert(view.successors({sid, view.node_start(sid) + i}, edge));
        }
    }
    out << "shell,first,local,graph,node,group,members,blocks,kind,sync,lanes,fn,parents\n";
    uint32_t next = 0;
    for (uint32_t sid = 0; sid < program.shells.length; ++sid) {
        const auto &s = view.shells[sid];
        const SubTaskDefinition *tasks = nullptr;
        if (s.graph) {
            const auto &u = state.pending_uploads[next++];
            const auto *g = graph_record_definition(state, state.definitions.find(u.graph_key)->second);
            tasks = graph_definition_array<SubTaskDefinition>(*g, g->off_sub_tasks, g->task_count);
            assert(tasks);
        }
        auto &outer = sm.tasks.get_slot_state_by_task_id(sid);
        for (uint32_t i = 0; i < s.size; ++i) {
            const auto &n = view.nodes[view.node_start(sid) + i];
            const auto &g = view.groups[n.group];
            int lanes = 0, fn = -1;
            if (g.resource != Resource::Control) {
                const auto mask = s.graph ? tasks[i].active_mask : outer.active_mask;
                lanes = mask.count();
                for (int l = 0; l < SUBTASK_SLOT_COUNT; ++l) {
                    if (!mask.has(static_cast<SubtaskSlot>(l))) continue;
                    fn = s.graph ? tasks[i].kernel_id[l] : outer.to_descriptor().kernel_id[l];
                    break;
                }
            }
            out << sid << ',' << s.first << ',' << i << ',' << s.graph << ',' << s.first + i << ','
                << view.group_id({sid, n.group}) << ',' << g.count << ',' << g.blocks << ','
                << int(g.resource) << ',' << g.sync << ',' << lanes << ',' << fn << ',';
            for (auto p : inputs[s.first + i]) out << p << ' ';
            out << '\n';
        }
    }
}

int main(int argc, char **argv) {
    assert(argc == 5 || argc == 6);
    const uint32_t capacity = CHIP_DEFAULT_GRAPH_TASKS;
    Ranges memory;
    std::ifstream file(argv[1], std::ios::binary | std::ios::ate);
    const size_t size = file.tellg();
    assert(file && size >= sizeof(ChipCallable));
    auto *bytes = static_cast<char *>(memory.take(size, true));
    file.seekg(0);
    file.read(bytes, size);
    const auto &chip = *reinterpret_cast<const ChipCallable *>(bytes);
    assert(file && chip.binary_size() && static_cast<const char *>(chip.binary_data()) + chip.binary_size() <= bytes + size);
    {
        std::ofstream out(argv[2], std::ios::binary);
        out.write(static_cast<const char *>(chip.binary_data()), chip.binary_size());
        assert(out);
    }
    void *lib = dlopen(argv[2], RTLD_NOW | RTLD_LOCAL);
    if (!lib) std::cerr << dlerror() << std::endl;
    assert(lib);
    auto activate = reinterpret_cast<void (*)(bool)>(dlsym(lib, "framework_graph_versions_v1"));
    auto bind = reinterpret_cast<void (*)(OrchContext *)>(dlsym(lib, "framework_bind_orch_context"));
    auto entry = reinterpret_cast<void (*)(const ChipTaskArgs &)>(dlsym(lib, chip.func_name()));
    auto finish = reinterpret_cast<void (*)()>(dlsym(lib, "framework_finish_orch"));
    assert(bind && entry && finish && activate && graph_recorder_prewarm());

    HostTensorAccessor access;
    ChipTaskArgs args;
    simpler::hbg::Tensor tensors[CHIP_MAX_TENSOR_ARGS];
    uint32_t cubes = 0, vectors = 0, n = 0, scalars = 0;
    std::cin >> cubes >> vectors >> n >> scalars;
    assert(cubes && n <= CHIP_MAX_TENSOR_ARGS && int(n) == chip.sig_count() && scalars <= CHIP_MAX_SCALAR_ARGS);
    for (uint32_t i = 0; i < n; ++i) {
        std::string name;
        unsigned int host = 0, rank = 0;
        uint32_t shape[MAX_TENSOR_DIMS]{};
        std::cin >> name >> host >> rank;
        assert(rank && rank <= MAX_TENSOR_DIMS);
        const auto kind = dtype(name);
        uint64_t length = get_element_size(kind);
        for (uint32_t d = 0; d < rank; ++d) {
            std::cin >> shape[d];
            length *= shape[d];
        }
        auto *p = memory.take(length, host != 0);
        if (host) {
            for (uint64_t j = 0; j < length; ++j) {
                unsigned int v = 0;
                std::cin >> v;
                static_cast<unsigned char *>(p)[j] = v;
            }
            ChipTensor current{};
            current.init_external(p, length, shape, rank, kind, AddressSpace::HOST, TensorTransfer::NONE);
            assert(access.add(current, ArgDirection::IN));
        }
        tensors[i].init_external(p, length, shape, rank, kind, 0, false,
                                 host ? AddressSpace::HOST : AddressSpace::DEVICE);
        args.add_input(tensors[i]);
    }
    for (uint32_t i = 0; i < scalars; ++i) {
        uint64_t scalar;
        std::cin >> scalar;
        args.add_scalar(scalar);
    }
    assert(std::cin);
    const size_t sm_size = SharedMemoryHandle::calculate_size(capacity);
    void *sm = memory.take(sm_size, true);
    auto storage = std::make_unique<OrchestrationScratch>();
    auto archive = std::make_unique<Archive>();
    auto state = make_graph_host_state({});
    auto orch = std::make_unique<OrchestratorState>();
    auto actual = Topology{cubes, vectors, static_cast<uint32_t>(std::stoi(argv[3]))};
    const Level level = static_cast<Level>(std::stoi(argv[4]));
    GraphImageArena arena{};
    arena.object_prefix_bytes = sizeof(GraphImageHeader);
    arena.object_align = GRAPH_DEFINITION_OBJECT_ALIGN;
    for (unsigned pass = 0; pass < 4; ++pass) {
        const bool audit = pass >= 2;
        const auto begin = Clock::now();
        memset(sm, 0, sm_layout::segment_offsets(capacity).storage);
        orch = std::make_unique<OrchestratorState>();
        storage->swap_storage(*orch);
        assert(orch->init(sm, reinterpret_cast<void *>(HEAP_VIRTUAL_BASE), MAX_HEAP_CAPACITY, capacity));
        SharedMemoryHandle handle;
        assert(handle.init(sm, sm_size, capacity));
        assert(state->reset_for_bind(arena));
        archive->capture.reset(GRAPH_MAX_DEFINITIONS, 1);
        state->capture = &archive->capture;
        orch->graph_host_state = state.get();
        OrchContext context{};
        context.orchestrator = orch.get();
        context.tensor_access = &access;
        orch_bind_ops(&context);
        orch->total_cluster_count = cubes;
        orch->total_aiv_count = vectors;
        activate(true);
        bind(&context);
        rt_scope_begin(&context);
        entry(args);
        rt_scope_end(&context);
        context.ops->graph_record_wait(&context);
        rt_orchestration_done(&context);
        assert(!orch->is_fatal());
        const auto shells = orch->task_allocator.active_count();
        const double record_ms = ms(begin);
        const auto start = Clock::now();
        const bool ok = archive->link(args, *static_cast<SharedMemoryHeader *>(sm), shells, *state, actual,
                                      PLATFORM_MAX_CORES, level, 1, audit);
        if (!ok) std::cerr << "link error " << archive->error << std::endl;
        assert(ok && (archive->hit == (pass % 2 == 1)));
        const auto &p = *reinterpret_cast<const Program *>(archive->image.data());
        const auto link_ms = ms(start);
        if (level == Level::Image) {
            assert(!p.nodes.length && !p.routes.length && !p.workspace && !p.owners && !p.patches.length);
        }
        if (audit && !archive->hit) {
            uint64_t pure = 0, inout = 0, inputs = 0, masked = 0, possible = 0;
            for (const auto &u : state->pending_uploads) {
                const auto *eff = archive->capture.find(u.graph_key);
                const auto *g = graph_record_definition(*state, state->definitions.find(u.graph_key)->second);
                const auto *tasks = graph_definition_array<SubTaskDefinition>(*g,g->off_sub_tasks,g->task_count);
                const auto *tensors = graph_definition_array<simpler::hbg::TensorData>(*g,g->off_tensors,g->tensor_arg_count);
                auto &outer = u.outer_slot->to_payload();
                for (int i = 0; i < g->task_count; ++i) {
                    const auto &task = tasks[i];
                    if (task.active_mask.is_empty()) continue;
                    for (int j = 0; j < task.tensor_count; ++j) {
                        const auto &t = tensors[task.tensor_offset + j];
                        if (t.owner_task_id.space() != TaskId::Space::PARAM) continue;
                        const auto &param = outer.tensor_data()[t.owner_task_id.local_id()];
                        if (param.buffer.addr < HEAP_VIRTUAL_BASE) continue;
                        const auto tag = eff->rows[i].tags[j];
                        pure += tag == TensorArgType::OUTPUT || tag == TensorArgType::OUTPUT_EXISTING;
                        inout += tag == TensorArgType::INOUT;
                        inputs += tag == TensorArgType::INPUT;
                        masked += task.predicate_slot != 0;
                        ++possible;
                    }
                }
            }
            std::cout << "internal_OPERANDS total=" << possible << " output=" << pure << " inout=" << inout
                      << " input=" << inputs << " guarded=" << masked << " renamed=" << p.renamed
                      << " bytes=" << p.renamed_bytes << " backing=" << p.backing << " patches=" << p.patches.length
                      << " escaped=" << p.escapes << std::endl;
        }
        assert(p.bytes == archive->image.size() && p.definitions.length &&
               p.definitions.length <= p.bytes && p.definitions.offset <= p.bytes - p.definitions.length);
        const auto *frames = reinterpret_cast<const std::byte *>(archive->image.data()) + p.definitions.offset;
        const GraphImageView reader{frames, p.definitions.length};
        for (const auto &u : state->pending_uploads) {
            GraphImageValue object{};
            const auto offset = u.outer_slot->to_descriptor().graph_definition_offset;
            assert(graph_definition_decode_framed(reader, offset, &object));
            const auto *original = graph_record_definition(*state, state->definitions.find(u.graph_key)->second);
            assert(object.definition.graph_key == u.graph_key && original->total_bytes == object.definition.total_bytes);
            assert(std::memcmp(frames + offset, original, original->total_bytes) == 0);
            assert(!graph_definition_decode_framed({frames, offset + original->total_bytes - 1}, offset, &object));
        }
        std::printf("iteration=%u audit=%d record_ms=%.3f link_ms=%.3f hit=%d defs=%zu shells=%d templates=%u "
                    "nodes=%u/%u groups=%u/%u edges=%u/%u cross=%u bytes=%u internal=%u live_in=%u independent=%u definition_bytes=%u rev=%lu\n", pass, int(audit), record_ms,
                    link_ms, int(archive->hit), archive->capture.used, shells, p.templates, p.nodes.length,
                    p.logical_nodes, p.groups.length, p.logical_groups, p.fanout.length, p.logical_edges,
                    p.cross_edges, p.bytes, p.repeated_internal, p.internal_live_in, p.independent, p.definitions.length, archive->capture.revision);
        std::fflush(stdout);
        if (argc == 6 && pass == 2) {
            if (level != Level::Image) emit_topology(argv[5], *state, p, *static_cast<SharedMemoryHeader *>(sm));
        }
        storage->swap_storage(*orch);
        orch->graph_host_state = nullptr;
        finish();
        bind(nullptr);
    }
    dlclose(lib);
}
