"""A directed qualification set, never a source of benchmark samples."""
from pathlib import Path
import hashlib,sys,torch
LAYERS=40
WEIGHTS=('input_rms_weight','wq','wk','wv','q_norm_weight','k_norm_weight','wo','w_gate','w_up','w_down','post_rms_weight')
def digest(t):
    return hashlib.sha256(t.contiguous().view(torch.uint8).numpy().tobytes()).hexdigest()
def signature(name,t,check=True):
    assert name in WEIGHTS and t.is_contiguous()
    layers=t.view(LAYERS,-1,t.shape[-1])
    ids=[digest(x[0]) for x in layers]
    if check:assert len(set(ids))==LAYERS,name
    return ids
def rotate(name,t):
    if name not in WEIGHTS:return
    dx=(17+2*WEIGHTS.index(name))
    views=t.view(LAYERS,-1,t.shape[-1])
    for i in range(1,LAYERS):views[i].copy_(views[i].roll(dx*i,dims=-1))
    return signature(name,t)
def pages(base):
    lens=base['seq_lens'].long()
    pages=base['block_table'].long()
    assert lens.shape==(16,) and (lens>=1).all() and (lens<=5500).all()
    assert pages.shape==(688,) and torch.equal(pages,torch.arange(688))
    slots=base['slot_mapping'].long()
    pos=lens-1
    assert torch.equal(slots,pages[torch.arange(16)*43+pos//128]*128+pos%128)
    assert len(slots.unique())==16 and slots.min()>=0 and slots.max()<88064
    return (slots[:,None]*8+torch.arange(8)).flatten()
def require_finite(x):
    assert torch.isfinite(x).all()
def bits(x):
    return x.contiguous().view(torch.int16)
def untampered(x,y):
    assert torch.equal(bits(x),bits(y).expand_as(x))
def make():
    from simpler_setup.goldens import qwen3_14b_decode as q
    torch.set_num_threads(6)
    seed,seq=13017,3167
    work=Path(__file__).resolve().parents[1]/'work'
    dest=work/'tmp'/f'fixture_{seed}_{seq}.pt'
    assert not dest.exists()
    base=dict(q.param_tensors(seed,seq,n_layers=1))
    ids=pages(base)
    args=q.generate_inputs(seed,seq,n_layers=LAYERS)
    checks={}
    for spec in q.param_specs():
        name=spec.name
        x=getattr(args,name)
        assert torch.equal(x.reshape(-1,*base[name].shape),base[name].expand_as(x.reshape(-1,*base[name].shape)))
        if name in WEIGHTS:
            checks[name]=rotate(name,x)
            print('DISTINCT',name,len(checks[name]),flush=True)
    assert set(checks)==set(WEIGHTS)
    def reject(fn,label):
        try:fn()
        except AssertionError:print('REJECTED',label,flush=True);return
        raise AssertionError(label)
    for name in ('wo','w_down','post_rms_weight'):
        x=getattr(args,name).view(LAYERS,-1,getattr(args,name).shape[-1])
        mutated=x[:,0].clone()
        mutated[-1]=mutated[0]
        reject(lambda:signature(name,mutated),'layer-zero-'+name)
    for label in ('skip-output','skip-K','skip-V'):
        x=torch.ones(128,dtype=torch.bfloat16);x[-1]=float('nan')
        reject(lambda:require_finite(x),label)
    a=torch.ones(8,dtype=torch.bfloat16);b=a.clone()
    bits(b)[2]^=1
    reject(lambda:untampered(a,b),'untouched-bit')
    for name in ('slot_mapping','block_table','seq_lens'):
        v=base[name].clone()
        v[0]=v[1] if name=='slot_mapping' else 688 if name=='block_table' else 0
        reject(lambda:pages(dict(base,**{name:v})),name)
    def golden():
        q.compute_golden(args)
        out={'out':args.out.clone()}
        for name in ('k_cache','v_cache'):
            y=getattr(args,name).view(LAYERS,*base[name].shape)
            out[name]=y[:,ids].clone()
            y[:,ids]=base[name][ids].unsqueeze(0)
            untampered(y,base[name])
        for t in out.values():require_finite(t)
        return out
    normal=golden()
    changed=base['hidden_states'].clone()
    changed[0].neg_()
    args.hidden_states.copy_(changed)
    other=golden()
    for name,x in normal.items():
        assert (x.float()-other[name].float()).abs().max()>.15
        print('CHANGED',name,digest(x)[:14],digest(other[name])[:14])
    torch.save(dict(base=base,expected=normal,kv_index=ids,seed=seed,seq=seq,distinct=True,style='all',
                    alternate=other,changed=changed,checks=checks),dest)
    print('ALL LAYERS READY',dest.name,dest.stat().st_size)
if __name__=='__main__':make()
