// SPDX-License-Identifier: Apache-2.0
#pragma once
#include "v3_protocol.h"
namespace hbg3 {
constexpr int cohort_cores=72;
constexpr int outer_limit=64;
inline bool valid_drain_index(int outer_id,int submit_index) {
    return static_cast<unsigned>(outer_id)<outer_limit && outer_id==submit_index;
}
// The only reader holds the launch CAS after both mask words were acquired.
// Return all tickets before any MMIO. Until ACK the core cannot be reused.
template<class Emit> inline bool gather(Ticket *owner,Emit emit) {
    uint64_t base[cohort_cores];
    uint32_t token[cohort_cores];
    for(int i=0;i<cohort_cores;i++) {
        if(!owner[i].take(base[i],token[i]) || !token[i] || token[i]>=max_seq)return false;
    }
    for(int i=0;i<cohort_cores;i++)emit(base[i],token[i]);
    return true;
}
// Exactly one checked sync task per outer Graph at most. No wrap or
// exchange between two drains. The ordinary ED tickets remain independent.
struct Cohort {
    uint32_t cells[cohort_cores]{};
    bool put(int c,uint32_t word) {
        if(static_cast<unsigned>(c)>=cohort_cores)return false;
        cells[c]=word<max_seq?word:0;
        return cells[c]!=0;
    }
    template<class Emit> bool release(const Ticket *owner,Emit emit) const {
        for(int i=0;i<cohort_cores;i++)if(!cells[i] || cells[i]>=max_seq)return false;
        for(int i=0;i<cohort_cores;i++)emit(owner[i].addr,cells[i]);
        return true;
    }
};
static_assert(sizeof(Cohort)==288);
}
