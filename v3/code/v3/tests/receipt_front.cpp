// SPDX-License-Identifier: Apache-2.0
#include "host_build_graph/v3_terminal_receipt.h"
#include <cassert>
#include <cstdio>
#include <algorithm>
using namespace v3_terminal;
struct Tensor {
    struct { uint64_t addr, size; } buffer;
    unsigned ndims, shapes[2], start_offset;
};
struct Api {
    uint64_t base = 0x1000000;
    mutable unsigned writes = 0, reads = 0;
    void *acquire_pooled_gm_heap() const { return reinterpret_cast<void *>(base); }
    int copy_to_device(void *to, const void *from, size_t n) const {
        // Independently derive the base of the four ordinary buffers via tiler.
        uint32_t sizes[16];
        for (auto &v : sizes) v=3500;
        Meta t{};
        assert(qwen_fai_tiler::build(sizes,16,43,688,t.tile,t.q,t.kv));
        const uint64_t live=t.tile.splitLseTotalSize+t.tile.splitOTotalSize;
        const uint64_t body=t.tile.mm1OutSize+t.tile.mm2OutSize+t.tile.smOnlineOutSize+t.tile.UpdateSize;
        assert(live+body==t.tile.workSpaceSize);
        const uint64_t addr=reinterpret_cast<uint64_t>(to)-base-kMetadata;
        if (live && !writes) {
            assert(addr==0 && n==live);
        } else {
            assert(writes==unsigned(live!=0) && addr==body+live && n==kWorkspace-body-live);
        }
        assert(addr+n<=kWorkspace && (addr+n<=live || addr>=live+body));
        auto s = static_cast<const uint32_t *>(from);
        assert(std::all_of(s,s+n/4,[](uint32_t a){ return a == kSentinel; }));
        ++writes;
        return 0;
    }
    int copy_from_device(void *to, const void *from, size_t n) const {
        const uint64_t addr=reinterpret_cast<uint64_t>(from)-base;
        if (!reads) {
            assert(addr==0 && n==sizeof(Meta));
            uint32_t sizes[16];
            for(auto &v:sizes) v=3500;
            Meta m{};
            assert(qwen_fai_tiler::build(sizes,16,43,688,m.tile,m.q,m.kv));
            std::memcpy(to,&m,n);
        } else if (kLive && reads==1) {
            assert(addr==kMetadata && n==kLive*4);
            std::fill_n(static_cast<uint32_t *>(to),n/4,0x40000000u);
        } else {
            assert(reads==1u+unsigned(kLive!=0) && addr==kMetadata+tail::scratch &&
                   n==kGuard*4 && addr+n==kMetadata+kWorkspace);
            std::fill_n(static_cast<uint32_t *>(to),n/4,kSentinel);
        }
        ++reads;
        return 0;
    }
};
static void bounds() {
    Api api, other;
    void *root = api.acquire_pooled_gm_heap();
    uint64_t b = api.base, size = kMetadata + kWorkspace, end = b + size;
    Range g{b, b + kMetadata};
    assert(g.valid(b, size, b, end));
    assert(!g.valid(b, UINT64_MAX, b, end));
    assert(!g.valid(b, size - 1, b, end));
    assert(!g.valid(b, size, b, end - 1));
    assert(!g.valid(b, size, b - 1, end));
    assert(!(Range{b, b + kMetadata - 1}.valid(b, size, b, end)));
    assert(!(Range{b, b - 1}.valid(b, size, b, end)));
    Tensor t[4] = {{{b,kMetadata},1,{kMetadata,0},0},
                   {{g.workspace,kWorkspace},1,{kWorkspace,0},0},
                   {{end,327680},2,{16,5120},0},{{end+327680,163840},2,{16,5120},0}};
    assert(descriptors(t,g));
    t[1].start_offset = 7;
    assert(!descriptors(t,g));
    t[1].start_offset = 0;
    --t[1].buffer.size;
    assert(!descriptors(t,g));
    Receipt run;
    assert(!run.arm(&run,&api,root,size,g,b,end-1));
    assert(api.writes == 0);
    assert(run.arm(&run,&api,root,size,g,b,end));
    assert(!run.arm(&other,&api,root,size,g,b,end));
    run.observe(&run,&other);
    run.observe(&other,&api);
    run.cancel(&other);
    assert(!run.arm(&other,&api,root,size,g,b,end));
    run.cancel(&run);
    run.observe(&run,&api);
    assert(api.writes == 1+unsigned(kLive!=0) && api.reads == 0 && other.reads == 0);
    api.writes=0;
    assert(run.arm(&run,&api,root,size,g,b,end));
    run.observe(&run,&api);
    run.observe(&run,&api);
    assert(api.writes==1+unsigned(kLive!=0) && api.reads==api.writes+1);
}
static void one(uint32_t n) {
    Meta m{};
    Result r{};
    uint32_t lengths[16]{};
    for(auto &i : lengths) i=n;
    assert(qwen_fai_tiler::build(lengths,16,43,688,m.tile,m.q,m.kv));
    Scratch s;
    s.fill(kSentinel);
    constexpr unsigned active = kSlots * 704;
    if constexpr (kSlots != 0) {
        assert(!evaluate(m,s,r));
        for(unsigned j=0; j!=kSlots; ++j) {
            for(auto p:{0u,1u,32u,33u,34u}) s[j*64+p]=0x40000000u;
            std::fill_n(s.begin()+64*kSlots+640*j,640,0xbf800000u);
        }
    }
    assert(evaluate(m,s,r));
    assert(r.rows==5*kSlots && r.lse==r.rows && r.out==128*r.rows && r.guard==kScratchWords-active);
    auto invalid = [&](unsigned index,uint32_t value) {
        auto old=s[index];s[index]=value;
        assert(!evaluate(m,s,r));s[index]=old;
    };
    if constexpr (kSlots != 0) {
        invalid(64*(kSlots-1)+34,kSentinel);
        invalid(active-1,0x7f800000u);
        invalid(64*kSlots,0xff800000u);
        s[10]=0xdeadbeefu; // the gap is not consumed
        assert(evaluate(m,s,r));
        std::fill_n(s.end()-(kScratchWords-active)-128,128,0x80000000u);
        assert(!evaluate(m,s,r));
        std::fill_n(s.end()-(kScratchWords-active)-128,128,0x3f800000u);
    }
    if constexpr (active!=kScratchWords) invalid(active,0);
    assert(evaluate(m,s,r));
    auto wrong=m;
    wrong.tile.needCoreNum=0;
    assert(!evaluate(wrong,s,r));
    wrong=m; ++wrong.kv[15];
    assert(!evaluate(wrong,s,r));
    wrong=m; --wrong.q[0];
    assert(!evaluate(wrong,s,r));
    wrong=m; --wrong.tile.coreInfo.endS2Idx[0];
    assert(!evaluate(wrong,s,r));
    wrong=m; ++wrong.tile.splitInfo.lseTaskOffset[7];
    assert(!evaluate(wrong,s,r));
    wrong=m; ++wrong.tile.splitInfo.oTaskOffset[0];
    assert(!evaluate(wrong,s,r));
    wrong=m; --wrong.tile.workSpaceSize;
    assert(!evaluate(wrong,s,r));
}
int main() {
    bounds();
    for(auto n:{3500u,2049u,2113u,2057u,3167u}) one(n);
    std::printf("WITNESS PASS pieces=%u slots=%u keep=%u lengths=5\n",kPieces,kSlots,kScratchWords-704*kSlots);
}
