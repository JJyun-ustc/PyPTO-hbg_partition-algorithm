// SPDX-License-Identifier: Apache-2.0
#pragma once
// Diagnostics only. Indexed by the owner, no atomics or foreign observations.
namespace hbg_lane {
using Word=unsigned long long;
static_assert(sizeof(Word)==8);
struct alignas(128) Record {
    Word group[64][9]{};
    unsigned bad=0;
    void init(){
        for(auto &v:group)for(auto &w:v)w=0;
        bad=0;
    }
    void put(unsigned g,unsigned physical,unsigned block,unsigned lane){
        if(g>=64 || physical>=72 || block>=24 || lane>=3){++bad;return;}
        Word &w=group[g][physical>>3];
        unsigned bit=(physical&7)*8;
        if((w>>bit)&255){++bad;return;}
        w|=Word(1+3*block+lane)<<bit;
    }
    template<class Emit> void report(Emit emit) const{
        for(unsigned g=0;g<64;g++){
            const auto &r=group[g];
            Word any=0;
            for(auto w:r)any|=w;
            if(any)emit(g,r);
        }
    }
};
inline Record writers[3]{};
}
