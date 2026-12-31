// SPDX-License-Identifier: Apache-2.0
#pragma once
// Host-only, serial guards. Neither another NPU task nor a timing candidate.
#include <array>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <mutex>
#include "v3_config.h"
#include "../../../examples/a2a3/tensormap_and_ringbuffer/qwen3_14b_decode/kernels/vendor/paged_attention_cce/tiling/qwen_fai_runtime_tiler.hpp"

namespace v3_terminal {
static_assert(V3_DIAG == 8 && (V3_TUNE & 12) != 0);
namespace tail = hbg_tail;
constexpr unsigned kPieces = tail::pieces;
constexpr unsigned kSlots = kPieces == 1 ? 0 : 8 * kPieces;
constexpr unsigned kMetadata = 27840, kWorkspace = 66132544;
constexpr uint32_t kSentinel = 0x7fc5a57b;
// IS_FD places its partials BEFORE the ordinary workspace, not after it.
// Check every unused byte beyond workSpaceSize, never a live attention tile.
constexpr unsigned kLive = kSlots * (64 + 640);
constexpr unsigned kScratchWords = (kWorkspace - tail::base_bytes) / sizeof(uint32_t);
constexpr unsigned kGuard = kScratchWords - kLive;
static_assert(kScratchWords * 4 == 72256 && tail::base_bytes == 66060288);
static_assert(kGuard >= 4672 / 4 && tail::scratch + kGuard * 4 == kWorkspace);
static_assert(kLive * 4 == tail::lse_bytes + tail::out_bytes);
static_assert(tail::base_bytes + kScratchWords * 4 <= kWorkspace);
static_assert(kSlots == tail::slots && kSlots * (64 + 640) * 4 + tail::base_bytes == tail::scratch);
struct Meta {
    FAInferTilingData tile;
    int64_t q[16], kv[16];
};
static_assert(sizeof(Meta) == qwen_fai_metadata::kBarrierAlignmentOffset);
static_assert(offsetof(Meta, q) == qwen_fai_metadata::kCumulativeQOffset);
static_assert(offsetof(Meta, kv) == qwen_fai_metadata::kKvLengthsOffset);
using Scratch = std::array<uint32_t, kScratchWords>;
struct Result {
    unsigned length = 0, lse = 0, out = 0, rows = 0, guard = 0;
    uint64_t hash = 14695981039346656037ull;
    bool finite(uint32_t word) {
        // The check is on bits even if the build uses fast-math.
        if ((word & 0x7f800000u) == 0x7f800000u) return false;
        hash = (hash ^ word) * 1099511628211ull;
        return true;
    }
};
inline bool evaluate(const Meta &m, const Scratch &s, Result &r) {
    r = Result{};
    const int64_t n = m.kv[0];
    if (n != 3500 && n != 2049 && n != 2113 && n != 2057 && n != 3167) return false;
    r.length = static_cast<unsigned>(n);
    uint32_t lengths[16] = {};
    for (unsigned i = 0; i != 16; ++i) {
        if (m.kv[i] != n || m.q[i] != i + 1) return false;
        lengths[i] = r.length;
    }
    Meta ref{};
    if (!qwen_fai_tiler::build(lengths, 16, 43, 688, ref.tile, ref.q, ref.kv)) return false;
    if (m.tile.needCoreNum != 24 || m.tile.workSpaceSize != tail::scratch ||
        m.tile.totalSplitNodeNum != (kPieces == 1 ? 0u : 8u) ||
        m.tile.coreInfo.endS2Idx[0] != (n + 511) / 512 ||
        std::memcmp(&ref, &m, sizeof(m)) != 0) return false;
    // Inspect only the two and three live LSE words and all five O rows.
    // Skip spare lanes in every LSE line. Verify untouched trailing bytes.
    for (unsigned pos = 0; pos != kSlots; ++pos) {
        for (unsigned h = 0; h != 5; ++h) {
            if (!r.finite(s[pos * 64 + (h < 2 ? h : 32 + h - 2)])) return false;
            ++r.lse;
            uint32_t mag = 0;
            for (unsigned v = 0; v != 128; ++v) {
                const auto word = s[64 * kSlots + 640 * pos + 128 * h + v];
                if (!r.finite(word)) return false;
                mag |= word & 0x7fffffffu;
                ++r.out;
            }
            if (mag == 0) return false;
            ++r.rows;
        }
    }
    for (unsigned i = kSlots * (64 + 640); i != kScratchWords; ++i) {
        if (s[i] != kSentinel) return false;
        ++r.guard;
    }
    return true;
}

struct Range {
    uint64_t meta = 0, workspace = 0;
    bool valid(uint64_t base, uint64_t bytes, uint64_t begin, uint64_t end) const {
        // Addresses were rebased by compact_live_image. The whole allocation
        // has to be inside this exact arena and the two descriptors disjoint.
        return base != 0 && bytes <= UINT64_MAX - base && base <= begin && begin == meta &&
               meta < workspace && workspace - meta >= kMetadata && workspace < end &&
               end - workspace >= kWorkspace && end <= base + bytes;
    }
};

template<class Tensor>
inline bool descriptors(const Tensor *t, const Range &g) {
    return t && t[0].ndims == 1 && t[1].ndims == 1 &&
           t[0].shapes[0] == kMetadata && t[1].shapes[0] == kWorkspace &&
           t[0].start_offset == 0 && t[1].start_offset == 0 &&
           t[0].buffer.size >= kMetadata && t[1].buffer.size >= kWorkspace &&
           t[0].buffer.size == g.workspace - g.meta &&
           t[2].ndims == 2 && t[3].ndims == 2 && t[2].shapes[0] == 16 &&
           t[3].shapes[0] == 16 && t[2].shapes[1] == 5120 && t[3].shapes[1] == 5120 &&
           t[2].buffer.addr > g.workspace && t[2].buffer.addr - g.workspace == t[1].buffer.size;
}
class Receipt {
    std::mutex lock_;
    const void *run_ = nullptr;
    const void *api_ = nullptr;
    void *base_ = nullptr;
    Range g_{};
    alignas(64) Scratch data_{};
    void *partials() const { return reinterpret_cast<void *>(g_.workspace); }
    void *suffix() const { return reinterpret_cast<void *>(g_.workspace + tail::scratch); }
    template<class Api>
    bool read_words(const Api *api) {
        if constexpr (kLive != 0) {
            if (api->copy_from_device(data_.data(), partials(), kLive * 4) != 0) return false;
        }
        return api->copy_from_device(data_.data() + kLive, suffix(), kGuard * 4) == 0;
    }
public:
    template<class Api>
    bool arm(const void *run, const Api *api, void *base, uint64_t bytes, Range g, uint64_t lo, uint64_t hi) {
        std::lock_guard<std::mutex> guard(lock_);
        if (run_ || !run || !api || api->acquire_pooled_gm_heap() != base ||
            !g.valid(reinterpret_cast<uint64_t>(base), bytes, lo, hi)) return false;
        g_ = g;
        data_.fill(kSentinel);
        if constexpr (kLive != 0) {
            if (api->copy_to_device(partials(), data_.data(), kLive * 4) != 0) return false;
        }
        if (api->copy_to_device(suffix(), data_.data() + kLive, kGuard * 4) != 0) return false;
        base_ = base;
        run_ = run;
        api_ = api;
        return true;
    }
    template<class Api>
    void observe(const void *run, const Api *api) {
        std::lock_guard<std::mutex> guard(lock_);
        if (!run_ || !run || run != run_ || api != api_) return;
        run_ = nullptr;
        alignas(64) Meta m{};
        Result r{};
        data_.fill(0);
        const bool ok = api->acquire_pooled_gm_heap() == base_ &&
            api->copy_from_device(&m, reinterpret_cast<const void *>(g_.meta), sizeof(m)) == 0 &&
            read_words(api) && evaluate(m, data_, r);
        // Independent of the early exits in evaluate. No raw addresses or payload values.
        unsigned untouched = 0, guard_bad = 0, meta_diff = 0, nonfinite = 0;
        for (unsigned i = 0; i != kLive; ++i) {
            untouched += data_[i] == kSentinel;
            nonfinite += (data_[i] & 0x7f800000u) == 0x7f800000u;
        }
        for (unsigned i = kLive; i < kScratchWords; ++i) guard_bad += data_[i] != kSentinel;
        if (r.length) {
            uint32_t sizes[16];
            for (auto &s : sizes) s = r.length;
            Meta ref{};
            if (qwen_fai_tiler::build(sizes, 16, 43, 688, ref.tile, ref.q, ref.kv)) {
                const unsigned char *x = reinterpret_cast<const unsigned char *>(&m);
                const unsigned char *y = reinterpret_cast<const unsigned char *>(&ref);
                for (unsigned i = 0; i < sizeof(Meta); ++i) meta_diff += x[i] != y[i];
            } else meta_diff = sizeof(Meta);
        } else meta_diff = sizeof(Meta);
        std::fprintf(stderr, "[V3-layout] live=%u remaining=%u untouched=%u nonfinite=%u guard_bad=%u meta_diff=%u\n",
            kLive, kGuard, untouched, nonfinite, guard_bad, meta_diff);
        std::fprintf(stderr, "[V3-terminal] ok=%d k=%u len=%u active=%u stacks=%d nodes=%u scratch=%llu lse=%u o=%u rows=%u keep=%u hash=%016llx\n",
            int(ok), kPieces, r.length, m.tile.needCoreNum, m.tile.coreInfo.endS2Idx[0], m.tile.totalSplitNodeNum,
            static_cast<unsigned long long>(m.tile.workSpaceSize), r.lse, r.out, r.rows, r.guard,
            static_cast<unsigned long long>(r.hash));
    }
    void cancel(const void *run) {
        std::lock_guard<std::mutex> guard(lock_);
        if (run && run == run_) run_ = nullptr;
    }
};
} // namespace v3_terminal
