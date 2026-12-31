// SPDX-License-Identifier: Apache-2.0
#pragma once
#include "host_build_graph/graph_image_view.h"
#include "host_build_graph/v3_exact_data.h"
#include <cstddef>
#include <cstring>

namespace hbg_exact {
static_assert(offsetof(Graph,graph_key)==0 && sizeof(Graph)==104 && sizeof(SubTaskDefinition)==80);
static_assert(HDS_PLAN_CLUSTER_GLOBAL==3);
static_assert(sizeof(Graph::graph_key)==8);
constexpr uint32_t skipped=sizeof(Graph::graph_key);
inline const Ref* lookup(int n) {
    for(const auto &r:refs)if(r.n==n)return &r;
    return nullptr;
}
// Called only with object decoded from this reader's immutable view. The header
// and definition already agreed on graph_key, full length and containment.
// No exchange of view bases, pointers to the image or mutable records.
inline bool matches(const GraphImageView &image,const GraphImageValue &object,const Ref &r) {
    const auto &d=object.definition;
    if(d.task_count!=r.n || d.off_tensors!=skipped+r.bytes)return false;
    uint32_t offset;
    if(!object.absolute(image,skipped,r.bytes,&offset))return false;
    alignas(16) unsigned char row[256];
    for(uint32_t pos=0;pos<r.bytes;pos+=sizeof(row)){
        uint32_t n=r.bytes-pos;
        if(n>sizeof(row))n=sizeof(row);
        if(!image.read(offset+pos,row,n) || std::memcmp(row,r.data+pos,n))return false;
    }
    return true;
}
inline bool install(GraphExecution &e,const GraphImageView &image,const GraphImageValue &object) {
    const Graph &d=object.definition;
    const auto *r=lookup(d.task_count);
    if(!r || !e.fanin_offsets || !e.fanout_offsets || !e.hds_plans ||
       e.task_count!=d.task_count || e.edge_count!=d.edge_count ||
       !e.fanin_indices || !e.fanout_indices || d.edge_count<=0 || d.root_count<1 ||
       d.root_count>int(sizeof(e.v3_roots)/sizeof(e.v3_roots[0])) ||
       !matches(image,object,*r))return false;
    // ABI fields are relative to byte 0 of Graph. Keep all array bounds explicit.
    const auto valid=[&](uint32_t off,size_t length){
        return off>=skipped && off<=d.off_tensors && length<=d.off_tensors-off;
    };
    size_t row=(size_t(d.task_count)+1)*sizeof(int32_t);
    size_t edge=size_t(d.edge_count)*sizeof(uint16_t);
    size_t roots=size_t(d.root_count)*sizeof(uint16_t);
    if(!valid(d.off_fanin_offsets,row)||!valid(d.off_fanout_offsets,row)||
       !valid(d.off_fanin_indices,edge)||!valid(d.off_fanout_indices,edge)||
       !valid(d.off_root_indices,roots))return false;
    const auto at=[&](uint32_t off){return r->data+(off-skipped);};
    std::memcpy(e.fanin_offsets,at(d.off_fanin_offsets),row);
    std::memcpy(e.fanout_offsets,at(d.off_fanout_offsets),row);
    std::memcpy(e.fanin_indices,at(d.off_fanin_indices),edge);
    std::memcpy(e.fanout_indices,at(d.off_fanout_indices),edge);
    std::memcpy(e.v3_roots,at(d.off_root_indices),roots);
    e.v3_root_count=d.root_count;
    std::memset(e.hds_plans,HDS_PLAN_CLUSTER_GLOBAL,size_t(d.task_count));
    e.v3_certified=true;
    return true;
}
}  // namespace hbg_exact
