// SPDX-License-Identifier: Apache-2.0
#include "host_build_graph/v3_region.h"
#include <algorithm>
#include <array>
#include <atomic>
#include <cassert>
#include <cstdio>
#include <random>
#include <thread>
using namespace hbg3;
namespace {
int expected_owner(int i,int j){
    auto &p=program[i];
    for(int s=0;s<3;s++)for(int a=0;a<p.n;a++)if(p.a[s][a]==j)return V3_STATIC?s:-1;
    for(int y=0;y<p.r;y++)if(p.y[y]==j)return !V3_YIELD?-1:V3_CHOICE==1?(y+i)%3:3;
    assert(false);return -2;
}
void exact(Shape z){
    int total=0;
    assert(z.ok() && !z.prologue());
    for(int i=0;i<22;++i){
        const auto &p=program[i];
        assert(p.r<=13 && p.n<=11 && p.r+3*p.n==nrow(i));
        uint64_t seen=0;
        auto mark=[&](int j){
            assert(j<nrow(i) && !(seen&(1ull<<j)));seen|=1ull<<j;
        };
        for(int u=0;u<p.r;++u)mark(p.y[u]);
        assert(seen==p.dynamic);
        total+=p.r;
        for(int s=0;s<3;++s)for(int u=0;u<p.n;++u)mark(p.a[s][u]);
        assert(seen==(1ull<<nrow(i))-1);
        for(int j=0;j<nrow(i);++j){
            int t=z.start(i)+j;
            assert(z.row(t)==i && !z.stage(t));
            assert(z.role(t).blocks==1 && intercepted(z,t)==(expected_owner(i,j)>=0));
            int n=0;
            z.predecessors(t,[&](int p0){assert(z.publish(p0)==i);++n;});
            assert(n==1);
        }
        // Both possible observation orders with the last member absent.
        for(int s=0;s<3;++s){
            Channels c{};RegionCount cnt;Reader reader;
            std::atomic<int> high{z.start(i)+nrow(i)-1};
            c.open(i);
            assert(!reader.refresh<true>(z,c,high,cnt));
            assert(reader.take<true>(z,c,s,8,cnt).size==0);
            high.store(high.load()+1,rel);
            assert(reader.refresh<true>(z,c,high,cnt));
            assert(!reader.take<true>(z,c,s,0,cnt).size);
            int a=0,y=0;
            while(true){
                Batch b=reader.take<true>(z,c,s,2,cnt);
                if(!b.size)break;
                assert(b.row==i && b.size<=2);
                if(b.elastic){assert(!V3_STATIC || a==p.n);y+=b.size;}
                else {assert(y==0);a+=b.size;}
            }
            assert(a==(V3_STATIC?p.n:0));
            int ny=0;
            if(V3_YIELD)for(int u=0;u<p.r;++u)ny+=V3_CHOICE!=1 || ((u+i)%3==s);
            assert(y==ny);
            Channels empty{};reader.reset();
            assert(!reader.refresh<true>(z,empty,high,cnt));
        }
    }
    assert(total==69);
    for(int t=0;t<z.n;++t)if(z.row(t)<0)assert(!intercepted(z,t));
}
void stress(Shape z,int seed,unsigned &won,unsigned &lost){
    Channels c{};
    int filled[310]{},finished[22]{};
    std::array<std::atomic<int>,310> visits;
    for(auto &a:visits)a.store(0);
    std::atomic<int32_t> high{0};
    Byte control{0};
    std::array<int,22> order{};
    for(int i=0;i<22;i++)order[i]=i;
    std::shuffle(order.begin(),order.end(),std::mt19937(seed));
    RegionCount cnt[3]{};
    std::atomic<int> ready_n{0};std::atomic<bool> go_n{false};
    auto worker=[&](int s){
        RegionCount &num=cnt[s];
        Reader reader;
        ++ready_n;
        while(!go_n.load(acq))std::this_thread::yield();
        int rounds=0;
        while((reader.retired_y&reader.retired_a)!=row_mask){
            assert(++rounds<5000000);
            if(!reader.refresh<true>(z,c,high,num)){
                std::this_thread::yield();continue;
            }
            int room=(seed+rounds+s)%9;
            auto b=reader.take<true>(z,c,s,room,num);
            assert(b.size<=room && b.size<=2);
            if(!b.size)continue;
            for(int k=0;k<b.size;k++){
                int t=k?b.t1:b.t0;
                assert(t>=0 && t<z.n && b.row==z.row(t));
                assert(finished[b.row]==b.row+1 && filled[t]==t+1);
                assert(filled[z.start(b.row)+nrow(b.row)-1]==z.start(b.row)+nrow(b.row));
                int owner=expected_owner(b.row,t-z.start(b.row));
                assert(owner==s || owner==3);
                assert(intercepted(z,t) && visits[t].fetch_add(1)==0);
            }
        }
    };
    auto writer=[&](){
        while(!go_n.load(acq))std::this_thread::yield();
        for(int t=0;t<z.n;t++){
            filled[t]=t+1;
            if((t+seed)%7==0 || t+1==z.n){
                publish_prefix(high,control,t+1);
                if(seed%3==1)std::this_thread::yield();
            }
        }
    };
    std::thread a(worker,0),b(worker,1),d(worker,2),w(writer);
    while(ready_n.load()!=3)std::this_thread::yield();
    go_n.store(true,rel);
    for(int i:order){
        finished[i]=i+1;
        c.open(i);
        if(seed%2)std::this_thread::yield();
    }
    a.join();b.join();d.join();w.join();
    unsigned n=0,m=0,x=0,y=0;
    for(auto &cc:cnt){n+=cc.a;m+=cc.y;x+=cc.won;y+=cc.lost;}
    assert(n==186*V3_STATIC && m==69*V3_YIELD);
    assert(y<=2*x && (V3_CHOICE==1 || !V3_YIELD ? x==0:x>=40 && x<=69));
    won+=x;lost+=y;
    for(int t=0;t<z.n;++t)assert(visits[t].load()==int(intercepted(z,t)));
}
}
int main(){
    unsigned n=0,won=0,lost=0;
    for(Shape z: {Shape{293,0},Shape{309,1},Shape{309,2},Shape{289,3},Shape{309,4},Shape{309,5}}){
        exact(z);
        for(int j=0;j<12;++j){stress(z,j,won,lost);++n;}
    }
    std::printf("REGION PASS static=%d elastic=%d choice=%d channels=%zu reader=%zu races=%u won=%u lost=%u\n",
                V3_STATIC,V3_YIELD,V3_CHOICE,sizeof(Channels),sizeof(Reader),n,won,lost);
}
