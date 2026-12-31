"""Exercise the official PA HostStaged ABI in isolation, including copy-back."""
import os
import torch
from operators import scene, st, Worker, configure_logging, DEVICE, artifact
from trial import event, invoke, memory, require_card, watch


def test():
    require_card()
    assert watch is not None
    configure_logging("timing")
    cls,spec=scene("attention", True)
    worker=Worker(level=2,platform="a2a3",runtime="host_build_graph",device_id=DEVICE)
    handle=worker.register(artifact("attention_graph"))
    worker.init()
    try:
        case=cls()
        params=next(c["params"] for c in cls.CASES if c["name"]=="HostStaged")
        assert params["child_memory"] is False
        torch.manual_seed(1234)
        args=case.generate_args(params)
        golden=args.clone()
        case.compute_golden(golden,params)
        argv,names=st._build_l2_ref_args(args,spec["orchestration"]["signature"],worker)
        assert names==["out"]
        for level,budget in [(1,4),(2,4),(3,6)]:
            os.environ["HBG_OPT_LEVEL"]=str(level)
            config=case._build_config({"aicpu_thread_num":budget})
            rounds=6
            event("case",workload="attention",shape="HostStaged",form="graph",params=params,
                  threads=budget,rounds=rounds,rtol=case.RTOL,atol=case.ATOL,label="U",mode="alloc",level=str(level))
            memory(worker,"host-staged")
            for i in range(rounds):
                args.out.fill_(float("nan"))
                invoke(worker,handle,argv,config,i)
                assert args.out.shape==golden.out.shape and torch.isfinite(args.out).all()
                case.compare_outputs(args,golden,names,params)
                err=(args.out.float()-golden.out.float()).abs()
                event("check",shape="HostStaged",index=i,name="out",maximum=err.max().item(),
                      mean=err.mean().item(),n=args.out.numel(),passed=True)
            event("pass",shape="HostStaged",rounds=rounds)
    finally:
        worker.close()


if __name__=="__main__":
    test()
