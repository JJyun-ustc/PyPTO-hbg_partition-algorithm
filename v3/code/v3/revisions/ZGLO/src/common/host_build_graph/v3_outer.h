// SPDX-License-Identifier: Apache-2.0
#pragma once
#include "host_build_graph/v3_config.h"
#ifndef V3_OUTER_HOST
#include "aicpu/device_time.h"
#include "common/unified_log.h"
#endif
namespace hbg_outer {
using U=unsigned long long;
static_assert(V3_DIAG==5 || V3_DIAG==6);
struct alignas(128) Record {
    U entry=0,seedStart=0,seedStop=0,begin=0,end=0,check0=0,check1=0,released=0;
    U fresh=0,reuse=0,abi=0,push=0,scan=0,direct=0,wake=0,early=0,fifo=0,print=0;
    int graphs=0,full=0,aliased=0,lines=0,added=0,arrivals=0,hung=0,immediate=0,
        eligible=0,queued=0,committed=0;
    U measured()const{return fresh+reuse+abi+push+scan+direct+wake+early;}
    bool valid()const{
        return entry<=seedStart && seedStart<=seedStop && seedStop<=begin && begin<=end &&
               end<=released && measured()<=end-begin && graphs==full+aliased && arrivals==hung+immediate;
    }
};
static_assert(sizeof(Record)%128==0);
inline Record local[6]{};
#ifndef V3_OUTER_HOST
inline U tick(){return get_sys_cnt_aicpu();}
inline void report(int n) {
    U start=local[0].entry;
    for(int j=1;j<n;++j)if(local[j].entry<start)start=local[j].entry;
    for(int j=0;j<n;++j){
        const auto &r=local[j];
        LOG_INFO("[V3-outer-time] tid=%d entry=%llu seedStart=%llu seedStop=%llu begin=%llu end=%llu released=%llu valid=%d",
                 j,r.entry-start,r.seedStart-start,r.seedStop-start,r.begin-start,r.end-start,r.released-start,int(r.valid()));
        LOG_INFO("[V3-outer-op] tid=%d fresh=%llu reuse=%llu abi=%llu push=%llu scan=%llu direct=%llu wake=%llu early=%llu",
                 j,r.fresh,r.reuse,r.abi,r.push,r.scan,r.direct,r.wake,r.early);
        LOG_INFO("[V3-outer-n] tid=%d graphs=%d full=%d alias=%d lines=%d added=%d arrivals=%d hung=%d immediate=%d eligible=%d queued=%d",
                 j,r.graphs,r.full,r.aliased,r.lines,r.added,r.arrivals,r.hung,r.immediate,r.eligible,r.queued);
        if(j==n-1)LOG_INFO("[V3-outer-check] tid=%d lo=%llu hi=%llu fifo=%llu print=%llu committed=%d",
                 j,r.check0-start,r.check1-start,r.fifo,r.print,r.committed);
    }
}
#endif
}  // namespace hbg_outer
