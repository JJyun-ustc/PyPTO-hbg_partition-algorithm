// SPDX-License-Identifier: Apache-2.0
#include "host_build_graph/v3_flush.h"
#include <array>
#include <atomic>
#include <cassert>
#include <cstdio>
#include <thread>

namespace m_stream {
int exercise(){
    for(bool enabled:{false,true}){
        for(int rc:{0,-1,21}){
            std::thread threads[6];
            std::array<int,6> done{},flushed{};
            for(int t=0;t<6;t++)threads[t]=std::thread([&,t]{
                auto call=[&](){done[t]=431+t;return rc;};
                int observed=hbg3::close_materialization_stream(t,enabled,call(),[&](int owner){
                    assert(owner==t && done[owner]==431+t);
                    ++flushed[t];
                });
                assert(observed==rc);
            });
            for(auto &t:threads)t.join();
            for(int i=0;i<6;i++)assert(flushed[i]==int(enabled && (i==3 || (i==4 && V3_PREP==5))));
        }
    }
    std::printf("CLOSE PASS enabled=2 results=3 mode=%d\n",V3_PREP);
    return 0;
}
[[maybe_unused]] const int checked=exercise();
}
#include "ordered.cpp"
