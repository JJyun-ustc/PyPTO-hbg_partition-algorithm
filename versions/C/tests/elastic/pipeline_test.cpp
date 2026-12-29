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

#include <cassert>
#include <iostream>
#include "host_build_graph/host/elastic_pipeline.h"

using namespace simpler::hbg::elastic;

int main() {
    constexpr std::array<Actor, 3> actors{{{31, 0}, {42, 1}, {55, 0}}};
    constexpr std::array<Arc, 3> cycle{{{0, 1, 1}, {1, 2, 0}, {0, 2, 0}}};
    constexpr auto plan = retime(actors, cycle);
    static_assert(plan.legal == 2 && plan.advanced(1) && plan.bound == 86 && plan.serial_bound == 97);
    static_assert(plan.shells(0) == 0 && plan.shells(1) == 2 && plan.shells(40) == 41);
    static_assert(plan.frame(0, 1).phase == Phase::Prologue && plan.frame(1, 1).phase == Phase::Drain);
    static_assert(plan.frame(1, 40).phase == Phase::Steady && plan.frame(1, 40).next == 1);
    static_assert(plan.frame(41, 40).phase == Phase::Native);
    constexpr auto serial = retime(actors, cycle, 0);
    static_assert(serial.legal == 2 && serial.mask == 0 && serial.bound == 97 && serial.shells(40) == 40);
    static_assert(serial.frame(2, 40).next == 3 && serial.frame(39, 40).next == 39);
    static_assert(!serial.frame(2, 40).has_next && serial.frame(2, 40).phase == Phase::Once);
    static_assert(!retime(actors, cycle, 2).legal);
    constexpr std::array<Arc, 2> inverted{{{0, 1, 0}, {1, 2, 0}}};
    static_assert(retime(actors, inverted).legal == 1 && !retime(actors, inverted).advanced(1));
    constexpr std::array<Arc, 2> circular{{{0, 1, 0}, {1, 0, 0}}};
    static_assert(!retime(actors, circular).legal);
    constexpr auto ready = [](int b) { return b % 5; };
    constexpr auto q = coalesce<50, 5>(ready, true);
    static_assert(q.valid && q.count == 10);
    static_assert(!coalesce<50, 5>(ready, false).valid);
    static_assert(!coalesce<50, 5>([](int b) { return b / 10; }, true).valid);
    static_assert(!coalesce<50, 5>([](int b) { return b == 42 ? 5 : b % 5; }, true).valid);
    for (uint8_t band = 0; band < 5; ++band) {
        const Hint hint{Role::ProjectQ, 1, band, 0};
        assert(valid_projection(hint, q.map[band], 10));
        assert(!valid_projection(hint, q.map[(band + 1) % 5], 10));
        assert(!valid_projection(hint, q.map[band], 9));
        assert(!q.map[band].valid(10, true));
        for (int n = 0; n < 10; ++n) assert(q.map[band].index(n) == 5*n + band);
    }
    static_assert(!valid_projection({Role::Output}, {1, 5}, 10));
    static_assert(!valid_projection({Role::ProjectK}, {0, 5}, 10));
    static_assert(!valid_projection({Role::Up}, {2, 3}, 2));
    static_assert(!BlockMap{1, 0}.valid(3, false));
    static_assert(!BlockMap{3, 3}.valid(3, false));
    static_assert(!BlockMap{0, 3}.valid(12000, false));
    std::cout << "retiming, warmup, drain, cyclic cover, grid rejection OK\n";
}
