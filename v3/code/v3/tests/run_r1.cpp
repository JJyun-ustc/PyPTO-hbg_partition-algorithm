// SPDX-License-Identifier: Apache-2.0
// Exercise the same one-shot gather and scoped token storage as the device path.
#include <cstdint>
#include <cstdio>
#include <cassert>
#include <thread>
#include <atomic>
#include <array>
#include <vector>
#include <random>
#include <algorithm>
#if __has_include("host_build_graph/v3_burst.h")
#include "host_build_graph/v3_burst.h"
namespace draincheck {
using namespace hbg3;
static_assert(cohort_cores==72 && outer_limit==64);
static void one(unsigned seed,bool use_board) {
    std::array<Ticket,72> owner{};
    Cohort cell{};
    std::atomic<uint64_t> low{0},high{0};
    std::atomic<unsigned> latch{0},pollers{0};
    std::array<unsigned,72> submitted{};
    unsigned sent=0;
    for(unsigned c=0;c<72;c++)owner[c].reset(512ul*(c+1));
    auto store=[&](uint64_t base,uint32_t t) {
        assert(sent<72 && 512ul*(sent+1)==base && t==sent+1+seed);
        if(sent==0){
            // All tickets returned even before the first MMIO.
            for(auto &v:owner)assert(v.token.load(acq)==0);
        }
        assert(submitted[sent]++==0);
        // Mock immediate ACK. Do not touch this ticket again after the callback.
        assert(owner[sent++].offer(65535));
    };
    auto launch=[&](){
        if(low.load(seq)!=~uint64_t(0) || high.load(seq)!=255u)return;
        unsigned expected=0;
        if(!latch.compare_exchange_strong(expected,1,seq))return;
        bool ok=use_board?cell.release(owner.data(),store):gather(owner.data(),store);
        assert(ok);
        latch.store(2,rel);
    };
    auto worker=[&](int id){
        std::mt19937 random(seed+id);
        std::vector<unsigned> lanes;
        for(unsigned i=0;i<72;i++){
            int s=(i<24?i:(i-24)/2)%3;
            if(id==s)lanes.push_back(i);
        }
        std::shuffle(lanes.begin(),lanes.end(),random);
        if(id<3)assert(lanes.size()==24);
        pollers.fetch_add(1,both);
        while(pollers.load(acq)<4)std::this_thread::yield();
        for(unsigned c:lanes){
            auto stamp=c+1+seed;
            bool ok=use_board?cell.put(c,stamp):owner[c].offer(stamp);
            assert(ok);
            auto &bits=c<64?low:high;
            auto mark=uint64_t{1}<<(c%64);
            assert(!(bits.fetch_or(mark,seq)&mark));
            if(random()&1)launch();
        }
        do {launch();std::this_thread::yield();} while(latch.load(acq)!=2);
    };
    std::thread t0(worker,0),t1(worker,1),t2(worker,2);
    worker(3);
    t0.join();t1.join();t2.join();
    assert(latch==2 && sent==72);
    for(auto &v:owner){
        uint64_t b;uint32_t word;
        assert(v.take(b,word)&&word==65535);
    }
}
static int test(){
    for(int i=-2;i<67;i++){
        assert(valid_drain_index(i,i)==(i>=0&&i<64));
        assert(!valid_drain_index(i,i+1));
    }
    for(int which=0;which<72;which++){
        Ticket table[72]{};
        Cohort c{};
        assert(!c.put(-1,1)&&!c.put(72,1)&&!c.put(0,65536)&&!c.put(0,0));
        for(int j=0;j<72;j++)if(j!=which){
            assert(c.put(j,j+1));
            assert(table[j].offer(j+1));
        }
        int sent=0;
        auto emit=[&](uint64_t,uint32_t){++sent;};
        assert(!c.release(table,emit) && !gather(table,emit) && sent==0);
    }
    for(int i=0;i<72;i++){
        one(i*241,true);
        one(i*241,false);
    }
    puts("BURST PASS writers=3 launchers=4 races=144 missing=72 handoff=72");
    return 0;
}
[[maybe_unused]] const int validated=test();
}
#endif
#include "protocol.cpp"
