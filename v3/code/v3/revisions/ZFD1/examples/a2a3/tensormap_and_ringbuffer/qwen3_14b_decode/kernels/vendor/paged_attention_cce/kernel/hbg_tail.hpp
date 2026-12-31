// SPDX-License-Identifier: Apache-2.0
#pragma once
#include <cstdint>
namespace hbg_tail {
constexpr uint32_t pieces=1;
constexpr uint32_t threads=24;
constexpr uint32_t heads=8;
constexpr uint32_t prefix=5;
constexpr uint32_t lse_floats=64;
constexpr uint32_t out_floats=5*128;
constexpr uint32_t slots=pieces==1?0:heads*pieces;
constexpr uint32_t lse_bytes=slots*lse_floats*sizeof(float);
constexpr uint32_t out_bytes=slots*out_floats*sizeof(float);
constexpr uint64_t base_bytes=66060288;
constexpr uint64_t scratch=base_bytes+lse_bytes+out_bytes;
static_assert(scratch<=66132544 && prefix*threads==15*heads && pieces*heads<=threads);
static_assert(lse_bytes%128==0 && out_bytes%128==0);
struct Interval {
    uint32_t batch,head,begin,end,lse,o;
    bool split;
};
HBG_PLAN_FN uint32_t count(uint32_t block) {
    return prefix+uint32_t(block<heads*pieces);
}
HBG_PLAN_FN Interval get(uint32_t block, uint32_t step, uint32_t n) {
    // n>=pieces. All QK, softmax and PV lanes use this exact function.
    if(step<prefix){
        uint32_t t=step*threads+block;
        return {t/heads,t%heads,0,n,0,0,false};
    }
    const uint32_t head=block%heads, rank=block/heads;
    const uint32_t pos=pieces==1?0:(head*pieces+rank);
    return {15,head,rank*n/pieces,(rank+1)*n/pieces,
            lse_floats*pos,out_floats*pos,pieces!=1};
}
HBG_PLAN_FN bool supports(uint32_t batch,uint32_t blocks,uint64_t buf,uint32_t active) {
    return active==threads && blocks==threads && batch==16 && buf>=scratch;
}
}  // namespace hbg_tail
