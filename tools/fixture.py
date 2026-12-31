import sys
from pathlib import Path
import torch
from simpler_setup.goldens import qwen3_14b_decode as q

torch.set_num_threads(int(__import__('os').environ['OMP_NUM_THREADS']))
seed, seq = map(int, sys.argv[1:3])
path = Path(__file__).resolve().parents[2] / 'work' / 'tmp' / f'fixture_{seed}_{seq}.pt'
assert not path.exists()
print('prepare compact fixture', seed, seq, flush=True)
base = dict(q.param_tensors(seed, seq, n_layers=1))
args = q.generate_inputs(seed, seq, n_layers=q.N_LAYERS)
for spec in q.param_specs():
    b = base[spec.name]
    full = getattr(args, spec.name)
    assert tuple(full.shape) == spec.shape
    assert torch.equal(full.reshape(-1,*b.shape), b.expand(full.numel()//b.numel(),*b.shape)), spec.name
print('all repeated inputs identical, computing full oracle', flush=True)
style=sys.argv[3]
assert style in ("standard","distinct","columns")
distinct = style!="standard"
if distinct:
    from layered import vary
    for spec in q.param_specs():
        vary(spec.name, getattr(args, spec.name),style)
    print("varied",style, flush=True)
q.compute_golden(args)
kv_index = ((args.slot_mapping.long()[:,None] * q.NUM_KV_HEADS) + torch.arange(q.NUM_KV_HEADS)).flatten()
expected = {'out':args.out.clone()}
for name in ('k_cache','v_cache'):
    layers = getattr(args,name).reshape(q.N_LAYERS,*base[name].shape)
    expected[name] = layers[:,kv_index].clone()
    layers[:,kv_index] = base[name][kv_index].unsqueeze(0)
    assert torch.equal(layers.view(torch.int16),base[name].expand_as(layers).view(torch.int16))
torch.save(dict(base=base,expected=expected,kv_index=kv_index,seed=seed,seq=seq,distinct=distinct,style=style),path)
print('fixture ready',path.name,path.stat().st_size)
