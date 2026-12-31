// SPDX-License-Identifier: Apache-2.0
#pragma once
#include "v3_rows.h"

namespace hbg3 {
static_assert(V3_SPLIT && (V3_STATIC || V3_YIELD), "requires the single-block row graph");
constexpr uint32_t front_mask=(1u<<5)-1, row_mask=(1u<<22)-1;
constexpr int nrow(int i){return i<5?34:5;}
inline bool intercepted(Shape z,int t){
    int i=z.row(t);
    if(i<0)return false;
    if constexpr(V3_STATIC && V3_YIELD)return true;
    return ((program[i].dynamic>>(t-z.start(i)))&1)?bool(V3_YIELD):bool(V3_STATIC);
}
// The graph arena promises alignment for ChipTaskStorage, never demand 128 B.
// Space the actual atomic words 128 B apart with a half-line guard at each end.
struct WordCell {
    uint8_t begin[64];
    std::atomic<uint32_t> word{0};
    uint8_t end[60];
};
static_assert(sizeof(WordCell)==128 && offsetof(WordCell,word)==64);
struct Channels {
    WordCell rows;
    WordCell cursors[22];
    // Only P calls open after the predecessor's final FIN has been observed.
    void open(int i){
        uint32_t prev=rows.word.load(relaxed);
        rows.word.store(prev|(1u<<i),rel);
    }
};
static_assert(sizeof(Channels)==2944);
struct Batch {int size,t0,t1,row;bool elastic;};
struct RegionCount {
    unsigned polls=0,empty=0,miss=0,high_reads=0,scans=0,reads=0,won=0,lost=0;
    unsigned a=0,y=0,spent=0,unavailable=0,passes=0,pending=0;
};
// This object lives on one S's stack. No state is ever shared across launches.
struct alignas(64) Reader {
    uint32_t retired_a=0,retired_y=0,visible=0;
    uint8_t a[22]{},y[22]{},head[4]{};
    int high=0;
    void reset(){*this=Reader{};}
    template<bool Observe>
    bool refresh(Shape z,const Channels &c,const std::atomic<int32_t>&published,RegionCount &cnt){
        if constexpr(Observe)++cnt.polls;
        uint32_t mask=c.rows.word.load(acq);
        if constexpr(!V3_STATIC)retired_a=row_mask;
        if constexpr(!V3_YIELD)retired_y=row_mask;
        mask&=~(retired_a&retired_y);
        if(!mask){
            if constexpr(Observe)++cnt.empty;
            visible=0;
            return false;
        }
        if(high<z.dcr()){
            if constexpr(Observe)++cnt.high_reads;
            high=published.load(acq);
            if(high<z.dcr()){
                // Each interval is contiguous and does not wrap.
                int n=high<z.gu()?0:high<z.down()?(high-z.gu())/34:5+(high-z.down())/5;
                mask&=(1u<<n)-1;
                if(!mask && Observe)++cnt.unavailable;
            }
        }
        visible=mask;
        return visible!=0;
    }
    template<bool Observe>
    Batch take(Shape z,Channels &c,int s,int room,RegionCount &cnt){
        if(room<=0)return {};
        for(int k=0;k<4;++k){
            const bool elastic=k&1;
            const bool down=k>=2;
            uint32_t &done=elastic?retired_y:retired_a;
            uint32_t mask=visible & ~done & (down?row_mask^front_mask:front_mask);
            while(mask){
                uint32_t after=mask & (~0u<<head[k]);
                int i=__builtin_ctz(after?after:mask);
                head[k]=uint8_t(i+1);
                if constexpr(Observe)++cnt.scans;
                int upto=room>=2 && (mask&(mask-1))==0 ? 2:1;
                const auto &p=program[i];
                const int base=z.start(i);
                if(!elastic){
                    int x=a[i];
                    if(x<p.n){
                        int n=(x+upto<=p.n)?upto:1;
                        a[i]=uint8_t(x+n);
                        if(a[i]==p.n)done|=1u<<i;
                        if constexpr(Observe)cnt.a+=n;
                        return {n,base+p.a[s][x],n==2?base+p.a[s][x+1]:0,i,false};
                    }
                }else if constexpr(V3_CHOICE==1){
                    int x=(s+24-i)%3+3*y[i];
                    if(x<p.r){
                        int n=upto==2 && x+3<p.r?2:1;
                        y[i]=uint8_t(y[i]+n);
                        if(x+3*n>=p.r)done|=1u<<i;
                        if constexpr(Observe)cnt.y+=n;
                        return {n,base+p.y[x],n==2?base+p.y[x+3]:0,i,true};
                    }
                }else{
                    auto &word=c.cursors[i].word;
                    uint32_t x=word.load(relaxed);
                    if constexpr(Observe)++cnt.reads;
                    while(x<p.r){
                        uint32_t n=x+upto<=p.r?upto:1;
                        if(word.compare_exchange_strong(x,x+n,relaxed,relaxed)){
                            if(x+n==p.r)done|=1u<<i;
                            if constexpr(Observe){++cnt.won;cnt.y+=n;}
                            return {int(n),base+p.y[x],n==2?base+p.y[x+1]:0,i,true};
                        }
                        if constexpr(Observe)++cnt.lost;
                    }
                }
                done|=1u<<i;
                mask&=~(1u<<i);
                if constexpr(Observe)++cnt.spent;
            }
        }
        if constexpr(Observe)++cnt.miss;
        return {};
    }
};
} // namespace hbg3
