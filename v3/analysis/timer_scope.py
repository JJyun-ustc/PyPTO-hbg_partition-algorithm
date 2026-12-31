"""Match the actual RunWall stamps, reducer, conversion and logger across releases."""
from common import *
from source_delta import restore
import tarfile
REL={
    'bracket':('src/a2a3/platform/onboard/aicpu/kernel.cpp',
               b'AicpuPhaseScope run_wall(AicpuPhase::RunWall);',b'\n}'),
    'scope':('src/common/platform/include/aicpu/device_phase_aicpu.h',None,None),
    'reducer':('src/common/platform/include/common/device_phase.h',
               b'reduce_aicpu_phase_windows(',b'\n}'),
    'readback':('src/common/platform/onboard/host/device_runner_base.cpp',
                b'void DeviceRunnerBase::read_device_wall_ns(',b'\n}'),
    'writeout':('src/common/platform/onboard/host/c_api_shared.cpp',
                b'const uint64_t run_wall_ns = timing.phase_ns[static_cast<int>(AicpuPhase::RunWall)];',
                b'\n    struct PhaseName')
}
def run():
    root=ROOT/'code/native'
    contents=restore()
    for label,p in [('R',root/'R.tar.xz'),('O',ROOT/'code/versions/base.tar.xz')]:
        items={}
        signed=matrix(read(label,root),['path'])
        with tarfile.open(p) as t:
            for f in t:
                if f.name not in {k[0] for k in REL.values()}:continue
                src=t.extractfile(f).read()
                file=root/'official'/f.name
                if label=='O' and file.is_file():src=file.read_bytes()
                assert signed[f.name,]['sha256']==sha(src)
                items[f.name]=src
        contents[label]=items
    block={};rows=[]
    for name in ['F','V','C','D2','O','R']:
        tree=contents[name]
        for kind,(path,start,stop) in REL.items():
            b=tree[path];value=b
            if start:
                assert b.count(start)==1,(name,path)
                begin=b.index(start)
                value=b[begin:b.index(stop,begin)]
            else:begin=0
            assert block.setdefault(kind,value)==value,(name,kind)
            rows.append(dict(model=name,part=kind,path=path,unit=sha(b),line=1+b[:begin].count(b'\n'),
                length=len(value),window=sha(value),identical_to_F=1))
    assert b'int rc = aicpu_execute(runtime);' in block['bracket']
    assert b'~AicpuPhaseScope() { aicpu_phase_end(phase_); }' in block['scope']
    assert all(s in block['reducer'] for s in [b'if (r.start_cycle < min_start)',b'if (r.end_cycle > max_end)',
              b'valid ? (max_end - min_start) : 0',b'r.end_cycle > r.start_cycle'])
    assert b'reduce_aicpu_phase_windows(buf.phases, kThreads' in block['readback']
    assert b'out.run_wall_end_cycles = run_wall_start + span_cycles' in block['readback']
    assert b'timing.run_wall_start_cycles' in block['writeout'] and b'timing.run_wall_end_cycles' in block['writeout']
    assert b'"chip.run.runner_run.device_wall"' in block['writeout']
    count=0
    for arm in sorted((ROOT/'code/v3/arms').glob('Z*.json')):
        spec=json.loads(arm.read_bytes())
        changed=set(spec['overlays'])&{k[0] for k in REL.values()}
        assert not spec['flags']['TUNE']&128
        if changed:
            # Only the explicitly enrolled diagnostic programs may read back
            # after drain. Require the complete host file less these five
            # particular inserted lines to equal the F bytes.
            path,start,stop=REL['writeout']
            allowed={8:{'ZFT1','ZFT2','ZFT3','ZFW1','ZFW2','ZFW3'},9:{'ZIC0','ZIC1','ZIC2','ZIC3'}}
            assert changed=={path} and arm.stem in allowed[spec['flags']['DIAG']],arm
            ref=spec['overlays'][path]
            assert ref['revision']=='ZFT1'
            b=(ROOT/'code/v3/revisions/ZFT1'/path).read_bytes()
            assert sha(b)==ref['sha256']
            hooks=[
                b'void v3_witness_complete(const Runtime *runtime, const HostApi *api);\n',
                b'    if (state->runtime) v3_witness_complete(state->runtime.get(), &state->host_api);\n',
                (b'        if (state->completion_rc == 0 && !state->execution_retired && state->runtime && !state->launch_not_started_proven) {\n'
                 b'            v3_witness_complete(state->runtime.get(), &state->host_api);\n        }\n')]
            absolute=b
            for hook in hooks:
                assert absolute.count(hook)==1
                absolute=absolute.replace(hook,b'')
            assert absolute==contents['F'][path]
            assert b.count(start)==1
            begin=b.index(start)
            value=b[begin:b.index(stop,begin)]
            assert value==block['writeout']
            rows.append(dict(model=arm.stem,part='writeout',path=path,unit=sha(b),line=1+b[:begin].count(b'\n'),
                             length=len(value),window=sha(value),identical_to_F=1))
        count+=1
    write('timer_fragments',rows)
    print('RunWall receipts',len(rows),'variants inheriting F timers',count)
if __name__=='__main__':run()
