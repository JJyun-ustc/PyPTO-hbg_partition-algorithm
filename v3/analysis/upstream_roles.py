"""Keep upstream graph-specific auto width distinct from the generic platform default.
This audit covers role assignment. It does not observe per-thread work in ranked runs.
"""
from common import *
from entry_integrity import selector
import tarfile

NATIVE=ROOT/'code/native'
PLAT='src/a2a3/platform/'
HBG='src/a2a3/runtime/host_build_graph/'
CONFIG=PLAT+'include/common/platform_config.h'
HOST=PLAT+'onboard/host/device_runner.cpp'
GRAPH=PLAT+'include/host/graph_thread_plan.h'
COLD=HBG+'runtime/scheduler/scheduler_cold_path.cpp'
EXEC=HBG+'aicpu/aicpu_executor.cpp'
EXPECT={
 'O':[(CONFIG,'PLATFORM_MAX_AICPU_THREADS = 4;'),(CONFIG,'PLATFORM_DEFAULT_AICPU_THREAD_NUM = 4;'),
      (HOST,'int resolved_aicpu = resolve_aicpu_thread_num('),
      (HOST,'static_cast<int>(user_cpus.size()), PLATFORM_DEFAULT_AICPU_THREAD_NUM'),
      (COLD,'active_sched_threads_ = aicpu_thread_num_ - 1;'),(COLD,'p_thread_idx_ = aicpu_thread_num_ - 1;'),
      (EXEC,'int32_t completed = (thread_idx == sched_ctx_.p_thread_idx()) ?')],
 'R':[(CONFIG,'PLATFORM_MAX_AICPU_THREADS = 5;'),(CONFIG,'PLATFORM_DEFAULT_AICPU_THREAD_NUM = 4;'),
      (HOST,'const bool has_graphs = run_has_graphs(runtime, 0);'),
      (HOST,'has_graphs ? graph_active_thread_count(config.aicpu_thread_num,'),
      (GRAPH,'const int count = requested == 0 ? 5 : requested;'),
      (GRAPH,'return count >= 3 && count <= PLATFORM_MAX_AICPU_THREADS && count <= usable ? count : -1;'),
      (GRAPH,'return runtime.get_graph_section_bytes() != 0;'),
      (COLD,'m_thread_idx_ = runtime->get_graph_section_bytes() != 0 ? aicpu_thread_num - 1 : -1;'),
      (COLD,'const int32_t auxiliary_threads = m_thread_idx_ >= 0 ? 2 : 1;'),
      (COLD,'active_sched_threads_ = aicpu_thread_num_ - auxiliary_threads;'),
      (COLD,'p_thread_idx_ = active_sched_threads_;'),
      (EXEC,'if (thread_idx == sched_ctx_.m_thread_idx()) {'),
      (EXEC,'completed = sched_ctx_.run_materialization_thread(runtime, thread_idx);'),
      (EXEC,'} else if (thread_idx == sched_ctx_.p_thread_idx()) {')]}
def evidence():
    lines=[]
    for n,path in [('O',ROOT/'code/versions/base.tar.xz'),('R',NATIVE/'R.tar.xz')]:
        signed=matrix(read(n,NATIVE),['path'])
        with tarfile.open(path) as a:
            data={}
            for name,part in EXPECT[n]:
                if name not in data:
                    p=NATIVE/'official'/name
                    raw=p.read_bytes() if n=='O' and p.is_file() else a.extractfile(name).read()
                    assert sha(raw)==signed[name,]['sha256']
                    data[name]=raw.decode().splitlines()
                i,s=one((i,v.strip())for i,v in enumerate(data[name],1) if part in v)
                lines.append(dict(build=n,path=name,file_sha256=signed[name,]['sha256'],line=i,statement=s))
    return lines
def run(root=OUT):
    lines=evidence()
    records=read('run_receipts',root)
    byarm=groups([r for r in records if r['mode']=='gold'],['arm'])
    kernels=groups(read('build_incore',root),['arm'])
    for n in ['O','R']:
        q=kernels[n,]
        assert len(q)==37 and all(x['diff_F']==x['sig_diff_F']=='0' for x in q)
    startup=[]
    for arm in ('O4','R4','R5'):
        rs=byarm[arm,]
        assert sorted(r['shape'] for r in rs)==list('dmsw')
        for r in sorted(rs,key=lambda x:'msdw'.index(x['shape'])):
            p=one((RAW/r['tag']).glob('[0-9]*_'+arm))
            policy=selector(p,arm)
            width=int(one(re.findall(r'Config: threads=(\d+), cores=72,',(p/'events.log').read_text(errors='replace'))))
            assert width==int(arm[-1])
            has_m=int(arm[0]=='R')
            owners=width-has_m-1
            assert owners in (2,3)
            startup.append(dict(tag=r['tag'],arm=arm,shape=r['shape'],selector=policy,observed=width,
                s_count=owners,expected_p_idx=owners,expected_m_idx=width-1 if has_m else '',
                receipt=r['binary_receipt']))
    write('upstream_thread_sources',lines)
    write('upstream_thread_start',startup)
    return len(lines),len(startup)
if __name__=='__main__':print('Native plan and width observations',run())
