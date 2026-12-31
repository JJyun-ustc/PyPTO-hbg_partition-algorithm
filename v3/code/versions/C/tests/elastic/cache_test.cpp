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

#include "host_build_graph/host/elastic_cache.h"
#include "host_build_graph/elastic_state.h"

using namespace simpler::hbg::elastic;
int main() {
    Model m{Phase::Steady, std::vector<Node>(2)};
    m.nodes[0].lane = Lane::Cube;
    m.nodes[1].lane = Lane::Vector;
    m.nodes[1].pred = {0};
    m.nodes[0].accesses.push_back({1, 0, 64, true});
    std::vector<ir_detail::Row> rows(2);
    rows[1].args = {{2, 42}};
    const auto k = ProgramCache::signature(m, rows, 3);
    assert(!k.empty());
    auto check = [&](auto mutate) {
        auto n = m;
        auto r = rows;
        mutate(n, r);
        assert(ProgramCache::signature(n, r, 3) != k);
    };
    check([](auto &n, auto &) { n.phase = Phase::Once; });
    check([](auto &n, auto &) { n.nodes[0].blocks = 5; });
    check([](auto &n, auto &) { n.nodes[0].graph_blocks.first = 2; });
    check([](auto &n, auto &) { n.nodes[1].hint.cost = 2; });
    check([](auto &n, auto &) { n.nodes[1].pred.clear(); });
    check([](auto &n, auto &) { ++n.nodes[0].accesses[0].alias; });
    check([](auto &n, auto &) { ++n.nodes[0].accesses[0].end; });
    check([](auto &, auto &r) { ++r[1].args[0].value; });
    check([](auto &, auto &r) { ++r[1].args[0].limit; });
    check([](auto &, auto &r) { r[1].signature = {0, 2}; });
    check([](auto &, auto &r) { r[1].predicated = true; });
    assert(ProgramCache::signature(m, rows, 2) != k);
    ProgramCache cache;
    std::vector<std::thread> threads;
    for (int s = 0; s < 6; ++s) threads.emplace_back([&,s] {
        for (int i = 0; i < 1000; ++i) {
            auto id = (i + s) % 19;
            auto key = k;
            key.push_back(id);
            const std::vector<std::byte> bytes(17, static_cast<std::byte>(id));
            std::vector<std::byte> tmp;
            if (cache.lookup(key, tmp)) assert(tmp == bytes);
            else cache.remember(std::move(key), bytes);
        }
    });
    for (auto &t : threads) t.join();
    Header header{};
    Ir ir{};
    header.schedulers = 3;
    State state{};
    state.view.header = &header;
    state.view.ir = &ir;
    state.local_mode = true;
    assert(state.drained());
    state.local[1].outstanding[0][2] = 1;
    assert(!state.drained());
    state.local[1].outstanding[0][2] = 0;
    state.local[1].lane[0].post(2);
    assert(!state.drained());
    assert(state.local[1].lane[0].take(2));
    Instruction ins{0, 0, 5, 0};
    header.code_count = 1;
    state.view.code = &ins;
    assert(!state.drained());
    state.next[0] = 5;
    assert(state.drained());
    std::cout << "cache value keys, 6000 concurrent probes, credit/cursor checks OK\n";
}
