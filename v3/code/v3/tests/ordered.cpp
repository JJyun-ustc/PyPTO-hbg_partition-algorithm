// SPDX-License-Identifier: Apache-2.0
#include "host_build_graph/v3_control.h"
#include <atomic>
#include <algorithm>
#include <array>
#include <cassert>
#include <cstdio>
#include <thread>
#include <vector>

namespace ordered_v3 {
using namespace hbg3;
struct Program {
    std::atomic<int32_t> end{0},cursor{0};
    Byte state{0};
    std::atomic<unsigned> issued{0};
    int roots[5]{};
    int token=0;
    int prepared=-1;
};
constexpr int tasks(int g){return g==0?8:g==40?289:309;}
void check(int trial){
    std::array<Program,41> slots{};
    std::atomic<int> next{0};
    std::array<int,5> accumulated{},slices{};
    auto consume=[&](int g,bool early){
        auto &cell=slots[g];
        if(!early && !(cell.state.load(acq)&8))return;
        int n=cell.end.load(acq);
        // Read none of the late fields without a positive prefix.
        if(n<=0)return;
        assert(cell.prepared>=0 && cell.token==g+1);
        const int roots=g==0?5:1;
        if(early){
            for(int i=0;i<roots;++i)assert(cell.roots[i]==i);
            return;
        }
        int begin=route_range(cell.cursor,n);
        for(int t=begin;t<n && t<roots;t++){
            assert(cell.roots[t]==t);
            assert((cell.issued.fetch_or(1u<<t,both)&(1u<<t))==0);
        }
    };
    auto producer=[&](int tid){
        int previous=-1;
        for(int j=first_graph(tid);;j+=next_stride()){
            int g=V3_PREP<3?next.fetch_add(1,relaxed):j;
            if(g>=41)break;
            assert(previous<g);
            previous=g;
            auto &cell=slots[g];
            assert(cell.prepared==-1);
            cell.token=g+1;
            cell.prepared=tid;
            for(int i=0;i<5;i++)cell.roots[i]=i;
            for(int n=0;n<tasks(g);){
                int batch=std::min(quantum(V3_PREP,n==0),tasks(g)-n);
                if((n+g+trial)%13==0)std::this_thread::yield();
                publish_prefix(cell.end,cell.state,n+=batch);
                accumulated[tid]+=batch;
                ++slices[tid];
                consume(g,false);
            }
        }
    };
    auto announce=[&]{
        for(int i=0;i<41;i++){
            int g=(trial%2==0?i:40-i);
            if((i+trial)%3==0)std::this_thread::yield();
            slots[g].state.fetch_or(8,both);
            consume(g,false);
        }
    };
    auto stage=[&]{
        for(int i=0;i<4*41;i++){
            consume((i*31+trial)%41,true);
            if(i%11==0)std::this_thread::yield();
        }
    };
    std::vector<std::thread> pool;
    if(trial%3==0)pool.emplace_back(announce);
    for(int t=0;t<5;t++){
        if((V3_PREP<3 && t<3) || is_materializer(t))pool.emplace_back(producer,t);
    }
    if(trial%3!=0)pool.emplace_back(announce);
    pool.emplace_back(stage);
    for(auto &t:pool)t.join();
    int total=0,n=0;
    for(int i=0;i<5;i++){total+=accumulated[i];n+=slices[i];}
    assert(total==12348 && n==(V3_PREP==1?2+39*78+73:440));
    if(V3_PREP==5){
        assert(accumulated[3]==6168 && accumulated[4]==6180);
        assert(slices[3]==220 && slices[4]==220);
    }
    for(int i=0;i<41;i++){
        auto &cell=slots[i];
        assert(cell.end==tasks(i) && cell.cursor==tasks(i));
        assert(cell.issued==(i==0?31u:1u));
        if(V3_PREP>=3)assert(cell.prepared==3+(V3_PREP==5?i%2:0));
        else assert(0<=cell.prepared && cell.prepared<3);
    }
}
int all(){
    for(int trial=0;trial<48;++trial)check(trial);
    std::printf("ORDERED PASS mode=%d graphs=41 trials=48 tasks=12348\n",V3_PREP);
    return 0;
}
[[maybe_unused]] const int accepted=all();
}
#include "run_r1.cpp"
