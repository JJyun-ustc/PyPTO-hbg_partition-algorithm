// SPDX-License-Identifier: Apache-2.0
// Link the actual diagnostic helper, substituting only the clock and affinity reader.
#include "host_build_graph/types.h"
#include "host_build_graph/graph_execution.h"
#include "host_build_graph/v3_observe.h"
#include <array>
#include <cassert>
#include <cstdio>
#include <pthread.h>
#include <thread>
static pthread_key_t identity;
int32_t platform_aicpu_affinity_thread_idx(){
    return int(reinterpret_cast<intptr_t>(pthread_getspecific(identity)))-1;
}
static std::atomic<uint64_t> stamp{100};
uint64_t get_sys_cnt_aicpu(){return ++stamp;}
void exercise(int tid){
    assert(!pthread_setspecific(identity,reinterpret_cast<void*>(uintptr_t(tid+1))));
    assert(hbgdiag::enabled(tid) && !hbgdiag::enabled((tid+1)%6));
    assert(!hbgdiag::enabled(-1) && !hbgdiag::enabled(6));
    hbgdiag::start(tid);
    auto &m=hbgdiag::local();
    assert(&m==&hbgdiag::cpu[tid]);
    for(unsigned j=1;j<=100;++j)m.observe(j==100?2048:j);
    assert(m.rank(50)==50 && m.rank(95)==95 && m.rank(100)==1024 && m.over==1 && m.pmax==2048);
    int n=V3_CUT>=2?309:V3_CUT==1?309:V3_SPLIT?293:277;
    int g=6+tid;
    ChipTaskStorage slot{};
    slot.task.task_id=TaskId::make_global(g);
    int starts[311]{};uint16_t prior[310]{};
    for(int j=1;j<=n;j++){
        starts[j]=j-1;
        prior[j-1]=j-1;
    }
    GraphExecution e{};e.task_count=n;
    e.outer_slot=&slot.slot;
    slot.slot.graph_context=&e;
    e.fanin_offsets=starts;e.fanin_indices=prior;
    assert(hbgdiag::id(e)==g);
    auto &r=hbgdiag::of(slot.slot);
    for(int t=0;t<n;++t){
        hbgdiag::prefix(e,t,t+1);
        hbgdiag::resolved(e,t);
    }
    assert(r.p[0] && r.d[0]==0 && r.p[7] && m.bad==0);
    for(int k=1;k<8;++k){
        int id=hbgdiag::inside(n,k);
        assert(id<n && id>0 && r.p[k]>r.d[k] && r.d[k]==hbgdiag::done[g][id-1]);
    }
    assert(hbgdiag::inside(8,6)==-1);
    m.at(64);m.at(-1);
    assert(m.bad==2);
    hbgdiag::start(tid);
    assert(m.bad==0 && m.pmax==0 && m.at(g).p[0]==0);
}
int main(){
    assert(!pthread_key_create(&identity,nullptr));
    for(int i=0;i<16;++i){
        std::array<std::thread,6> workers;
        for(int j=0;j<6;++j)workers[j]=std::thread(exercise,j);
        for(auto &w:workers)w.join();
    }
    assert(!pthread_key_delete(identity));
    std::printf("OBSERVER PASS iterations=16 streams=6 points=8 bytes=%zu\n",sizeof(hbgdiag::Measuring));
}
