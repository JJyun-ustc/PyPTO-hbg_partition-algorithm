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

#include "host_build_graph/host/prg/templates.h"

#include "utils/run_storage.h"
#include "platform/include/host/scheduler_affinity.h"

#include <array>
#include <atomic>
#include <cassert>
#include <cstdio>
#include <cstring>
#include <thread>
#include <vector>

using namespace simpler::hbg::prg;

namespace {

void allocation_ledger() {
    std::pmr::monotonic_buffer_resource memory;
    AllocationLedger ledger(&memory);
    const Region envelope{128, 384};
    assert(!ledger.contains(128, 1));
    assert(!ledger.publish(envelope, 120, 32));
    assert(!ledger.publish(envelope, 312, 80));
    assert(!ledger.publish(envelope, 168, UINT64_MAX));
    assert(ledger.publish(envelope, 128, 56));
    assert(ledger.publish(envelope, 192, 64));
    assert(!ledger.publish(envelope, 248, 16));
    assert(ledger.publish(envelope, 256, 64));
    assert(ledger.contains(128, 56) && ledger.contains(248, 8));
    assert(!ledger.contains(248, 16));  // Two touching output leases.
    assert(!ledger.contains(184, 1));   // Alignment padding.
    assert(!ledger.contains(320, 1));   // Unallocated packed suffix.
    assert(!ledger.contains(128, UINT64_MAX));
    assert(ledger.publish({512, 1024}, 512, 512));
    assert(ledger.contains(130, 8));    // A later writer did not move this storage.
    assert(!ledger.contains(320, 192)); // Private graph heap between two outer slices.
}

void geometry() {
    const uint32_t unit[] = {1};
    Geometry fp32{0x1000, 64, 0, 4, unit, unit, 1};
    Geometry fp16{0x1000, 64, 2, 2, unit, unit, 1};
    Region a{}, b{};
    bool dense = false;
    assert(fp32.envelope(a, dense) && dense && fp16.envelope(b, dense) && !a.intersects(b));
    ++fp32.offset;
    ++fp16.offset;
    assert(fp32.envelope(a, dense) && fp16.envelope(b, dense) && a.intersects(b));
    fp16.address += 5;
    fp16.offset = 0;
    assert(fp16.envelope(b, dense) && a.intersects(b));
    const uint32_t shape[] = {3, 2};
    const uint32_t stride[] = {7, 1};
    Geometry view{100, 50, 2, 2, shape, stride, 2};
    assert(view.envelope(a, dense) && !dense && a.begin == 104 && a.end == 136);
    view.bytes = 34;
    assert(!view.envelope(a, dense));
    view.offset = UINT64_MAX;
    assert(!view.envelope(a, dense));
    view.address = UINT64_MAX - 1;
    assert(!view.envelope(a, dense));
    const uint32_t empty[] = {0};
    assert((Geometry{100, 0, 0, 2, empty, unit, 1}.envelope(a, dense) && a.empty()));
    uint64_t result = 0;
    assert(!mul_checked(UINT64_MAX, 2, result) && !add_checked(UINT64_MAX, 1, result));
}

void anchor() {
    using simpler::host::anchor_dispatch_roles;
    std::vector<int32_t> result;
    assert(anchor_dispatch_roles({0, 2, 5, 9, 14, 28}, {5, 9, 14, 28}, result));
    assert((result == std::vector<int32_t>{5, 9, 14, 0, 2, 28}));
    assert(anchor_dispatch_roles({4, 6, 7}, {4, 6, 7}, result));
    assert((result == std::vector<int32_t>{4, 6, 7}));
    assert(!anchor_dispatch_roles({1, 2, 3}, {2, 5}, result));
    assert(!anchor_dispatch_roles({1, 1, 2}, {1, 2}, result));
    assert(!anchor_dispatch_roles({1, 2, 3}, {1, 1}, result));
    assert(!anchor_dispatch_roles({1, 2, 3}, {2}, result));
}

void topology() {
    assert((Topology{20, 40, 1}.owners(128) == 0));
    assert((Topology{20, 39, 4}.owners(128) == 0));
    assert((Topology{24, 48, 2}.owners(64) == 0));
    assert((Topology{24, 48, 2}.owners(128) == 1));
    for (uint32_t c : {20u, 24u, 17u, 1u, 7u, 37u, 65u}) {
        for (uint32_t threads : {2u, 3u, 4u, 5u, 6u}) {
            const Topology h{c, 2 * c, threads};
            assert(h.complete(2) && !h.complete(3));
            const uint32_t k = h.owners(128);
            if ((c == 20 || c == 24) && threads >= 4) assert(k == 3);
            if (((c - 1) / (threads - 1) + 1) * 3 > 128) {
                assert(!k);  // No possible partition fits the physical tracker.
                continue;
            }
            assert(k && k < threads);
            std::vector<uint32_t> sparse_ids;
            for (uint32_t i = 0; i < c; ++i) sparse_ids.push_back(i * 7 + 4);
            for (uint32_t lanes : {1u, 2u}) {
                const Partition partition{c, k, lanes};
                for (uint32_t blocks = 1; blocks <= 5 * c * lanes; ++blocks) {
                    uint32_t assigned = 0;
                    for (uint32_t owner = 0; owner < k; ++owner) {
                        uint32_t held = 0;
                        for (size_t i = owner; i < sparse_ids.size(); i += k) ++held;
                        assert(held == partition.count(owner));
                        assert(partition.start(blocks, owner) == assigned);
                        const auto portion = partition.share(blocks, owner);
                        if (blocks <= c * lanes) assert(portion <= partition.capacity(owner));
                        assigned += portion;
                    }
                    assert(assigned == blocks);
                }
            }
        }
    }
    assert(low_bits(0) == 0 && low_bits(64) == UINT64_MAX);
    for (uint32_t width = 1; width <= 64; ++width) {
        uint64_t remaining = low_bits(width);
        for (uint32_t ordinal = 0; ordinal < width; ++ordinal) {
            assert(static_cast<uint32_t>(__builtin_ctzll(remaining)) == ordinal);
            remaining &= remaining - 1;
        }
        assert(!remaining);
    }
}

View compile(Compiler &c, Bytes &bytes) {
    assert(c.liveness() && c.lower() && c.serialize(bytes));
    View view{};
    assert(view.attach(reinterpret_cast<const Program *>(bytes.data()), bytes.size()));
    assert(c.validate(view, true));
    return view;
}

void frontier() {
    Scratch arena;
    Compiler c(arena);
    assert(c.configure({20, 40, 4}, 128, Level::Release));
    assert(c.shell(2, true));
    assert(c.shell(1, false));
    assert(c.shell(1, false));
    assert(c.shell(1, true));
    assert(c.shell(1, true));
    const uint32_t left = c.shells[3].first;
    const uint32_t right = c.shells[4].first;
    c.accesses.push_back({{0, 16}, 0, true, false, false, true, true, false});
    c.accesses.push_back({{0, 16}, 1, true, false, false, true, true, false});
    c.accesses.push_back({{0, 8}, left, true, true, false, true, true, false});
    c.accesses.push_back({{8, 16}, right, true, true, false, true, true, false});
    c.operations[left].guard = {{100, 104}, 0, 1};
    Bytes image;
    const View view = compile(c, image);
    for (uint32_t id : {left, right}) assert(c.inputs[id].size() == 2 && c.inputs[id][0] == 0 && c.inputs[id][1] == 1);
    assert(view.header->cross_edges == 4);
    auto *header = reinterpret_cast<Program *>(image.data());
    View invalid{};
    assert(!invalid.attach(header, image.size() - 1));
    const Record saved = header->groups;
    header->groups.offset = header->bytes - 1;
    assert(!invalid.attach(header, image.size()));
    header->groups = saved;
    header->routes.length = UINT32_MAX;
    assert(!invalid.attach(header, image.size()));
}

void local_hazards() {
    Scratch arena;
    Compiler c(arena);
    assert(c.configure({20, 40, 6}, 128, Level::Release));
    assert(c.shell(5, true) && c.shell(1, true));
    c.accesses.push_back({{0, 8}, 0, true, false, false, true, true, false});
    c.accesses.push_back({{0, 8}, 1, false, true, false, true, false, false});
    c.accesses.push_back({{0, 8}, 2, false, true, false, true, false, false});
    c.accesses.push_back({{8, 16}, 3, true, true, true, true, true, false});
    c.accesses.push_back({{8, 16}, 4, true, true, true, true, true, false});
    c.accesses.push_back({{8, 16}, 6, true, true, false, true, true, false});
    assert(c.depend(0, 1, true) && c.depend(0, 1, true));
    Bytes bytes;
    compile(c, bytes);
    assert(c.inputs[1].size() == 1 && c.inputs[2].size() == 1 && c.inputs[2][0] == 1 && c.inputs[4].empty());
    assert(!c.elided.empty() && c.elided.front().source == 0 && c.elided.front().target == 2);
    assert(c.inputs[6].size() == 2 && c.inputs[6][0] == 3 && c.inputs[6][1] == 4);
    View v{};
    assert(v.attach(reinterpret_cast<const Program *>(bytes.data()), bytes.size()));
    // A false claim that two explicitly cooperative writers had a path
    // must fail, even when the generic conflict checker exempts the pair.
    c.elided.push_back({3, 4});
    assert(!c.validate(v, true));
    assert(!c.depend(4, 4) && !c.depend(6, 3));
}

void conditional_definitions() {
    for (bool modified : {false, true}) {
        for (bool initialized : {false, true}) {
            Scratch arena;
            Compiler c(arena);
            assert(c.configure({24, 48, 6}, 128, Level::Release));
            assert(c.shell(3, true));
            const Guard condition{{100, 104}, 1, 1};
            c.operations[0].guard = c.operations[2].guard = condition;
            c.accesses.push_back({condition.operand, 0, true, false, false, true, true, true});
            c.accesses.push_back({{200, 208}, 0, false, true, false, true, initialized, false});
            if (modified) c.accesses.push_back({condition.operand, 1, false, true, false, true, true, false});
            c.accesses.push_back({condition.operand, 2, true, false, false, true, true, true});
            c.accesses.push_back({{200, 204}, 2, true, false, false, true, false, false});
            assert(c.liveness() == (!modified || initialized));
        }
    }
}

void predicate_live_ins() {
    for (bool external : {false, true}) {
        for (bool producer : {false, true}) {
            Scratch arena;
            Compiler c(arena);
            assert(c.configure({20, 40, 4}, 128, Level::Release));
            assert(c.shell(2, true));
            const Guard condition{{32, 36}, 0, 1};
            c.operations[1].guard = condition;
            if (producer) c.accesses.push_back({condition.operand, 0, false, true, false, true, false, false});
            c.accesses.push_back({condition.operand, 1, true, false, false, true, external, true});
            assert(c.liveness() == (external || producer));
            if (producer) assert(c.inputs[1].size() == 1 && c.inputs[1][0] == 0);
        }
    }
}

struct alignas(64) Lease {
    static inline std::atomic<int> live{0};
    int cookie;
    explicit Lease(int input) : cookie(input) {
        if (input < 0) throw input;
        ++live;
    }
    ~Lease() { --live; }
};

void host_recycling() {
    using namespace simpler::host;
    auto &storage = RunStorage<alignof(Lease)>::instance();
    try {
        (void)run_unique<Lease>(-1);
        assert(false);
    } catch (int code) {
        assert(code == -1 && Lease::live == 0);
    }
    {
        auto first = run_unique<Lease>(1);
        auto second = run_unique<Lease>(2);
        assert(Lease::live == 2);
    }
    const size_t misses = storage.misses();
    for (int i = 0; i < 1000; ++i) {
        auto first = run_unique<Lease>(i);
        auto second = run_unique<Lease>(i + 1);
        assert(first.get() != second.get() && first->cookie == i && Lease::live == 2);
        assert(reinterpret_cast<uintptr_t>(first.get()) % alignof(Lease) == 0);
    }
    assert(misses == storage.misses() && Lease::live == 0);
    auto command = run_shared<Lease>(7);
    std::thread peer([stay = command] { assert(stay->cookie == 7); });
    command.reset();
    peer.join();
    assert(Lease::live == 0);
    bool caught = false;
    try {
        (void)RunAllocator<Lease>{}.allocate(SIZE_MAX / sizeof(Lease) + 1);
    } catch (const std::bad_array_new_length &) {
        caught = true;
    }
    assert(caught);
}

void compression() {
    const uint32_t samples[] = {10, 14, 22, 26, 34, 38};
    const Formula good = Formula::fit(samples, 6);
    for (uint32_t i = 0; i < 6; ++i) assert(good.width && good.evaluate(i) == samples[i]);
    const uint32_t irregular[] = {1, 4, 8, 17, 19, 23, 31};
    assert(Formula::fit(irregular, 7).width == 0);
    Scratch arena;
    Compiler c(arena);
    assert(c.configure({20, 40, 4}, 128, Level::Adaptive));
    assert(c.shell(43, true) && c.shell(2, true));
    for (auto &op : c.operations) if (!op.join) op.resource = Resource::Vector;
    c.operations[44].sync = true;
    c.operations[44].blocks = 40;
    c.operations[45].resource = Resource::Mixed;
    c.operations[45].blocks = 19;
    assert(c.depend(c.shells[0].terminal(), 44, true));
    Bytes first;
    auto a = compile(c, first);
    Bytes second(first);
    View b{};
    assert(b.attach(reinterpret_cast<const Program *>(second.data()), second.size()));
    assert(a.nodes != b.nodes && a.shells != b.shells && a.groups != b.groups);
    assert(a.groups[0].count == 40 && a.groups[1].count == 3);
    assert(a.header->formulas == 2 && b.shells[1].first == 44);
    for (uint32_t i = 0; i < b.groups[0].count; ++i) assert(b.member(b.groups[0], i) == i);
    Workspace work{};
    assert(work.layout(*a.header, nullptr, a.header->workspace));
    assert(!work.layout(*a.header, nullptr, a.header->workspace - 1));
    auto *route = const_cast<Route *>(b.routes);
    route->mask = 0;
    assert(!c.validate(b, true));
    assert(c.validate(a, true));
}

void gates() {
    Gate early{1, Gate::State::Waiting};
    assert(early.arrive() && !early.issue(false) && early.state == Gate::State::Pending);
    assert(early.issue(true) && !early.issue(true));
    Gate late{2, Gate::State::Waiting};
    assert(!late.issue(true) && !late.arrive() && late.arrive() && late.issue(true) && !late.arrive());
    for (uint32_t i = 0; i < 100000; ++i) {
        Gate gate{1, Gate::State::Waiting};
        assert(gate.arrive() && gate.issue(true));
    }
    Cohort c{};
    assert(c.begin() && !c.begin() && !c.advance(0));
    assert(c.advance(1) && c.phase == Phase::Go && !c.advance(0) && c.advance(1));
    assert(c.begin() && !c.advance(1));
    c.fail();
    assert(!c.advance(2) && !c.begin());
    Cohort after_go{};
    assert(after_go.begin() && after_go.advance(1));
    after_go.fail();
    assert(!after_go.advance(1));
    Cohort end{};
    end.epoch = UINT32_MAX;
    assert(!end.begin());
    Cohort barrier{};
    std::array<uint32_t, 3> ready{}, sent{};
    for (uint32_t epoch = 1; epoch <= 32; ++epoch) {
        assert(barrier.begin() && !barrier.advance(epoch + 1));
        for (auto *acks : {&ready, &sent}) {
            // The zero-share participant must also acknowledge the new command.
            (*acks)[0] = (*acks)[1] = epoch;
            assert(!barrier.advance(*std::min_element(acks->begin(), acks->end())));
            (*acks)[2] = epoch;
            assert(barrier.advance(*std::min_element(acks->begin(), acks->end())));
        }
        assert(barrier.phase == Phase::Open && barrier.epoch == epoch);
    }
}

void publication() {
    std::array<unsigned, 3> values{};
    std::atomic<unsigned> lanes{0};
    std::atomic<bool> last{false};
    std::array<std::thread, 3> workers;
    for (unsigned i = 0; i < workers.size(); ++i) {
        workers[i] = std::thread([&, i]() {
            values[i] = i + 1;
            if (lanes.fetch_add(1, std::memory_order_acq_rel) == workers.size() - 1) {
                last.store(true, std::memory_order_release);
            }
        });
    }
    while (!last.load(std::memory_order_acquire)) {}
    assert(values[0] == 1 && values[1] == 2 && values[2] == 3);
    for (auto &worker : workers) worker.join();
}

void audit_omissions() {
    // Mutate only the lowered edge set. There are no buffer conflicts that
    // could independently force the intended order in these unit assertions.
    for (int missing = -1; missing != 5; ++missing) {
        Scratch arena;
        Compiler c(arena);
        assert(c.configure({20, 40, 4}, 128, Level::Release));
        assert(c.shell(1, false) && c.shell(1, false) && c.shell(2, true));
        const uint32_t first = c.shells.back().first;
        const uint32_t join = c.shells.back().terminal();
        c.obligations.push_back({0, first, "explicit"});
        c.obligations.push_back({1, first + 1, "PARAM"});
        c.obligations.push_back({first, first + 1, "CSR"});
        if (missing != 0) assert(c.depend(0, first, true));
        if (missing != 1) assert(c.depend(missing == 2 ? 0 : 1, first + 1, true));
        if (missing != 3) assert(c.depend(first, first + 1, true));
        if (missing == 4) c.inputs[join].pop_back();
        Bytes image;
        View view{};
        assert(c.liveness() && c.lower() && c.serialize(image));
        assert(view.attach(reinterpret_cast<const Program *>(image.data()), image.size()));
        assert(c.validate(view, false));  // CSR alone agrees with erroneous lowering.
        assert(c.validate(view, true) == (missing < 0));
        if (missing >= 0) {
            const char *why[] = {"explicit", "PARAM", "PARAM", "CSR", "incomplete invocation join"};
            assert(c.error && std::strcmp(c.error, why[missing]) == 0);
        }
    }
}

void measured_admission() {
    using simpler::host::measured_partition;
    assert(measured_partition(0, 0, 0, 0, 0, 0));
    assert(!measured_partition(1, 0, 40, 20, 1, 2));
    assert(!measured_partition(1, 20, 0, 20, 1, 2));
    assert(!measured_partition(1, 20, 39, 20, 1, 2));
    assert(!measured_partition(1, 20, 40, 0, 1, 2));
    assert(!measured_partition(4, 3, 6, 3, 1, 2));
    assert(measured_partition(3, 20, 40, 20, 1, 2));
    assert(measured_partition(3, 24, 48, 24, 1, 2));
    // A same-start MIX submission from the unmodified official decode
    // orchestrator cannot be split into waves on a narrower partition.
    for (uint32_t cubes : {20u, 24u}) {
        Scratch arena;
        Compiler c(arena);
        assert(c.configure({cubes, cubes * 2, 6}, 128, Level::Release));
        assert(c.shell(1, true));
        c.operations[0].resource = Resource::Mixed;
        c.operations[0].blocks = 24;
        c.operations[0].sync = true;
        assert(c.liveness());
        const bool fits = c.operations[0].blocks <= cubes;
        assert(c.lower() == fits);
        if (!fits) assert(c.error && std::strcmp(c.error, "infeasible synchronous launch") == 0);
    }
}

enum class Proof { Kill, State, Tail, Concurrent, Masked, Sparse, External, Opaque, Mixed, Bridge, Alias, Hole };

void modulo_test() {
    for (auto kind : {Proof::Kill, Proof::State, Proof::Tail, Proof::Concurrent, Proof::Masked,
                      Proof::Sparse, Proof::External, Proof::Opaque, Proof::Mixed, Proof::Bridge, Proof::Alias,
                      Proof::Hole}) {
        Scratch arena;
        Compiler local(arena);
        assert(local.configure({20, 40, 4}, 128, Level::Release));
        assert(local.shell(3, true));
        const Parameter args[] = {{{4096, 4352}, 4096, kind != Proof::External},
                                  {{4096, 4352}, 4128, kind != Proof::External}};
        for (uint32_t i = 0; i < 3; ++i) local.operations[i].resource = Resource::Vector;
        auto access = [&](uint32_t n, Region r, bool read, bool write, uint32_t index, uint32_t origin) {
            local.accesses.push_back({r, n, read, write, true, true, false, false, origin, index, write && !read});
        };
        access(0, {4096, kind == Proof::Hole ? 4128u : 4160u}, kind == Proof::State, true, 0, 0);
        if (kind == Proof::Sparse) local.accesses.back().dense = false;
        if (kind == Proof::Masked) local.operations[0].guard = {{64, 68}, 1, 1};
        if (kind == Proof::Alias) access(0, {4100, 4112}, true, false, 1, 0);
        access(1, {4128, kind == Proof::Bridge ? 4224u : 4160u}, true, true, 2, 1);
        if (kind == Proof::Opaque) local.accesses.back().opaque = true;
        if (kind == Proof::Concurrent) access(1, {4130, 4136}, false, true, 3, 1);
        else assert(local.depend(0, 1, true));
        access(2, {4096, 4160}, true, false, 4, 0);
        const bool extra = kind == Proof::Mixed || kind == Proof::Bridge;
        if (extra) access(2, {4160, 4224}, true, true, 5, 0);
        assert(local.depend(1, 2, true));
        assert(local.liveness() && local.lower(true));
        uint32_t baseline = 0;
        for (bool enable : {false, true}) {
            Compiler out(arena);
            assert(out.configure({20, 40, 4}, 128, Level::Release));
            TemplateLink link(out, 4, enable);
            uint32_t id;
            assert(link.define(1, local, args, 2, id));
            for (unsigned i = 0; i < 3; ++i) assert(link.instantiate(id, true, args, 2));
            if (kind == Proof::Tail) {
                Compiler tail(arena);
                assert(tail.configure({20, 40, 4}, 128, Level::Release) && tail.shell(1, false));
                tail.operations[0].resource = Resource::Vector;
                tail.accesses.push_back({{4096, 4100}, 0, true, false, false, true, false, false, 0});
                assert(tail.liveness() && tail.lower(true) && link.define(0, tail, args, 2, id));
                assert(link.instantiate(id, false, args, 2));
            }
            assert(link.finish());
            Bytes bytes;
            assert(out.serialize(bytes));
            View v{};
            assert(v.attach(reinterpret_cast<const Program *>(bytes.data()), bytes.size()));
            const auto &p = *v.header;
            if (!enable) baseline = p.cross_edges;
            assert(baseline >= 2);
            if (enable && (kind == Proof::Kill || kind == Proof::Mixed)) {
                assert(p.renamed == 1 && p.renamed_bytes == 64 && p.patches.length == 3);
                assert(v.instances[1].patch_count == 3 && v.instances[2].patch_count == 0);
                struct MockTensor { struct Buffer { uint64_t addr{4096}, size{256}; } buffer; };
                MockTensor mock[6];
                std::vector<uint8_t> memory(p.workspace);
                Workspace workspace{};
                assert(workspace.layout(p, reinterpret_cast<char *>(memory.data()), memory.size()));
                assert(!v.relocate(1, mock, 4, workspace.backing));
                assert(v.relocate(1, mock, 6, workspace.backing));
                assert(mock[0].buffer.addr != 4096 && mock[0].buffer.addr == mock[2].buffer.addr &&
                       mock[4].buffer.addr == mock[0].buffer.addr && mock[5].buffer.addr == 4096);
                if (kind == Proof::Kill) {
                    assert(p.cross_edges < baseline);
                    std::printf("modulo_D2 baseline=%u renamed=%u bytes=%llu backing=%u patches=%u\n",
                                baseline, p.cross_edges, static_cast<unsigned long long>(p.renamed_bytes),
                                p.backing, p.patches.length);
                    Compiler proof(arena);
                    assert(proof.configure({20, 40, 4}, 128, Level::Release));
                    for (unsigned sid = 0; sid < 3; ++sid) {
                        assert(proof.shell(3, true));
                        const uint32_t first = proof.shells.back().first;
                        for (unsigned n = 0; n < 3; ++n) proof.operations[first + n] = local.operations[n];
                        for (auto a : local.accesses) {
                            a.node += first;
                            proof.accesses.push_back(a);
                        }
                        proof.obligations.push_back({first, first + 1, "kill must precede accumulation"});
                        proof.obligations.push_back({first + 1, first + 2, "read must follow accumulation"});
                    }
                    assert(replay_relocation(proof, v));
                    assert(recover_templates(proof, v));
                    Bytes expanded;
                    View recovered{};
                    assert(proof.serialize(expanded));
                    assert(recovered.attach(reinterpret_cast<const Program *>(expanded.data()), expanded.size()));
                    assert(proof.validate(recovered, true));
                    for (auto dest : out.destinations) assert(dest.shell == 2);
                    assert(p.cross_edges > 0);  // the first colour is reused
                } else assert(p.internal_live_in == 1 && p.repeated_internal == 2);
            } else {
                assert(!p.renamed && !p.patches.length && !p.backing && p.cross_edges == baseline);
            }
        }
    }
    std::puts("PASS modulo: manual kill + accumulation, suballocation, D2 reuse, guarded/state/tail/alias vetoes");
}

void adaptive() {
    Adaptive inactive{};
    inactive.start(2, false);
    assert(!inactive.enabled);
    Adaptive a{};
    a.start(2, true);
    a.start(2, true);
    assert(a.enabled == 1 && a.changes == 1);
    a.observe(100, 1, 2, true, false);
    assert(a.enabled == 1);
    a.observe(100, 1, 2, true, false);
    assert(a.enabled == 2);
    a.observe(100, 1, 2, false, true);
    assert(a.enabled == 2);
    a.observe(100, 1, 2, false, true);
    assert(a.enabled == 1);
    for (uint32_t i = 0; i < 8; ++i) a.observe(1, 100, 2, true, false);
    assert(!a.enabled);
    Adaptive alternating{};
    for (uint32_t i = 0; i < 100; ++i) alternating.observe(i % 2 ? 1 : 100, i % 2 ? 100 : 1, 2, true, false);
    assert(alternating.enabled == 0 && alternating.changes == 0);
    Adaptive limited{};
    limited.start(0, true);
    limited.observe(100, 0, 0, true, false);
    limited.observe(100, 0, 0, true, false);
    assert(!limited.enabled);
    assert(Adaptive::average(UINT64_MAX, UINT64_MAX) == UINT64_MAX);
    assert(Adaptive::average(UINT64_MAX, 0) == UINT64_MAX / 2);
    Adaptive edge{};
    for (int i = 0; i < 4; ++i) edge.observe(100, 75, 2, true, false);
    assert(edge.sampled && !edge.enabled && !edge.changes);
    edge.observe(100, 1, 2, true, false);
    edge.observe(100, 1, 2, false, false);
    assert(!edge.enabled && !edge.trend);
    edge.start(2, true);
    assert(!edge.enabled);  // A first batch permanently ends the starvation exemption.
}

}  // namespace

int main() {
    modulo_test();
    geometry();
    allocation_ledger();
    anchor();
    topology();
    frontier();
    local_hazards();
    conditional_definitions();
    predicate_live_ins();
    host_recycling();
    compression();
    gates();
    publication();
    audit_omissions();
    measured_admission();
    adaptive();
    std::puts("PASS geometry anchored_affinity topology frontier local_hazards predicates live_ins leases relocation gates publication adaptive strong_order measured_admission");
}
