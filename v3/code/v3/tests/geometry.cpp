// SPDX-License-Identifier: Apache-2.0
// CPU diagnostic. Replay the actual prebuilt orchestration DSO with synthetic,
// disjoint external buffer descriptors. There are no tensor values or NPU API calls.
#include "host_build_graph/host/orchestrator.h"
#include "host_build_graph/host/graph_host_state.h"
#include "host_build_graph/host/graph_recorder_pool.h"
#include "host_build_graph/host/orch_ops.h"
#include "host_build_graph/runtime_core.h"
#include "host_build_graph/runtime_types.h"
#include "host_build_graph/shared_memory.h"
#include "host_build_graph/graph.h"
#include "v3_layout.h"
#include <cstdio>
#include <cstring>
#include <cassert>
#include <array>
#include <algorithm>
#include <dlfcn.h>
#include <fstream>
#include <map>
#include <string>
#include <memory>
#include <cstdlib>
#include <string_view>
using VTensor=simpler::hbg::Tensor;
int main(int argc,char **argv) {
    assert(argc==5);
    const auto ext=std::strtoul(argv[2],nullptr,10);
    const auto capacity=std::strtoul(argv[3],nullptr,10);
    assert((ext==0 || ext==1) && (capacity==256 || capacity==16384));
    const std::string prefix=argv[4];
    auto *dso=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);
    if(!dso){std::fprintf(stderr,"DSO load %s\n",dlerror());return 1;}
    const auto enter=reinterpret_cast<void(*)(const ChipTaskArgs&)>(dlsym(dso,"aicpu_orchestration_entry"));
    const auto bind=reinterpret_cast<void(*)(OrchContext*)>(dlsym(dso,"framework_bind_orch_context"));
    const auto finish=reinterpret_cast<void(*)()>(dlsym(dso,"framework_finish_orch"));
    assert(enter && bind && finish);
    assert(graph_recorder_prewarm());
    constexpr auto layout=simpler::hbg::v3layout::qwen_decode_layout();
    std::array<VTensor,20> inputs{};
    ChipTaskArgs args;
    for(unsigned j=0;j<20;++j){
        auto &s=layout[j];
        uint64_t addr=0x1000000000ULL+(ext?39-j:j)*0x400000000ULL;
        uint32_t dims[2]={s.rows,s.columns};
        uint64_t n=uint64_t(s.rows)*(s.columns?s.columns:1);
        auto &t=inputs[j];
        t.init_external(reinterpret_cast<void*>(addr),n*get_element_size(s.type),dims,s.columns?2:1,s.type,0);
        assert(s.matches(t) && t.buffer.size<0x400000000ULL);
        args.add_input(t);
    }
    assert(args.tensor_count()==20);
    auto size=SharedMemoryHandle::calculate_size(capacity);
    void *memory=nullptr;
    assert(posix_memalign(&memory,4096,size)==0 && memory!=nullptr);
    std::unique_ptr<void,decltype(&std::free)> cleaner(memory,&std::free);
    auto segs=sm_layout::segment_offsets(capacity);
    std::memset(memory,0,segs.storage);
    OrchestratorState host{};
    assert(host.init(memory,reinterpret_cast<void*>(HEAP_VIRTUAL_BASE),MAX_HEAP_CAPACITY,capacity));
    SharedMemoryHandle handle;
    assert(handle.init(memory,size,capacity));
    GraphImageArena arena{};
    arena.object_prefix_bytes=sizeof(GraphImageHeader);
    arena.object_align=GRAPH_DEFINITION_OBJECT_ALIGN;
    auto state=make_graph_host_state(arena);
    assert(state);
    host.graph_host_state=state.get();
    host.total_cluster_count=24;
    host.total_aiv_count=48;
    OrchContext ctx{};
    ctx.orchestrator=&host;
    orch_bind_ops(&ctx);
    bind(&ctx);
    rt_scope_begin(&ctx);
    enter(args);
    rt_scope_end(&ctx);
    ctx.ops->graph_record_wait(&ctx);
    rt_orchestration_done(&ctx);
    assert(!host.is_fatal() && !state->any_recording());
    std::printf("CAPACITY %lu external=%lu tasks=%d mirror=%llu header=%llu fanins=%d tensors=%d scalars=%d definitions=%zu invocations=%zu heap=%llu\n",
        capacity,ext,host.task_allocator.active_count(),(unsigned long long)size,
        (unsigned long long)segs.storage,host.fanin_pool_cursor,host.tensor_pool_cursor,host.scalar_pool_cursor,
        state->definitions.size(),state->pending_uploads.size(),(unsigned long long)host.task_allocator.heap_used_bytes());
    std::map<uint64_t,size_t> names;
    for(const auto &entry:state->pending_uploads) {
        if(names.count(entry.graph_key))continue;
        const auto index=names.size();
        names.emplace(entry.graph_key,index);
        const auto &def=state->definitions.at(entry.graph_key);
        const auto *g=graph_record_definition(*state,def);
        assert(g && g->graph_key==entry.graph_key && g->total_bytes==def.bytes);
        assert(g->boundary_tensor_count==int(def.boundary_match_info.tensors.size()));
        const std::string id=prefix+std::to_string(index);
        std::vector<unsigned char> data(g->total_bytes);
        std::memcpy(data.data(),g,data.size());
        // The function identity may change with ASLR, so it cannot be part of this comparison.
        std::memset(data.data()+offsetof(Graph,graph_key),0,sizeof(g->graph_key));
        std::ofstream raw(id+".img",std::ios::binary);
        raw.write(reinterpret_cast<const char*>(data.data()),data.size());
        raw.close();assert(raw);
        std::ofstream info(id+".key",std::ios::binary);
        for(const auto &t:def.boundary_match_info.tensors) {
            GraphBoundaryTensorMatch v{};
            v.buffer_size=t.buffer_size;v.start_offset=t.start_offset;
            std::copy_n(t.shapes,t.ndims,v.shapes);
            std::copy_n(t.strides,t.ndims,v.strides);
            v.alias_rep=t.alias_rep;v.ndims=t.ndims;v.tag=t.tag;
            v.dtype=t.dtype;v.manual_dep=t.manual_dep;v.is_contiguous=t.is_contiguous;
            info.write(reinterpret_cast<const char*>(&v),sizeof(v));
        }
        info.close();assert(info);
        std::printf("DEFINITION %zu tasks=%d edges=%d boundary=%d records=%d bytes=%u scalars=%d predicates=%d\n",
            index,g->task_count,g->edge_count,g->boundary_tensor_count,g->tensor_arg_count,g->total_bytes,
            g->boundary_scalar_count,g->predicate_count);
    }
    assert(!names.empty() && names.size()==state->definitions.size());
    finish();bind(nullptr);
    // DSO lives through recorder shutdown at process teardown.
    host.graph_host_state=nullptr;
    std::printf("GEOMETRY OBSERVED %zu\n",names.size());
}
