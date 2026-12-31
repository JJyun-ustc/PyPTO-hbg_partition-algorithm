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
#include <cstdint>

#include "host_build_graph/tensor.h"

namespace simpler::hbg::v3layout {

// The harvested Qwen3-14B kernels use fixed pitches and fixed TLOAD widths.
// A shorter extent cannot be made safe by changing a graph edge or tile hint.
// Sequence lengths vary per run, but the physical table and cache are fixed.
struct DecodeArgument {
    DataType type;
    uint32_t rows;
    uint32_t columns;  // zero for a vector

    bool matches(const Tensor &t) const {
        if (!t.buffer.addr || !t.is_contiguous || !t.buffer.size ||
            t.buffer.size>UINT64_MAX-t.buffer.addr || t.dtype != type || t.ndims != (columns ? 2 : 1) ||
            t.shapes[0] != rows || t.strides[0] != (columns ? columns : 1) ||
            (columns && (t.shapes[1] != columns || t.strides[1] != 1))) return false;
        const uint64_t elements = t.buffer.size / get_element_size(type);
        const uint64_t count = static_cast<uint64_t>(rows) * (columns ? columns : 1);
        return t.start_offset <= elements && count <= elements - t.start_offset;
    }
};

inline constexpr std::array<DecodeArgument, 20> qwen_decode_layout() {
    constexpr auto bf = DataType::BFLOAT16;
    constexpr auto fp = DataType::FLOAT32;
    constexpr auto i32 = DataType::INT32;
    constexpr uint32_t layers = 40, batch = 16, dim = 128, hidden = 40 * dim, kv = 8 * dim, ff = 17408;
    constexpr uint32_t max_seq = 5500;
    constexpr uint32_t pages = batch * ((max_seq + 127) / 128);
    constexpr uint32_t rows = layers * pages * 8 * 128;
    return {{
        {bf, batch, hidden}, {fp, layers, hidden},
        {bf, layers * hidden, hidden}, {bf, layers * hidden, kv}, {bf, layers * hidden, kv},
        {fp, layers, dim}, {fp, layers, dim},
        {i32, batch, 0}, {i32, pages, 0}, {i32, batch, 0},
        {fp, max_seq, dim}, {fp, max_seq, dim},
        {bf, rows, dim}, {bf, rows, dim},
        {bf, layers * hidden, hidden}, {bf, layers * hidden, ff}, {bf, layers * hidden, ff},
        {bf, layers * ff, hidden}, {fp, layers, hidden}, {bf, batch, hidden}
    }};
}

}  // namespace simpler::hbg::v3layout
