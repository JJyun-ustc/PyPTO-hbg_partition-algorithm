// SPDX-License-Identifier: Apache-2.0
#include "host_build_graph/v3_schema.h"
#include <algorithm>
#include <array>
#include <cassert>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <string>
#include <thread>
#include <random>
#include <vector>
using namespace hbg3;
namespace {
void responsibility(){
    unsigned normal=0,gated=0;
    for(bool ok:{false,true})for(bool drain:{false,true}){
        std::string order="AAAAAARR";
        do {
            Byte d{0},e{none};
            int a=0,r=0,delivery=0,rings=0;
            bool have=false,loaded=false,running=false;
            auto launch=[&](){
                if(e.load()==dispatched&&running&&!rings) ++rings;
            };
            for(char c:order){
                if(c=='R'){
                    if(r++==0) e.exchange(dispatched);
                    else {if(release_to_queue(d))++delivery;else launch();}
                    continue;
                }
                uint8_t x=none;
                switch(a++){
                case 0: loaded=e.compare_exchange_strong(x,staging); break;
                case 1: if(loaded&&!ok){x=staging;e.compare_exchange_strong(x,none);} break;
                case 2: have=loaded&&ok&&claim(d);break;
                case 3: have=have&&owned(d.load());break;
                case 4:
                    if(have){
                        if(e.load()==staging&&drain)d.fetch_or(armed);
                        else if(cancel_to_queue(d))++delivery;
                    }
                    break;
                case 5: if(d.load()&armed){running=true;d.fetch_or(complete);launch();}break;
                }
            }
            assert(delivery+rings==1 && e.load()==dispatched && (d.load()&ready));
            if(rings)assert((d.load()&(armed|complete))==(armed|complete));
            normal+=delivery;gated+=rings;
        }while(std::next_permutation(order.begin(),order.end()));
    }
    assert(normal+gated==112 && gated>0);
    printf("responsibility total=%u ordinary=%u gated=%u\n",normal+gated,normal,gated);
}
void bit_ownership(){
    for(int a=0;a<2;++a)for(int b=0;b<2;++b){
        std::string events="AAARR";
        do{
            Byte e{staging};
            std::atomic<uint64_t> bits{0};
            int p=0,r=0;bool late=false;
            uint64_t mask=a?(b?~uint64_t{0}:0x1041):0;
            uint64_t loc=0,remote=0;
            for(char c:events){
                if(c=='A'){
                    switch(p++){
                    case 0:bits.fetch_or(mask);break;
                    case 1:late=e.load()==dispatched;break;
                    case 2:if(late)loc=taken(bits,mask);break;
                    }
                }else if(!r++)e.exchange(dispatched);
                else remote=bits.exchange(0);
            }
            assert((loc|remote)==mask && !(loc&remote) && !bits.load());
        }while(std::next_permutation(events.begin(),events.end()));
    }
    Ticket slot;slot.reset(123);
    uint32_t t;uint64_t b;
    assert(!slot.take(b,t)&&!slot.offer(0)&&!slot.offer(65536));
    std::atomic<unsigned> posted{0},ack{0};
    constexpr unsigned N=30000;
    std::thread producer([&]{
        for(unsigned i=1;i<=N;i++){
            while(ack.load(acq)!=i-1)std::this_thread::yield();
            assert(slot.offer(i)&&!slot.offer(i+1));posted.store(i,rel);
        }
    });
    for(unsigned i=1;i<=N;i++){
        while(posted.load(acq)!=i)std::this_thread::yield();
        assert(slot.take(b,t)&&b==123&&t==i);
        ack.store(i,rel);
        if(!(i%32))std::this_thread::yield();
        assert(b==123&&t==i);
    }
    producer.join();
    assert(!slot.take(b,t));
    puts("ticket generations=30000 exclusive mask empty/full/late PASS");
}
void termination(){
    std::atomic<int32_t> q{0};
    for(int path=0;path<2;path++)for(int point=0;point<=72;++point){
        q.store(0);
        if(path==0){
            assert(!must_stage(q)&&!try_go(q));continue;
        }
        assert(try_go(q));
        int written=0;
        for(;written<point;++written){}
        assert(must_stage(q));
        for(;written<72;++written){}
        assert(written==72);
        for(int rung=0;rung<=72;rung++){
            // A RINGING owner must finish, no cancellation after the latch.
            int finish=rung;
            if(finish>0){while(finish<72)++finish;}
            assert(finish==0||finish==72);
            int witnesses=0;
            for(int c=0;c<72;++c){
                assert(!committed_seen(7,8,7,false));
                assert(!committed_seen(7,8,6,true));
                assert(committed_seen(7,8,8,false));
                assert(!committed_seen(8,-1,8,false));
                assert(committed_seen(8,-1,8,true));
                assert(committed_seen(7,8,7,true));
                witnesses+=committed_seen(7,8,7,c<rung);
            }
            assert(witnesses==rung);
        }
    }
    for(int i=0;i<240;++i){
        q.store(0);
        bool committed=false;
        std::thread leader([&]{committed=try_go(q);});
        bool join=must_stage(q);
        leader.join();
        assert(join==committed);
    }
    Quiesce gate;
    std::array<int,6> visible{};
    std::array<std::thread,6> t;
    for(int i=0;i<6;i++)t[i]=std::thread([&,i]{
        visible[i]=i+1;gate.arrive();
        while(!gate.all(6))std::this_thread::yield();
        for(int j=0;j<6;j++)assert(visible[j]==j+1);
        gate.checked();
        while(!gate.safe_to_exit(6))std::this_thread::yield();
    });
    for(auto &i:t)i.join();
    gate.isolate.store(true);
    assert(!gate.safe_to_exit(6));gate.reset();assert(!gate.all(6));
    puts("stop OPEN/GO/ABORT, 73x73 cut points, ACK/FIN, 240 races, all 6 arrivals PASS");
}
void queues(){
    Queue<unsigned> ring;
    std::atomic<bool> stop{false};
    ring.init(2048);
    unsigned x=0;
    for(int i=0;i<2048;++i)assert(ring.push(&x,stop));
    assert(!ring.push(&x,stop)&&ring.size()==2048);
    stop.store(true);
    assert(!ring.push(&x,stop));
    for(int i=0;i<2048;++i)assert(ring.pop()==&x);
    assert(!ring.pop());
    stop.store(false);
    constexpr unsigned N=200000;
    std::vector<unsigned> vec(N);
    std::thread writer([&]{
        for(unsigned i=0;i<N;++i){
            vec[i]=i*119;
            while(!ring.push(&vec[i],stop))std::this_thread::yield();
        }
    });
    for(unsigned i=0;i<N;++i){
        unsigned *p=nullptr;
        while(!(p=ring.pop()))std::this_thread::yield();
        assert(p==&vec[i]&&*p==i*119);
    }
    writer.join();assert(!ring.size());ring.destroy();
    // A legal release/acquire store-buffering execution can miss both on
    // distinct words. An acq_rel RMW chain on control forbids that outcome.
    // Exercise the actual prefix primitive with a racing external publisher.
    for(int it=0;it<480;it++){
        Byte control{0};
        std::atomic<int> prefix{0},cursor{0},roots{0};
        auto route=[&]{
            if(!(control.load(acq)&8))return;
            int n=prefix.load(acq);
            int start=route_range(cursor,n);
            for(int i=start;i<n;i++)if(i%13==0)roots.fetch_add(1,relaxed);
        };
        std::thread mat([&]{for(int n=1;n<=1024;n+=1+(it%7)){
            publish_prefix(prefix,control,n);route();}
            publish_prefix(prefix,control,1024);route();});
        control.fetch_or(8,both);route();mat.join();
        assert(cursor.load()==1024&&roots.load()==79);
    }
    puts("SPSC full cancellation wrap 200000 prefix races 480 PASS");
}
void topology(){
    int32_t in[]={0,0,0,2,3};
    uint16_t src[]={0,1,2};
    int32_t out[]={0,1,2,3,3};
    uint16_t dst[]={2,2,3},roots[]={0,1};
    auto test=[&]{return validate_csr(4,3,in,src,out,dst,2,roots);};
    assert(test());
    roots[1]=0;assert(!test());roots[1]=1;
    src[0]=2;assert(!test());src[0]=0;
    dst[1]=3;assert(!test());dst[1]=2;
    out[1]=2;src[1]=0;assert(!test());src[1]=1;out[1]=1;
    in[0]=1;assert(!test());in[0]=0;
    assert(test());
    std::mt19937 rng(20261230);
    for(int trial=0;trial<2048;trial++){
        int n=2+rng()%30;
        int32_t a[33]{},b[33]{};
        uint16_t ij[512]{},ji[512]{},r[32]{};
        int h=0,total=0,m=0;
        bool original[32][32]{};
        for(int j=0;j<n;++j){
            for(int i=0;i<j;++i)if((rng()%4==0)||(i==0&&j==1)){
                original[i][j]=true;ij[m++]=i;
            }
            a[j+1]=m;
            if(a[j]==m)r[h++]=j;
        }
        for(int i=0;i<n;++i){
            for(int j=0;j<n;++j)if(original[i][j])ji[total++]=j;
            b[i+1]=total;
        }
        assert(total==m && validate_csr(n,m,a,ij,b,ji,h,r));
        ji[rng()%m]=n;assert(!validate_csr(n,m,a,ij,b,ji,h,r));
    }
    assert(footprint(native_role(9),11,12,12,24,72,true));
    assert(!footprint(native_role(9),11,12,12,24,71,true));
    assert(!footprint(native_role(9),11,12,-1,24,72,true));
    int p=0;assert(append(0,1,2,p)&&!append(0,1,2,p)&&!append(1,2,2,p)&&append(1,1,2,p));
    assert(!append(2,INT32_MAX,INT32_MAX,p));
    puts("CSR 2048 DAGs all mutants rejected, shape and pools PASS");
}
void micro(){
    using clock=std::chrono::steady_clock;
    constexpr int n=400000;
    Byte ctrl{0};std::atomic<int> pos{0},published{0};
    auto a=clock::now();
    for(int j=1;j<=n;++j)publish_prefix(published,ctrl,j);
    auto b=clock::now();
    for(int j=1;j<=n;++j)assert(route_range(pos,j)==j-1);
    auto c=clock::now();
    assert(pos.load()==published.load()&&pos.load()==n);
    printf("host ns per op prefix=%.3f range=%.3f\n",
           std::chrono::duration<double,std::nano>(b-a).count()/n,
           std::chrono::duration<double,std::nano>(c-b).count()/n);
}
}
#if __has_include("host_build_graph/v3_control.h")
#include "host_build_graph/v3_control.h"
void controls(){
    std::mt19937 gen(182);
    uint64_t t=0;
    for(int step:{1,2,17,100,505,9600,9603}){
        for(int when=-2;when<105;++when){
            int calls=0,stops=0;
            auto now=[&](){auto k=t;t+=step;return k;};
            auto stop=[&](){return ++stops==1 && when==-2;};
            auto grant=[&](){return ++calls==when;};
            auto event=credit(now,stop,grant);
            assert(calls<=97);
            if(when==-2)assert(event==Credit::stopped && !calls);
            else if(when>0 && calls==when)assert(event==Credit::accepted);
            else assert(event==Credit::expired);
            if(step==1 && when==-1)assert(calls==97);
        }
    }
    for(auto duration:{1,5,32}){
        uint64_t before=t;
        backoff([&](){t+=duration;return t;});
        assert(t-before>=idle_ticks);
    }
    struct Waiter{Waiter *next_in_ed_publish_list;bool ready;};
    Waiter items[251];
    for(int j=0;j<251;++j)items[j]={j<250?items+j+1:nullptr,false};
    auto ptr=items;
    int count=0;
    while(ptr){
        int n=detach<8>(ptr,[&](Waiter *q){
            assert(!q->ready);
            q->next_in_ed_publish_list=items;
            q->ready=true;
            ++count;
        });
        assert(n==8 || !ptr);
    }
    assert(count==251);
    Pending q;
    for(int i=0;i<MAX_SUB;++i)q.enter(i,MAX_FANIN);
    int last[MAX_SUB]{};
    for(int r=1;r<=128*16;++r){
        for(int i=0;i<8;++i){
            int id=q.pick();
            assert(id>=0 && r>last[id] && r-last[id]<=128);
            last[id]=r;
            bool done=q.advance(id,[](int){return true;});
            if(done)q.retire(id);
        }
    }
    assert(q.active==0);
    uint64_t tests=0;
    for(int trial=0;trial<35;++trial){
        q.reset();
        std::fill(last,last+MAX_SUB,0);
        uint64_t alive=0;
        for(int r=1;r<1200;++r){
            for(int i=0;i<8 && q.seen<MAX_SUB;++i){
                int k=q.seen++;
                if(gen()%5){
                    last[k]=r-1;
                    q.enter(k,1+gen()%MAX_FANIN);
                    ++alive;
                }
            }
            int selected=std::min(q.active,8);
            for(int i=0;i<selected;++i){
                int id=q.pick();
                assert(id>=0 && id<q.seen && last[id]<r && r-last[id]<=128);
                last[id]=r;
                int before=q.cursor[id], reads=0;
                bool stale=gen()%8==0;
                bool done=!stale && q.advance(id,[&](int x){
                    assert(0<=x && x<before && x==before-1-reads);
                    ++reads;
                    return gen()%3!=0;
                });
                assert(reads<=8 && before>=q.cursor[id]);
                if(done || stale){q.retire(id);--alive;}
                ++tests;
            }
            assert(q.active==int(alive));
            for(int i=0;i<q.seen;++i)if((q.mask[i>>6]>>(i&63))&1)assert(r-last[i]<128);
        }
    }
    for(int mode=0;mode<5;++mode){
        int z=0,n=0;
        while(z<277){z+=quantum(mode,n==0);++n;}
        assert(n==(mode<2?70:10));
    }
    printf("CONTROL PASS credit probes<=97, pending scans=%llu, residual links=%d\n",(unsigned long long)tests,count);
}
#endif
#if __has_include("host_build_graph/v3_shape.h")
#include "host_build_graph/v3_shape.h"
void generated_graphs(){
    uint32_t seen=0;
    for(int cut=0;cut<=5;++cut){
        int nodes=0,certificates=0,sinks=0,blocks=0,tiles=0;
        for(int g=0;g<(cut>=2?41:40);++g){
            int n=cut==0?293:cut==1?309:g==0?8:g==40?289:309;
            nodes+=n;
            Shape z{n,cut};
            assert(z.ok());
            std::vector<int> in(n+1),out(n+1);
            std::vector<uint16_t> src,dst,roots;
            std::vector<std::vector<uint16_t>> reverse(n);
            int counters[22]{};
            bool ids[3][50]{};
            for(int t=0;t<n;++t){
                auto r=z.role(t);
                assert(r.lane>=0 && r.id>=3 && r.blocks>0);
                if(r.id==6 || r.id==9 || r.id==10){
                    int which=r.id==6?0:r.id-8;
                    for(int j=0;j<r.blocks;++j){
                        int k=z.mapped(t,j);++tiles;
                        assert(k>=0 && k<(which?10:50) && !ids[which][k]);
                        ids[which][k]=true;
                    }
                }
                z.predecessors(t,[&](int p){
                    assert(p>=0 && p<t);
                    src.push_back(p);reverse[p].push_back(t);
                });
                in[t+1]=src.size();
                if(in[t+1]==in[t])roots.push_back(t);
                int i=z.row(t);
                if(i>=0){
                    assert(!z.stage(t));
                    assert(in[t]+1==in[t+1] && z.publish(src.back())==i && t==z.start(i)+counters[i]);
                    ++counters[i];
                }
            }
            if(!z.prologue())for(int i=0;i<22;++i)assert(counters[i]==(i<5?34:5));
            for(int t=0;t<n;++t){
                dst.insert(dst.end(),reverse[t].begin(),reverse[t].end());out[t+1]=dst.size();
                if(reverse[t].empty() && cut>=4 && n!=289){++sinks;blocks+=z.role(t).blocks;}
            }
            if(cut>=4&&n!=289)++certificates;
            assert(validate_csr(n,int(src.size()),in.data(),src.data(),out.data(),dst.data(),roots.size(),roots.data()));
            assert(z.check(in.data(),src.data(),out.data()));
            if(!z.prologue()){
                auto id=in[z.down()];
                ++src[id];assert(!z.check(in.data(),src.data(),out.data()));--src[id];
                int t=z.dcr();out[t+1]=out[t]+int(z.sink(t));
                assert(!z.check(in.data(),src.data(),out.data()));
            }
            ++seen;
        }
        assert(tiles==70*40 && nodes==(cut==0?11720:cut==1?12360:12348));
        if(cut>=4)assert(sinks==708 && blocks==2920 && certificates==40);
    }
    // Two publishers account their own last batch. Only one may expose the certificate.
    for(int u=0;u<64;++u){
        std::atomic<int> left{2},issued{0};
        int state[2]={};
        auto publish=[&](int i){
            state[i]=i+1;
            if(left.fetch_sub(1,both)==1){
                assert(state[0]==1 && state[1]==2);
                ++issued;
            }
        };
        std::thread other(publish,u&1);publish(1-(u&1));other.join();
        assert(issued==1 && left==0);
    }
    printf("SHAPE PASS graphs=%u sink=708 blocks=2920 cert=40 publishers=64\n",seen);
}
#endif
int main(){
#if __has_include("host_build_graph/v3_shape.h")
    generated_graphs();
#endif
#if __has_include("host_build_graph/v3_control.h")
    controls();
#endif
    printf("layout queue=%zu head=%zu tail=%zu ticket=%zu pad=%zu align=%zu\n",sizeof(Queue<unsigned>),
           offsetof(Queue<unsigned>,head),offsetof(Queue<unsigned>,tail),sizeof(Ticket),sizeof(Pad<uint64_t>),alignof(Advisory));
    responsibility();bit_ownership();termination();queues();topology();micro();
    puts("HOST PROTOCOL PASS");
}
