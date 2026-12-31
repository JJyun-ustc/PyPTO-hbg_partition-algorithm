// SPDX-License-Identifier: Apache-2.0
#pragma once
#include "v3_protocol.h"
#include <initializer_list>
namespace hbg3 {
constexpr int MAX_ROOT=32;
// Replay the transpose by destination. A second match of (src,dst)
// cannot satisfy both cursor depletion and the last-visit test.
inline bool validate_csr(int n,int m,const int32_t* in,const uint16_t* src,
                         const int32_t* out,const uint16_t* dst,
                         int count,const uint16_t* root){
    if(n<=0||n>MAX_SUB||m<0||m>n*MAX_FANIN||count<=0||count>MAX_ROOT||count>n||
       !in||!out||!root||(m && (!src||!dst))||in[0]||out[0]||in[n]!=m||out[n]!=m)return false;
    int next[MAX_SUB];
    int r=0;
    for(int j=0;j<n;++j){
        if(in[j]<0||in[j+1]<in[j]||in[j+1]>m||in[j+1]-in[j]>MAX_FANIN||
           out[j]<0||out[j+1]<out[j]||out[j+1]>m)return false;
        next[j]=out[j];
        if(in[j]==in[j+1] && (r>=count||root[r++]!=j))return false;
        for(int e=in[j];e<in[j+1];++e){
            int i=src[e];
            if(i>=j||next[i]>=out[i+1]||dst[next[i]]!=j||
               (next[i]>out[i]&&dst[next[i]-1]==j))return false;
            ++next[i];
        }
    }
    if(r!=count)return false;
    for(int i=0;i<n;++i) if(next[i]!=out[i+1])return false;
    return true;
}
inline bool append(int pos,int n,int total,int &at){
    if(pos!=at||pos<0||pos>total||n<0||n>total-pos)return false;
    at+=n;return true;
}
struct Role {
    int id;
    int blocks;
    int lane; // 0 cube, 1 vector, 2 cohort, -1 synthetic
};
inline Role native_role(int t){
    if(t==0||t==10||(44<=t&&t<64&&t%4<2))return {-1,1,-1};
    if(t<=8)return {t+2,t==4?50:(t==7||t==8)?10:1,(t==4||t==7||t==8)?0:1};
    if(t==9)return {11,24,2};
    if(t<37)return {13,1,0};
    if(t==37)return {14,24,0};
    if(t<44)return {t-23,1,1};
    if(t<64)return {21+(t-44)/4*2+t%2,6,0};
    if(t<174)return {31+t%2,1,0};
    if(t<191)return {33,1,1};
    if(t<276)return {34,1,0};
    return {35,5,1};
}
inline bool footprint(Role r,int cube,int vector0,int vector1,int blocks,int need,bool sync) {
    if(blocks<=0||blocks!=r.blocks||sync!=(r.lane==2))return false;
    switch(r.lane){
        case 2:return cube==11&&vector0==12&&vector1==12&&blocks==24&&need==72;
        case 0:return cube==r.id&&vector0<0&&vector1<0&&need==blocks;
        case 1:return cube<0&&vector0==r.id&&vector1<0&&need==blocks;
        case -1:return cube<0&&vector0<0&&vector1<0&&need==0;
        default:return false;
    }
}
inline bool has_source(const int32_t *in,const uint16_t *src,int t,int u){
    for(int j=in[t];j<in[t+1];j++)if(src[j]==u)return true;
    return false;
}
inline bool native_dependencies(int n,const int32_t *in,const uint16_t *src){
    if(n!=277)return false;
    for(int u:{1,2,4,6,7,8})if(!has_source(in,src,9,u))return false;
    for(int t=11;t<37;++t)if(!has_source(in,src,t,10))return false;
    if(!has_source(in,src,10,9)||!has_source(in,src,37,9))return false;
    for(int t=11;t<=37;++t)if(!has_source(in,src,43,t))return false;
    for(int t=64;t<174;++t)if(!has_source(in,src,t,44+(t-64)%10/2*4+t%2))return false;
    for(int t=174;t<191;++t){
        if(!has_source(in,src,t,43))return false;
        int k=t-174;
        for(int c=0;c<5;++c)for(int op=0;op<2;++op){
            int u=k<6?46+4*c+op:64+10*(k-6)+2*c+op;
            if(!has_source(in,src,t,u))return false;
        }
    }
    for(int t=191;t<276;++t)if(!has_source(in,src,t,174+(t-191)%17))return false;
    for(int t=191;t<276;++t)if(!has_source(in,src,276,t))return false;
    return true;
}
} // namespace hbg3
