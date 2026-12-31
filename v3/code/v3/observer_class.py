"""Add inclusive and nested timers to the non-ranking companion, without touching the parent."""
from capture import *
from kernels import K
from observer_plus import Edit,H,S
from tempfile import TemporaryDirectory

FIELDS={
    'attach':'whole fresh alias frame firstFrame storage firstStorage',
    'walk':'bind csr descriptors backwards roots paired pattern',
    'work':'prepare decode construct route counted marks samples calibration',
}
def source(k,x):
    f=HERE/'revisions'/x['revision']/k
    assert sha(f.read_bytes())==x['sha256']
    return f

def emit(label,source_label):
    parent=read_arm(source_label)['parent']
    cfg=read_arm(source_label)
    assert cfg['flags']['DIAG']==2 and cfg['flags']['TOPO']==1
    assert not cfg['flags']['CUT'] and not cfg['flags']['SPLIT']
    blobs={k:source(k,x) for k,x in cfg['overlays'].items() if not k.startswith(K)}
    files={}
    def load(k):
        files[k]=Edit(k,blobs[k].read_text())
        return files[k]
    ob=load(H+'v3_observe.h')
    records=[];body=[]
    for group,fields in FIELDS.items():
        keys=fields.split()
        records.append('    U '+','.join('x_'+x+'=0' for x in keys)+';')
        fmt=' '.join(x+'=%llu' for x in keys)
        body.append('        LOG_INFO("[V3-loc-'+group+'] tid=%d '+fmt+'",tid,'+
                    ','.join('x_'+x for x in keys)+');')
    ob.before('    void report(int tid){','\n'.join(records))
    ob.after('    void report(int tid){','''        auto firstTick=tick();
        for(int t=0;t<512;++t){auto now=tick();x_calibration+=now-firstTick;firstTick=now;}
'''+'\n'.join(body))
    g=load(H+'device/graph_execution.cpp')
    g.after('#include "host_build_graph/v3_schema.h"','#include "host_build_graph/v3_observe.h"')
    # All per-thread accumulations are local to the reader.
    g.after('bool bind_graph_topology(GraphExecution &execution, const GraphImageView &image, const GraphImageValue &object) {',
            '''    auto &cost=hbgdiag::local();
    auto t0=hbgdiag::tick();''')
    g.before('    int tpos=0,spos=0;','    auto t1=hbgdiag::tick();')
    g.before('    int32_t observed_roots = 0;','    auto t2=hbgdiag::tick();')
    g.before('    if (observed_roots != definition.root_count) return false;','    auto t3=hbgdiag::tick();')
    g.before('    if(!hbg3::validate_csr(definition.task_count,definition.edge_count,rows,indices,fo_rows,fo_indices,',
             '    auto t4=hbgdiag::tick();')
    g.change('    return hbg3::native_dependencies(definition.task_count,rows,indices);',
             '''    auto t5=hbgdiag::tick();
    bool ok=hbg3::native_dependencies(definition.task_count,rows,indices);
    auto t6=hbgdiag::tick();
    cost.x_bind+=t6-t0;
    cost.x_csr+=t1-t0;cost.x_descriptors+=t2-t1;cost.x_backwards+=t3-t2;
    cost.x_roots+=t4-t3;cost.x_paired+=t5-t4;cost.x_pattern+=t6-t5;
    return ok;''')
    g.after('const GraphExecution *prior) {','''    auto &loc=hbgdiag::local();
    const auto enter=hbgdiag::tick();''')
    g.before('    TaskPayload &payload = outer_slot.to_payload();','    const auto head=hbgdiag::tick();')
    g.before('    execution->definition_offset = object.image_offset;','    const auto got=hbgdiag::tick();')
    g.after('    outer_slot.graph_context = execution;', '''    const auto depart=hbgdiag::tick();
    loc.x_whole+=depart-enter;
    loc.x_frame+=head-enter;loc.x_storage+=got-head;
    if(execution->v3_reused)loc.x_alias+=depart-enter;
    else {
        loc.x_firstFrame+=head-enter;loc.x_firstStorage+=got-head;loc.x_fresh+=depart-enter;
    }''')
    # Capture each materialization as a whole. Never place a timer in a per-element loop.
    g.before('    if (!graph_definition_decode_framed(image, execution.definition_offset, &object)) {',
             '    auto df0=hbgdiag::tick();')
    g.before('    const GraphExecutionPhase phase = graph_execution_phase(execution);',
             '''    auto df1=hbgdiag::tick();
    auto &dloc=hbgdiag::local();
    dloc.x_decode+=df1-df0;
    ++dloc.x_samples;''')
    s=load(S+'scheduler.h')
    s.before('        const int32_t before = execution->materialized_tasks;',
             '''        auto &phaseLog=hbgdiag::local();
        const auto ta=hbgdiag::tick();''')
    s.after('graph_execution_materialize_slice(outer_slot, *execution, image, max_tasks, tasks_materialized);',
            '        const auto tb=hbgdiag::tick();')
    s.change('            graph_incremental_publish(*execution, before, execution->materialized_tasks);',
             '''            const int32_t after=execution->materialized_tasks;
            graph_incremental_publish(*execution,before,after);
            ++phaseLog.x_marks;
            phaseLog.x_counted+=after-before;''')
    s.after('            phaseLog.x_counted+=after-before;\n        }',
            '''        const auto tc=hbgdiag::tick();
        phaseLog.x_construct+=tb-ta;
        phaseLog.x_route+=tc-tb;
        phaseLog.x_prepare+=tc-ta;''')
    with TemporaryDirectory(dir=ROOT.parent/'tmp') as folder:
        for j,(k,v) in enumerate(files.items()):
            p=Path(folder)/str(j)
            p.write_bytes(('\n'.join(line.rstrip() for line in v.raw.splitlines()).rstrip()+'\n').encode())
            blobs[k]=p
        derive(label,'Localize, topology and materialization attribution only. No ranking.',parent,{'DIAG':2},blobs)
if __name__=='__main__':
    emit('ZQPH','ZQKA')
