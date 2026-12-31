// The exact production Graph boundary, allocation and cache lookup. No NPU access.
#include "host_build_graph/types.h"
#include "host_build_graph/v3_archive.h"
#include <cassert>
#include <cstdio>
#include <thread>
#include <array>
#include <vector>
using simpler::hbg::Tensor;
int main() {
    // A fixed callable owns a slot. Other callables and phases have disjoint slots.
    hbg3::Archive slot(1),another(2);
    std::array<uint8_t,1024> data{},other{};
    uint32_t shape[2]={8,8};
    Tensor a{},b{};
    a.init_external(data.data(),data.size(),shape,2,DataType::BFLOAT16,0);
    b=a;
    b.start_offset=128;
    Graph def{};
    def.graph_key=17; def.total_bytes=sizeof(Graph); def.boundary_tensor_count=2;
    GraphTaskArgs args;args.v3_archive=&slot;
    args.add_input(a);args.add_inout(b);
    GraphBoundaryMatchInfo meta;
    for(int i=0;i<2;++i){
        auto m=graph_boundary_tensor_match_of(args.tensor(i).ref(),args.tag(i));
        m.alias_rep=0;
        meta.tensors.push_back(m);
    }
    auto request=[&](int scenario,uint64_t key){
        Tensor u=a,v=b;
        u.buffer.addr=v.buffer.addr=reinterpret_cast<uintptr_t>(other.data());
        int c=24,r=48;
        GraphTaskArgs q;q.v3_archive=&slot;
        switch(scenario){
        case 1: u.shapes[1]--;break;
        case 2: v.strides[0]++;break;
        case 3: u.buffer.size--; break;
        case 4: u.start_offset++;v.start_offset++;break;
        case 5: v.start_offset++;break;
        case 6: v.buffer.addr=a.buffer.addr;break;
        case 7: u.manual_dep=!u.manual_dep;break;
        case 8: v.is_contiguous=false;break;
        case 9: v.buffer.addr=0;break;
        case 10: c--;break;
        case 11: r--;break;
        case 12: q.v3_archive=&another;break;
        case 13: q.set_task_timing_slot(0);break;
        case 14: v.dtype=DataType::FLOAT32;break;
        case 15: q.add_scalar(7);break;
        case 16: q.reset();break;
        case 17: u.ndims=MAX_TENSOR_DIMS+1;break;
        }
        q.add_input(u);
        if(scenario==18)q.add_input(v);else q.add_inout(v);
        Graph restored{};
        GraphBoundaryMatchInfo match;
        bool asked=false;
        bool ok=slot.restore(q,key,match,c,r,[&](size_t n)->std::byte* {
            assert(!asked && n==sizeof(restored));
            asked=true;
            return scenario==19?nullptr:reinterpret_cast<std::byte*>(&restored);
        });
        if(ok)assert(asked && restored.graph_key==key && match.tensors.size()==2 && restored.boundary_tensor_count==2);
        else assert(restored.graph_key==0 && (!asked || scenario==19));
        return ok;
    };
    assert(!request(0,123));
    assert(slot.save(def,meta,24,48));
    assert(request(0,222));
    for(int i=1;i<=19;++i) assert(!request(i,i));
    auto too_big=def; too_big.total_bytes=256*1024+1;
    assert(!slot.save(too_big,meta,24,48));
    assert(!slot.save(def,meta,0,48));
    assert(!slot.save(def,meta,24,0));
    assert(request(0,301));
    auto s=slot.stats();
    assert(s.hit==2 && s.miss==20 && s.reject==3 && s.save==1);
    std::vector<std::thread> workers;
    for(int j=0;j<6;++j) workers.emplace_back([&,j](){
        for(uint64_t i=0;i<512;++i){
            if(j==0)assert(slot.save(def,meta,24,48));
            else assert(request(0,1000*(j+1)+i));
        }
    });
    for(auto &w: workers) w.join();
    s=slot.stats();
    assert(s.hit==2562 && s.save==513 && s.moved==sizeof(Graph)*(s.hit+s.save));
    std::printf("V3 ARCHIVE PASS save=%u hit=%u miss=%u reject=%u moved=%llu\n",
                s.save,s.hit,s.miss,s.reject,(unsigned long long)s.moved);
}
