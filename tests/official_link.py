"""Replay only the real host ELF with official argument descriptors. No NPU use."""
import argparse
import ctypes
import json
import os
from pathlib import Path
import re
import shlex
import subprocess
import sys
import tempfile

ROOT=Path(os.environ["PACK"])
LAB=Path(os.environ["LAB"])
SOURCE=ROOT/"simpler"
sys.path.insert(0,str(ROOT/"tools"))
os.chdir(SOURCE)


def build():
    host=SOURCE/"build/cache/a2a3/onboard/host_build_graph/host"
    config=json.loads((host/"compile_commands.json").read_text())
    cmd=next(row["command"] for row in config if row["file"].endswith("runtime_maker.cpp"))
    flags=[x for x in shlex.split(cmd) if x.startswith(("-I","-D","-std=")) and x!="-DNDEBUG"]
    host=SOURCE/"build/lib/a2a3/onboard/host_build_graph"
    assert (host/"libhost_runtime.so").is_file()
    binary=LAB/"build/official-link"
    subprocess.run(["g++",*flags,"-UNDEBUG","-pthread","-O2","../tests/official_link.cpp",
                    "-L"+str(host),"-Wl,-rpath,"+str(host),"-lhost_runtime","-ldl","-o",binary],check=True)
    return binary


def specs(suite,shape):
    from simpler.task_interface import TensorTransfer
    if suite=="U":
        from simpler_setup.goldens.qwen3_14b_decode import param_specs
        return [(q.dtype,q.shape,None) for q in param_specs()],[]
    if suite in ("stack","local"):
        from ds_run import tensor,slots,exports,route
        given=exports(suite)
        if suite=="local":
            given.update(route(shape))
        tensors=[]
        for name in slots(suite):
            t=given[name] if name in given else tensor(name)
            tensors.append((str(t.dtype).split(".")[-1].upper(),list(t.shape),None))
        return tensors,[]
    from operators import scene,pa_params,bg_params,TensorArg,torch
    family=suite.split("_")[0]
    cls,_=scene(family,True)
    params=pa_params(cls,shape) if family=="attention" else bg_params(shape)
    torch.manual_seed(1234)
    args=cls().generate_args(params)
    tensors=[]
    scalars=[]
    for field in args.specs:
        t=field.value
        if isinstance(field,TensorArg):
            data=None if field.transfer!=TensorTransfer.NONE else bytes(t.contiguous().view(torch.uint8).numpy())
            tensors.append((str(t.dtype).split(".")[-1].upper(),list(t.shape),data))
        else:
            value=ctypes.string_at(ctypes.addressof(t),ctypes.sizeof(t))
            scalars.append(int.from_bytes(value,sys.byteorder))
    return tensors,scalars


def integration(binary,folder,suite,shape,levels):
    tensors,scalars=specs(suite,shape)
    topology=(ROOT/"audit/topology.txt").read_text()
    hardware=re.search(r"stream.cube=(\d+) stream.vector=(\d+)",topology)
    fields=[*hardware.groups(),len(tensors),len(scalars)]
    for dtype,dims,host in tensors:
        fields.extend([dtype,int(host is not None),len(dims),*dims])
        if host:fields.extend(host)
    fields.extend(scalars)
    message=" ".join(map(str,fields))+"\n"
    key=(LAB/"logs"/(suite+".artifact")).read_text().strip()
    cache=SOURCE/"build/cache/kernels"/key/"callable.bin"
    for level in levels:
        print("HOST-LINK",suite,shape,level,flush=True)
        args=[binary,cache,folder/"orchestration.so",str(4 if level<4 else 6),str(level)]
        if opts.tables:
            assert opts.tables.resolve().is_relative_to(LAB)
            opts.tables.mkdir(exist_ok=True,parents=True)
            args.append(opts.tables/f"{suite}-{shape}-o{level}.csv")
        subprocess.run(args,
                       input=message,text=True,check=True)


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--only",nargs="+")
    p.add_argument("--tables",type=Path)
    p.add_argument("--levels",type=int,nargs="+",default=[1,2,3,4])
    p.add_argument("--skip-build",action="store_true")
    p.add_argument("--build-only",action="store_true")
    opts=p.parse_args()
    program=LAB/"build/official-link" if opts.skip_build else build()
    if opts.build_only:sys.exit(0)
    import torch
    torch.set_num_threads(4)
    with tempfile.TemporaryDirectory(dir=LAB/"tmp") as folder:
        for suite,shape in [("U","m"),("stack","all"),("local","native"),("attention_graph","wide"),
                            ("attention_graph","ragged"),("bgemm_graph","128x2x250x1"),("bgemm_graph","128x2x250x4")]:
            if not opts.only or suite in opts.only:
                integration(program,Path(folder),suite,shape,opts.levels)
