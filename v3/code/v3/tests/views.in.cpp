// SPDX-License-Identifier: Apache-2.0
// Output of preparation is synthetic device geometry. No host pointer is dereferenced.
#include "host_build_graph/types.h"
#include "v3_layout.h"
#include <cassert>
#include <algorithm>
#include <cstdio>
#include <array>
using HbgTensor=simpler::hbg::Tensor;
constexpr uint32_t kLayers=40;
// @CD
// @CHECK
int main(){
    constexpr auto layout=simpler::hbg::v3layout::qwen_decode_layout();
    int offset_tests=0,shape_reject=0,forced_reject=0;
    uint64_t largest=0;
    for(unsigned base_case=0;base_case<2;++base_case){
        std::array<HbgTensor,20> inputs{};
        for(unsigned j=0;j<20;++j){
            auto &s=layout[j];
            uint64_t addr=0x1000000000ULL+(20*base_case+j)*0x400000000ULL;
            uint32_t dims[2]={s.rows,s.columns};
            uint64_t origin=base_case?257+j*512:0;
            uint64_t n=origin+uint64_t(s.rows)*(s.columns?s.columns:1);
            auto &t=inputs[j];
            t.init_external(reinterpret_cast<void*>(addr),n*get_element_size(s.type),dims,s.columns?2:1,s.type,0);
            t.start_offset=origin;
            assert(s.matches(t));
            auto bad=[&](const HbgTensor&v){assert(!s.matches(v));++shape_reject;};
            auto v=t;v.strides[0]++;bad(v);
            v=t;v.shapes[0]--;bad(v);
            v=t;v.buffer.size--;bad(v);
            v=t;v.buffer.addr=0;bad(v);
            v=t;v.start_offset++;bad(v);
            v=t;v.buffer.addr=UINT64_MAX-32;bad(v);
            v=t;v.is_contiguous=false;bad(v);
            v=t;v.dtype=(s.type==DataType::BFLOAT16)?DataType::FLOAT32:DataType::BFLOAT16;bad(v);
        }
        // @DECLS
        const uint32_t num_layers=40;
        for(uint32_t layer=0;layer<num_layers;++layer){
            // @LAMBDA
            auto verify=[&](const HbgTensor &v,unsigned j,unsigned depth,unsigned h,unsigned w){
                const auto &s=inputs[j];
                assert(s.shapes[0]==40*h && s.shapes[1]==w);
                uint64_t off=s.start_offset+uint64_t(depth)*h*w;
                auto eq=[&](const HbgTensor &x){
                    return x.buffer.addr==s.buffer.addr && x.start_offset==off && x.shapes[0]==h &&
                        x.shapes[1]==w && x.strides[0]==w && x.strides[1]==1 && x.ndims==2 &&
                        x.buffer.size/get_element_size(s.dtype)>=off+uint64_t(h)*w && x.dtype==s.dtype;
                };
                auto cd=::layer_view(s,depth,h);
                assert(eq(v) && eq(cd) && checked_slice(v,s,depth,h) && checked_slice(cd,s,depth,h));
                if(off>largest)largest=off;
                ++offset_tests;
                auto false_origin=layer_view(s,depth?0:1,h);
                assert(!eq(false_origin) && !checked_slice(false_origin,s,depth,h));
                ++forced_reject;
                auto p=v;++p.strides[0];assert(!checked_slice(p,s,depth,h));++forced_reject;
                p=v;p.buffer.addr=inputs[(j+1)%20].buffer.addr;assert(!checked_slice(p,s,depth,h));++forced_reject;
            };
            verify(next_input_rms_weight,1,layer==39?39:layer+1,1,5120);
            verify(wq,2,layer,5120,5120);
            verify(wk,3,layer,5120,1024);
            verify(wv,4,layer,5120,1024);
            verify(q_norm_w_inline124,5,layer,1,128);
            verify(k_norm_w_inline114,6,layer,1,128);
            verify(k_cache,12,layer,704512,128);
            verify(v_cache,13,layer,704512,128);
            verify(wo,14,layer,5120,5120);
            verify(w_gate,15,layer,5120,17408);
            verify(w_up,16,layer,5120,17408);
            verify(w_down,17,layer,17408,5120);
            verify(post_rms_weight,18,layer,1,5120);
        }
    }
    assert(largest>uint64_t(1)<<31);
    std::printf("LAYERS PASS paired=%d invalid_layout=%d invalid_view=%d largest=%llu\n",
            offset_tests,shape_reject,forced_reject,(unsigned long long)largest);
}
