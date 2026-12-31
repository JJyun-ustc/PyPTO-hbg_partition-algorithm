"""Official PA transfer-policy audit, outside the performance study."""
from contextlib import ExitStack
import os
import time
import torch
from operators import scene, st, Worker, configure_logging, DEVICE, artifact
from simpler_setup import TaskArgsBuilder, TensorArg
from trial import event, invoke, memory, require_card, watch


def sample(case,spec,worker,policy,seed,stack):
    params=dict(next(c["params"] for c in case.CASES if c["name"]=="HostStaged"))
    torch.manual_seed(seed)
    test=case.generate_args(params)
    assert not params["child_memory"]
    if policy!="HostStaged":
        selected=[]
        for field in test.specs:
            if isinstance(field,TensorArg):
                cpu=field.name=="host_context_lens"
                if policy=="QueryHost" and field.name=="query":
                    cpu=True
                field=field._replace(child_memory=not cpu)
            selected.append(field)
        test=TaskArgsBuilder(*selected)
    golden=test.clone()
    case.compute_golden(golden,params)
    sig=spec["orchestration"]["signature"]
    children=stack.enter_context(st._child_memory_args(worker,test,sig))
    argv,names=st._build_l2_ref_args(test,sig,worker,child_args=children)
    assert names==["out"] and ("query" in children.tensors)==(policy=="ChildMemory")
    assert ("out" in children.tensors)==(policy!="HostStaged")
    test.out.fill_(float("nan"))
    return dict(args=argv,children=children,test=test,golden=golden,names=names,seed=seed,params=params)


def clear(z):
    z["test"].out.fill_(float("nan"))
    if "out" in z["children"].tensors:
        z["children"].worker.copy_to(z["children"].buffers["out"],z["test"].out)


def check(case,z,kind,**info):
    if "out" in z["children"].tensors:
        z["children"].copy_back(z["test"],z["names"])
    actual=z["test"].out
    expected=z["golden"].out
    assert actual.shape==expected.shape and torch.isfinite(actual).all()
    case.compare_outputs(z["test"],z["golden"],z["names"],z["params"])
    err=(actual.float()-expected.float()).abs()
    event(kind,maximum=err.max().item(),mean=err.mean().item(),n=actual.numel(),seed=z["seed"],passed=True,**info)


def test():
    require_card()
    assert watch is not None
    configure_logging("timing")
    cls,spec=scene("attention",True)
    worker=Worker(level=2,platform="a2a3",runtime="host_build_graph",device_id=DEVICE)
    handle=worker.register(artifact("attention_graph"))
    worker.init()
    try:
        case=cls()
        with ExitStack() as stack:
            policies=("HostStaged","QueryHost","ChildMemory","HostStaged")
            sets={p:[sample(case,spec,worker,p,s,stack) for s in (1234,2027)]
                  for p in policies[:3]}
            assert not torch.equal(sets["HostStaged"][0]["golden"].out,sets["HostStaged"][1]["golden"].out)
            for policy in policies:
                for level in (1,2,3):
                    os.environ["HBG_OPT_LEVEL"]=str(level)
                    for budget in (4,6):
                        cfg=case._build_config({"aicpu_thread_num":budget})
                        pair=sets[policy]
                        event("case",workload="attention",shape=policy,form="graph",params=pair[0]["params"],
                              threads=budget,rounds=6,rtol=case.RTOL,atol=case.ATOL,label="U",mode="alloc",level=level)
                        for i,slot in enumerate((0,0,1,1,0,0)):
                            z=pair[slot]
                            clear(z)
                            invoke(worker,handle,z["args"],cfg,i)
                            check(case,z,"check",shape=policy,index=i,name="out",
                                  address=worker._chip_worker.retained_temp_addr(0))
                        event("pass",shape=policy,rounds=6)
            # Physical completion can return the slot before the user consumes
            # the result. Keep two different output owners, wait in reverse.
            runs=[]
            for z in sets["HostStaged"]:
                clear(z)
                h=worker.submit(handle,z["args"],cfg)
                end=time.monotonic()+30
                while not h.done:
                    if time.monotonic()>end:
                        raise TimeoutError("delayed copy-back did not retire")
                    time.sleep(.001)
                loc=worker._chip_worker.retained_temp_addr(0)
                runs.append((h,z,loc))
                event("physical",seed=z["seed"],address=loc,undelivered=bool(torch.isnan(z["test"].out).all()))
            assert runs[0][2] and runs[1][2] and runs[0][2]!=runs[1][2]
            for h,z,loc in reversed(runs):
                h.wait()
                check(case,z,"delayed",address=loc)
    finally:
        worker.close()


if __name__=="__main__":
    test()
