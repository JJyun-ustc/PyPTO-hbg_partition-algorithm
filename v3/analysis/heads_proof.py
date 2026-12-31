"""Compile-time constraints on the two RoPE mappings. Device timings are separate."""
from common import *
from source_delta import restore
sys.path.insert(0,str(ROOT/'code/v3/tests'))
import heads

def run():
    f=restore()['F']
    def text(name):return f[heads.PATH+name].decode()
    schedules=[]
    for w in (32,48):
        p=text('kernel/rope_qkv_generated.hpp').replace('v27 = 32;',f'v27 = {w};')
        q=text('kernel/fai_body.hpp').replace('kQwenRopeCores = 32;',f'kQwenRopeCores = {w};')
        schedules+=heads.proof(p,q,w)
    pre=heads.prefixes(text('tiling/qwen_fai_runtime_tiler.hpp'))
    receipts=[]
    for item in sorted((ROOT/'code/v3/arms').glob('Z*.json')):
        d=json.loads(item.read_bytes())
        t=d['flags']['TUNE']
        if not t:continue
        def actual(k):
            p=heads.PATH+k
            if p not in d['overlays']:return f[p].decode()
            ov=d['overlays'][p]
            data=(ROOT/'code/v3/revisions'/ov['revision']/p).read_bytes()
            assert sha(data)==ov['sha256']
            return data.decode()
        w=48 if t&2 else 32
        g=actual('kernel/rope_qkv_generated.hpp')
        b=actual('kernel/fai_body.hpp')
        mapped=heads.proof(g,b,w)
        assert mapped==[q for q in schedules if q['width']==w]
        src=actual('vendor/fused_infer_attention_score/flash_attention_regular.h')
        if (t&1) and t<4:
            assert all(s in src for s in ('curBatchTmp = taskIdx / 8u;', 'qNBlockIdxCur = taskIdx % 8u;',
                                          'FaiKernel::inputLayout::TND && PAGED_CACHE_FLAG'))
        receipts.append(dict(arm=item.stem,tune=t,lanes=w,events=sum(x['events'] for x in mapped),
                             rope=sha(g.encode()),body=sha(b.encode()),attention=sha(src.encode())))
    if receipts:write('head_binary_sources',receipts)
    write('head_ownership',schedules)
    write('head_prefixes',pre)
    assert all(x['steps']==4*x['batch']*(x['batch']-1) for x in pre)
    print('Event schedules',Counter((x['width'],x['pairs'],x['events']) for x in schedules),
          'prefix cases',len(pre))
if __name__=='__main__':run()
