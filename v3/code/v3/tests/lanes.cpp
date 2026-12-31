// SPDX-License-Identifier: Apache-2.0
#include <array>
#include <cassert>
#include <thread>
#include <cstdio>
#include <cstdlib>
#include "host_build_graph/v3_lanes.h"

namespace lane_test {
using hbg_lane::writers;
using hbg_lane::Word;
void worker(unsigned m){
    if(m>=3) std::abort();
    auto &w=writers[m];
    w.init();
    for(unsigned g=0;g<64;g++){
        for(unsigned c=m;c<72;c+=3)w.put(g,c,(c/3+g)%24,c%3);
    }
    w.put(64,0,0,0);
    w.put(0,72,0,0);
    w.put(0,m,24,0);
    w.put(0,m,0,3);
    w.put(63,69+m,0,0);
    w.put(unsigned(-1),0,0,0);
    assert(w.bad==6);
}
int all(){
    for(unsigned round=0;round<8;round++){
        std::array<std::thread,3> threads;
        for(unsigned i=0;i<3;i++)threads[i]=std::thread(worker,i);
        for(auto &t:threads)t.join();
        for(unsigned i=0;i<3;i++){
            auto &w=writers[i];
            unsigned total=0;
            w.report([&](unsigned g,const Word *r){
                assert(g==total++);
                for(unsigned c=0;c<72;c++){
                    unsigned got=(r[c>>3]>>((c&7)*8))&255;
                    unsigned want=i!=c%3 ? 0 : 1+3*((c/3+g)%24)+c%3;
                    assert(got==want);
                }
            });
            assert(total==64);
            w.init();
            assert(w.bad==0);
            w.report([](unsigned,const Word *){assert(false);});
        }
    }
    puts("LANE PASS rounds=8 groups=64 writers=3 boundaries=6");
    return 0;
}
[[maybe_unused]] const int verified=all();
}
#include "run_r1.cpp"
