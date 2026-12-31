"""Local head reduction contract and source-level negative controls. No NPU timing."""
from pathlib import Path
import math,struct,sys
from heads import PATH,reject

def f32(x):return struct.unpack('f',struct.pack('f',x))[0]
def val(i):return ((i*197)%113-56)*0.08125
def block(x,a,b,cast):
    top=max(x[a:b])
    weights=[cast(math.exp(cast(z-top))) for z in x[a:b]]
    total=cast(math.fsum(weights))
    return (cast(top+cast(math.log(total))),
            cast(math.fsum(cast(w*val(i+a)) for i,w in enumerate(weights))/total))

def merge(parts,cast):
    largest=max(l for l,y in parts)
    d=cast(math.fsum(cast(math.exp(cast(l-largest))) for l,y in parts))
    ln=cast(largest+cast(math.log(d)))
    return cast(math.fsum(cast(cast(math.exp(cast(l-ln)))*y) for l,y in parts))

def source(text):
    # Validate post-generation inclusion of the shared plan, real barrier, LSE
    # layout, local end condition, and unique epilogue data path.
    t,a,b,k,w,r,c=text
    assert 'fill_terminal(tiling,kv_seqlens);' in t and 'hbg_tail.hpp' in t
    assert 'tiling.totalSplitNodeNum=kNumKvHeads' in t
    assert 's.lseTaskOffset[j]=j*hbg_tail::pieces*hbg_tail::lse_floats' in t
    assert 'hbg_tail::supports' in a and 'scratch_desc->shapes[0]' in a
    assert 'run_qwen_fai<false, true>' in a
    assert 'CombineScale, true, true, false>' in b and b.count('SyncAll<false>();')==1
    assert 'const auto a=hbg_tail::get(coreIdx,step,n);' in k
    assert k.count('AscendC::SyncAll<false>();')==1 and 'AscendC::SyncAll();' not in k
    assert k.index('AscendC::PipeBarrier<PIPE_ALL>();')<k.index('AscendC::SyncAll<false>();')<k.index('combineScale(')
    assert 'nowkvSIdx + 1 >= kvEnd' in k and 'blockMmadPV.resetBlockStart(kvStart' in k
    assert 'isFirstStackTile && isFirstRowLoop && isSplitKV' in w
    assert 'const int64_t gmLseoffsetLse = 32 * subBlockIdx;' in r
    assert 'blockParams.gCombineLse = splitParams.gCombineLse[gmLseoffsetLse]' in r
    assert 'blockParams.gCombineo = splitParams.gCombineo[gmloffset]' in r
    assert 'srcStride = 64 - lseBlock' in c and '+ 32 * vectorsubBlockID' in c
    assert 'GetBufferByByte<ElementOutput>(GO16_UB_OFFSET + 8192)' in c
    assert c.index('Duplicate(tlUbTensor')<c.index('V_MTE2>(EVENT_ID1)')<c.index('DataCopyPad(llUbTensor')
    assert 'Exp(glUbTensor, glUbTensor, count)' in c and 'oCoreTmpGmTensor[addrOOffset + nIdx * oCount_vector]' in c

def run(get,pieces):
    base='vendor/fused_infer_attention_score/'
    inner=base+'attn_infra/epilogue/block/'
    names=['tiling/qwen_fai_runtime_tiler.hpp','attention_rope/entry.cpp','kernel/fai_body.hpp',
           base+'flash_attention_regular.h',inner+'block_epilogue_online_softmax.hpp',
           inner+'block_epilogue_rescale_o.hpp',inner+'CombineScale.hpp']
    text=[get(name) for name in names]
    source(text)
    for pos,bad in [(0,'fill_terminal(tiling,kv_seqlens);'),(1,'hbg_tail::supports'),(2,'true, true, false>'),
                    (3,'<false>();'),(3,'nowkvSIdx + 1 >= kvEnd'),(4,'&& isSplitKV'),
                    (5,'32 * subBlockIdx'),(6,'64 - lseBlock'),(6,'GO16_UB_OFFSET + 8192')]:
        trial=text[:]
        trial[pos]=trial[pos].replace(bad,'')
        reject(lambda:source(trial))
    assert f'constexpr uint32_t pieces={pieces};' in get('kernel/hbg_tail.hpp')
    worst=[0.,0.];ntrial=0
    for length in [2049,2057,2113,2560,3073,3167,3500,3584]:
        n=(length+511)//512
        cuts=[min(length,512*(r*n//pieces)) for r in range(pieces+1)]
        assert cuts[0]==0 and cuts[-1]==length
        for kind in range(6):
            x=[(0.,(i%27-13)*0.53125,8.*math.sin(i/64),
                  (-80. if i<length-1 else 80.),120. if i==512 else -120.,
                  -100+(i%33)*0.5)[kind] for i in range(length)]
            identity=lambda z:z
            _,want=block(x,0,length,identity)
            for j,cast in enumerate([identity,f32]):
                parts=[block(x,a,b,cast) for a,b in zip(cuts,cuts[1:])]
                got=merge(parts,cast)
                assert math.isfinite(got) and abs(want-got)<[1.e-11,1.e-4][j]
                worst[j]=max(worst[j],abs(want-got))
            ntrial+=1
    return dict(pieces=pieces,tests=ntrial,negatives=9,max_double=worst[0],max_f32=worst[1])
if __name__=='__main__':
    root=Path(sys.argv[1])/PATH
    print('MERGE PASS',run(lambda p:(root/p).read_text(),int(sys.argv[2])))
