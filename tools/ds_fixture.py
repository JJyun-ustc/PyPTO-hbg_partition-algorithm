"""Once-per-suite, CPU-only, official seed-1234 fixture streamed one tensor at a time."""

import hashlib
import json
import torch
from simpler_setup.goldens import deepseek_v4_flash_decode as ds

from deepseek import chip_spec, slots
from trial import LAB, LOGS


def materialize():
    out = LAB / "work/ds"
    out.mkdir(parents=True, exist_ok=True)
    torch.set_num_threads(4)
    full = {k: v for k, v in (slots("stack") | slots("local")).items() if isinstance(v, int)}
    assert len(full) == 69 and set(full.values()) == set(range(69))
    directions = {k: v for suite in ("stack", "local")
                  for k, v in zip(slots(suite), chip_spec(suite)["orchestration"]["signature"])}
    metadata = {}
    for key, tensor in ds.param_tensors(seed=1234):
        name = key.removesuffix("_r0")
        if name not in full:
            continue
        if name.startswith("routed_"):
            stride = ds.N_LOCAL
            assert len(tensor) == ds.FWD_NUM_LAYERS * stride
            value = tensor.narrow(0, 2 * stride, stride).clone()
            assert torch.equal(value, tensor[:stride])
        else:
            value = tensor.contiguous()
        target = out / (name + ".pt")
        torch.save(value, target.with_suffix(".tmp"))
        target.with_suffix(".tmp").replace(target)
        with target.open("rb") as saved:
            digest = hashlib.file_digest(saved, "sha256").hexdigest()
        metadata[name] = dict(sha256=digest, shape=list(value.shape), dtype=str(value.dtype),
                              direction=str(directions[name]), size=value.nbytes)
        print(full[name], name, value.nbytes, str(directions[name]), flush=True)
        del tensor, value
        if set(metadata) == set(full):
            break
    assert set(metadata) == set(full), set(full) - set(metadata)
    (LOGS / "deepseek-fixtures.json").write_text(json.dumps(metadata, indent=2) + "\n")
    with (LOGS / "deepseek-fixtures.sha256").open("w") as sums:
        for name, info in metadata.items():
            print(info["sha256"], " " + name + ".pt", file=sums)
    print("resident source bytes", sum(m["size"] for m in metadata.values()))


if __name__ == "__main__":
    materialize()
