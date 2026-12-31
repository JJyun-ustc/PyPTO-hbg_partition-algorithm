// SPDX-License-Identifier: Apache-2.0
#pragma once
#include "host_build_graph/v3_shape.h"
#include "host_build_graph/graph.h"
namespace hbg3 {
// Verify recorded relocation records against an independent decoder layout.
// This check runs on CPU before definition publication. It never dereferences GM.
inline bool arguments(const Shape &p,int t,const SubTaskDefinition &task,
                      const simpler::hbg::TensorData *a,const uint64_t *s){
    const int k=p.role(t).id;
    int nt=0,ns=0;
    const int bf=p.prologue()?5:20,fp=p.prologue()?4:21;
    constexpr int rms=0,q=256,key=q+81920,v=key+16384,d=v+16384,gate=d+81920,
                  up=gate+278528,o=up+278528,post=o+81920,inv=post+81920;
    static_assert(inv+256==918016);
    auto arg=[&](int id,int origin){
        if(nt>=task.tensor_count)return false;
        const auto &m=a[nt++];
        return m.owner_task_id==TaskId::make_param(id) && m.buffer.addr==0 &&
               m.start_offset==static_cast<uint64_t>(origin) && m.ndims>0 && m.ndims<=MAX_TENSOR_DIMS;
    };
    auto mat=[&](int id,int origin,int h,int w,int step=0){
        if(!arg(id,origin))return false;
        const auto &m=a[nt-1];
        return m.ndims==2 && m.shapes[0]==uint32_t(h) && m.shapes[1]==uint32_t(w) &&
               (m.strides[0]==uint32_t(step?step:w) ||
                (h==1 && step==5120 && m.strides[0]==uint32_t(w))) && m.strides[1]==1;
    };
    auto val=[&](int expected){return ns<task.scalar_count && s[ns++]==uint64_t(expected);};
    bool ok=false;
    switch(k){
        case 8:ok=mat(fp,d,16,5120)&&mat(fp,gate,16,17408)&&mat(fp,up,16,17408)&&mat(fp,o,16,5120);break;
        case 4:ok=mat(p.prologue()?6:p.body()?1:0,0,16,5120)&&mat(fp,rms,16,1);break;
        case 3:ok=mat(bf,81920,16,5120);break;
        case 5:ok=mat(fp,q,16,5120);break;
        case 7:ok=mat(fp,key,16,1024)&&mat(fp,v,16,1024);break;
        case 6:case 9:case 10:{
            int col=k==6?5120:1024,j=k==6?0:k-8;
            ok=mat(fp,j==0?q:j==1?key:v,16,col) && mat(p.prologue()?0:p.body()?2:25,0,16,5120) &&
               mat((p.prologue()?1:22)+j,0,5120,col)&&val(0);
            break;
        }
        case 11:{
            ok=arg(bf,81920)&&arg(bf,0)&&mat(11,0,704512,128)&&mat(12,0,704512,128)&&
               arg(7,0)&&arg(18,0)&&arg(19,0)&&mat(fp,q,16,5120)&&mat(fp,key,16,1024)&&
               mat(fp,v,16,1024)&&arg(4,0)&&arg(5,0)&&arg(9,0)&&arg(10,0)&&
               mat(fp,rms,16,1)&&arg(8,0)&&arg(6,0)&&val(0);
            for(int i=0;i<2&&ok;++i)
                ok=a[i].ndims==3 && a[i].shapes[0]==16 && a[i].strides[0]==5120 &&
                   a[i].shapes[1]==40 && a[i].strides[1]==128 && a[i].shapes[2]==128 && a[i].strides[2]==1;
            break;
        }
        case 14:ok=mat(bf,81920,16,5120)&&mat(13,0,5120,5120)&&mat(fp,o,16,5120)&&
                   val((t-p.output())*10)&&val(0);break;
        case 15:case 16:case 17:case 18:case 19:
            ok=mat(bf,163840,16,5120)&&mat(fp,post,16,5120)&&mat(fp,o,16,5120)&&
               mat(0,0,16,5120)&&mat(17,0,1,5120)&&val((k-15)*1024)&&val(0);break;
        case 20:ok=mat(fp,o,16,5120)&&mat(0,0,16,5120)&&mat(fp,inv,16,1);break;
        case 31:case 32:{
            int r=t-p.gu();
            ok=mat(bf,163840,16,5120)&&mat(k==31?14:15,0,5120,17408)&&mat(fp,k==31?gate:up,16,17408)&&
               val((r/34)*1024)&&val(0)&&val((r%34/2)*1024);break;
        }
        case 33:ok=mat(fp,inv,16,1)&&mat(bf,245760,16,17408)&&mat(fp,gate,16,17408)&&
                   mat(fp,up,16,17408)&&val((t-p.silu())*1024);break;
        case 34:ok=mat(bf,245760,16,17408)&&mat(16,0,17408,5120)&&mat(fp,d,16,5120)&&
                   val((t-p.down())/5*1024)&&val(0)&&val((t-p.down())%5*1024);break;
        case 35:{
            int a0=(t-p.dcr())*1024,w=p.cut?1024:5120;
            ok=mat(fp,d+a0,16,w,5120)&&mat(fp,post+a0,16,w,5120)&&mat(1,a0,16,w,5120)&&
               mat(3,a0,1,w,5120)&&mat(2,a0,16,w,5120)&&val(0);
            break;
        }
    }
    return ok && nt==task.tensor_count && ns==task.scalar_count;
}
} // namespace hbg3
