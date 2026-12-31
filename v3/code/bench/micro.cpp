/*
 * Copyright (c) PyPTO Contributors.
 * This program is free software, you can redistribute it and/or modify it under the terms and conditions of
 * CANN Open Software License Agreement Version 2.0 (the "License").
 * Please refer to the License for details. You may not use this file except in compliance with the License.
 * THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED,
 * INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY, OR FITNESS FOR A PARTICULAR PURPOSE.
 * See LICENSE in the root of the software repository for the full text of the License.
 * -----------------------------------------------------------------------------------------------------------
 */

#include <chrono>
#include <fstream>
#define main release_test_unused_main
#include "release_test.cpp"
#undef main

namespace {
using Time = std::chrono::steady_clock;
long long ns(Time::time_point start){
    return std::chrono::duration_cast<std::chrono::nanoseconds>(Time::now()-start).count();
}

// Direct solver replay, not reconstruction from its own cost model.
void replay_matrix(const std::string &source) {
    std::ifstream f(source);
    unsigned n;
    int64_t old, expected, elapsed;
    std::string name;
    f>>name>>n>>old>>expected>>elapsed;
    assert(f && name=="matrix" && (n==85 || n==170));
    v2::Matrix cost(n,std::vector<int32_t>(n));
    std::vector<unsigned> mapping(n);
    for(unsigned i=0;i<n;++i){
        int task,u,v;
        f>>task>>mapping[i]>>u>>v;
        for(auto &c:cost[i]) f>>c;
        assert(f);
    }
    for(int repeat=0;repeat<13;++repeat){
        v2::Solution x;
        auto start=Time::now();
        assert(v2::solve(cost,x));
        auto elapsed=ns(start);
        assert(x.total==expected && v2::certificate(cost,x));
        for(unsigned i=0;i<n;++i)assert(x.col[i]==mapping[i]);
        std::cout<<"REPLAY path="<<source.substr(source.find_last_of('/')+1)
                 <<" n="<<n<<" repeat="<<repeat<<" old="<<old<<" new="<<x.total
                 <<" ns="<<elapsed<<" verified=1\n";
    }
}

void compile(Phase phase,unsigned repeat){
    auto m=decoder(3,phase);
    size_t n=m.nodes.size();
    std::vector<ir_detail::Row> rows(n);
    Buffer ir;
    const auto t=Time::now();
    assert(ir_detail::build(m,rows,0,ir));
    const auto rt=ns(t);
    for(uint8_t s:{3,5}){
        Schedule p;
        auto start=Time::now();
        assert(schedule(m,s,p));
        auto sched=ns(start);
        start=Time::now();
        assert(verify_schedule(m,s,p));
        auto verify=ns(start);
        Buffer code;
        start=Time::now();
        assert(encode_schedule(p,code));
        auto encode=ns(start);
        size_t old=code.size();
        start=Time::now();
        if(v2::active(v2::policy())) assert(v2::compile_release(m,p,code));
        auto emit=ns(start);
        std::cout<<"HOST mode="<<v2::policy()<<" phase="<<unsigned(phase)
            <<" S="<<unsigned(s)<<" repeat="<<repeat<<" n="<<n<<" ir_ns="<<rt
            <<" sched_ns="<<sched<<" verify_ns="<<verify<<" encode_ns="<<encode
            <<" release_ns="<<emit<<" bytes_pre="<<old<<" bytes="<<code.size()<<"\n";
    }
}
// One binding producer and 3/5 competing scheduling workers. The arena is
// private to a round. In each round all 512 positions are published exactly
// once and individually checked against the union of the workers' results.
constexpr unsigned Rounds=128;
struct alignas(64) Arena {
    Mailbox box{};
    std::atomic<uint32_t> counter[512]{};
    std::atomic<bool> published{false};
};
struct alignas(64) Consumer {
    uint64_t got[Rounds][8]{};
    long long attempts=0, requested=0, hits=0, checksum=0;
};
void atomic_test(unsigned team,unsigned members,unsigned width,unsigned repeat){
    assert(kWords==8 && (members==1 || members==8));
    auto a=std::make_unique<Arena[]>(Rounds);
    auto c=std::make_unique<Consumer[]>(team);
    for(unsigned r=0;r<Rounds;++r)
        for(unsigned pos=0;pos<512;pos+=members) a[r].counter[pos].store(3);
    std::atomic<unsigned> ready{0},done{0};
    std::atomic<bool> go{false};
    unsigned posts=0;
    std::vector<std::thread> workers;
    for(unsigned i=0;i<team;++i)workers.emplace_back([&,i]{
        auto &z=c[i];
        ready.fetch_add(1);
        while(!go.load(std::memory_order_acquire))std::this_thread::yield();
        for(unsigned r=0;r<Rounds;++r) {
            auto &q=a[r];
            for(;;) {
                const bool complete=q.published.load(std::memory_order_acquire);
                bool busy=false;
                for(unsigned w=0;w<kWords;++w) {
                    auto &slot=q.box.valid[w];
                    uint64_t bits=slot.load(std::memory_order_acquire);
                    if(!bits)continue;
                    busy=true;
                    auto mask=v2::prefix_bits(bits,width);
                    auto won=slot.fetch_and(~mask,std::memory_order_acq_rel)&mask;
                    ++z.attempts;
                    z.requested+=__builtin_popcountll(mask);
                    assert(!(z.got[r][w]&won));
                    z.got[r][w]|=won;
                    while(won) {
                        const unsigned b=__builtin_ctzll(won);
                        ++z.hits;
                        z.checksum+=1+64*w+b;
                        won&=won-1;
                    }
                }
                if(complete && !busy)break;
            }
        }
        done.fetch_add(1);
    });
    while(ready.load()!=team)std::this_thread::yield();
    auto start=Time::now();
    go.store(true,std::memory_order_release);
    for(unsigned r=0;r<Rounds;++r){
        auto &q=a[r];
        for(unsigned pos=0;pos<512;pos+=members){
            auto &gate=q.counter[pos];
            unsigned left=3;
            for(unsigned step=0;step<4;++step) {
                bool binding=step==(r+pos/members)%4;
                if(!binding)--left;
                auto rc=binding?bind_slot(gate):contribute(gate);
                assert(rc==(step==3?Arrival::Ready:Arrival::Wait));
            }
            assert(!left && gate.load()==kMaterialized);
            for(unsigned j=0;j<members;j+=width) {
                const uint64_t mask=((uint64_t{1}<<std::min(width,members))-1)<<((pos+j)%64);
                auto old=q.box.valid[pos/64].fetch_or(mask,std::memory_order_release);
                assert(!(old&mask));
                ++posts;
            }
        }
        q.published.store(true,std::memory_order_release);
    }
    while(done.load()!=team)std::this_thread::yield();
    const auto elapsed=ns(start);
    for(auto &t:workers)t.join();
    long long hits=0,attempts=0,requested=0,checksum=0;
    for(unsigned i=0;i<team;++i) {
        hits+=c[i].hits;attempts+=c[i].attempts;
        requested+=c[i].requested;checksum+=c[i].checksum;
    }
    for(unsigned r=0;r<Rounds;++r)for(unsigned w=0;w<8;++w){
        uint64_t seen=0;
        for(unsigned i=0;i<team;++i){
            assert(!(seen & c[i].got[r][w]));
            seen|=c[i].got[r][w];
        }
        assert(seen==UINT64_MAX && !a[r].box.valid[w].load());
    }
    assert(hits==Rounds*512 && checksum==Rounds*256*513);
    std::cout<<"ATOMIC workers="<<team<<" group="<<members<<" width="<<width
        <<" repeat="<<repeat<<" rounds="<<Rounds<<" blocks="<<hits<<" checksum="<<checksum
        <<" counter_ops="<<Rounds*512*4/members<<" posts="<<posts<<" claims="<<attempts
        <<" requested="<<requested<<" lost="<<requested-hits<<" ns="<<elapsed<<" errors=0\n";
}
}
int main(int argc,char **argv){
    assert(argc>=2);
    std::string op=argv[1];
    if(op=="compile") {
        for(unsigned r=0;r<=10;++r)
            for(auto phase:{Phase::Steady,Phase::Drain})compile(phase,r);
    } else if(op=="matrix") {
        for(int i=2;i<argc;++i)replay_matrix(argv[i]);
    } else {
        assert(op=="atomic");
        for(unsigned r=0;r<=20;++r) {
            for(unsigned k=0;k<8;++k){
                const unsigned j=(k+r)%8;
                atomic_test(j&4?5:3,j&2?8:1,j&1?8:1,r);
            }
        }
    }
    std::cout<<"MICRO PASS "<<op<<"\n";
}
