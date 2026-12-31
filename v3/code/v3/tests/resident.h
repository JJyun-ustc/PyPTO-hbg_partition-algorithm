// SPDX-License-Identifier: Apache-2.0
#pragma once
// Observation of this process's own allocation. Never log addresses.
// Only pages fully contained in the C++ array are counted by mincore.
// AnonHugePages is the counter for the whole covering VMA, which may be larger.
#include <sys/mman.h>
#include <cstdint>
#include <cstdio>
#include <unistd.h>
#include <cassert>
namespace hbg3page {
inline void resident(unsigned long n, unsigned long scheme, int stage,
                     const void* raw, size_t bytes) {
    const auto size=static_cast<uintptr_t>(sysconf(_SC_PAGESIZE));
    const auto start=reinterpret_cast<uintptr_t>(raw);
    const auto lo=(start+size-1)/size*size;
    const auto hi=(start+bytes)/size*size;
    assert(lo<hi && size>=4096);
    unsigned char present[4096]={};
    size_t pages=(hi-lo)/size;
    assert(pages<=sizeof(present));
    assert(mincore(reinterpret_cast<void*>(lo),hi-lo,present)==0);
    unsigned long cnt=0;
    for(size_t i=0;i<pages;i++) cnt+=present[i]&1u;
    auto *fp=std::fopen("/proc/self/smaps","r");
    bool inside=false;
    unsigned long low=0,high=0,kb=0,anon=0,region=0;
    if(fp){
        char line[768];
        while(std::fgets(line,sizeof(line),fp)){
            if(std::sscanf(line,"%lx-%lx",&low,&high)==2){
                inside=low<=lo && hi<=high;
                if(inside)region=(high-low)/1024;
            } else if(inside && std::sscanf(line,"AnonHugePages: %lu",&kb)==1){
                anon=kb;break;
            }
        }
        std::fclose(fp);
    }
    std::printf("RESIDENT %lu %lu %d %zu %lu %lu %lu\n",n,scheme,stage,pages,cnt,region,anon);
}
}
