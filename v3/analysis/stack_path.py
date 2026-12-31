"""Check paged source and producer/reducer index rules in the inherited FAI code.
No simulation of cache coherence or undocumented instruction queue counts.
"""
from common import *
from source_delta import restore
def source():
    ref=restore()['F']
    root='examples/a2a3/tensormap_and_ringbuffer/qwen3_14b_decode/kernels/vendor/paged_attention_cce/'
    vend='vendor/fused_infer_attention_score/'
    def get(k):return ref[root+k].decode()
    body=get('kernel/fai_body.hpp')
    src=get(vend+'flash_attention_regular.h')
    common=get(vend+'kernel_common.hpp')
    tiler=get('tiling/qwen_fai_runtime_tiler.hpp')
    for needle in ('PRE_LAUNCH = 2;', 'MAX_KV_STACK_LEN = 512;'):assert needle in common
    assert 'kBlockSize = 128;' in tiler
    assert 'Epilogue::LseMode::NONE' in body and 'Epilogue::SinkMode::DISABLE' in body
    for needle in ('stackSeqCount = 0','kvStart = stS2IdxNow','kvEnd + preKVNum',
            'stackSeqCount % (PRE_LAUNCH + 1U)','kvSIdx >= kvStart + preKVNum',
            'nowkvSIdx = kvSIdx - preKVNum','(stackSeqCount - PRE_LAUNCH) % (PRE_LAUNCH + 1U)',
            'nowkvSIdx + 1 >= kvEnd','stackSeqCount++','stackSeqCount - PRE_LAUNCH == 0'):
        assert needle in src
    for name in ('qk','pv'):
        gemm=get(vend+'attn_infra/gemm/block/block_mmad_'+name+'.hpp')
        assert 'blockStartOffset = kvStart * maxKVStackLen % pagedBlockSize;' in gemm
        assert 'nowNIdx = nIdx * maxKVStackLen / blockSize + curBlockIdx;' in gemm
        assert gemm.count('nLoop')==1
    soft=get(vend+'attn_infra/epilogue/block/block_epilogue_online_softmax.hpp')
    res=get(vend+'attn_infra/epilogue/block/block_epilogue_rescale_o.hpp')
    assert 'isFirstStackTile && isFirstRowLoop && isSplitKV' in soft
    assert 'MTE3_V>(EVENT_ID4)' in soft and 'MTE3_V>(EVENT_ID4)' in res
def rounds(L,k,rank):
    n=(L+511)//512
    lo=n*rank//k;hi=n*(rank+1)//k
    # The page IDs are logical indices in each batch's block table.
    slots={};reads=[];peak=0;pages=[];events=Counter();rows=[]
    first=last=0;lse=1
    for j in range(lo,hi+2):
        r=j-lo
        if j<hi:
            full=j<n-1
            size=512 if full else L-j*512
            assert 1<=size<=512
            s=r%3
            assert s not in slots
            extent=[];offset=lo*512%128
            assert offset==0
            if size>=128:
                partial=(size-128)%128 or 128
                m=(size-128+127)//128+1
            else:m=1;partial=size
            for u in range(m):
                count=128 if u<m-1 else partial
                page=j*512//128+u
                assert 0<=page<(L+127)//128
                extent.append((page*128,page*128+count))
                pages.append(page)
            assert sum(b-a for a,b in extent)==size
            slots[s]=j,extent
            peak=max(peak,len(slots))
            first+=int(r==0)
            if k>1 and r==0:
                assert lse==1
                lse=0
            events.update(['QK','softmax'])
        if j>=lo+2:
            prev=j-2
            s=(r-2)%3
            w,extent=slots.pop(s)
            assert w==prev
            reads+=extent
            last+=int(prev+1>=hi)
            if k>1 and prev+1>=hi:
                assert not lse
                lse=1
            events.update(['PV','rescale'])
    assert first==last==lse==1 and not slots and peak==min(3,hi-lo)
    assert set(events.values())=={hi-lo}
    assert all(a<b<=L for a,b in reads)
    return dict(start=lo,stop=hi,depth=peak,stacks=hi-lo,calls=sum(events.values()),
                max_page=max(pages),single=int(hi-lo==1)),reads,pages
def main():
    source()
    result=[]
    for n in (5,7):
        for t in range(1,513):
            L=(n-1)*512+t
            for k in (1,2,3):
                outputs=[];indices=[]
                for r in range(k):
                    work,d,h=rounds(L,k,r)
                    outputs+=d;indices+=h
                    result.append(dict(k=k,rank=r,n=n,tail=t,L=L,**work))
                assert outputs[0][0]==0 and outputs[-1][1]==L
                assert all(x[1]==y[0] for x,y in zip(outputs,outputs[1:]))
                assert indices==list(range((L+127)//128))
    write('stack_work',result)
    assert len(result)==6144
    print('Logical subranges',len(result),'single-stack',sum(v['single'] for v in result))
if __name__=='__main__':main()
