"""CPU-side environment and model geometry, independent of the timing data."""
from pathlib import Path
import configparser
from datetime import datetime, timezone
import hashlib
from importlib.metadata import version
import json
import math
import os
import platform
import socket
import subprocess
import sys

import torch
from simpler_setup.goldens import qwen3_14b_decode as qwen
from evidence import LAB, ROOT, csvout, insist, sha


def identity(out):
    home = Path(os.environ["ASCEND_HOME_PATH"])
    profile = home/"aarch64-linux/data/platform_config/Ascend910B2.ini"
    # This is independent evidence, NOT queried by the runtime or the compiler.
    props = configparser.ConfigParser(strict=False,interpolation=None)
    props.read_string(profile.read_text().split("[AICoreMemoryRates]")[0])
    sections={"version":["SoC_version","AIC_version"],"SoCInfo":
              ["cube_core_cnt","vector_core_cnt","ai_cpu_cnt","memory_size","l2_size"],
              "AICoreSpec":["cube_freq","cube_m_size","cube_n_size","cube_k_size","l1_size","l0_a_size",
                            "l0_b_size","l0_c_size","ub_size"]}
    topology={name:{k:props[name][k] for k in keys} for name,keys in sections.items()}
    def read(command):
        return subprocess.check_output(command, text=True,stderr=subprocess.STDOUT).splitlines()[0]
    host=dict(alias="jin_ver",hostname_sha256=hashlib.sha256(socket.gethostname().encode()).hexdigest(),
              time_utc=datetime.now(timezone.utc).isoformat(),os=platform.freedesktop_os_release()["PRETTY_NAME"],
              arch=platform.machine(),kernel=platform.release(),python=platform.python_version(),
              cann=str(home),torch=torch.__version__,versions={n:version(n) for n in ("nanobind","scikit-build-core","numpy")},
              compiler={bin:read([bin,"--version"]) for bin in ("g++","cmake","ninja","bisheng")},
              manifest=str(profile),profile_sha256=sha(profile),hardware=topology,
              threads={v:os.getenv(v) for v in ("OMP_NUM_THREADS","MKL_NUM_THREADS","OPENBLAS_NUM_THREADS")},
              isa=(ROOT/"simpler/pto_isa.pin").read_text().strip(),sources={})
    prior = Path("/data/hbg/run/bench")
    for name in ("inputs.sh","run.sh","layered.py","fixture.py"):
        path=prior/name
        host["sources"][str(path)]=sha(path)
    insist(sha(prior/"layered.py")==sha(ROOT/"tools/layered.py"),"variation helper differs from prior")
    for p in ("msparser/hardware/hbm_parser.py","msmodel/hardware/hbm_model.py"):
        source=home/"tools/profiler/profiler_tool/analysis"/p
        host["sources"][str(source)]=sha(source)
    (out/"platform.json").write_text(json.dumps(host,indent=2,sort_keys=True,ensure_ascii=False)+"\n")
    return topology


def geometry(out, properties):
    specs = qwen.param_specs()
    names = set("wq wk wv wo w_gate w_up w_down".split())
    projections = [p for p in specs if p.name in names]
    insist(len(projections)==len(names) and all(p.dtype=="BFLOAT16" for p in projections),"projection type")
    width = torch.bfloat16.itemsize
    elements = sum(math.prod(p.shape) for p in projections)
    records=[]
    for name,seed,seq in [("m",1234,3500),("s",2027,2049),("d",7301,2113),("w",9413,2057)]:
        file=LAB/"work/tmp"/f"fixture_{seed}_{seq}.pt"
        src=torch.load(file,weights_only=True,mmap=True)
        lens=src["base"]["seq_lens"]
        insist(all(v==seq for v in lens.tolist()) and len(lens)==qwen.BATCH,"sequence mismatch")
        n=2*qwen.N_LAYERS*qwen.KV_HIDDEN*sum(int(t)-1 for t in lens)
        records.append(dict(shape=name,layers=qwen.N_LAYERS,batch=qwen.BATCH,sequence=seq,seed=seed,
                            style=src.get("style","standard"),dense_elements=elements,weight_bytes=width*elements,
                            prior_kv_bytes=width*n,projection_flops=2*qwen.BATCH*elements,
                            attention_flops=4*qwen.BATCH*qwen.N_LAYERS*seq*qwen.HIDDEN,
                            l2_bytes=int(properties["SoCInfo"]["l2_size"])))
    csvout(out/"qwen-traffic.csv",records)


if __name__=="__main__":
    out=ROOT/"audit"
    geometry(out,identity(out))
    print("platform facts and four input geometries verified")
