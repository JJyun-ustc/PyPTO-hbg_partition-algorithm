// SPDX-License-Identifier: Apache-2.0
#pragma once
#include <atomic>
#include <cstdint>
#include <cstddef>
#include "v3_config.h"

// All state is scoped to a single invocation. There is no allocator or task reuse in an epoch.
namespace hbg3 {
using Byte = std::atomic<uint8_t>;
constexpr auto seq = std::memory_order_seq_cst;
constexpr auto rel = std::memory_order_release;
constexpr auto acq = std::memory_order_acquire;
constexpr auto both = std::memory_order_acq_rel;
constexpr auto relaxed = std::memory_order_relaxed;
constexpr uint8_t owner=1, armed=2, ready=4, complete=8, abandoned=16;
constexpr uint8_t none=0, staging=1, dispatched=3;
constexpr int open=0, go=1, abort_gate=2;
constexpr int MAX_SUB=1024, MAX_FANIN=128;
constexpr uint64_t max_seq=65536;

inline bool claim(Byte &d) {
    uint8_t old=0;
    return d.compare_exchange_strong(old,owner,seq,seq);
}
inline bool owned(uint8_t x) {return (x & (owner|abandoned))==owner;}
inline bool release_to_queue(Byte &d) {
    return !owned(d.fetch_or(ready,seq));
}
inline bool cancel_to_queue(Byte &d) {
    uint8_t old=d.fetch_or(abandoned,seq);
    return owned(old) && !(old & armed) && (old & ready);
}
inline bool try_go(std::atomic<int32_t> &q) {
    int32_t expected=open;
    return q.compare_exchange_strong(expected,go,both,acq);
}
inline bool must_stage(std::atomic<int32_t> &q) {
    int32_t expected=open;
    return !q.compare_exchange_strong(expected,abort_gate,both,acq) && expected==go;
}
inline int route_range(std::atomic<int32_t>& cursor,int limit) {
    int first=cursor.load(relaxed);
    while(first<limit && !cursor.compare_exchange_weak(first,limit,both,relaxed)) {}
    return first;
}
inline void publish_prefix(std::atomic<int32_t>& end,Byte& control,int limit) {
    end.store(limit,rel);
    (void)control.fetch_or(0,both);
}
inline uint64_t taken(std::atomic<uint64_t>& bits,uint64_t mask) {
    return bits.fetch_and(~mask,seq)&mask;
}

struct Ticket {
    uint64_t addr{0};
    std::atomic<uint64_t> token{0};
#if V3_ISOLATE
    uint8_t separation[112];
#endif
    void reset(uint64_t base) {
        addr=base;
        token.store(0,relaxed);
    }
    bool offer(uint32_t t) {
        if(!t || t>=max_seq || token.load(acq)!=0) return false;
        token.store(uint64_t(t)+1,rel);
        return true;
    }
    // The exclusive owner of a mask bit copies the record and hands it
    // back before a possible hardware ACK. No access after that store.
    bool take(uint64_t &base,uint32_t &t) {
        uint64_t v=token.load(acq);
        if(!v) return false;
        base=addr;
        t=static_cast<uint32_t>(v-1);
        token.store(0,rel);
        return true;
    }
};
template<typename T> struct Queue {
    T **buf{nullptr};
    uint64_t cap{0}, mask{0};
    alignas(64) std::atomic<uint64_t> head{0};
    alignas(64) std::atomic<uint64_t> tail{0};
    void init(uint64_t n) {
        cap=n; mask=n-1;
        buf=new T*[n];
        head.store(0,relaxed); tail.store(0,relaxed);
    }
    void destroy(){delete[] buf; buf=nullptr;}
    bool push(T* item,const std::atomic<bool>& stop) {
        uint64_t t=tail.load(relaxed);
        uint32_t n=0;
        while(t-head.load(acq)>=cap) {
            if(stop.load(acq) || ++n==4096) return false;
        }
        buf[t&mask]=item;
        tail.store(t+1,rel);
        return true;
    }
    T* pop() {
        uint64_t h=head.load(relaxed);
        if(h==tail.load(acq)) return nullptr;
        T* item=buf[h&mask];
        head.store(h+1,rel);
        return item;
    }
    uint64_t size() const {
        uint64_t a=tail.load(acq), b=head.load(acq);
        return a>=b ? a-b : 0;
    }
};
template<class T> struct Pad {
    std::atomic<T> word{0};
#if V3_ISOLATE
    uint8_t gap[128-sizeof(T)];
#endif
};
struct alignas(64) Advisory {
    std::atomic<uint32_t> word{0};
    uint32_t last{0};
    static constexpr uint32_t busy=0x80000000U;
    void reset(){last=0; word.store(0,relaxed);}
    void set(uint32_t value) {
        if(last!=value){word.store(value,relaxed); last=value;}
    }
};
inline bool committed_seen(int id,int pending,int observed,bool fin) {
    return id>=0 && ((id==observed && fin) || (pending>=0 && pending==observed && pending>id));
}
struct Quiesce {
    std::atomic<int32_t> stopped{0},safe{0};
    std::atomic<bool> isolate{false};
    void reset(){stopped.store(0,relaxed);safe.store(0,relaxed);isolate.store(false,relaxed);}
    void arrive(){stopped.fetch_add(1,both);}
    void checked(){safe.fetch_add(1,both);}
    bool all(int n)const{return stopped.load(acq)==n;}
    bool safe_to_exit(int n)const{return safe.load(acq)==n && !isolate.load(acq);}
};
} // namespace hbg3
