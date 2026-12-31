// SPDX-License-Identifier: Apache-2.0
#pragma once
#include <array>
#include <cstdint>
#include <cstdio>
#include <mutex>
#include "v3_config.h"
namespace v3_terminal {
static_assert(V3_DIAG == 9);
constexpr unsigned kMetadata=27840, kWorkspace=66132544;
constexpr unsigned pieces = V3_TUNE == 0 ? 0 : ((V3_TUNE >> 2) % 3 + 1);
constexpr unsigned lines=72*2;
constexpr uint64_t stride = 688ull*128*1024;
using Words=std::array<uint64_t,lines*16>;
static_assert(sizeof(Words)==18432 && 4096+127+sizeof(Words)<=kMetadata);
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

inline bool validate(const Words &rows, uint64_t *origin) {
    for (unsigned i=0; i<lines; ++i) {
        const auto *p = rows.data()+16*i;
        if (p[15]!=0x3ac70100u+i/72 || p[14]!=i%72 ||
            p[13]!=stride*(i<72?9:39) || p[12]!=pieces) return false;
        for (unsigned j=1; j<=11; ++j) if (p[j]<p[j-1]) return false;
        if (!p[0] || p[6]<=p[5] || p[11]-p[0]>50000000ull) return false;
        if (i%72==0 || p[0]<origin[i/72]) origin[i/72]=p[0];
    }
    return true;
}
class Receipt {
    std::mutex lock_;
    const void *run_ = nullptr, *api_ = nullptr;
    void *base_ = nullptr, *address_ = nullptr;
    alignas(128) Words words_{};
public:
    template<class Api>
    bool arm(const void *run, const Api *api, void *base, uint64_t bytes, Range g, uint64_t lo, uint64_t hi) {
        std::lock_guard<std::mutex> lock(lock_);
        if (run_ || !run || !api || api->acquire_pooled_gm_heap()!=base ||
            !g.valid(reinterpret_cast<uint64_t>(base),bytes,lo,hi)) return false;
        uint64_t addr=(g.meta + 4096+127) & ~uint64_t(127);
        if (addr<g.meta || addr+sizeof(words_)>g.meta+kMetadata) return false;
        address_ = reinterpret_cast<void *>(addr);
        words_.fill(0);
        if (api->copy_to_device(address_,words_.data(),sizeof(words_))!=0) return false;
        run_=run; api_=api; base_=base;
        return true;
    }
    template<class Api> void observe(const void *run, const Api *api) {
        std::lock_guard<std::mutex> lock(lock_);
        if (!run_ || run!=run_ || api!=api_) return;
        run_=nullptr;
        words_.fill(0);
        uint64_t origin[2]{};
        bool ok=api->acquire_pooled_gm_heap()==base_ &&
            api->copy_from_device(words_.data(),address_,sizeof(words_))==0 &&
            validate(words_,origin);
        std::fprintf(stderr,"[V3-inset] ok=%u pieces=%u rows=%u\n",unsigned(ok),pieces,lines);
        for (unsigned i=0; i<lines; ++i){
            const auto *p=words_.data()+16*i;
            unsigned bank=i/72;
            if (!ok) {
                unsigned monotone=1;
                for (int j=1; j<=11; ++j) if (p[j]<p[j-1]) monotone=0;
                std::fprintf(stderr,"[V3-inbad] i=%u id=%u rank=%u entry=%u mode=%u order=%u clock=%u\n",
                    i,unsigned(p[15]==0x3ac70100u+bank),unsigned(p[14]==i%72),
                    unsigned(p[13]==stride*(bank?39:9)),unsigned(p[12]==pieces),monotone,unsigned(p[0]>0));
                continue;
            }
            char line[512]{};
            unsigned n=0;
            for(int j=0;j<=11;++j) {
                const int s=std::snprintf(line+n,sizeof(line)-n," %llu",
                    static_cast<unsigned long long>(p[j]-origin[bank]));
                if(s<=0 || static_cast<unsigned>(s)>=sizeof(line)-n) break;
                n+=unsigned(s);
            }
            std::fprintf(stderr,"[V3-ic] k=%u layer=%u lane=%u%s\n",pieces,bank?39:9,i%72,line);
        }
    }
    void cancel(const void *run) {
        std::lock_guard<std::mutex> lock(lock_);
        if (run && run_==run) run_=nullptr;
    }
};
} // namespace v3_terminal
