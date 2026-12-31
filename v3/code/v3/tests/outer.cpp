// SPDX-License-Identifier: Apache-2.0
#define V3_OUTER_HOST 1
#include "host_build_graph/v3_outer.h"
#include "host_build_graph/v3_protocol.h"
#include <cassert>
#include <cstdio>
#include <cstdlib>
#include <thread>
#include <array>

namespace outer_test {
using hbg_outer::local;
using hbg_outer::Record;
void worker(unsigned i){
    if(i>=6)std::abort();
    auto &a=local[i];a=Record{};
    a.entry=10+i;a.seedStart=19;a.seedStop=20;
    a.begin=21;a.end=165;a.released=170;
    a.graphs=i+1;a.full=1;a.aliased=i;
    a.arrivals=4;a.immediate=1;a.hung=3;
    a.fresh=20;a.reuse=10;a.abi=50;a.push=12;
    a.scan=9;a.direct=11;a.wake=6;a.early=26;
    assert(a.measured()==144 && a.valid());
    Record b=a;
    ++b.hung;assert(!b.valid());
    b=a;--b.end;assert(!b.valid());
    b=a;++b.graphs;assert(!b.valid());
    b=a;b.released=1;assert(!b.valid());
}
int all(){
    for(unsigned width:{4u,6u}){
        for(unsigned n=0;n<12;n++){
            std::array<std::thread,6> writers;
            for(unsigned i=0;i<width;++i)writers[i]=std::thread(worker,i);
            for(unsigned i=0;i<width;++i)writers[i].join();
            for(unsigned i=0;i<width;++i){
                assert(local[i].valid() && local[i].entry==10+i && local[i].aliased==int(i));
                assert(uintptr_t(&local[i])%128==0);
            }
        }
    }
    puts("OUTER PASS width=4,6 trials=24 negatives=4");
    return 0;
}
[[maybe_unused]] const int checked=all();
}
#if V3_PREP
#include "ordered.cpp"
#else
#include "run_r1.cpp"
#endif
