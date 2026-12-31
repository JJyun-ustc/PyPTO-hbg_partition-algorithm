// SPDX-License-Identifier: Apache-2.0
// Observer used only in separately compiled, qualified, non-ranking experiments.
// One writer per permitted CPU, read only by that same thread at its exit.
// Platform pthread keys are used throughout, never ELF TLS in a reloadable DSO.
#pragma once
#include <new>
#include <cstddef>
#include <cstdint>
#include "aicpu/device_time.h"
#include "aicpu/platform_aicpu_affinity.h"
#include "common/unified_log.h"
#include "host_build_graph/v3_config.h"
namespace hbgdiag {
using U=unsigned long long;
inline U tick(){return get_sys_cnt_aicpu();}
inline void first(U &a,U v){if(!a)a=v;}
struct Row {
    U ready=0,start=0,fill=0,firstcmd=0,tailcmd=0,staged=0,running=0,winner=0,bell0=0,bellN=0,finish=0,firstsink=0,lastsink=0,certificate=0,exposed=0,ext=0,retire=0,syncTry=0,gated=0,plain=0,batches=0,words=0,terms=0,parts=0,blocks=0,promoted=0,seen=0,cas=0,lost=0;
    U p[8]{},d[8]{};
};
constexpr int cap=64;
// Parallel sidecar of the first 256 elements of ed_publish_drain_queue.
// The producer writes strictly before the sequence release. One consumer reads
// strictly after the sequence acquire and before releasing the same cell.
constexpr int stampCap=256;
inline U publishedStamp[stampCap]{};
struct alignas(128) Measuring {
    U entry=0,booted=0,startClass=0,endClass=0,released=0,quit=0,joined=0,bad=0,graphs=0,reuse=0,full=0,routes=0,nonempty=0,routeSkip=0,steps=0,routeTry=0,routed=0,donePut=0,donePoll=0,doneGet=0,hintOps=0,hintWrite=0,seals=0,drop=0,sealsSkip=0,sealsNone=0,roots=0,offered=0,enterED=0,staleED=0,failED=0,queuedED=0,outerED=0,torn=0,peek=0,attempts=0,headRead=0,seqRead=0,qCas=0,qDone=0,qLost=0,blocked=0,emptyQ=0,check=0,hung=0,revisit=0,sent=0,terminal=0,stepsED=0,readsED=0,attemptED=0,casED=0,groupGate=0,groupPlain=0,ordinary=0,low=0,ordinaryBatches=0,published=0,tracked=0,eligible=0,chunks=0,orEd=0,orMx=0,releases=0,exchanges=0,zeroEmpty=0,byR=0,byLate=0,lateTry=0,lateWon=0,lateLost=0,lateTrips=0,gatedRuns=0,withdraw=0,promote=0,tryRing=0,casMiss=0,won=0,pollMask=0,notRunning=0,notReady=0,checks=0,sClock=0,sTicks=0,pauseSum=0,p50=0,p95=0,pmax=0,over=0,sample=0,idlePause=0,wakeScan=0,wakeTry=0,wakeCas=0,wakeLost=0,tasksVisible=0,readUpper=0,countUpper=0;
    Row graph[cap]{};
    const void *chainQ{};
    uint32_t lag[1025]{};
    uint32_t maxGraph=0;
    U hold=0,app=0,pushTry=0,appFull=0,appOk=0,writeCost=0,writeMax=0,
      got=0,stampCost=0,qMax=0,qOver=0,outstanding=0,gap0=0,gapP=0,
      intervals=0,holeCost=0,holeMax=0,emptyCost=0,withCost=0,readsClock=0;
    uint32_t delay[1025]{};
    void record(U pos){
        if(pos>=stampCap){++bad;return;}
        U t=tick();
        publishedStamp[pos]=t;
        U work=t-hold;
        writeCost+=work;
        if(work>writeMax)writeMax=work;
    }
    void receive(U pos){
        if(pos>=stampCap){++bad;return;}
        U tx=publishedStamp[pos];
        U t=tick();
        if(tx==0 || t<tx){++bad;return;}
        ++got;
        U span=t-tx;
        stampCost+=span;
        qOver+=span>=1024;
        ++delay[span<1024?span:1024];
        if(span>qMax)qMax=span;
    }
    void hole(U pos,bool seen){
        if(outstanding && (pos!=gapP || !seen)){
            U span=tick()-gap0;
            holeCost+=span;
            if(span>holeMax)holeMax=span;
            outstanding=0;
        }
        if(seen) {
            ++blocked;
            if(!outstanding){gap0=tick();gapP=pos;++intervals;outstanding=1;}
        }
    }
    U d_rank(U num){
        if(!got)return 0;
        U r=0;
        for(int i=0;i<=1024;++i){
            r+=delay[i];
            if(100*r>=num*got)return i;
        }
        return 1024;
    }
    // Measured after the computation has stopped. The empty and clock loops
    // run the same number of times, on the same worker, in the same image.
    void calibrate(){
        readsClock=sClock?sClock:4096;
        U z=0,x=tick();
        for(U i=0;i<readsClock;++i){asm volatile("" ::: "memory");z^=i;}
        asm volatile("" : : "r"(z) : "memory");
        U y=tick();
        for(U i=0;i<readsClock;++i){asm volatile("" ::: "memory");z^=i^tick();}
        asm volatile("" : : "r"(z) : "memory");
        U t=tick();
        emptyCost=y-x;withCost=t-y;
    }
    void observe(U ticks){
        pauseSum+=ticks;
        ++lag[ticks<1024?ticks:1024];
        ++sample;
        if(ticks>pmax)pmax=ticks;
        over+=ticks>=1024;
    }
    U rank(U num){
        U r=0;
        for(int x=0;x<=1024;x++){
            r+=lag[x];
            if(r*100>=num*sample)return x;
        }
        return 1024;
    }
    Row &at(int id){
        if(unsigned(id)>=unsigned(cap-1)){++bad;return graph[cap-1];}
        if(unsigned(id)>maxGraph)maxGraph=unsigned(id);
        return graph[id];
    }
    U x_whole=0,x_fresh=0,x_alias=0,x_frame=0,x_firstFrame=0,x_storage=0,x_firstStorage=0;
    U x_bind=0,x_csr=0,x_descriptors=0,x_backwards=0,x_roots=0,x_paired=0,x_pattern=0;
    U x_prepare=0,x_decode=0,x_construct=0,x_route=0,x_counted=0,x_marks=0,x_samples=0,x_calibration=0;
    void report(int tid){
        auto firstTick=tick();
        for(int t=0;t<512;++t){auto now=tick();x_calibration+=now-firstTick;firstTick=now;}
        LOG_INFO("[V3-loc-attach] tid=%d whole=%llu fresh=%llu alias=%llu frame=%llu firstFrame=%llu storage=%llu firstStorage=%llu",tid,x_whole,x_fresh,x_alias,x_frame,x_firstFrame,x_storage,x_firstStorage);
        LOG_INFO("[V3-loc-walk] tid=%d bind=%llu csr=%llu descriptors=%llu backwards=%llu roots=%llu paired=%llu pattern=%llu",tid,x_bind,x_csr,x_descriptors,x_backwards,x_roots,x_paired,x_pattern);
        LOG_INFO("[V3-loc-work] tid=%d prepare=%llu decode=%llu construct=%llu route=%llu counted=%llu marks=%llu samples=%llu calibration=%llu",tid,x_prepare,x_decode,x_construct,x_route,x_counted,x_marks,x_samples,x_calibration);
        p50=rank(50);p95=rank(95);
        if(enterED<outerED+queuedED)++bad;
        else staleED=enterED-outerED-queuedED;
        if(attempts<qDone+emptyQ)++bad;
        else torn=attempts-qDone-emptyQ;
        sTicks=quit>released?quit-released:0;
        LOG_INFO("[V3-measure-boot] tid=%d entry=%llu booted=%llu startClass=%llu endClass=%llu released=%llu quit=%llu joined=%llu bad=%llu",tid,entry,booted,startClass,endClass,released,quit,joined,bad);
        LOG_INFO("[V3-measure-rate] tid=%d app=%llu pushTry=%llu appFull=%llu appOk=%llu writeCost=%llu writeMax=%llu",tid,app,pushTry,appFull,appOk,writeCost,writeMax);
        LOG_INFO("[V3-measure-delay] tid=%d got=%llu stampCost=%llu p50q=%llu p95q=%llu qMax=%llu qOver=%llu intervals=%llu outstanding=%llu holeCost=%llu holeMax=%llu",tid,got,stampCost,d_rank(50),d_rank(95),qMax,qOver,intervals,outstanding,holeCost,holeMax);
        LOG_INFO("[V3-measure-clock] tid=%d readsClock=%llu emptyCost=%llu withCost=%llu",tid,readsClock,emptyCost,withCost);
        LOG_INFO("[V3-measure-owner] tid=%d graphs=%llu reuse=%llu full=%llu routes=%llu nonempty=%llu routeSkip=%llu steps=%llu routeTry=%llu routed=%llu",tid,graphs,reuse,full,routes,nonempty,routeSkip,steps,routeTry,routed);
        LOG_INFO("[V3-measure-transfer] tid=%d donePut=%llu donePoll=%llu doneGet=%llu hintOps=%llu hintWrite=%llu seals=%llu drop=%llu sealsSkip=%llu sealsNone=%llu",tid,donePut,donePoll,doneGet,hintOps,hintWrite,seals,drop,sealsSkip,sealsNone);
        LOG_INFO("[V3-measure-choice] tid=%d roots=%llu offered=%llu enterED=%llu staleED=%llu failED=%llu queuedED=%llu outerED=%llu torn=%llu",tid,roots,offered,enterED,staleED,failED,queuedED,outerED,torn);
        LOG_INFO("[V3-measure-queue] tid=%d peek=%llu attempts=%llu headRead=%llu seqRead=%llu qCas=%llu qDone=%llu qLost=%llu blocked=%llu emptyQ=%llu",tid,peek,attempts,headRead,seqRead,qCas,qDone,qLost,blocked,emptyQ);
        LOG_INFO("[V3-measure-scan] tid=%d check=%llu hung=%llu revisit=%llu sent=%llu terminal=%llu stepsED=%llu readsED=%llu attemptED=%llu casED=%llu",tid,check,hung,revisit,sent,terminal,stepsED,readsED,attemptED,casED);
        LOG_INFO("[V3-measure-cost] tid=%d groupGate=%llu groupPlain=%llu ordinary=%llu low=%llu ordinaryBatches=%llu published=%llu tracked=%llu eligible=%llu chunks=%llu",tid,groupGate,groupPlain,ordinary,low,ordinaryBatches,published,tracked,eligible,chunks);
        LOG_INFO("[V3-measure-pub] tid=%d orEd=%llu orMx=%llu releases=%llu exchanges=%llu zeroEmpty=%llu byR=%llu byLate=%llu lateTry=%llu lateWon=%llu lateLost=%llu",tid,orEd,orMx,releases,exchanges,zeroEmpty,byR,byLate,lateTry,lateWon,lateLost);
        LOG_INFO("[V3-measure-bells] tid=%d lateTrips=%llu gatedRuns=%llu withdraw=%llu promote=%llu tryRing=%llu casMiss=%llu won=%llu pollMask=%llu notRunning=%llu notReady=%llu",tid,lateTrips,gatedRuns,withdraw,promote,tryRing,casMiss,won,pollMask,notRunning,notReady);
        LOG_INFO("[V3-measure-waitQ] tid=%d checks=%llu sClock=%llu sTicks=%llu pauseSum=%llu p50=%llu p95=%llu pmax=%llu over=%llu sample=%llu idlePause=%llu",tid,checks,sClock,sTicks,pauseSum,p50,p95,pmax,over,sample,idlePause);
        LOG_INFO("[V3-measure-wake] tid=%d wakeScan=%llu wakeTry=%llu wakeCas=%llu wakeLost=%llu tasksVisible=%llu readUpper=%llu countUpper=%llu",tid,wakeScan,wakeTry,wakeCas,wakeLost,tasksVisible,readUpper,countUpper);
        for(int g=0;g<=int(maxGraph);++g){
            auto &a=graph[g];
            if(a.ready||a.start||a.fill||a.firstcmd||a.tailcmd||a.staged||a.running||a.winner||a.bell0||a.bellN||a.finish) LOG_INFO("[V3-measure-wave] tid=%d g=%d ready=%llu start=%llu fill=%llu firstcmd=%llu tailcmd=%llu staged=%llu running=%llu winner=%llu bell0=%llu bellN=%llu finish=%llu",tid,g,a.ready,a.start,a.fill,a.firstcmd,a.tailcmd,a.staged,a.running,a.winner,a.bell0,a.bellN,a.finish);
            if(a.firstsink||a.lastsink||a.certificate||a.exposed||a.ext||a.retire||a.syncTry) LOG_INFO("[V3-measure-outer] tid=%d g=%d firstsink=%llu lastsink=%llu certificate=%llu exposed=%llu ext=%llu retire=%llu syncTry=%llu",tid,g,a.firstsink,a.lastsink,a.certificate,a.exposed,a.ext,a.retire,a.syncTry);
            if(a.gated||a.plain||a.batches||a.words||a.terms||a.parts||a.blocks||a.promoted||a.seen||a.cas||a.lost) LOG_INFO("[V3-measure-meter] tid=%d g=%d gated=%llu plain=%llu batches=%llu words=%llu terms=%llu parts=%llu blocks=%llu promoted=%llu seen=%llu cas=%llu lost=%llu",tid,g,a.gated,a.plain,a.batches,a.words,a.terms,a.parts,a.blocks,a.promoted,a.seen,a.cas,a.lost);
            auto points=[&](U *x,int side){
                if(x[0]||x[1]||x[2]||x[3]||x[4]||x[5]||x[6]||x[7])
                    LOG_INFO("[V3-measure-point] tid=%d g=%d side=%d root=%llu cast=%llu castEnd=%llu gu=%llu guEnd=%llu down=%llu downEnd=%llu end=%llu",
                             tid,g,side,x[0],x[1],x[2],x[3],x[4],x[5],x[6],x[7]);
            };
            points(a.p,0);points(a.d,1);
        }
    }
};
alignas(128) inline Measuring cpu[6]{};
inline Measuring &local(){
    // Enabled active workers alone execute the instrumented scheduling operations.
    int tid=platform_aicpu_affinity_thread_idx();
    always_assert(tid>=0 && tid<6);
    return cpu[tid];
}
inline int id(const GraphExecution &e){return e.outer_slot->to_descriptor().task_id.local_id();}
inline Row &of(const GraphExecution &e){return local().at(id(e));}
inline Row &of(const ChipTaskSlotState &v){
    return of(*static_cast<const GraphExecution *>(v.graph_context));
}
inline int inside(int n,int mark){
    if(mark==0)return 0;
    if(mark==7)return n-1;
    if(n==8)return -1;
    if(n==277){
        constexpr int map[]={0,38,42,46,173,191,275};
        return map[mark];
    }
    const int cast=(V3_CUT==0?14:V3_CUT==1?26:n==309?8:6);
    const int gu=cast+6;
    const int down=gu+187;
    int map[]={0,cast,cast+4,gu,gu+169,down,down+84};
    return map[mark];
}
inline void prefix(GraphExecution &e,int start,int last){
    auto &m=local();
    auto &r=m.at(id(e));
    ++m.countUpper;
    m.tasksVisible+=last-start;
    for(int i=0;i<8;++i){
        int x=inside(e.task_count,i);
        if(start<=x && x<last)r.p[i]=tick();
    }
}
// In F6 local HDS completion and the P path each own disjoint task ids.
// Start each side record before publishing its native completion. Read the
// predecessor after the real graph dependency. No observer wakes production.
inline std::atomic<U> done[cap][310]{};
inline void resolved(GraphExecution &e,int x){
    auto &m=local();
    int g=id(e);
    if(unsigned(g)>=cap-1||unsigned(x)>=310){++m.bad;return;}
    auto &r=m.at(g);
    done[g][x].store(tick(),std::memory_order_release);
    for(int i=0;i<8;++i)if(inside(e.task_count,i)==x){
        U v=0;
        for(int j=e.fanin_offsets[x];j<e.fanin_offsets[x+1];++j){
            auto t=done[g][e.fanin_indices[j]].load(std::memory_order_acquire);
            if(!t)++m.bad;
            if(t>v)v=t;
        }
        r.d[i]=v;
    }
}
inline int enabled(int tid){
    return tid>=0 && tid<6 && platform_aicpu_affinity_thread_idx()==tid;
}
inline void start(int tid){
    auto &m=cpu[tid];
    new(&m) Measuring{};
    m.entry=tick();
}
} // namespace hbgdiag
