// SPDX-License-Identifier: Apache-2.0
#include "host_build_graph/v3_terminal_receipt.h"
#include <cassert>
#include <algorithm>
#include <vector>
#include <cstring>
namespace test_ic {
using namespace v3_terminal;
struct T {
    struct { uint64_t addr, size; } buffer;
    unsigned ndims, shapes[2], start_offset;
};
static int check() {
    uint64_t src=0x1923200;
    for (unsigned x=0;x<512;x++) {
        Range g{src+x,src+x+28160};
        const uint64_t off=(g.meta+4096+127)&~uint64_t(127);
        assert(off>=g.meta+4096 && off%128==0 && g.valid(src,80000000,g.meta,g.workspace+kWorkspace));
        assert(!g.valid(src,80000000,g.meta,g.workspace+kWorkspace-1));
        assert(!g.valid(src,80000000,g.meta+1,g.workspace+kWorkspace));
        assert(!g.valid(src,UINT64_MAX,g.meta,g.workspace+kWorkspace));
        T t[4]={{{g.meta,28160},1,{kMetadata,0},0},{{g.workspace,66133000},1,{kWorkspace,0},0},
                {{g.workspace+66133000,0},2,{16,5120},0},{{0,0},2,{16,5120},0}};
        assert(descriptors(t,g));
        t[1].start_offset=1;
        assert(!descriptors(t,g));
        std::array<bool, 144> slots{};
        for(uint64_t l=0;l<40;l++) for(unsigned cube=0;cube<24;cube++) for(unsigned h=0;h<3;h++) {
            const uint64_t base=l*688ull*8*128*128;
            if(base!=stride*9 && base!=stride*39)continue;
            unsigned row=(base==stride*9 ? 0 : 72)+3*cube+h;
            assert(row<slots.size() && !slots[row]);
            slots[row]=true;
            uint64_t last=off+128*(row+1);
            assert(last<=g.meta+kMetadata);
        }
        assert(std::all_of(slots.begin(),slots.end(),[](bool ok){return ok;}));
    }
    Words ref{};
    uint64_t origin[2]{};
    assert(!validate(ref,origin));
    for (unsigned i=0;i<144;i++) {
        uint64_t *p=ref.data()+16*i;
        for(unsigned k=0;k<12;k++)p[k]=77+33*i+2*k;
        p[12]=pieces;p[13]=(i<72?9:39)*stride;p[14]=i%72;p[15]=0x3ac70100u+i/72;
    }
    assert(validate(ref,origin) && origin[0]==77 && origin[1]==77+33*72);
    for (unsigned i=0;i<144;i++) {
        for(int k=0;k<16;k++){
            Words bad=ref;
            bad[16*i+k]^=UINT64_C(1)<<60;
            assert(!validate(bad,origin));
        }
    }
    puts("INSIDE PASS lanes=144 bad=2304 alignments=512 epochs=2");
    return 0;
}
[[maybe_unused]] static const int ready=check();
}
#include "run_r1.cpp"
