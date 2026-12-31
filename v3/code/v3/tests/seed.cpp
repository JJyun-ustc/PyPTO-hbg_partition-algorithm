// SPDX-License-Identifier: Apache-2.0
// Test the linked, immutable 26-parameter image with real restore and fallback.
#include "host_build_graph/types.h"
#include "host_build_graph/v3_archive.h"
#include "host_build_graph/v3_seed.h"
#include <array>
#include <cassert>
#include <cstring>
#include <cstdio>
using simpler::hbg::Tensor;
using namespace hbg3;
int main(){
    static Archive slot(1,seed::program,seed::boundary), wrong(2,seed::program,seed::boundary);
    std::array<Tensor,26> inputs{};
    std::array<GraphBoundaryTensorMatch,26> layout{};
    std::memcpy(layout.data(),seed::boundary,sizeof(layout));
    static std::array<unsigned char,26> buffers{};
    GraphTaskArgs args;
    for(int i=0;i<26;++i){
        const auto &k=layout[i];
        auto &a=inputs[i];
        a.init_external(&buffers[k.alias_rep],k.buffer_size,k.shapes,k.ndims,k.dtype,0);
        a.start_offset=k.start_offset;
        if(k.tag==TensorArgType::INPUT)args.add_input(a);
        else{assert(k.tag==TensorArgType::INOUT);args.add_inout(a);}
    }
    struct Body {
        Graph g;
        std::array<unsigned char,sizeof(seed::program)-sizeof(Graph)> rest;
    };
    static Body body{};
    GraphBoundaryMatchInfo meta;
    int allocated=0;
    auto ask=[&](Archive &who,int c,int v){
        args.v3_archive=&who;
        return who.restore(args,0xf12,meta,c,v,[&](size_t n)->std::byte*{
            ++allocated;
            assert(n==sizeof(seed::program));
            return reinterpret_cast<std::byte*>(&body);
        });
    };
    assert(!ask(wrong,24,48));
    assert(!ask(slot,23,48)&&!ask(slot,24,46));
    for(int i=0;i<26;++i){
        auto before=inputs[i];
        inputs[i].start_offset++;
        assert(!ask(slot,24,48));
        inputs[i]=before;
        inputs[i].buffer.addr=inputs[(i+1)%26].buffer.addr;
        assert(!ask(slot,24,48));
        inputs[i]=before;
    }
    assert(allocated==0 && ask(slot,24,48));
    assert(allocated==1 && body.g.graph_key==0xf12 && meta.tensors.size()==26);
    body.g.graph_key=0;
    assert(!std::memcmp(&body,seed::program,sizeof(seed::program)));
    // A recorded replacement must evict the seed even with the same byte count.
    body.g.execution_storage_bytes+=8;
    assert(slot.save(body.g,meta,24,48));
    body.g.execution_storage_bytes=0;
    assert(ask(slot,24,48) && body.g.execution_storage_bytes==207482);
    auto q=slot.stats();
    assert(q.hit==2 && q.save==1 && q.miss==54 && allocated==2);
    puts("LINKED IMAGE PASS parameters=26 bytes=117620 relink=1 replace=1 mismatch=55");
}
