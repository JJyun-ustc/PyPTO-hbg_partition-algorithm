// SPDX-License-Identifier: Apache-2.0
#pragma once
#include "v3_protocol.h"
namespace hbg3 {
constexpr uint64_t credit_period=100, credit_limit=9600, idle_ticks=25;
constexpr int max_graphs=41;
static_assert(V3_PREP<=5 && (V3_PREP!=5 || !V3_TAIL));
static_assert(!(V3_PASS&64) || ((V3_PREP==2 || V3_PREP==3 || V3_PREP==5) && V3_ROUTE && !V3_TAIL));
inline constexpr int first_graph(int tid) {
    return V3_PREP==5 ? tid-3 : 0;
}
inline constexpr int next_stride() {
    return V3_PREP==5 ? 2 : 1;
}
inline constexpr bool is_materializer(int tid) {
    return V3_PREP>=3 && (tid==3 || (tid==4 && V3_PREP==5));
}
inline int quantum(int mode, bool first) {return mode<2 ? 4 : (first?12:32);}
enum class Credit { accepted, expired, stopped };
// The checking period is counted from the preceding observation. Never catch up
// after a preemption and never give a late credit a correctness obligation.
template<class Now,class Stop,class Granted>
inline Credit credit(Now now,Stop stopped,Granted granted) {
    const uint64_t start=now();
    uint64_t elapsed=0;
    for(;;){
        if(stopped())return Credit::stopped;
        if(granted())return Credit::accepted;
        if(elapsed>=credit_limit)break;
        const uint64_t next=elapsed+credit_period;
        do {elapsed=now()-start;} while(elapsed<next && elapsed<credit_limit);
        if(elapsed>credit_limit || elapsed<next) break;
    }
    return Credit::expired;
}
template<class Now> inline void backoff(Now now){
    const uint64_t t=now();
    while(now()-t<idle_ticks){}
}
// Tail's private table is thrown away when a completed graph is observed.
// A slot can enter at most once. A scan round visits min(active,8) DISTINCT
// indices in cyclic order. No insertion is allowed in the middle of a round.
struct Pending {
    static constexpr int W=MAX_SUB/64;
    uint64_t mask[W]{};
    uint16_t cursor[MAX_SUB];
    int active=0, seen=0, next=0;
    void reset(){
        for(auto &m:mask)m=0;
        next=active=seen=0;
    }
    void enter(int k,int n){
        mask[k>>6]|=uint64_t(1)<<(k&63);
        ++active;
        cursor[k]=static_cast<uint16_t>(n);
    }
    int pick() {
        int w=next>>6;
        uint64_t word=mask[w] & (~uint64_t(0)<<(next&63));
        for(int n=0;!word && n<W;++n){
            w=(w+1)%W;
            word=mask[w];
        }
        if(!word)return -1;
        const int k=w*64+__builtin_ctzll(word);
        next=(k+1)%MAX_SUB;
        return k;
    }
    void retire(int k){
        mask[k>>6]&=~(uint64_t(1)<<(k&63));
        --active;
    }
    template<class Test> bool advance(int k,Test visible){
        uint16_t &i=cursor[k];
        for(int n=0;n<8 && i>0;++n){
            if(!visible(int(i-1)))break;
            --i;
        }
        return !i;
    }
};
template<int Limit,class Task,class Consume>
inline int detach(Task *&head,Consume f){
    int n=0;
    while(head && n<Limit){
        Task *w=head;
        head=w->next_in_ed_publish_list;
        ++n;
        f(w);
    }
    return n;
}
} // namespace hbg3
