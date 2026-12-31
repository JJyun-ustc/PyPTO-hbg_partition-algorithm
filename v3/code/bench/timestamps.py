"""Instrumentation-only F/C/D2 twins. Never enter any speed ranking.
Sampling sparse CPU boundary stamps on the target. See the phase table in 01.
"""
from pathlib import Path
from hashlib import sha256
import sys
ROOT=Path(__file__).resolve().parents[1]/'work'
BASE={'PF':'F','PC':'C','PD':'D2'}
EXEC='src/a2a3/runtime/host_build_graph/aicpu/aicpu_executor.cpp'
COLD='src/a2a3/runtime/host_build_graph/runtime/scheduler/scheduler_cold_path.cpp'

def twin(name,source):
    if name not in (EXEC,COLD):
        return source
    code=source.decode()
    def insert(anchor,line,after=False):
        nonlocal code
        assert code.count(anchor)==1,anchor
        code=code.replace(anchor,anchor+'\n'+line if after else line+'\n'+anchor)
    if name==EXEC:
        def mark(phase,start,stop):
            insert(start,'    aicpu_phase_start(AicpuPhase::'+phase+');')
            insert(stop,'    aicpu_phase_end(AicpuPhase::'+phase+');',True)
        mark('ConfigValidate','    sched_ctx_.handshake_partition(runtime, tidx, nthreads);',
             '    sched_ctx_.handshake_partition(runtime, tidx, nthreads);')
        insert('    if (g_aicpu_executor.init(runtime) != 0) {','    aicpu_phase_start(AicpuPhase::Preamble);')
        insert('    int32_t rc = g_aicpu_executor.run(runtime);','    aicpu_phase_end(AicpuPhase::Preamble);')
        insert('    int32_t affinity_exec_idx = platform_aicpu_affinity_thread_idx();','    aicpu_phase_start(AicpuPhase::ArenaWire);')
        insert('    if (rt != nullptr && rt->scheduler != nullptr) {\n        rt->scheduler->seed_work_queues_partition',
               '    aicpu_phase_end(AicpuPhase::ArenaWire);\n    aicpu_phase_start(AicpuPhase::SmReset);')
        insert('    seed_arrived_.fetch_add(1, std::memory_order_acq_rel);','    aicpu_phase_end(AicpuPhase::SmReset);')
        insert('    if (!sched_ctx_.is_completed() && rt != nullptr) {','    aicpu_phase_start(AicpuPhase::GraphBuild);')
        insert('    classify_arrived_.fetch_add(1, std::memory_order_acq_rel);','    aicpu_phase_end(AicpuPhase::GraphBuild);')
        insert('    bool normal_path = true;','    aicpu_phase_start(AicpuPhase::SchedWindow);')
        insert('    int32_t shutdown_rc = sched_ctx_.shutdown(thread_idx, runtime);','    aicpu_phase_end(AicpuPhase::SchedWindow);')
        mark('PostOrch','    int32_t shutdown_rc = sched_ctx_.shutdown(thread_idx, runtime);',
             '    int32_t shutdown_rc = sched_ctx_.shutdown(thread_idx, runtime);')
        insert('        snapshot_run_terminal(runtime);','        aicpu_phase_start(AicpuPhase::OrchWindow);')
        insert('    });\n\n    return run_rc;', '        aicpu_phase_end(AicpuPhase::OrchWindow);')
    else:
        insert('#include "aicpu/device_time.h"','#include "aicpu/device_phase_aicpu.h"')
        cut=code.index('void SchedulerContext::classify_partition(')
        head,code=code[:cut],code[cut:]
        ix=code.index('    for (int32_t id = lo;')
        code=code[:ix]+'    bool first_localize = true;\n'+code[ix:]
        ln=next(l for l in code.splitlines() if 'if (graph_execution_localize(' in l)
        insert(ln,'            if (first_localize) aicpu_phase_start(AicpuPhase::SoLoad);')
        insert(ln,'            if (first_localize) aicpu_phase_end(AicpuPhase::SoLoad);\n            first_localize = false;',True)
        code=head+code
    return code.encode()

def restore(label):
    src=ROOT/BASE[label]
    dst=ROOT/label
    new=[]
    manifest=(ROOT/(src.name+'.sha256')).read_text().splitlines()
    assert len(manifest)>700
    for line in manifest:
        name=line[66:]
        assert not (src/name).is_symlink() and (src/name).resolve().is_relative_to(src)
        data=(src/name).read_bytes()
        assert sha256(data).hexdigest()==line[:64]
        data=twin(name,data)
        p=dst/name
        if p.exists():
            assert not p.is_symlink() and p.read_bytes()==data
        else:
            p.parent.mkdir(exist_ok=True,parents=True)
            p.write_bytes(data)
        new.append(sha256(data).hexdigest()+'  '+name+'\n')
    dest=ROOT/(label+'.sha256')
    data=''.join(new).encode()
    if dest.exists():
        assert dest.read_bytes()==data
    else:
        dest.write_bytes(data)
    print('PHASE TWIN',label,src.name,len(new),sha256(data).hexdigest())

if __name__=='__main__':
    restore(sys.argv[1])
