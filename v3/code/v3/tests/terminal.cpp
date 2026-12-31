// SPDX-License-Identifier: Apache-2.0
// Host builds exactly the tiler and the same interval function as the mixed kernel.
#include <cstdio>
#include <algorithm>
#include <array>
#include <cassert>
#include <cstring>
#include "tiling/qwen_fai_runtime_tiler.hpp"
namespace ht=hbg_tail;
using Words=std::array<uint32_t,16>;

static FAInferTilingData test(const Words &lengths, uint32_t B, uint32_t pages,
                              uint32_t blocks, bool expect){
    FAInferTilingData t{};
    int64_t q[16]{},kv[16]{};
    assert(qwen_fai_tiler::build(lengths.data(),B,pages,blocks,t,q,kv));
    for(uint32_t b=0;b<B;++b){
        assert(q[b]==b+1 && kv[b]==lengths[b]);
    }
    assert(t.batch==B && t.totalTaskNum==8*B && t.firstBatchTaskNum==8);
    assert(t.numHeads==40 && t.embeddingSize==128 && t.embeddingSizeV==128);
    assert(t.kvHeads==8 && t.blockSize==128 && t.maxNumBlocksPerBatch==pages);
    assert(t.mm1OutSize+t.mm2OutSize+t.smOnlineOutSize+t.UpdateSize==ht::base_bytes);
    assert(t.workSpaceSize==ht::base_bytes+t.splitLseTotalSize+t.splitOTotalSize);
    assert(ht::supports(B,24,66132544,t.needCoreNum)==expect);
    if(!expect){
        assert(!t.needCoreNum && !t.totalSplitNodeNum && !t.splitLseTotalSize && !t.splitOTotalSize);
        return t;
    }
    assert(!ht::supports(B,23,66132544,t.needCoreNum));
    assert(!ht::supports(15,24,66132544,t.needCoreNum));
    assert(!ht::supports(B,24,t.workSpaceSize-1,t.needCoreNum));
    assert(t.workSpaceSize==ht::scratch && t.workSpaceSize<=66132544);
    assert(t.needCoreNum==24 && t.totalSplitNodeNum==(ht::pieces==1 ? 0u : 8u));
    assert(t.splitLseTotalSize==ht::lse_bytes && t.splitOTotalSize==ht::out_bytes);
    assert(unsigned(t.coreInfo.endS2Idx[0])==(lengths[0]+511)/512);
    return t;
}
static void verify(uint32_t n,const FAInferTilingData &t){
    // A transfer touching the whole coherence line must not touch any other writer.
    std::array<int,528> owner{};
    auto put=[&](uint64_t start,uint32_t lines,int who){
        assert(start%128==0);
        for(uint32_t i=0;i<lines;i++){
            unsigned j=start/128+i;
            assert(j<owner.size() && (j+1)*128<=t.splitLseTotalSize+t.splitOTotalSize);
            assert(owner[j]==0);
            owner[j]=who;
        }
    };
    unsigned seen[16][8][7]{},out[16][40]{};
    unsigned peak=0;
    for(unsigned block=0;block<24;++block){
        unsigned busy=0;
        assert(ht::count(block)==5+unsigned(block<8*ht::pieces));
        for(unsigned step=0;step<ht::count(block);++step){
            auto a=ht::get(block,step,n);
            assert(a.batch<16 && a.head<8 && a.begin<a.end && a.end<=n);
            assert((a.batch==15 && ht::pieces>1)==a.split);
            if(step<5)assert(a.batch*8+a.head==step*24+block);
            else assert(a.batch==15 && a.head==block%8);
            for(unsigned j=a.begin;j<a.end;j++)assert(++seen[a.batch][a.head][j]==1);
            busy+=a.end-a.begin;
            if(!a.split){
                assert(a.begin==0 && a.end==n && !a.lse && !a.o);
                for(unsigned h=a.head*5;h<a.head*5+5;h++)assert(++out[a.batch][h]==1);
                continue;
            }
            auto &s=t.splitInfo;
            unsigned h=a.head,rank=block/8;
            assert(a.begin==n*rank/ht::pieces && a.end==n*(rank+1)/ht::pieces);
            assert(s.batchIdx[h]==15 && s.qStartIdx[h]==0 && s.qEndIdx[h]==1);
            assert(s.headStartIdx[h]==int(h*5) && s.headEndIdx[h]==int(h*5+5));
            assert(s.splitNum[h]==int(ht::pieces));
            for(unsigned sub=0;sub<2;sub++){
                unsigned lo=2*sub,count=2+sub;
                auto lse=a.lse+32*sub;
                auto o=a.o+128*lo;
                assert(lse==s.lseTaskOffset[h]+rank*64+32*sub);
                assert(o==s.oTaskOffset[h]+rank*640+lo*128);
                assert(4*(lse+count)<=t.splitLseTotalSize);
                assert(4*(o+128*count)<=t.splitOTotalSize);
                put(4*lse,1,1+2*block+sub);
                put(t.splitLseTotalSize+4*o,4*count,1+2*block+sub);
            }
        }
        peak=std::max(peak,busy);
    }
    assert(peak==5*n+(n+ht::pieces-1)/ht::pieces);
    for(unsigned lane=0;lane<48;++lane){
        if(lane>=t.totalSplitNodeNum*2)continue;
        for(unsigned r=0;r<2+lane%2;++r)assert(++out[15][5*(lane/2)+2*(lane%2)+r]==1);
    }
    for(auto &batch:out)for(unsigned w:batch)assert(w==1);
    for(auto &batch:seen)for(auto &head:batch)for(unsigned i=0;i<7;i++)assert(head[i]==unsigned(i<n));
    for(unsigned i=0;i<owner.size();++i)assert((owner[i]!=0)==(128*i<t.splitOTotalSize+t.splitLseTotalSize));
}
int main(int argc,char**argv){
    assert(argc==2 && argv[1][0]=='0'+int(ht::pieces) && !argv[1][1]);
    static_assert(ht::threads==24 && ht::prefix==5 && ht::heads==8);
    Words x{};
    unsigned accepted=0;
    for(unsigned len=0;len<=4096;++len){
        x.fill(len);
        bool ok=(2048<len && len<=2560)||(3072<len && len<=3584);
        auto t=test(x,16,32,512,ok);
        if(!ok)continue;
        ++accepted;
        verify((len+511)/512,t);
        unsigned shortpage=(len-1)/128;
        test(x,16,shortpage,512,false);
        test(x,16,32,shortpage,false);
        test(x,15,32,512,false);
        for(unsigned b=0;b<16;b++){x[b]++;test(x,16,32,512,false);x[b]--;}
    }
    assert(accepted==1024);
    // Replay the five actual input lengths with the model's full 43 x 16 page
    // table, in addition to the smaller capacity and short-table controls.
    constexpr unsigned seq[]={3500,2049,2113,2057,3167};
    for(unsigned len:seq){
        x.fill(len);
        auto t=test(x,16,43,688,true);
        assert(t.numBlocks==688 && t.maxNumBlocksPerBatch==43);
        verify((len+511)/512,t);
        std::printf("INPUT PASS len=%u pages=43 pool=688 blocks=%u nodes=%u pieces=%u scratch=%llu\n",
                    len,unsigned(t.needCoreNum),unsigned(t.totalSplitNodeNum),ht::pieces,
                    static_cast<unsigned long long>(t.workSpaceSize));
    }
    x.fill(~0u);test(x,16,32,512,false);
    FAInferTilingData t{};
    assert(!qwen_fai_tiler::build(nullptr,17,32,512,t,nullptr,nullptr));
    assert(!qwen_fai_tiler::build(nullptr,0,32,512,t,nullptr,nullptr));
    std::printf("TERMINAL PASS pieces=%u active=%u scratch=%llu\n",ht::pieces,accepted,
                static_cast<unsigned long long>(ht::scratch));
}
