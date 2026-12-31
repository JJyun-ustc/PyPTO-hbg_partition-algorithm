"""Regenerate official operator data on CPU and fingerprint actual tensors outside all timed calls."""
import argparse
import hashlib
import json
from pathlib import Path
import torch

from simpler_setup import TensorArg
from evidence import SHAPES, csvout


def digest(t):
    raw=t.detach().cpu().contiguous().reshape(-1).view(torch.uint8).numpy()
    return hashlib.sha256(memoryview(raw)).hexdigest()


def identity(test,golden,suite):
    target="out" if suite=="attention" else "C"
    items=[]
    for field in test.specs:
        data=field.value
        if isinstance(field,TensorArg):
            items.append((field.name,str(data.dtype),list(data.shape),digest(data)))
        else:
            items.append((field.name,type(data).__name__,str(getattr(data,"value",data))))
    fingerprint=hashlib.sha256(json.dumps(items,separators=(",",":")).encode()).hexdigest()
    return fingerprint,digest(getattr(golden,target))


def matrix(wrapped):
    from operators import materialize, scene
    torch.set_num_threads(4)
    for suite in ("attention","bgemm"):
        cls,_=scene(suite,wrapped)
        names=list(SHAPES[suite+("_graph" if wrapped else "_flat")])
        for shape in names if wrapped else reversed(names):
            test,golden,params=materialize(cls(),suite,shape)
            inputs,answer=identity(test,golden,suite)
            yield dict(suite=suite,shape=shape,inputs=inputs,golden=answer)
            del test,golden


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("form",choices=["graph","flat"])
    p.add_argument("out",type=Path)
    a=p.parse_args()
    results=sorted(matrix(a.form=="graph"),key=lambda r:(r["suite"],r["shape"]))
    csvout(a.out,results)
    print(a.form,len(results),"operator input and oracle fingerprints")
