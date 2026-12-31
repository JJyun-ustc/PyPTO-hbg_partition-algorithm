// SPDX-License-Identifier: Apache-2.0
#pragma once
#include "host_build_graph/v3_control.h"
namespace hbg3 {
static_assert(V3_DIAG==7 && (V3_PREP==3 || V3_PREP==5) && V3_TAIL==0);
// The work result is an argument. It must be complete before the sink runs.
// Never close the phase pool of a worker other than this role's owner.
template<class Sink> inline int close_materialization_stream(int tid,bool observed,int result,Sink sink) {
    if(observed && is_materializer(tid))sink(tid);
    return result;
}
}  // namespace hbg3
