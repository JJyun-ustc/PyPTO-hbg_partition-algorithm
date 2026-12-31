"""Check the actual compiler modes used by the installed on-board runtime."""
import sys,hashlib,json,shlex,re
from pathlib import Path
root=Path(__file__).resolve().parents[1]/'work'
out=root/'logs'/sys.argv[1]
out.mkdir()
rows={}
for b in sys.argv[2:]:
    assert b in ['C','F','D0','D1','D2']
    d=root/b
    records={}
    for f in sorted((d/'build/cache/a2a3/onboard/host_build_graph').rglob('compile_commands.json')):
        assert f.resolve().is_relative_to(d)
        units=json.loads(f.read_text())
        for row in units:
            src=Path(row['file']).name
            if src not in ['scheduler_dispatch.cpp','scheduler_completion.cpp','graph_execution.cpp','scheduler_cold_path.cpp','graph_submit.cpp']:continue
            args=shlex.split(row['command'])
            selected=[a for a in args if a.startswith(('-march=','-mtune=','-O','-g','-std=','-f','-DNDEBUG',
                      '-DSIMPLER_DFX','-DSIMPLER_HOST_STRACE','-DSIMPLER_SCHED_PROFILING')) and '/' not in a]
            key=f.parent.relative_to(d/'build/cache/a2a3/onboard/host_build_graph').as_posix()+'/'+src
            records[key]=dict(tool=Path(args[0]).name,flags=selected)
    assert records
    rows[b]=records
    print('FLAGS',b,len(records),sorted(records),flush=True)
(out/'selected.json').write_text(json.dumps(rows,indent=2)+'\n')
shared=set.intersection(*(set(x) for x in rows.values()))
assert any(x.endswith('/graph_submit.cpp') for x in shared)
assert any(x.endswith('/scheduler_dispatch.cpp') for x in shared)
for f in sorted(shared):
    assert all(r[f]==rows['C'][f] for r in rows.values()),f
print('SAME FLAGS',sorted(shared))
