// SPDX-License-Identifier: Apache-2.0
#pragma once
#include <sys/resource.h>
#include <unistd.h>
#include <time.h>
#include <cassert>
#include <cstdio>
namespace hbg3page {
struct Point { timespec wall, cpu; rusage ru; };
inline thread_local Point points[12];
inline thread_local int pos;
inline thread_local bool armed;
inline void sample(int id) {
    if (!armed) return;
    assert(pos==id && id<12);
    auto &p=points[pos++];
    assert(!clock_gettime(CLOCK_MONOTONIC,&p.wall));
    assert(!clock_gettime(CLOCK_THREAD_CPUTIME_ID,&p.cpu));
    assert(!getrusage(RUSAGE_THREAD,&p.ru));
}
inline void start() {
    armed=true;
    for (int i=0;i<12;i++) sample(i);
    pos=0;
    sample(0);
}
inline long long diff(timespec b,timespec a) {
    return (b.tv_sec-a.tv_sec)*1000000000LL+b.tv_nsec-a.tv_nsec;
}
inline void stop() {
    sample(10);
    armed=false;
}
inline void report(unsigned long capacity, unsigned long scheme, size_t entry, int nb, int pool,
                   int high, int live) {
    std::printf("PAGES %lu %lu %ld %zu %d %d %d %d\n",capacity,scheme,sysconf(_SC_PAGESIZE),
                entry,nb,pool,high,live);
    for (int i=1;i<pos;++i) {
        const auto &a=points[i-1]; const auto &b=points[i];
        std::printf("PAGE %d %lld %lld %ld %ld %ld %ld\n",i,diff(b.wall,a.wall),diff(b.cpu,a.cpu),
                    b.ru.ru_minflt-a.ru.ru_minflt,b.ru.ru_majflt-a.ru.ru_majflt,
                    b.ru.ru_nvcsw-a.ru.ru_nvcsw,b.ru.ru_nivcsw-a.ru.ru_nivcsw);
    }
    assert(pos==11);
}
}
