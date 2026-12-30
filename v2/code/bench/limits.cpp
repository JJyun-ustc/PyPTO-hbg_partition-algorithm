/*
 * Copyright (c) PyPTO Contributors.
 * This program is free software, you can redistribute it and/or modify it under the terms and conditions of
 * CANN Open Software License Agreement Version 2.0 (the "License").
 * Please refer to the License for details. You may not use this file except in compliance with the License.
 * THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED,
 * INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY, OR FITNESS FOR A PARTICULAR PURPOSE.
 * See LICENSE in the root of the software repository for the full text of the License.
 * -----------------------------------------------------------------------------------------------------------
 */

#include <cassert>
#include <iostream>
#include <memory>
#include "host_build_graph/host/elastic_archive.h"
#include "host_build_graph/host/elastic_compiler.h"
using namespace simpler::hbg::elastic;

int main() {
    Model model{Phase::Steady, std::vector<Node>(1)};
    std::vector<ir_detail::Row> rows(1);
    const size_t baseline=ProgramCache::signature(model,rows,0).size();
    assert(baseline>0);
    for (int diff=-1;diff<=1;++diff) {
        const unsigned words=128*1024+diff, bytes=512*1024+diff;
        rows[0].signature.resize(words-baseline);
        auto k=ProgramCache::signature(model,rows,0);
        assert(k.empty()==(diff>0));
        for (bool size_limit : {false,true}) {
            ProgramCache cache;
            ProgramCache::Key key(size_limit?32:words,123);
            std::vector<std::byte> in(size_limit?bytes:32,std::byte{13}),out;
            cache.remember(ProgramCache::Key(key),in);
            assert(cache.lookup(key,out)==(diff<=0));
            if (diff<=0) assert(out==in);
        }
        auto archive=std::make_unique<Archive>();
        GraphBoundaryMatchInfo match{};
        match.phase=Phase::Steady;
        std::vector<std::byte> buf(words);
        auto &g=*new(buf.data()) Graph{};
        g.elastic_bytes=words-sizeof(Graph);
        g.total_bytes=words;
        assert(archive->save(g,match,24,48)==(diff<=0));
        GraphExecutionStorageLayout layout{};
        assert(graph_execution_storage_layout(309,947,607,589,&layout,kImageLimit+diff)==(diff<=0));
        std::cout<<"CAPACITY mode="<<v2::policy()<<" archive="<<words<<" cache_words="<<words
                 <<" cache_bytes="<<bytes<<" layout_image="<<kImageLimit+diff
                 <<" expected_accept="<<(diff<=0)<<" PASS\n";
    }
    std::cout<<"ABI graph="<<sizeof(Graph)<<" execution="<<sizeof(GraphExecution)
             <<" slot="<<sizeof(ChipTaskStorage)<<" align="<<alignof(ChipTaskStorage)
             <<" tensor="<<sizeof(simpler::hbg::Tensor)<<" state="<<sizeof(State)
             <<" taskState="<<sizeof(std::atomic<ChipTaskState>)<<" extra8="<<extra_bytes(8)
             <<" bind="<<sizeof(std::atomic<uint32_t>)<<" image="<<sizeof(Image)
             <<" header="<<sizeof(Header)<<" template="<<sizeof(Templates)<<"\n";
}
