// SPDX-License-Identifier: Apache-2.0
#pragma once
#include "v3_schema.h"
namespace hbg3 {
// A typed shape grammar independent of the orchestration implementation.
// The task count and cut identify the phase. No array lookup by a raw
// unvalidated task ID is allowed in the materializer.
struct Shape {
    const int n;
    const int cut;
    bool prologue()const{return n==8;}
    bool shifted()const{return cut>=2;}
    bool body()const{return shifted() && n==309;}
    bool tiled()const{return !prologue() && cut>0;}
    bool ok()const{
        return cut==0?n==293:cut==1?n==309:
            (cut>=2&&cut<=5&&(n==8||n==309||n==289));
    }
    int init()const{return body()?291:0;}
    int seed()const{return body()?1:3;}
    int project()const{return body()?294:5;}
    int mix()const{return shifted()?0:cut==1?20:8;}
    int output()const{return mix()+1+(body()?2:0);}
    int cast()const{return output()+5;}
    int join()const{return cast()+5;}
    int gu()const{return join()+1;}
    int silu()const{return gu()+170;}
    int down()const{return silu()+17;}
    int dcr()const{return down()+85;}
    bool has_projection()const{return !shifted()||prologue()||body();}
    int bands()const{return tiled()?5:1;}
    int row(int t)const{
        if(prologue())return -1;
        if(t>=gu() && t<silu())return (t-gu())/34;
        if(t>=down() && t<dcr())return 5+(t-down())/5;
        return -1;
    }
    int start(int i)const{return i<5?gu()+34*i:down()+5*(i-5);}
    int publish(int t)const{
        if(prologue())return -1;
        if(t>=cast() && t<join())return t-cast();
        if(t>=silu() && t<down())return 5+t-silu();
        return -1;
    }
    bool sink(int t)const {
        if(shifted() && n!=289) return (t>=init()&&t<init()+3) || t>=project();
        return t>=dcr();
    }
    int sinks()const{return prologue()?6:body()?18:cut==0?1:5;}
    Role role(int t)const{
        if(has_projection()){
            if(t>=init() && t<init()+3)return {t==init()?8:t==init()+1?4:3,1,1};
            if(t>=seed() && t<seed()+2)return {t==seed()?5:7,1,1};
            if(t>=project() && t<project()+3*bands()){
                int i=(t-project())/bands();
                return {i?8+i:6,(i?10:50)/bands(),0};
            }
        }
        if(t==mix())return {11,24,2};
        if(t>=output() && t<cast())return {14,10,0};
        if(t>=cast() && t<join())return {15+(t-cast()),1,1};
        if(t==join())return {20,1,1};
        if(t>=gu() && t<silu())return {31+(t-gu())%2,1,0};
        if(t>=silu() && t<down())return {33,1,1};
        if(t>=down() && t<dcr())return {34,1,0};
        if(t>=dcr() && t<dcr()+(cut?5:1))return {35,cut?1:5,1};
        return {-1,0,-2};
    }
    bool stage(int t)const{
        if(!prologue()){
            if(t==mix())return !shifted();
            if(t>=output() && t<cast())return true;
            if(t>=dcr() && t<dcr()+(cut?5:1))return true;
        }
        if(!has_projection())return false;
        if(t>=seed() && t<seed()+2)return body();
        if(t>=init() && t<init()+3)return body();
        return t>=project() && t<project()+bands();
    }
    template<class Add> void predecessors(int t,Add add)const{
        if(has_projection()){
            if(t>=init() && t<init()+3){
                if(body())for(int k=0;k<5;++k)add(dcr()+k);
                return;
            }
            if(t>=seed() && t<seed()+2){
                if(body())add(mix());
                return;
            }
            if(t>=project() && t<project()+3*bands()){
                add(seed()+int(t>=project()+bands()));
                if(body()){
                    if(cut==2 || ((V3_PASS&16) && cut==5)){for(int k=0;k<5;++k)add(dcr()+k);}
                    else add(dcr()+(t-project())%5);
                }
                return;
            }
        }
        if(t==mix()){
            if(!shifted()){
                for(int k=0;k<3;++k)add(init()+k);
                for(int k=0;k<3*bands();++k)add(project()+k);
            }
        }else if(t<cast())add(mix());
        else if(t<join())add(output()+t-cast());
        else if(t==join()){for(int k=0;k<5;++k)add(output()+k);}
        else if(t<silu())add(cast()+(t-gu())/34);
        else if(t<down()){
            add(join());
            for(int k=0;k<5;++k)for(int p=0;p<2;++p)add(gu()+34*k+2*(t-silu())+p);
        }else if(t<dcr())add(silu()+(t-down())/5);
        else for(int k=0;k<85;++k)if(!cut||k%5==t-dcr())add(down()+k);
    }
    bool check(const int32_t *in,const uint16_t *src,const int32_t *out)const {
        if(!ok())return false;
        uint16_t stamp[310]{};
        int sinks_seen=0;
        for(int i=0;i<n;++i){
            if(sink(i)!=(out[i]==out[i+1]))return false;
            sinks_seen+=sink(i);
            int emitted=0;
            predecessors(i,[&](int u){stamp[u]=uint16_t(i+1);++emitted;});
            if(emitted!=in[i+1]-in[i])return false;
            for(int k=in[i];k<in[i+1];++k){
                int x=src[k];
                if(x>=i || stamp[x]!=i+1)return false;
                stamp[x]=0;
            }
        }
        return sinks_seen==sinks();
    }
    int mapped(int t,int local)const{
        if(tiled() && has_projection() && t>=project() && t<project()+15)
            return (t-project())%5 + 5*local;
        return local;
    }
};
inline Shape shape(int n){return {n,V3_CUT};}
} // namespace hbg3
