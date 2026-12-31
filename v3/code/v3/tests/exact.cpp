// SPDX-License-Identifier: Apache-2.0
// The two functions are private to graph_execution.cpp. Compile that implementation
// unaltered into the host test TU and discard unrelated sections at link time.
#include "host_build_graph/device/graph_execution.cpp"
#include <array>
#include <cassert>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <thread>

[[noreturn]] void assert_impl(const char *what,const char *file,int line) {
    std::fprintf(stderr,"assertion %s at %s line %d\n",what,file,line);
    std::abort();
}

namespace {
struct Local {
    std::array<int32_t,310> in{},out{};
    std::array<uint16_t,600> parents{},children{};
    std::array<uint8_t,309> plans{};
    GraphExecution e{};
    explicit Local(Graph g){
        assert(g.task_count<=309 && g.edge_count<=600);
        e.task_count=g.task_count;
        e.edge_count=g.edge_count;
        e.fanin_offsets=in.data();
        e.fanout_offsets=out.data();
        e.fanin_indices=parents.data();
        e.fanout_indices=children.data();
        e.hds_plans=plans.data();
    }
    void compare(const Local &b){
        assert(in==b.in && out==b.out && parents==b.parents && children==b.children);
        assert(plans==b.plans);
        assert(e.v3_root_count==b.e.v3_root_count && e.v3_root_count>0);
        assert(!std::memcmp(e.v3_roots,b.e.v3_roots,sizeof(e.v3_roots)));
    }
};

static void check(const hbg_exact::Ref &ref,uint64_t key,bool exhaustive) {
    constexpr unsigned H=sizeof(GraphImageHeader);
    Graph g{};
    auto *head=reinterpret_cast<unsigned char*>(&g);
    std::memcpy(head+8,ref.data,sizeof(Graph)-8);
    g.graph_key=key;
    assert(g.task_count==ref.n && g.off_tensors==ref.bytes+8);
    assert(g.total_bytes>g.off_tensors && g.total_bytes<150000);
    std::vector<std::byte> bytes(H+g.total_bytes);
    auto *image=bytes.data()+H;
    GraphImageHeader hdr{};
    hdr.magic=GRAPH_DEFINITION_OBJECT_MAGIC;
    hdr.definition_bytes=g.total_bytes;
    hdr.graph_key=key;
    std::memcpy(bytes.data(),&hdr,H);
    std::memcpy(image,&key,8);
    std::memcpy(image+8,ref.data,ref.bytes);
    GraphImageView view{bytes.data(),uint32_t(bytes.size())};
    GraphImageValue o{};
    assert(graph_definition_decode_framed(view,H,&o));
    Local fast(g),slow(g);
    assert(bind_graph_topology_slow(slow.e,view,o) && !slow.e.v3_certified);
    assert(bind_graph_topology(fast.e,view,o) && fast.e.v3_certified);
    fast.compare(slow);
    auto wrong=view;
    --wrong.bytes;
    GraphImageValue truncated{};
    assert(!graph_definition_decode_framed(wrong,H,&truncated));
    assert(!hbg_exact::matches(wrong,o,ref));
    auto changed=o;
    changed.image_offset=UINT32_MAX-8;
    assert(!hbg_exact::matches(view,changed,ref));
    if(exhaustive){
        for(unsigned i=8;i<g.off_tensors;i++){
            image[i]^=std::byte{1};
            assert(!hbg_exact::matches(view,o,ref));
            image[i]^=std::byte{1};
        }
    }
    // A tensor is still checked during materialization, outside this certificate.
    image[g.off_tensors]^=std::byte{8};
    assert(hbg_exact::matches(view,o,ref));
    image[g.off_tensors]^=std::byte{8};
    // A slow-path legal change in padding keeps the full bind valid.
    assert(offsetof(Graph,off_predicates)+sizeof(g.off_predicates)<sizeof(Graph));
    image[sizeof(Graph)-1]^=std::byte{8};
    assert(graph_definition_decode_framed(view,H,&o));
    Local fallback(g);
    assert(bind_graph_topology(fallback.e,view,o) && !fallback.e.v3_certified);
    fallback.compare(slow);
    image[sizeof(Graph)-1]^=std::byte{8};
    // The key is excluded from structural equality but checked by the frame.
    image[0]^=std::byte{4};
    assert(!graph_definition_decode_framed(view,H,&o));
    image[0]^=std::byte{4};
    assert(graph_definition_decode_framed(view,H,&o));
    for(auto bad:{g.off_fanin_offsets,g.off_fanout_offsets,g.off_root_indices,g.off_sub_task_offsets}){
        Local invalid(g);
        auto z=image[bad];
        image[bad]=std::byte{255};
        assert(!bind_graph_topology(invalid.e,view,o) && !invalid.e.v3_certified);
        image[bad]=z;
    }
}
}  // namespace

int main(){
    unsigned walked=0,objects=0;
    for(const auto &r:hbg_exact::refs){
        check(r,193,true);
        walked+=r.bytes;
        ++objects;
    }
    std::array<std::thread,6> readers;
    for(unsigned id=0;id<6;++id)readers[id]=std::thread([id]{
        for(const auto &r:hbg_exact::refs)check(r,899+id,false);
    });
    for(auto &t:readers)t.join();
    assert(!hbg_exact::lookup(-1) && !hbg_exact::lookup(310));
    std::printf("EXACT PASS objects=%u faults=%u readers=6\n",objects,walked);
}
