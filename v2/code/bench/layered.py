def vary(name, tensor, style="distinct"):
    """Rotate selected weight rows differently for each layer, deterministically."""
    if style=="columns":
        if name not in ("w_gate","w_up"):return
    elif name not in ("input_rms_weight", "wq", "wk", "wv"):
        return
    assert tensor.is_contiguous() and tensor.shape[0] % 40 == 0
    views = tensor.view(40, -1, tensor.shape[-1])
    for i in range(1,40):
        views[i].copy_(views[i].roll((29 if name=="w_gate" else 37 if name=="w_up" else 17) * i, dims=-1))
    assert all(not views[i,0].equal(views[i-1,0]) for i in range(1,40))
    print("fixture variation",style,name,40,"layers",flush=True)
