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

#include <algorithm>
#include <array>
#include <cstddef>
#include <stdexcept>
#include <utility>

namespace simpler::hbg {

// Small host metadata whose maximum cardinality is a checked ABI limit.
template <typename T, size_t N>
class BoundedList {
public:
    size_t size() const { return size_; }
    bool empty() const { return size_ == 0; }
    T *begin() { return data(); }
    T *end() { return data() + size_; }
    const T *begin() const { return data(); }
    const T *end() const { return data() + size_; }
    T *data() { return entries_.data(); }
    const T *data() const { return entries_.data(); }
    T &operator[](size_t index) { return entries_[index]; }
    const T &operator[](size_t index) const { return entries_[index]; }
    void resize(size_t size) {
        if (size > N) throw std::length_error("host metadata capacity exceeded");
        while (size_ > size) entries_[--size_] = T{};
        size_ = size;
    }
    void clear() { resize(0); }
    void push_back(T item) {
        resize(size_ + 1);
        entries_[size_ - 1] = std::move(item);
    }

private:
    std::array<T, N> entries_{};
    size_t size_{};
};

template <typename Key, typename T, size_t N>
class BoundedTable : public BoundedList<std::pair<Key, T>, N> {
public:
    auto find(Key key) {
        return std::find_if(this->begin(), this->end(), [key](const auto &item) { return item.first == key; });
    }
    auto find(Key key) const {
        return std::find_if(this->begin(), this->end(), [key](const auto &item) { return item.first == key; });
    }
    void emplace(Key key, T item) {
        if (find(key) != this->end()) throw std::logic_error("duplicate graph definition");
        this->push_back({key, std::move(item)});
    }
    void erase(Key key) {
        auto it = find(key);
        if (it == this->end()) return;
        if (it + 1 != this->end()) *it = std::move(this->end()[-1]);
        this->resize(this->size() - 1);
    }
};

}  // namespace simpler::hbg
