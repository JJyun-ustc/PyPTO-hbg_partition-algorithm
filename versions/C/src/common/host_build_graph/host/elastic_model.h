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

#include <string>
#include <vector>

#include "host_build_graph/elastic_program.h"

namespace simpler::hbg::elastic {

struct Access {
    uint32_t alias{0};
    uint64_t begin{0};
    uint64_t end{0};
    bool write{false};
    uint8_t generations{1};
};

struct Node {
    Hint hint{};
    Lane lane{Lane::Control};
    Path path{Path::Dynamic};
    uint16_t blocks{1};
    uint8_t region{0};
    std::vector<uint16_t> pred;
    std::vector<Access> accesses;
    bool sync_start{false};
    BlockMap graph_blocks{};
};

struct Model {
    Phase phase{Phase::Native};
    std::vector<Node> nodes;
};

struct Ticket {
    uint16_t task{0};
    uint16_t block{0};
    uint32_t start{0};
    uint32_t finish{0};
    uint8_t owner{0};
    uint8_t core{0};
    Lane lane{Lane::Control};
};

struct Schedule {
    std::vector<Ticket> audit;
    Header header{};
    std::vector<Place> places;
    std::vector<Piece> pieces;
    std::vector<Instruction> code;
    std::vector<Reservation> reservations;
    std::vector<uint16_t> critical_cycle;
    uint32_t saved_pcs{0};
    std::string diagnostic;
};

}  // namespace simpler::hbg::elastic
