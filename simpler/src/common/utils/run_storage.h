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
#include <limits>
#include <memory>
#include <mutex>
#include <new>
#include <utility>
#include <vector>

namespace simpler::host {

// One size-class cache per runtime module and alignment. Storage can cross
// prepare/launch/completion threads. Only the last owner's deallocation
// publishes a block for reuse. Locks protect host object lifetimes, never
// the device dispatch path or a call into the driver.
template <size_t Alignment>
class RunStorage final {
    struct Free {
        Free *next;
    };

    static constexpr size_t BITS = std::numeric_limits<size_t>::digits;
    static constexpr auto ALIGN = static_cast<std::align_val_t>(std::max(Alignment, alignof(Free)));
    std::array<Free *, BITS> lists_{};
    std::mutex mutex_;
    size_t misses_{};

    static size_t index(size_t bytes) {
        size_t size = std::max(bytes, sizeof(Free)) - 1;
        size_t result = 0;
        while (size) {
            ++result;
            size >>= 1;
        }
        if (result >= BITS) throw std::bad_alloc();
        return result;
    }

public:
    static RunStorage &instance() {
        static RunStorage storage;
        return storage;
    }

    ~RunStorage() {
        for (auto *block : lists_) {
            while (block) {
                auto *next = block->next;
                ::operator delete(block, ALIGN);
                block = next;
            }
        }
    }

    void *acquire(size_t bytes) {
        const auto bin = index(bytes);
        {
            std::lock_guard<std::mutex> lock(mutex_);
            if (Free *block = lists_[bin]) {
                lists_[bin] = block->next;
                return block;
            }
            ++misses_;
        }
        return ::operator new(size_t{1} << bin, ALIGN);
    }

    void recycle(void *block, size_t bytes) noexcept {
        if (!block) return;
        const auto bin = index(bytes);
        std::lock_guard<std::mutex> lock(mutex_);
        lists_[bin] = ::new (block) Free{lists_[bin]};
    }

    size_t misses() {
        std::lock_guard<std::mutex> lock(mutex_);
        return misses_;
    }
};

template <typename T>
struct RunAllocator {
    using value_type = T;
    using is_always_equal = std::true_type;

    RunAllocator() noexcept = default;
    template <typename U>
    RunAllocator(const RunAllocator<U> &) noexcept {}

    T *allocate(size_t count) {
        if (count > std::numeric_limits<size_t>::max() / sizeof(T)) throw std::bad_array_new_length();
        return static_cast<T *>(RunStorage<alignof(T)>::instance().acquire(count * sizeof(T)));
    }
    void deallocate(T *block, size_t count) noexcept {
        RunStorage<alignof(T)>::instance().recycle(block, count * sizeof(T));
    }
    template <typename U>
    bool operator==(const RunAllocator<U> &) const noexcept { return true; }
    template <typename U>
    bool operator!=(const RunAllocator<U> &) const noexcept { return false; }
};

template <typename T>
using RunVector = std::vector<T, RunAllocator<T>>;

template <typename T, class... Args>
std::shared_ptr<T> run_shared(Args &&...args) {
    return std::allocate_shared<T>(RunAllocator<T>{}, std::forward<Args>(args)...);
}

template <typename T>
struct ReleaseRunObject {
    void operator()(T *object) const noexcept {
        if (!object) return;
        object->~T();
        RunAllocator<T>{}.deallocate(object, 1);
    }
};

template <typename T, class... Args>
std::unique_ptr<T, ReleaseRunObject<T>> run_unique(Args &&...args) {
    T *storage = RunAllocator<T>{}.allocate(1);
    try {
        return std::unique_ptr<T, ReleaseRunObject<T>>{::new (storage) T(std::forward<Args>(args)...)};
    } catch (...) {
        RunAllocator<T>{}.deallocate(storage, 1);
        throw;
    }
}

// For the two existing type-erased execution handoffs whose unique_ptr
// deleter is part of the runner's virtual interface.
template <typename T>
struct RunObject {
    static void *operator new(size_t bytes) {
        if (bytes != sizeof(T)) throw std::bad_alloc();
        return RunAllocator<T>{}.allocate(1);
    }
    static void operator delete(void *object) noexcept {
        RunAllocator<T>{}.deallocate(static_cast<T *>(object), 1);
    }
};

}  // namespace simpler::host
