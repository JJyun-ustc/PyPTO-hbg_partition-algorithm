import json
import pathlib
import shlex
records = json.loads(pathlib.Path('build/cache/a2a3/onboard/host_build_graph/host/compile_commands.json').read_text())
sample = next(v for v in records if v['file'].endswith('/host/graph_submit.cpp'))
for a in shlex.split(sample['command']):
    if a.startswith(('-I', '-D', '-isystem/')) and not a.startswith(('-DNDEBUG', '-DSIMPLER_PTO_ISA_BUILD_COMMIT')):
        print(a)
