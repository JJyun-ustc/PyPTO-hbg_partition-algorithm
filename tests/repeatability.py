"""Repeatability audit on unmodified chip callables. Kept outside every timing table."""
import os

import torch

from operators import Worker, st, configure_logging, materialize, scene
from operator_bytes import digest, identity
import qwen
from trial import DEVICE, EXAMPLES, LAB, artifact, event, load_module, require_card
from evidence import sha


def observed(name,value,expected,previous,kept=0):
    assert value.shape==expected.shape and torch.isfinite(value).all() and torch.isfinite(expected).all()
    error=(value.float()-expected.float()).abs()
    item=dict(name=name,n=value.numel(),golden=digest(expected),actual=digest(value),preserved=kept,
              max_abs=error.max().item(),mean_abs=error.mean().item())
    if name in previous:
        delta=(value.float()-previous[name].float()).abs()
        width=value.element_size()
        a=value.contiguous().view(torch.uint8).reshape(-1,width)
        b=previous[name].contiguous().view(torch.uint8).reshape(-1,width)
        item.update(changed_elements=int((a!=b).any(dim=1).sum().item()),max_delta=delta.max().item(),
                    mean_delta=delta.mean().item())
    else:
        previous[name]=value.clone()
    event("observation",**item)


def operator(worker,handle,key,shape):
    suite,form=key.split("_")
    cls,spec=scene(suite,form=="graph")
    case=cls()
    test,golden,params=materialize(case,suite,shape)
    fingerprint,answer=identity(test,golden,suite)
    sig=spec["orchestration"]["signature"]
    target="out" if suite=="attention" else "C"
    initial=getattr(test,target).clone()
    if suite=="attention":
        initial.fill_(float("nan"))
    expected=getattr(golden,target)
    event("case",suite=key,shape=shape,fingerprint=fingerprint,reference=answer)
    with st._child_memory_args(worker,test,sig) as child:
        argv,names=st._build_l2_ref_args(test,sig,worker,child_args=child)
        assert names==[target]
        for level,budget in [(0,4),(0 if form=="flat" else 3,6)]:
            cfg=case._build_config({"aicpu_thread_num":budget})
            os.environ["HBG_OPT_LEVEL"]=str(level)
            previous={}
            for trial in range(2):
                worker.copy_to(child.buffers[target],initial)
                event("repeat",level=level,budget=budget,trial=trial)
                worker.run(handle,argv,cfg)
                child.copy_back(test,names)
                case.compare_outputs(test,golden,names,params)
                observed(target,getattr(test,target),expected,previous)
                equal=0
                for name,buf in child.buffers.items():
                    if name==target:
                        continue
                    src=getattr(test,name)
                    tmp=torch.empty_like(src)
                    worker.copy_from(tmp,buf)
                    assert torch.equal(src.view(torch.uint8),tmp.view(torch.uint8)),name
                    equal+=src.nbytes
                    del tmp
                assert digest(expected)==answer
                event("retained",bytes_equal=equal)
    event("pass",suite=key,shape=shape)


def caches(worker,child,driver,fixture,previous):
    indices=fixture["kv_index"]
    assert indices.unique().numel()==indices.numel()
    for name in ("out","k_cache","v_cache"):
        expected=fixture["expected"][name]
        preserved=0
        if name=="out":
            actual=torch.empty_like(expected)
            worker.copy_from(actual,child.buffers[name])
        else:
            base=fixture["base"][name]
            array=torch.empty((driver.N_LAYERS*base.size(0),base.size(1)),dtype=base.dtype)
            worker.copy_from(array,child.buffers[name])
            array=array.view(driver.N_LAYERS,*base.shape)
            actual=array[:,indices].contiguous()
            array[:,indices]=base[indices].unsqueeze(0)
            assert torch.equal(array.view(torch.int16),base.view(torch.int16).expand_as(array))
            preserved=array.numel()-actual.numel()
            del array
        driver._compare_tensor(name,actual,expected)
        observed(name,actual,expected,previous,preserved)

def decode(worker,handle):
    entry=load_module("official_qwen",EXAMPLES/"qwen3_14b_decode/main.py")
    driver=entry._load_tmr_driver()
    sig=driver._chip_spec(entry.ORCHESTRATION_SOURCE,"aicpu_orchestration_entry")["orchestration"]["signature"]
    params=driver.param_specs(driver.N_LAYERS)
    seed,seq=qwen.SHAPES["m"]
    f=LAB/"work"/"tmp"/f"fixture_{seed}_{seq}.pt"
    fixture=torch.load(f,map_location="cpu",weights_only=True,mmap=True)
    assert not fixture.get("distinct") and driver.N_LAYERS==40 and len(sig)==len(params)
    event("case",suite="qwen",shape="m",fingerprint=sha(f))
    with driver.ChildMemoryTaskArgs(worker) as child:
        for desc,direction in zip(params,sig):
            base=fixture["base"][desc.name]
            copies=desc.shape[0]//base.size(0)
            value=base if copies==1 else torch.cat([base]*copies)
            assert tuple(value.shape)==desc.shape
            child.add(desc.name,value,direction)
            del value
        argv=child.build_args(expected_count=len(params))
        cfg=driver._build_config({},enable_chip_swimlane=0,dump_args=0,enable_pmu=0,
                                 enable_dep_gen=False,enable_scope_stats=False,output_prefix="")
        for level,budget in [(0,4),(3,6)]:
            os.environ["HBG_OPT_LEVEL"]=str(level)
            cfg.aicpu_thread_num=budget
            previous={}
            for trial in range(2):
                worker.copy_to(child.buffers["out"],torch.full_like(fixture["expected"]["out"],float("nan")))
                if trial or level:
                    for name in ("k_cache","v_cache"):
                        worker.copy_to(child.buffers[name],torch.cat([fixture["base"][name]]*driver.N_LAYERS))
                event("repeat",level=level,budget=budget,trial=trial)
                worker.run(handle,argv,cfg)
                caches(worker,child,driver,fixture,previous)
                # Verify read-only tensors against this distribution's actual
                # layer broadcast after every invocation, including the first.
                equal=0
                for desc in params:
                    name=desc.name
                    if name in ("out","k_cache","v_cache"):
                        continue
                    src=fixture["base"][name]
                    actual=torch.empty(desc.shape,dtype=src.dtype)
                    worker.copy_from(actual,child.buffers[name])
                    parts=actual.reshape(-1,src.numel()).view(torch.uint8)
                    assert torch.equal(parts,src.reshape(1,-1).view(torch.uint8).expand_as(parts)),name
                    equal+=actual.nbytes
                    del parts,actual
                event("retained",bytes_equal=equal)
    event("pass",suite="qwen",shape="m")


if __name__=="__main__":
    require_card()
    configure_logging("info")
    worker=Worker(level=2,platform="a2a3",runtime="host_build_graph",device_id=DEVICE)
    handles={name:worker.register(artifact(name)) for name in ("attention_flat","attention_graph","bgemm_graph","U")}
    worker.init()
    try:
        for shape in ("short","ragged"):
            for name in ("attention_flat","attention_graph"):
                operator(worker,handles[name],name,shape)
        operator(worker,handles["bgemm_graph"],"bgemm_graph","128x2x250x4")
        decode(worker,handles["U"])
    finally:
        worker.close()
