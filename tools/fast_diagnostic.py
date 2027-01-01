"""One diagnostic process on the signed admission binary, never a timed comparison."""
import os
from pathlib import Path
import sys

import qwen
import trial


def main(folder):
    trial.require_card()
    os.environ["HBG_OPT_LEVEL"]="0"
    entry=trial.load_module("official_qwen",trial.EXAMPLES/"qwen3_14b_decode/main.py")
    driver=entry._load_tmr_driver()
    driver.configure_logging("timing")
    spec=driver._chip_spec(entry.ORCHESTRATION_SOURCE,"aicpu_orchestration_entry")
    args=driver.param_specs(driver.N_LAYERS)
    sig=spec["orchestration"]["signature"]
    worker=driver.Worker(level=2,platform="a2a3",runtime=entry.RUNTIME,device_id=trial.DEVICE,collect_across_runs=True)
    handle=worker.register(trial.artifact("U"))
    worker.init()
    choices=[(1,4),(2,4),(3,6),(0,4)]
    observed=[]
    def diagnose(worker,handle,tensors,config,index):
        level,threads=choices[index]
        directory=folder/f"o{level}"
        directory.mkdir()
        os.environ["HBG_OPT_LEVEL"]=str(level)
        config.enable_chip_swimlane=1
        config.output_prefix=str(directory)
        config.aicpu_thread_num=threads
        trial.event("diagnostic",level=level,threads=threads,index=index)
        trial.invoke(worker,handle,tensors,config,index)
        observed.append((level,threads))
    original=qwen.invoke
    try:
        qwen.invoke=diagnose
        qwen.exercise(worker,handle,driver,args,sig,"U","m",4,"pilot",len(choices),False)
        assert observed==choices
    finally:
        qwen.invoke=original
        worker.close()


if __name__=="__main__":
    main(Path(sys.argv[1]))
