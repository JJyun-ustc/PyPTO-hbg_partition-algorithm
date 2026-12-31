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
// Per-program relocation archive. Derived from V2 elastic_archive.h.
// A slot is private to a fixed graph functor/phase in a single compiled DSO.
// Objects and keys from a different DSO or configuration never enter this slot.
#pragma once
#include "host_build_graph/graph.h"
#include "host_build_graph/host/graph_boundary_match.h"
#include <array>
#include <chrono>
#include <cstddef>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <mutex>
#include <type_traits>

namespace hbg3 {
class Archive {
    using Clock = std::chrono::steady_clock;
    struct Stats {
        unsigned save{},hit{},miss{},reject{};
        uint64_t moved{},wait_ns{},lookup_ns{},copy_ns{};
    };
    const unsigned phase_;
    const bool diagnostic_{std::getenv("HBG3_ARCHIVE_TRACE") != nullptr};
    std::mutex lock_;
    Stats ledger_{};
    int32_t clusters_{},vectors_{},count_{};
    uint32_t bytes_{};
    // Only set by the constructor for this program's immutable definition.
    const unsigned char *seed_{};
    std::array<GraphBoundaryTensorMatch,32> items_{};
    alignas(std::max_align_t) std::array<std::byte,256*1024> image_;
    Clock::time_point clock() const { return diagnostic_ ? Clock::now() : Clock::time_point{}; }
    static uint64_t diff(Clock::time_point a,Clock::time_point b) {
        return std::chrono::duration_cast<std::chrono::nanoseconds>(b-a).count();
    }
    void receipt(const char *op,Clock::time_point start,Clock::time_point locked,
                 Clock::time_point copied,uint32_t n) {
        if(!diagnostic_) return;
        auto done=clock();
        ledger_.wait_ns+=diff(start,locked);
        ledger_.lookup_ns+=diff(locked,copied);
        ledger_.copy_ns+=diff(copied,done);
        std::fprintf(stderr,"[V3-cache] phase=%u op=%s n=%u save=%u hit=%u miss=%u reject=%u moved=%llu "
                     "wait_ns=%llu lookup_ns=%llu copy_ns=%llu\n",phase_,op,n,
                     ledger_.save,ledger_.hit,ledger_.miss,ledger_.reject,
                     (unsigned long long)ledger_.moved,(unsigned long long)ledger_.wait_ns,
                     (unsigned long long)ledger_.lookup_ns,(unsigned long long)ledger_.copy_ns);
    }
public:
    explicit Archive(unsigned phase):phase_(phase) {}
    template<size_t N,size_t M>
    Archive(unsigned phase,const unsigned char (&def)[N],const unsigned char (&key)[M]):phase_(phase) {
        static_assert(sizeof(Graph)==104 && sizeof(GraphBoundaryTensorMatch)==64);
        static_assert(std::is_trivially_copyable<Graph>::value);
        static_assert(std::is_trivially_copyable<GraphBoundaryTensorMatch>::value);
        static_assert(N==117620 && M==26*64);
        // Only this build's compiled-in, post-checked image. Never accept external data.
        Graph h{};
        std::memcpy(&h,def,sizeof(h));
        if(phase!=1 || h.graph_key || h.required_heap || h.total_bytes!=N ||
           h.task_count!=277 || h.edge_count!=583 || h.root_count!=3 ||
           h.boundary_tensor_count!=26 || h.boundary_scalar_count ||
           h.predicate_count || h.tensor_arg_count!=833 || h.scalar_arg_count!=717 ||
           h.execution_storage_bytes!=207474 || h.off_fanout_offsets!=sizeof(Graph))return;
        std::memcpy(items_.data(),key,M);
        clusters_=24;vectors_=48;count_=h.boundary_tensor_count;bytes_=N;
        seed_=def;
    }
    static bool eligible(const GraphTaskArgs &a) {
        return a.v3_archive && !a.has_error() && !a.scalar_count() && !a.dump_arg_mask() &&
               a.task_timing_slot()==TASK_TIMING_SLOT_NONE && a.tensor_count()>0 && a.tensor_count()<=32;
    }
    Stats stats() { std::lock_guard<std::mutex> guard(lock_); return ledger_; }
    bool save(const Graph &g,const GraphBoundaryMatchInfo &key,int32_t clusters,int32_t vectors) {
        auto start=clock();
        const std::lock_guard<std::mutex> guard(lock_);
        auto locked=clock();
        if (clusters<=0 || vectors<=0 || g.total_bytes>image_.size() || g.total_bytes<sizeof(Graph) ||
            g.boundary_scalar_count || g.boundary_tensor_count<=0 || key.tensors.size()>items_.size() ||
            g.boundary_tensor_count!=static_cast<int32_t>(key.tensors.size())) {
            ++ledger_.reject;
            receipt("reject",start,locked,clock(),0);
            return false;
        }
        auto copy=clock();
        bytes_=g.total_bytes; clusters_=clusters; vectors_=vectors; count_=g.boundary_tensor_count;
        std::copy(key.tensors.begin(),key.tensors.end(),items_.begin());
        seed_=nullptr;
        std::memcpy(image_.data(),&g,bytes_);
        ++ledger_.save; ledger_.moved+=bytes_;
        receipt("save",start,locked,copy,bytes_);
        return true;
    }
    template<class Alloc>
    bool restore(const GraphTaskArgs &args,uint64_t current_key,GraphBoundaryMatchInfo &match,
                 int32_t clusters,int32_t vectors,Alloc allocate) {
        auto start=clock();
        const std::lock_guard<std::mutex> guard(lock_);
        auto locked=clock();
        auto reject=[&](){
            ++ledger_.miss;
            receipt("miss",start,locked,clock(),0);
            return false;
        };
        if (!eligible(args) || args.v3_archive!=this || !bytes_ || args.tensor_count()!=count_ ||
            clusters!=clusters_ || vectors!=vectors_) return reject();
        for(int32_t i=0;i<count_;++i){
            const auto &t=args.tensor(i).ref();
            if (!t.buffer.addr || !t.buffer.size || t.ndims>MAX_TENSOR_DIMS ||
                items_[i].start_offset!=t.start_offset ||
                !graph_boundary_tensor_matches(items_[i],t,args.tag(i))) return reject();
        }
        if (!graph_boundary_arrangement_matches(items_.data(),args)) return reject();
        auto *out=allocate(bytes_);
        if(!out) return reject();
        auto copy=clock();
        if(seed_)std::memcpy(out,seed_,bytes_);
        else std::memcpy(out,image_.data(),bytes_);
        reinterpret_cast<Graph*>(out)->graph_key=current_key;
        match.tensors.assign(items_.begin(),items_.begin()+count_);
        ++ledger_.hit; ledger_.moved+=bytes_;
        receipt("hit",start,locked,copy,bytes_);
        return true;
    }
};
}  // namespace hbg3
