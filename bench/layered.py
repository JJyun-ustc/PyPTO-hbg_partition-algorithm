def vary(name, tensor):
    """Rotate selected weight rows differently for each layer, deterministically."""
    if name not in ("input_rms_weight", "wq", "wk", "wv"):
        return
    assert tensor.is_contiguous() and tensor.shape[0] % 40 == 0
    views = tensor.view(40, -1, tensor.shape[-1])
    for i in range(1,40):
        views[i].copy_(views[i].roll(17 * i, dims=-1))
    assert not views[1].equal(views[0])
