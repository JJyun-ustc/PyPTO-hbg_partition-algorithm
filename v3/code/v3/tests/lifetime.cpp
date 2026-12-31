// SPDX-License-Identifier: Apache-2.0
// Exercise the actual map implementation. Stub only diagnostics, keep asserts fatal.
#include "host_build_graph/host/tensormap.h"
#include <cassert>
#include <cstdio>
#include <cstdlib>
#include <vector>
[[noreturn]] void assert_impl(const char *what,const char *file,int line) {
    std::fprintf(stderr,"assertion %s at %s line %d\n",what,file,line);
    std::abort();
}
extern "C" void unified_log_error(const char *, const char *,...){std::abort();}
int main(){
    using Entry=ChipTensorMapEntry;
    ChipTensorMap map{};
    size_t total=0;
    for(int n:{1,2,90,256,65536,65536,128,1}){
        assert(map.init(128,n,312));
        assert(map.free_entries()==n && map.pool_capacity()==n);
        auto *pool=map.entry_pool.get();
        int round=0;
        do{
            std::vector<Entry*> entries;
            for(int i=0;i<n;++i){
                Entry *v=map.new_entry();
                assert(v==&pool[i].value && uintptr_t(v)%64==0);
                assert(v->bucket_index==-1 && !v->next_in_bucket && !v->prev_in_bucket);
                assert(!v->next_in_task && !v->prev_in_task && !v->producer_task_id.is_valid());
                v->producer_task_id=TaskId::make_global(1);
                entries.push_back(v);
            }
            assert(!map.free_entries() && map.current_used()==n);
            for(int i=n-1;i>=0;--i){
                Entry *v=entries[i];v->bucket_index=i%128;
                map.buckets[v->bucket_index]=v;
                map.free_entry(*v);
                assert(!map.buckets[i%128]);
            }
            assert(map.free_entries()==n && !map.current_used());
            for(int i=0;i<n;++i){
                Entry *v=map.new_entry();
                assert(v==entries[i] && v->producer_task_id.is_valid() && v->bucket_index==-1);
            }
            map.reset();
            assert(!map.current_used() && map.entry_pool.get()==pool);
            assert(map.init(128,n,2) && map.task_entry_capacity==312 && map.entry_pool.get()==pool);
            total+=n;
        }while(++round<3);
    }
    std::printf("LIFETIME PASS full_capacity=65536 live=%zu reused=%zu\n",total,total);
}
