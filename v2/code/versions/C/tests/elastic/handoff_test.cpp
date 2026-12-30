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

#include <atomic>
#include <cassert>
#include <iostream>
#include <thread>
#include <vector>

#include "host_build_graph/elastic_state.h"

using namespace simpler::hbg::elastic;

static void stale_snapshot() {
    static_assert(!overtook(1, 1, 1, 1, 2, 1));
    static_assert(!overtook(2, 3, 0, 1, 2, 1));
    static_assert(overtook(2, 0, 0, 1, 2, 1));
    static_assert(!overtook(2, 0, 0, UINT64_MAX, 2, 1));
    for (uint16_t pc : {63, 64}) {
        Mailbox box;
        std::atomic<uint16_t> pos{0};
        unsigned visited = 0;
        box.post(pc);
        const auto old = pos.load(std::memory_order_relaxed);
        auto issue = [&](unsigned n) {
            assert(box.take(pc));
            const auto next = pos.load(std::memory_order_relaxed);
            for (unsigned i = next; i < next + n; ++i) {
                assert((visited & (1U << i)) == 0);
                visited |= 1U << i;
            }
            pos.store(next + n, std::memory_order_relaxed);
            if (next + n != 6) box.post(pc);
            return next;
        };
        assert(issue(2) == 0);
        box.post(pc ^ 1);
        assert(issue(1) == 2 && box.take(pc ^ 1));
        assert(old == 0 && issue(3) == 3 && visited == 63 && !box.take(pc));
    }
}

static void multicast() {
    constexpr int n = 4096;
    constexpr int nodes = 3;
    struct Epoch {
        std::atomic<uint32_t> gate[nodes]{{5}, {1}, {1}};
        unsigned producer[5]{};
        bool payload[nodes]{};
        std::atomic<unsigned> issued{0}, pulses{0};
    };
    std::vector<Epoch> epochs(n);
    std::vector<std::thread> workers;
    for (int id = 0; id < 5 + nodes; ++id) {
        workers.emplace_back([&, id] {
            for (int k = 0; k < n; ++k) {
                auto &epoch = epochs[(k + id * 73) % n];
                auto receive = [&](uint16_t t, Arrival event) {
                    assert(event != Arrival::Invalid);
                    if (event != Arrival::Ready) return;
                    for (unsigned j = 0; j < 5; ++j) assert(epoch.producer[j] == j + 1);
                    assert(epoch.payload[t]);
                    assert(!(epoch.issued.fetch_or(1U << t) & (1U << t)));
                };
                if (id < 5) {
                    epoch.producer[id] = id + 1;
                    epoch.pulses += notify_join(epoch.gate, 0, 3, receive);
                    assert(!notify_join(epoch.gate, 1, 0, receive));
                } else {
                    epoch.payload[id - 5] = true;
                    receive(id - 5, bind_slot(epoch.gate[id - 5]));
                }
            }
        });
    }
    for (auto &thread : workers) thread.join();
    for (const auto &epoch : epochs) assert(epoch.issued == 7 && epoch.pulses == 7);
}

