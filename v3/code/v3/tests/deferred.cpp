// SPDX-License-Identifier: Apache-2.0
#include "host_build_graph/device/graph_execution.cpp"
#if !(V3_PASS & 32)
// Only synthetic test data from the enrolled three encodings, never linked
// into an uncertified device build.
#include "../revisions/ZWE/src/common/host_build_graph/v3_exact_data.h"
#endif
#include <atomic>
#include <cassert>
#include <cstdlib>
#include <cstring>
#include <vector>
#include <thread>
#include <cstdio>

[[noreturn]] void assert_impl(const char *what,const char *file,int line) {
    std::fprintf(stderr,"assertion %s at %s line %d\n",what,file,line);
    std::abort();
}
namespace {
constexpr uint32_t H=sizeof(GraphImageHeader);
struct Outer {
    ChipTaskStorage chip{};
    GraphExecution e{};
    int32_t fwd[310]{},rev[310]{};
    uint16_t fi[600]{},ri[600]{};
    uint8_t plans[309]{};
    Outer(const Graph &g){
        assert(g.task_count<=309 && g.edge_count<=600);
        chip.slot.task_kind=TaskKind::GRAPH;
        chip.task.graph_definition_offset=H;
        chip.slot.graph_context=&e;
        e.outer_slot=&chip.slot;
        e.definition_offset=H;
        e.task_count=g.task_count;
        e.edge_count=g.edge_count;
        e.fanin_offsets=fwd;
        e.fanout_offsets=rev;
        e.fanin_indices=fi;
        e.fanout_indices=ri;
        e.hds_plans=plans;
    }
    GraphExecution *link(const GraphImageView &view,GraphExecution *prior=nullptr){
        return graph_execution_bind_later(chip.slot,view,prior);
    }
};
void probe(const hbg_exact::Ref &r,unsigned number) {
    Graph g{};
    std::memcpy(reinterpret_cast<char*>(&g)+8,r.data,sizeof(g)-8);
    g.graph_key=687+number;
    std::vector<std::byte> b(H+g.total_bytes);
    GraphImageHeader h{};
    h.magic=GRAPH_DEFINITION_OBJECT_MAGIC;
    h.graph_key=g.graph_key;
    h.definition_bytes=g.total_bytes;
    std::memcpy(b.data(),&h,H);
    std::memcpy(b.data()+H,&g.graph_key,8);
    std::memcpy(b.data()+H+8,r.data,r.bytes);
    GraphImageView view{b.data(),uint32_t(b.size())};
    Outer x(g),y(g),z(g),w(g);
    int attempted=7;
    assert(graph_execution_materialize_slice(x.chip.slot,x.e,view,4,&attempted)==GraphMaterializeResult::INVALID);
    assert(attempted==0 && !x.e.v3_bound && x.e.published_tasks==0);
    assert(x.link(view)==&x.e && x.e.v3_bound && !x.e.v3_reused);
    assert(!x.link(view));
    assert(x.e.fanin_offsets[g.task_count]==g.edge_count && x.e.v3_root_count==g.root_count);
    assert(y.link(view,&x.e)==&y.e && y.e.v3_bound && y.e.v3_reused);
    assert(y.e.fanin_offsets==x.e.fanin_offsets && y.e.fanout_indices==x.e.fanout_indices);
    assert(y.e.v3_root_count==g.root_count && !std::memcmp(x.e.v3_roots,y.e.v3_roots,sizeof(x.e.v3_roots)));
    assert(y.e.hds_dep_state==nullptr && &y.e.control!=&x.e.control);
    assert(z.link(view,&w.e)==&z.e && !z.e.v3_reused);
    x.e.definition_offset=H+8;
    assert(w.link(view,&x.e)==&w.e && !w.e.v3_reused);
    x.e.definition_offset=H;
    Outer wrong(g);
    auto short_view=view;
    --short_view.bytes;
    assert(!wrong.link(short_view,&x.e) && !wrong.e.v3_bound);
    wrong.chip.task.graph_definition_offset=H+4;
    assert(!wrong.link(view,&x.e));
    wrong.chip.task.graph_definition_offset=H;
    wrong.e.published_tasks=1;
    assert(!wrong.link(view));
    wrong.e.published_tasks=0;
    b[H+g.off_fanin_offsets]=std::byte{19};
    assert(!wrong.link(view) && !wrong.e.v3_bound && wrong.e.published_tasks==0);
    b[H+g.off_fanin_offsets]=std::byte{};
    assert(wrong.link(view) && wrong.e.v3_bound);
    // Destroy the view. Both the owning and aliasing execution still have a
    // valid copy in the graph arena and independent publication state.
    std::fill(b.begin(),b.end(),std::byte{127});
    assert(y.e.fanin_offsets[g.task_count]==g.edge_count && x.e.fanout_offsets[0]==0);
    graph_execution_signal_external_ready(y.e);
    assert(graph_execution_external_ready(y.e) && !graph_execution_external_ready(x.e));
}
}
int main(){
    static_assert(V3_PASS & 64);
    std::thread t[6];
    for(unsigned j=0;j<6;j++)t[j]=std::thread([j]{
        for(const auto &ref:hbg_exact::refs)probe(ref,j);
    });
    for(auto &a:t)a.join();
    puts("DEFER PASS eager=0 readers=6 definitions=3 rejected-before-publish");
}
