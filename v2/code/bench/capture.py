"""Equal logging, output path, starting state and host boundary for levels 0-3.
The same prebuilt callable & combined.py run each time. One timed invocation.
"""
from pathlib import Path
import sys,os,time,runpy,shutil
import torch
from simpler.worker import Worker
from simpler import task_interface as task

level=int(sys.argv.pop(1))
assert level in range(4) and sys.argv[2]=='verify' and sys.argv[4]=='1'
out=Path(sys.argv[-1]).resolve()
t0=Worker.run
measure=[]
def timed(self,chip,args,cfg,*a,**kw):
    assert not cfg.enable_chip_swimlane
    cfg.enable_chip_swimlane=level
    cfg.output_prefix=str(out/'raw')
    task._bind_host_log_session_directory()
    begin=time.perf_counter_ns()
    result=t0(self,chip,args,cfg,*a,**kw)
    elapsed=time.perf_counter_ns()-begin
    measure.append(elapsed)
    print('INSTRUMENT',level,elapsed,flush=True)
    return result
Worker.run=timed
try:
    runpy.run_path(str(Path(__file__).with_name('combined.py')),run_name='__main__')
finally:
    assert len(measure)==1
    assert task._flush_host_log(3000)
    assert not task._host_log_dropped_records()
    spool=Path(task._native_host_log_directory()).resolve()
    assert spool.is_relative_to(Path(os.environ['TMPDIR']).resolve())
    assert spool==task._HOST_LOG_SESSION_DIRECTORY.resolve()
    for i,p in enumerate(sorted(spool.rglob('*'))):
        assert not p.is_symlink()
        if p.is_file():
            assert p.stat().st_size<=8*1024**2
            shutil.copyfile(p,out/f'host{i}.log')
            print('HOST-SPOOL',i,p.stat().st_size,flush=True)