// U,V -> A,B share a join. B is already bound. An isolated sink C has
// no dependency on either producer. U pauses *after* contributing, and
// must not be needed again until the cold summary collects send counts.
static void distributed_exit() {
    constexpr int epochs = 1024;
    struct Trial {
        std::atomic<uint32_t> gates[2]{{2}, {kMaterialized | 1U}};
        LocalState owner[4];
        ExitJoin exits{};
        std::atomic<int> step{0};
        std::atomic<bool> b_ready{false};
        Trial() { exits.remaining.store(3); }
        void wait(int value) const {
            // Do not accidentally establish a happens-before from this test
            // harness. The gate and exit protocol must supply those edges.
            while (step.load(std::memory_order_relaxed) != value) std::this_thread::yield();
        }
    };
    std::vector<Trial> trials(epochs);
    std::thread u([&] {
        for (auto &t : trials) {
            t.exits.record(&t.owner[0]);
            assert(notify_join(t.gates, 0, 2, [](uint16_t, Arrival a) { assert(a == Arrival::Wait); }) == 1);
            t.step.store(1, std::memory_order_relaxed);
            t.wait(4);
            t.owner[0].sent = 2;
        }
    });
    std::thread v([&] {
        for (auto &t : trials) {
            t.wait(1);
            t.exits.record(&t.owner[1]);
            assert(notify_join(t.gates, 0, 2, [&](uint16_t id, Arrival a) {
                assert(a == (id == 0 ? Arrival::Wait : Arrival::Ready));
                if (id) t.b_ready.store(true, std::memory_order_release);
            }) == 2);
            t.owner[1].sent = 2;
        }
    });
    std::thread b([&] {
        for (auto &t : trials) {
            while (!t.b_ready.load(std::memory_order_acquire)) std::this_thread::yield();
            t.exits.record(&t.owner[2]);
            assert(t.exits.arrive() == ExitResult::Wait);
            t.step.store(2, std::memory_order_relaxed);
        }
    });
    std::thread c([&] {
        for (auto &t : trials) {
            t.wait(2);
            t.exits.record(nullptr);
            assert(t.exits.arrive() == ExitResult::Wait);
            t.step.store(3, std::memory_order_relaxed);
        }
    });
    for (auto &t : trials) {
        t.wait(3);
        assert(bind_slot(t.gates[0]) == Arrival::Ready);
        t.exits.record(&t.owner[3]);
        assert(t.exits.arrive() == ExitResult::Last);
        assert(t.exits.total(t.owner, 4) == 5 && !t.exits.remaining.load());
        t.step.store(4, std::memory_order_relaxed);
    }
    u.join(); v.join(); b.join(); c.join();
    for (const auto &t : trials) assert(t.owner[0].sent + t.owner[1].sent == 4);
    ExitJoin empty;
    assert(empty.arrive() == ExitResult::Invalid);
}

int main() {
    distributed_exit();
    stale_snapshot();
    multicast();
    for (int threshold : {1, 5, 17, 85, 511}) {
        for (int instant = 0; instant <= threshold; ++instant) {
            std::atomic<uint32_t> gate{static_cast<uint32_t>(threshold)};
            int ready = 0;
            for (int i = 0; i <= threshold; ++i) {
                const auto event = i == instant ? bind_slot(gate) : contribute(gate);
                assert(event != Arrival::Invalid);
                ready += event == Arrival::Ready;
                assert(ready == (i == threshold));
            }
            assert(contribute(gate) == Arrival::Invalid);
            assert(bind_slot(gate) == Arrival::Invalid);
        }
    }
    constexpr int epochs = 4096;
    struct Epoch {
        std::atomic<uint32_t> gate{5};
        uint32_t values[6]{};
        std::atomic<uint32_t> launches{0};
    };
    std::vector<Epoch> all(epochs);
    std::vector<std::thread> workers;
    for (int s = 0; s < 6; ++s) {
        workers.emplace_back([&, s] {
            for (int t = 0; t < epochs; ++t) {
                auto &e = all[(t + s * 61) % epochs];
                e.values[s] = s + 1;
                const auto event = s == 5 ? bind_slot(e.gate) : contribute(e.gate);
                assert(event != Arrival::Invalid);
                if (event != Arrival::Ready) continue;
                for (int k = 0; k < 6; ++k) assert(e.values[k] == static_cast<uint32_t>(k + 1));
                ++e.launches;
            }
        });
    }
    for (auto &w : workers) w.join();
    for (const auto &e : all) assert(e.launches == 1);
    Mailbox box{};
    uint16_t next[kMaxTasks]{};
    for (int t = 0; t < kMaxTasks; ++t) box.post(t);
    workers.clear();
    std::atomic<int> done{0};
    for (int s = 0; s < 5; ++s) {
        workers.emplace_back([&, s] {
            for (int n = s; done.load() < kMaxTasks; n = (n + 17) % kMaxTasks) {
                if (!box.take(n)) continue;
                auto cursor = ++next[n];
                assert(cursor <= 37);
                if (cursor == 37) ++done;
                else box.post(n);
            }
        });
    }
    for (auto &w : workers) w.join();
    for (int i = 0; i < kMaxTasks; ++i) assert(next[i] == 37 && !box.take(i));
    std::cout << "epoch joins " << epochs << " unique slices " << kMaxTasks * 37 << " OK\n";
}
