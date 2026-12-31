"""Static geometry of the untouched MIX, and observed order statistics.
The time of a whole head is not a measured per-stack service time. The
parallel bounds below charge no reduction, no fill/drain and no traffic.
"""
from common import *
from source_delta import restore
def fact():
    ref=restore()['F']
    root='examples/a2a3/tensormap_and_ringbuffer/qwen3_14b_decode/'
    path=root+'kernels/vendor/paged_attention_cce/'
    vend='vendor/fused_infer_attention_score/'
    def readfile(name):return ref[path+name].decode()
    tiler=readfile('tiling/qwen_fai_runtime_tiler.hpp')
    body=readfile('kernel/fai_body.hpp')
    geom=readfile(vend+'kernel_common.hpp')
    rope=readfile('kernel/rope_qkv_generated.hpp')
    entry=readfile('attention_rope/entry.cpp')
    old=readfile(vend+'flash_attention_regular.h')
    orch=ref['examples/a2a3/host_build_graph/qwen3_14b_decode/kernels/orchestration/decode_fwd_layers.cpp'].decode()
    def has(buf,*lines):assert all(stmt in buf for stmt in lines),[x for x in lines if x not in buf]
    has(orch,'attention_core_num_inline188 = 24','MixedKernels mixed_11 = {11, 12, 12}',
        'pa_workspace_ci_shapes[1] = {66132544}','launch_spec.set_block_num(attention_core_num_inline188)')
    has(tiler,'kNumHeads = 40','kNumKvHeads = 8','kHeadDim = 128','kMaxBatch = 16','kBlockSize = 128',
        'kPlanningCoreNum = 24','kKvTile = 512',"kBaseWorkspaceSize = 66'060'288",
        'cumulative_q_lengths[batch_idx] = batch_idx + 1','tasks_per_batch = kNumKvHeads',
        'tiling.totalTaskNum = tasks_per_batch * batch','fill_task_counts(tiling, batch);','zero_tiling(tiling);')
    init=tiler.split('QWEN_FAI_TILER_FUNCTION bool build(')[-1]
    path_taken=tiler[tiler.index('QWEN_FAI_TILER_FUNCTION void zero_tiling'):tiler.index('QWEN_FAI_TILER_FUNCTION void init_core_info')]+tiler[tiler.index('QWEN_FAI_TILER_FUNCTION void fill_workspace'):]
    assert 'coreInfo' not in init and 'needCoreNum' not in path_taken
    assert 'tiling.needCoreNum = core_idx + 1;' in tiler and 'consume_remaining' not in path_taken
    assert 'initialize_tiling(tiling, batch' in init and 'fill_workspace(tiling);' in init
    has(body,'kQwenRopeCores = 32','rope_lane = block_idx * 2 + sub_block_idx','AscendC::SyncAll<false>()',
        'if (rope_lane < kQwenRopeCores)','FaiKernel::inputLayout::TND')
    has(rope,'v27 = 32;','v29 = 4;','v38 = 128;','v28 = 2;','i80 += v28','if (v82 < v38)','if (v83 < v38)')
    has(entry,'tiling->needCoreNum != 0','run_qwen_fai<false, true>(args)')
    has(old,'taskIdx += uint32_t(coreNum)','taskIdx >= curTotalTaskNumTmp','curBatchTmp < batch - 1',
        'curTotalTaskNumTmp += curQNBlockNumTmp * curQSBlockNumTmp','while (taskIdx')
    has(geom,'Q_TILE_CEIL = 128','N_SPLIT_HELPER = 2','MAX_KV_STACK_LEN = 512',
        '(Q_TILE_CEIL / qSeqlen) / N_SPLIT_HELPER * N_SPLIT_HELPER','uint32_t qSBlockTile = Q_TILE_CEIL;')
    # The old RoPE index is KV head major. The subsequent attention loop is batch major.
    pairs=Counter(divmod(lane+j*32,16) for lane in range(32) for j in range(4))
    covered=Counter()
    seen=[];rows=[]
    for core in range(24):
        jobs=list(range(core,128,24));prefix=0
        for task in jobs:
            b=0;pre=0;end=8
            while task>=end and b<15:
                b+=1;pre=end
                group=40//8
                qn=max(1,min(group,(128//1)//2*2))
                blocks=math.ceil(group/qn)*8*math.ceil(1/128)
                assert blocks==8
                end+=blocks
                prefix+=1
            kv=task-pre
            assert (b,kv)==divmod(task,8)
            seen.append(task)
            covered[kv,b]+=1
        rows.append(dict(logical=core,heads=len(jobs),batch=' '.join(str(t//8) for t in jobs),
          kv_head=core%8,increments=prefix,loop_qkv_reads=prefix*3,redecode_reads=sum(2+(t>=8) for t in jobs)))
    assert covered==pairs and len(pairs)==128 and max(pairs.values())==1 and sorted(seen)==list(range(128))
    assert sum(x['increments'] for x in rows)==960 and Counter(x['heads'] for x in rows)=={5:16,6:8}
    write('mix_domains',rows)
def hypothesis():
    limits=[]
    for key,seq in [('m',3500),('s',2049),('d',2113),('w',2057),('e',3167)]:
        stacks=math.ceil(seq/512)
        for splits in (1,2,3):
            assert splits<=stacks
            pieces=[(i+1)*stacks//splits-i*stacks//splits for i in range(splits)]
            assert sum(pieces)==stacks and min(pieces)>0 and max(pieces)-min(pieces)<=1
            jobs=[5*stacks]*24
            for i,n in enumerate(pieces):
                for j in range(8):jobs[8*i+j]+=n
            assert sum(jobs)==128*stacks
            # One float log-partition and 128 float values per partial query.
            partial=0 if splits==1 else 8*5*splits
            lse=(partial*4+511)//512*512
            o=partial*128*4
            extra=66132544-66060288
            cap=math.ceil(128*stacks/24)
            limits.append(dict(shape=key,seq=seq,stacks=stacks,splits=splits,last=seq-(stacks-1)*512,
                intervals=' '.join(map(str,pieces)),total=sum(jobs),peak=max(jobs),min_load=min(jobs),unit_bound=cap,
                excess=max(jobs)-cap,full=6*stacks,partial_heads=partial,LSE=lse,output=o,
                workspace_slack=extra-lse-o,head_fraction=1-max(pieces)/stacks))
            assert max(jobs)>=cap and extra>=lse+o
    write('mix_stack_scenarios',limits)
    points=[]
    for key,rs in groups(read('launch_wave'),['tag','arm','level']).items():
        rs=[r for r in rs if int(r['layer'])>0]
        assert len(rs)==39
        def n(k):return [float(r[k]) for r in rs]
        geom=[int(r['high_count'])==24 and int(r['high_aic'])==8 and int(r['late_cubes'])==8 for r in rs]
        shift=mean(n('band_diff'))
        points.append(dict(zip(('tag','arm','level'),key),n=len(rs),predicted_cardinality=sum(geom),
             same_owner=int(sum(n('one_owner'))) if key[2]=='3' else '',late_earlier=mean(n('start48'))-mean(n('start24')),
             avg_gap=mean(n('fixed_gap')),min_gap=min(n('fixed_gap')),p50_gap=median(n('fixed_gap')),
             contrast=shift,tail_mass=mean(n('final_skew')),span=mean(n('duration')),skew=mean(n('skew')),
             vector_start=mean(n('last_vector')),Q_to_completion=mean(n('tailQ')),
             budget_2=shift*3/7,budget_3=shift*4/7))
    write('mix_band_stats',points)
    print('MIX',len(points),'traces,',sum(r['predicted_cardinality'] for r in points),'of',39*len(points),'steady waves agree in cardinality')
if __name__=='__main__':
    fact()
    hypothesis()
