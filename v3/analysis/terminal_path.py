"""Branch inputs, dispatch ABI and observed post-MIX dispersion.
The branch follows from source and the exact fixture. A clock is not a branch counter.
"""
from common import *
from source_delta import restore
import probe
from checks import SHAPES
sys.path[:0]=[str(ROOT/'code/v3'),str(ROOT/'code/v3/tests')]
from make import read_arm,HERE,PREFIX
from heads import PATH

def path_test():
    base=restore()['F']
    rows=[]
    def contains(code,*snippets):
        for s in snippets:assert s in code,s
    src=base['simpler_setup/goldens/qwen3_14b_decode.py'].decode()
    contains(src,'BATCH = 16','NUM_KV_HEADS = 8','MAX_SEQ = 5500','SEQ_TILE = 128',
        'MAX_CTX_BLOCKS = (MAX_SEQ + SEQ_TILE - 1) // SEQ_TILE','MAX_BLOCKS_PER_SEQ = MAX_CTX_BLOCKS',
        'NUM_PAGES = BATCH * MAX_BLOCKS_PER_SEQ','CACHE_ROWS = NUM_PAGES * NUM_KV_HEADS * BLOCK_SIZE',
        'ParamSpec("k_cache", (n_layers * CACHE_ROWS, HEAD_DIM)','ParamSpec("block_table", (BATCH * MAX_BLOCKS_PER_SEQ,)',
        'seq_lens = torch.full([BATCH], seq_len, dtype=torch.int32)')
    cap=(5500+127)//128
    pages=16*cap
    assert (cap,pages)==(43,688) and 40*pages*8*128//(40*1024)==pages
    assert 'seq_lens' not in (ROOT/'code/bench/layered.py').read_text()
    tags=matrix(read('host_tests'),['arm']) if '--selftest' not in sys.argv else None
    for file in sorted((HERE/'arms').glob('Z*.json')):
        label=file.stem
        d=read_arm(label);f=d['flags']
        if not f['TUNE']&12:continue
        parts={4:2,8:3,12:1}[f['TUNE']&12]
        def get(name):
            r=d['overlays'].get(name)
            raw=(HERE/'revisions'/r['revision']/name).read_bytes() if r else base[name]
            return raw.decode()
        orch=get('examples/a2a3/host_build_graph/qwen3_14b_decode/kernels/orchestration/decode_fwd_layers.cpp')
        contains(orch,'pa_workspace_ci_shapes[1] = {66132544}','KV_CACHE_ROWS_DYN / (num_layers * 1024)',
                'BLOCK_TABLE_FLAT_DYN / 16','params_t0.add_input(ext_seq_lens)','params_t0.add_output(pa_metadata)',
                'params_t0.add_scalar(pa_max_blocks_i32)','params_t0.add_scalar(pa_num_pages_i32)',
                'attention_core_num_inline188 = 24','set_block_num(attention_core_num_inline188)',
                'set_require_sync_start(true)')
        args=re.findall(r'params_t11\.add_\w+\((\w+)\)',orch)
        assert args[5:7]==['pa_workspace','pa_metadata']
        contains(get(PREFIX+'host/graph_submit.cpp'),'task.logical_block_num = args.launch_spec.block_num()')
        contains(get(PREFIX+'host/graph_recording.cpp'),'task.logical_block_num = source.logical_block_num')
        contains(get(PREFIX+'device/graph_execution.cpp'),'slot.logical_block_num = source.logical_block_num')
        rt='src/a2a3/runtime/host_build_graph/'
        contains(get(rt+'runtime/scheduler/scheduler_dispatch.cpp'),
                 'dispatch_payload.local_context.block_num = slot_state.logical_block_num')
        contains(get(rt+'common/intrinsic.h'),'return ctx->block_num;')
        contains(get(PATH+'tiling/entry.cpp'),'args[2]','args[3]','qwen_fai_tiler::build(',
                 'local_seq_lens, batch, max_blocks_per_batch, num_blocks, tiling,')
        contains(get(PATH+'tiling/qwen_fai_runtime_tiler.hpp'),'fill_terminal(tiling,kv_seqlens);',
                 'pages>tiling.maxNumBlocksPerBatch || pages>tiling.numBlocks','stacks!=5 && stacks!=7',
                 'tiling.needCoreNum=hbg_tail::threads','tiling.totalSplitNodeNum=kNumKvHeads')
        contains(get(PATH+'attention_rope/entry.cpp'),'tensor_data<uint8_t>(args, 6)','args[5]',
                 'hbg_tail::supports(tiling->batch,static_cast<uint32_t>(get_block_num(args))',
                 'scratch_desc->shapes[0],tiling->needCoreNum','run_qwen_fai<true, true>')
        contains(get(PATH+'kernel/hbg_tail.hpp'),'active==threads && blocks==threads && batch==16 && buf>=scratch')
        for shape,(seed,n) in SHAPES.items():
            length=(n+127)//128;stacks=(n+511)//512
            assert 2048<n<=3584 and stacks in (5,7) and length<=cap<=pages
            scratch=66060288+(0 if parts==1 else (64+5*128)*4*8*parts)
            assert scratch<=66132544
            if tags and (label,) in tags:
                item=f'INPUT PASS len={n} pages={cap} pool={pages} blocks=24 nodes={8 if parts>1 else 0} pieces={parts} scratch={scratch}'
                assert item in tags[label,]['tiler_inputs'].split('|')
            rows.append(dict(label=label,shape=shape,seed=seed,length=n,pages=length,capacity=cap,pool=pages,
                stacks=stacks,pieces=parts,blocks=24,scratch=scratch,free=66132544-scratch,
                maxlocal=5*stacks+math.ceil(stacks/parts)))
    return rows

def run():
    tests=path_test()
    if '--selftest' in sys.argv:
        print('Verified source path',len(tests));return
    write('terminal_path',tests)
    terms={t['label']:t['pieces'] for t in tests}
    active=[r for r in read('launch_wave') if r['arm'][:-1] in terms]
    if not active:return
    detail=[]
    for (tag,a,lev),s in groups(active,['tag','arm','level']).items():
        k=terms[a[:-1]]
        assert len(s)==40 and {int(x['layer']) for x in s}==set(range(40))
        def mid(f):return median(float(x[f]) for x in s)
        lag=[float(x['finish_vector'])-float(x['finish_cube']) for x in s]
        ratio=lambda q:sum(1 for z in s if q(z))
        detail.append(dict(tag=tag,arm=a,level=lev,pieces=k,duration=mid('duration'),
            total=sum(float(x['duration']) for x in s),tail=mid('tailQ'),launch=mid('skew'),
            finish=mid('cluster'),spread_late24=mid('band_diff'),gap=mid('fixed_gap'),
            gap_at_24=ratio(lambda r:int(r['high_count'])==24),
            gap_at_16=ratio(lambda r:int(r['high_count'])==16),
            gap_16_vector_only=ratio(lambda r:int(r['high_count'])==16 and int(r['high_aic'])==0),
            gap_at_24_gt20=ratio(lambda r:float(r['fixed_gap'])>=20.),
            aiv_later=sum(x>0 for x in lag),aiv_lag=median(lag),aiv_p95=quantile(lag)))
    write('terminal_signature',detail)
    print('Host activation cases',len(tests),'observed FD time envelopes',len(detail))
if __name__=='__main__':run()
