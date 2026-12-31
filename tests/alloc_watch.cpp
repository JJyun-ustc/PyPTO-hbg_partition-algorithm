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

// Diagnostic process only. Interpose glibc entry points without changing the
// allocator. Collect call sites across all threads in the measured L2 call.
#include <atomic>
#include <cerrno>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <dlfcn.h>
#include <execinfo.h>
#include <runtime/mem.h>
#include <unistd.h>

extern "C" {
void *__libc_malloc(size_t);
void *__libc_calloc(size_t, size_t);
void *__libc_realloc(void *, size_t);
void *__libc_memalign(size_t, size_t);
}

namespace {
constexpr int DEPTH = 36;
constexpr unsigned CAPACITY = 4096;

struct Site {
    uint64_t calls;
    uint64_t bytes;
    int count;
    void *frames[DEPTH];
};

Site records[CAPACITY]{};
uint64_t lost = 0;
std::atomic_flag lock = ATOMIC_FLAG_INIT;
std::atomic<bool> enabled{false};
thread_local bool scanning __attribute__((tls_model("initial-exec"))) = false;

void acquire() {
    while (lock.test_and_set(std::memory_order_acquire)) {}
}

void release() { lock.clear(std::memory_order_release); }

__attribute__((noinline)) void sample(size_t bytes) noexcept {
    if (!enabled.load(std::memory_order_relaxed) || scanning) return;
    scanning = true;
    const int saved = errno;
    void *pcs[DEPTH];
    const int n = backtrace(pcs, DEPTH);
    uintptr_t key = 0;
    for (int i = 0; i < n; ++i) key = key * 16777619u ^ (reinterpret_cast<uintptr_t>(pcs[i]) >> 2);
    acquire();
    if (enabled.load(std::memory_order_acquire)) {
        unsigned j = 0;
        for (; j < CAPACITY; ++j) {
            auto &slot = records[(key + j) % CAPACITY];
            if (!slot.calls) {
                slot.count = n;
                memcpy(slot.frames, pcs, n * sizeof(*pcs));
            } else if (slot.count != n || memcmp(slot.frames, pcs, n * sizeof(*pcs))) {
                continue;
            }
            ++slot.calls;
            slot.bytes += bytes;
            break;
        }
        if (j == CAPACITY) ++lost;
    }
    release();
    errno = saved;
    scanning = false;
}

void *aligned(size_t alignment, size_t bytes) noexcept {
    sample(bytes);
    return __libc_memalign(alignment, bytes);
}
}  // namespace

extern "C" void *malloc(size_t bytes) noexcept {
    sample(bytes);
    return __libc_malloc(bytes);
}

extern "C" void *calloc(size_t count, size_t bytes) noexcept {
    sample(count * bytes);
    return __libc_calloc(count, bytes);
}

extern "C" void *realloc(void *ptr, size_t bytes) noexcept {
    sample(bytes);
    return __libc_realloc(ptr, bytes);
}

extern "C" void *memalign(size_t alignment, size_t bytes) noexcept { return aligned(alignment, bytes); }
extern "C" void *aligned_alloc(size_t alignment, size_t bytes) noexcept { return aligned(alignment, bytes); }
extern "C" void *valloc(size_t bytes) noexcept { return aligned(sysconf(_SC_PAGESIZE), bytes); }

extern "C" int posix_memalign(void **dest, size_t alignment, size_t bytes) noexcept {
    if (!alignment || alignment % sizeof(void *) || (alignment & (alignment - 1))) return EINVAL;
    int saved = errno;
    void *result = aligned(alignment, bytes);
    errno = saved;
    if (!result) return ENOMEM;
    *dest = result;
    return 0;
}

// Mirror the exact CANN API used by MemoryAllocator::Reservation::commit_alloc.
// The diagnostic worker loads libruntime locally. Resolve its real symbol by
// handle (not RTLD_DEFAULT, which would select this interposer again).
namespace {
std::atomic<uint64_t> device_requests{0}, device_bytes{0}, device_releases{0};
void *provider() {
    static void *handle = dlopen("libruntime.so", RTLD_LAZY | RTLD_NOLOAD);
    if (!handle) _exit(111);
    return handle;
}
}  // namespace

extern "C" rtError_t rtMalloc(void **out, uint64_t bytes, rtMemType_t kind, uint16_t module) {
    static auto backend = reinterpret_cast<decltype(&rtMalloc)>(dlsym(provider(), "rtMalloc"));
    if (!backend || backend == &rtMalloc) _exit(112);
    if (enabled.load(std::memory_order_acquire)) {
        ++device_requests;
        device_bytes += bytes;
    }
    return backend(out, bytes, kind, module);
}

extern "C" rtError_t rtFree(void *ptr) {
    static auto backend = reinterpret_cast<decltype(&rtFree)>(dlsym(provider(), "rtFree"));
    if (!backend || backend == &rtFree) _exit(113);
    if (enabled.load(std::memory_order_acquire)) ++device_releases;
    return backend(ptr);
}

extern "C" void watch_begin() {
    void *frames[DEPTH];
    backtrace(frames, DEPTH);
    acquire();
    memset(records, 0, sizeof(records));
    lost = 0;
    device_requests = device_bytes = device_releases = 0;
    enabled.store(true, std::memory_order_release);
    release();
}

extern "C" void watch_end(int index) {
    enabled.store(false, std::memory_order_release);
    acquire();
    release();
    // Serialize after closing the window. A background proof return can
    // concurrently print to stderr, even after the synchronous run returns.
    const auto *path = std::getenv("HBG_ALLOCATION_TRACE");
    auto *out = path ? std::fopen(path, "a") : stderr;
    if (!out) _exit(114);
    uint64_t total = 0;
    for (const auto &slot : records) {
        if (!slot.calls) continue;
        total += slot.calls;
        std::fprintf(out, "\nHEAP %d %lu %lu", index, slot.calls, slot.bytes);
        for (int i = 1; i < slot.count; ++i) {
            Dl_info d{};
            auto pc = reinterpret_cast<uintptr_t>(slot.frames[i]) - 1;
            if (!dladdr(reinterpret_cast<void *>(pc), &d) || !d.dli_fname) {
                std::fprintf(out, " unresolved@%lx", pc);
                continue;
            }
            const auto *slash = std::strrchr(d.dli_fname, '/');
            std::fprintf(out, " %s@%lx", slash ? slash + 1 : d.dli_fname,
                         pc - reinterpret_cast<uintptr_t>(d.dli_fbase));
        }
        std::fprintf(out, "\n");
    }
    std::fprintf(out, "HEAP_TOTAL %d %lu %lu\n", index, total, lost);
    std::fprintf(out, "HEAP_DEVICE %d %lu %lu %lu\n", index, device_requests.load(),
                 device_bytes.load(), device_releases.load());
    if (path && (std::ferror(out) || std::fclose(out))) _exit(115);
}
