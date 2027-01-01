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

#include <gtest/gtest.h>
#include <atomic>
#include <thread>
#include <vector>

#include "lane_reservation.h"
#include "scheduler_context.h"
#include "host_build_graph/prg/image.h"
#include "host_build_graph/host/orchestration/graph_config.h"

namespace {

using namespace simpler::hbg::prg;

TEST(CompletionRing, RetainedSpscWrapAndReattach) {
    ASSERT_EQ(completion_ring_slots(1), 256u);
    ASSERT_EQ(completion_ring_slots(256), 256u);
    ASSERT_EQ(completion_ring_slots(257), 512u);
    ASSERT_EQ(completion_ring_slots(UINT32_MAX), uint64_t{1} << 32);
    ChipTaskSlotState *slots[4]{};
    CompletedTaskQueue queue;
    for (int run = 0; run < 2; ++run) {
        queue.attach(slots, 4);
        ASSERT_EQ(queue.pop(), nullptr);
        for (uintptr_t n = 1; n < 13; ++n) {
            auto *item = reinterpret_cast<ChipTaskSlotState *>(n * alignof(ChipTaskSlotState));
            queue.push(item);
            EXPECT_EQ(slots[(n - 1) % 4], item);
            EXPECT_EQ(queue.pop(), item);
        }
        EXPECT_EQ(queue.size(), 0u);
    }
    queue.destroy();  // a borrowed ring never releases caller memory
    EXPECT_EQ(queue.buf, nullptr);
}

TEST(PartitionedRoutes, EveryBlockExactlyOnceEvenAtRoundingAndWaveBoundaries) {
    for (uint32_t n : {1, 2, 7, 16, 20, 24, 31, 36}) {
        for (uint32_t k = 1; k <= std::min(n, 6u); ++k) {
            for (uint32_t lanes : {1, 2, 3}) {
                const Partition p{n, k, lanes};
                const auto capacity = n * lanes;
                for (uint32_t phase = 0; phase < capacity; ++phase) {
                    for (uint32_t blocks = 0; blocks <= 2 * capacity; ++blocks) {
                        uint32_t cursor = 0;
                        for (uint32_t s = 0; s < k; ++s) {
                            const auto left = p.fair_start(blocks, s, phase);
                            const auto right = p.fair_start(blocks, s + 1, phase);
                            ASSERT_EQ(cursor, left);
                            ASSERT_LE(left, right);
                            if (blocks <= capacity) ASSERT_LE(right - left, p.capacity(s));
                            cursor = right;
                        }
                        ASSERT_EQ(cursor, blocks);
                    }
                }
            }
        }
    }
}

TEST(LaneQuotas, UnrelatedVectorDoesNotBlockCohortOrLoseItsSlot) {
    CoreTracker tracker{};
    tracker.init(2);
    tracker.change_core_state(2);  // V1 is running. Leave it in flight.
    LaneReservation reservation;
    const auto pair = LaneMask(true, true, false);
    ASSERT_TRUE(reservation.select(tracker, pair, 2));
    EXPECT_TRUE(reservation.ready(tracker));
    EXPECT_EQ(reservation.held.count(), 4);
    EXPECT_EQ(reservation.available(tracker, ResourceShape::AIV, false).count(), 1);
    EXPECT_EQ(reservation.available(tracker, ResourceShape::AIV, true).count(), 1);
    EXPECT_FALSE(reservation.available_mix(tracker, LaneMask::all()).has_value());
    EXPECT_FALSE(reservation.available(tracker, ResourceShape::AIC, false).has_value());
    ASSERT_TRUE(reservation.select(tracker, LaneMask::all(), 2));
    EXPECT_FALSE(reservation.ready(tracker));
    EXPECT_FALSE(reservation.available(tracker, ResourceShape::AIV, true).has_value());
    tracker.change_core_state(2);
    EXPECT_TRUE(reservation.ready(tracker));
    ASSERT_TRUE(reservation.select(tracker, LaneMask::all(), 0));
    EXPECT_EQ(reservation.held.count(), 0);
    EXPECT_TRUE(reservation.ready(tracker));
    EXPECT_FALSE(reservation.select(tracker, LaneMask::all(), 3));
}

TEST(LaneQuotas, PreferFreeClusterAndSeparateCubeAndVector) {
    CoreTracker tracker{};
    tracker.init(2);
    tracker.change_core_state(0);
    LaneReservation reservation;
    ASSERT_TRUE(reservation.select(tracker, LaneMask::all(), 1));
    EXPECT_TRUE(reservation.ready(tracker));
    EXPECT_EQ(reservation.targets.pop_first(), 3);
    EXPECT_EQ(reservation.available(tracker, ResourceShape::AIC, false).count(), 0);
    EXPECT_EQ(reservation.available(tracker, ResourceShape::AIV, false).count(), 2);
    tracker.set_pending_occupied(0);
    EXPECT_EQ(reservation.available(tracker, ResourceShape::AIV, false).count(), 2);
    EXPECT_EQ(reservation.available(tracker, ResourceShape::AIC, true).count(), 0);
    EXPECT_EQ(reservation.available_mix(tracker, LaneMask::both_aiv()).count(), 1);
}

TEST(ReleaseProtocol, ConcurrentShapePublicationAndLocalBypass) {
    constexpr unsigned producers = 6;
    constexpr unsigned entries = 4096;
    std::vector<Message> cells(producers * entries);
    Channel inbox[3];
    L0ReadyBuf local[3], remote[3];
    std::vector<std::thread> writers;
    for (unsigned p = 0; p < producers; ++p) {
        writers.emplace_back([&, p] {
            for (unsigned i = 0; i < entries; ++i) {
                uint32_t id = p * entries + i;
                cells[id] = {{p, i}, EMPTY, 0, uint64_t{1} << (i % 64)};
                if (!p) local[i % 3].push(cells.data(), id);
                else inbox[i % 3].push(cells.data(), id);
            }
        });
    }
    writers.front().join();
    std::vector<uint32_t> seen(cells.size());
    unsigned previous[producers][3]{};
    size_t count = 0;
    while (count < cells.size()) {
        for (unsigned k : {2, 1, 0}) {
            remote[k].take(inbox[k], cells.data());
            auto &ready = local[k].empty() ? remote[k] : local[k];
            if (ready.empty()) continue;
            const uint32_t id = ready.pop(cells.data());
            ASSERT_LT(id, cells.size());
            ASSERT_EQ(++seen[id], 1u);
            const auto &x = cells[id];
            ASSERT_EQ(x.ticket.shell, id / entries);
            ASSERT_EQ(x.ticket.index, id % entries);
            ASSERT_EQ(x.ticket.index % 3, k);
            ASSERT_EQ(x.mask, uint64_t{1} << (x.ticket.index % 64));
            ASSERT_GE(x.ticket.index, previous[x.ticket.shell][k]);
            previous[x.ticket.shell][k] = x.ticket.index + 1;
            ++count;
        }
    }
    for (unsigned i = 1; i < producers; ++i) writers[i].join();
    for (unsigned k = 0; k < 3; ++k) {
        EXPECT_EQ(inbox[k].detach(), EMPTY);
        EXPECT_TRUE(local[k].empty());
        EXPECT_TRUE(remote[k].empty());
    }
}

TEST(ReleaseProtocol, MultipleRetirementsOnePublishPerTarget) {
    constexpr unsigned senders = 4, bundles = 48, width = 17;
    std::vector<Message> words(senders * bundles * width);
    Channel rx;
    std::vector<std::thread> producers;
    for (unsigned t = 0; t < senders; ++t) producers.emplace_back([&,t] {
        L0ReadyBuf queue;
        for (unsigned b = 0; b < bundles; ++b) {
            for (unsigned i = 0; i < width; ++i) {
                const auto slot = (t * bundles + b) * width + i;
                words[slot].ticket = {t, b * width + i};
                queue.prepend(words.data(), slot);
            }
            queue.publish(rx, words.data());
            EXPECT_TRUE(queue.empty());
        }
    });
    uint32_t per_sender[senders]{};
    L0ReadyBuf consumer;
    for (size_t n = 0; n < words.size();) {
        consumer.take(rx, words.data());
        while (!consumer.empty()) {
            auto ticket = words[consumer.pop(words.data())].ticket;
            EXPECT_EQ(ticket.index, per_sender[ticket.shell]++);
            ++n;
        }
    }
    for (auto &p : producers) p.join();
    for (auto count : per_sender) ASSERT_EQ(count, bundles * width);
    ASSERT_EQ(rx.detach(), EMPTY);
}

TEST(ReleaseProtocol, LastArrivalAcquiresAllWritersAndVisibility) {
    for (unsigned trial = 0; trial < 64; ++trial) {
        uint32_t debt = 5;
        uint32_t values[5]{};
        std::atomic<unsigned> winners{};
        std::vector<std::thread> writers;
        for (unsigned i = 0; i < 5; ++i) writers.emplace_back([&,i] {
            values[i] = i + 1;
            if (arrive(debt) == 1) {
                for (unsigned j = 0; j < 5; ++j) EXPECT_EQ(values[j], j + 1);
                ++winners;
            }
        });
        for (auto &t : writers) t.join();
        ASSERT_EQ(winners.load(), 1u);
        ASSERT_EQ(debt, 0u);
    }
}

TEST(LaneQuotas, FinalPublisherAcquiresEveryStagedOwnerAndEpoch) {
    constexpr unsigned n = 5, rounds = 257;
    std::atomic<unsigned> request{}, go{}, arrivals{}, sent{};
    std::array<unsigned, n> staged{};
    std::atomic<unsigned> total{};
    std::vector<std::thread> peers;
    for (unsigned owner = 0; owner < n; ++owner) peers.emplace_back([&, owner] {
        for (unsigned epoch = 1; epoch <= rounds; ++epoch) {
            while (request.load(std::memory_order_acquire) != epoch) std::this_thread::yield();
            staged[owner] = epoch;
            if (last_reservation(arrivals, n)) {
                ++total;
                go.store(epoch, std::memory_order_release);
            }
            while (go.load(std::memory_order_acquire) != epoch) std::this_thread::yield();
            for (auto x : staged) EXPECT_EQ(x, epoch);
            sent.fetch_add(1, std::memory_order_acq_rel);
        }
    });
    for (unsigned epoch = 1; epoch <= rounds; ++epoch) {
        sent.store(0, std::memory_order_relaxed);
        arrivals.store(0, std::memory_order_relaxed);
        request.store(epoch, std::memory_order_release);
        while (sent.load(std::memory_order_acquire) != n) std::this_thread::yield();
    }
    for (auto &p : peers) p.join();
    ASSERT_EQ(total.load(), rounds);
}

TEST(LaneQuotas, UnpublishedSlotsAreExcludedFromHardwarePolling) {
    CoreTracker tracker{};
    tracker.init(3);
    tracker.change_core_state(2);
    auto unrelated = tracker.get_all_running_cores();
    LaneReservation r;
    ASSERT_TRUE(r.select(tracker, LaneMask(true, true, false), 2));
    ASSERT_TRUE(r.ready(tracker));
    auto bits = r.held;
    while (bits.has_value()) tracker.change_core_state(bits.pop_first());
    EXPECT_EQ((tracker.get_all_running_cores() & ~r.held).count(), unrelated.count());
    EXPECT_TRUE((tracker.get_all_running_cores() & ~r.held & unrelated).has_value());
    EXPECT_EQ(tracker.get_all_running_cores().count(), r.held.count() + 1);
}

struct Colliding : simpler::hbg::ConfigBase {
    int value;
    explicit Colliding(int v) : value(v) {}
    uint64_t hash() const { return 0; }
    bool operator==(const Colliding &other) const { return value == other.value; }
};

TEST(VersionedDefinition, IdentityRequiresTypeValueCodeAndLifetime) {
    using namespace simpler::hbg;
    set_versioned_graph_handles(true);
    const auto a = retain_config(2, Colliding(11));
    const auto b = retain_config(2, Colliding(12));
    EXPECT_NE(a, b);
    EXPECT_NE(a, retain_config(2, DefaultConfig{}));
    EXPECT_NE(a, retain_config(3, Colliding(11)));
    clear_config_registry();
    EXPECT_EQ(a, retain_config(2, Colliding(11)));
    clear_config_registry();
    EXPECT_NE(b, retain_config(2, Colliding(12)));
    clear_config_registry();
    set_versioned_graph_handles(false);
    EXPECT_EQ(1u, retain_config(2, Colliding(11)));
    clear_config_registry();
}
}  // namespace
