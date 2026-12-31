"""Freeze diagnostic overlays on the *host* binding path only."""
from capture import *
import tempfile
path='src/a2a3/runtime/host_build_graph/host/runtime_maker.cpp'
steps={
  "580": "definitions",
  "592": "staging|block_bytes",
  "614": "frame",
  "639": "publish|block_bytes",
  "802": "resume",
  "811": "static_arena|device_arena_bytes",
  "855": "leases",
  "878": "run_staging|upload_bytes",
  "882": "image_copy|copied_bytes",
  "886": "image_compact|image_bytes",
  "895": "prerequisites",
  "919": "enter_orch",
  "923": "mirror",
  "924": "header|sm_segs.storage",
  "945": "scratch",
  "953": "orchestrator",
  "960": "sm_handle",
  "1027": "graph_state",
  "1036": "record",
  "1038": "record_join",
  "1086": "finish",
  "1105": "rebase_graph",
  "1181": "shape|heap_bytes",
  "1383": "start",
  "1427": "validate",
  "1583": "args",
  "1612": "reserve",
  "1669": "wire",
  "1677": "unbind",
  "1689": "park",
  "1695": "handoff"
}
clock=r'''#include <sys/resource.h>
#include <time.h>
#include <cstdio>
#include <cstdlib>
// Diagnostic-only overlay on the host. A call finishes collecting all timestamps
// before printing. The STRACE bind includes printing and is never used for ranking.
namespace {
struct Hbg3Clock {
    using Tick=long long;
    struct Moment {
        const char *name;
        unsigned long long bytes;
        Tick wall,cpu;
        long pages,vol,preempt;
    };
    Moment values[64]{};
    bool active=false;
    int n=0,id=0;
    static Tick now(clockid_t type){
        timespec t{};
        if(clock_gettime(type,&t))std::abort();
        return Tick(t.tv_sec)*1000000000+t.tv_nsec;
    }
    void mark(const char *name,unsigned long long bytes=0){
        if(!active)return;
        rusage u{};
        if(getrusage(RUSAGE_THREAD,&u)||n==64)std::abort();
        values[n++]={name,bytes,now(CLOCK_MONOTONIC),now(CLOCK_THREAD_CPUTIME_ID),
                     u.ru_minflt,u.ru_nvcsw,u.ru_nivcsw};
    }
    void start(){
        n=0;
        active=std::getenv("HBG3_ARCHIVE_TRACE")!=nullptr;
        if(!active)return;
        ++id;mark("begin");mark("sample");
    }
    void finish(){
        if(!active)return;
        active=false;
        for(int i=1;i<n;++i){
            const auto &a=values[i-1],&b=values[i];
            std::fprintf(stderr,
                "[V3-binding] id=%d slot=%d stage=%s ns=%lld cpu=%lld pages=%ld wait=%ld preempt=%ld bytes=%llu\n",
                id,i,b.name,b.wall-a.wall,b.cpu-a.cpu,b.pages-a.pages,b.vol-a.vol,b.preempt-a.preempt,b.bytes);
        }
    }
};
thread_local Hbg3Clock hbg3Timer;
}
'''
def make(label,parent):
    ref=build(parent,False)
    assert path not in ref['overlays']
    assert sha((F/path).read_bytes())=='7803e8b809dc941887a5d2eaab9673be4dbb54e795afd254bd63bd11a57040b9'
    src=[]
    for line,s in enumerate((F/path).read_text().splitlines(),1):
        src.append(s.rstrip())
        if line==41:src+=clock.splitlines()
        if str(line) not in steps:continue
        code=steps[str(line)]
        step,_,expr=code.partition('|')
        if step=='start':src+=['    hbg3Timer.start();']
        else:
            src+=['    hbg3Timer.mark("'+step+'"'+(', '+expr if expr else '')+');']
            if step=='handoff':src+=['    hbg3Timer.finish();']
    with tempfile.TemporaryDirectory(dir=ROOT.parent/'tmp') as tmp:
        f=Path(tmp)/'clocked.cpp'
        f.write_bytes(('\n'.join(src)+'\n').encode())
        derive(label,'Non-ranking host bind intervals, self time and page deltas. Companion of '+parent,
               parent,{'DIAG':3},{path:str(f)})
if __name__=='__main__':
    for arg in sys.argv[1:]:make(*arg.split('='))
