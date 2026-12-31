"""Extract the production decoder layer code. No performance instrumentation, metadata only."""
from pathlib import Path
import sys,hashlib,re,json
here=Path(__file__).resolve().parent
src=here.parents[1]/'work'
pat='examples/a2a3/host_build_graph/qwen3_14b_decode/kernels/orchestration/decode_fwd_layers.cpp'
native=(src/'F'/pat).read_text()
record=here.parent/'revisions'
def body(t):
    i=t.index('auto layer_view =')
    j=t.index('layer_view(ext_post_rms_weight, layer, 1);',i)
    return t[i:t.index(';',j)+1]
def fn(t,head):
    a=t.index(head)
    return t[a:t.index('\n}',a)+2]
def stamp(tag,text):
    print('SUBJECT',tag,len(text),hashlib.sha256(text.encode()).hexdigest())
def make(out):
    cases=body(native)
    stamp('F-body',cases)
    assert cases.count('layer_view(')==13
    for a in ('PF','ZFX','ZRT','ZTP','ZB'):
        same=body((src/a/pat).read_text())
        assert same==cases
        stamp(a,same)
    c=fn((src/'C'/pat).read_text(),'HbgTensor layer_view(')
    d=fn((src/'D2'/pat).read_text(),'HbgTensor layer_view(')
    u=(record/'ZU0'/pat).read_text()
    check=fn(u,'bool checked_slice(')
    assert fn(u,'HbgTensor layer_view(')==c==d
    stamp('CDU',d);stamp('U-check',check)
    for a in ('F','C','D2','ZB'):
        assert (src/a/'src/common/host_build_graph/tensor.h').read_bytes()==(src/'F/src/common/host_build_graph/tensor.h').read_bytes()
    args=re.findall(r'const simpler::hbg::Tensor &(ext_\w+) = orch_args.tensor\((\d+)\).ref\(\);',native)
    assert [int(i) for x,i in args]==list(range(20))
    consts='\n'.join('        const auto &'+x+'=inputs['+i+'];' for x,i in args if x in cases)
    # Test the named calls and their actual argument order, not an invented stride rule.
    stmt=(here/'views.in.cpp').read_text().replace('// @LAMBDA',cases).replace('// @DECLS',consts)
    stmt=stmt.replace('// @CD',d).replace('// @CHECK',check)
    out.write_text(stmt)
    stamp('generated',stmt)
if __name__=='__main__':make(Path(sys.argv[1]))
