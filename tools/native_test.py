"""Build the two C++ suites shipped with the local O checkout."""
import json
import os
from pathlib import Path
import shlex
import subprocess

source = Path(os.environ["PACK"]) / "simpler"
os.chdir(source)
prefix = Path(os.environ["LAB"]) / "build" / "upstream"
build = Path("build/cache/a2a3/onboard/host_build_graph")
hbg = Path("src/common/host_build_graph")
sched = Path("src/a2a3/runtime/host_build_graph/runtime/scheduler")
tests = Path("tests/ut/cpp")
stubs = [tests / "support" / (k + "_stubs.cpp") for k in ("unified_log","assert")]
library = prefix / "usr/lib64"
for suite in ("graph_cache","stall_dump_level"):
    cpu = suite != "graph_cache"
    config = json.loads((build / ("aicpu" if cpu else "host") / "compile_commands.json").read_text())
    includes = [s for s in shlex.split(config[0]["command"]) if s.startswith("-I")]
    binary = prefix / ("test_hbg_"+suite)
    files = [tests / "common" / "host_build_graph" / (binary.name + ".cpp"),
             hbg / "device/graph_execution.cpp", *stubs]
    if cpu:
        files += [sched / name for name in ("scheduler_cold_path.cpp","scheduler_completion.cpp","scheduler.cpp")]
        files += [Path("src/common/platform/sim/aicpu/cache_ops.cpp"), Path("../tests/unused_mmio.cpp")]
    flags = ["-std=c++17","-pthread","-O1","-fno-omit-frame-pointer","-ffunction-sections","-fdata-sections",
             "-Wl,--gc-sections", *includes, "-I"+str(hbg/"host"), "-I"+str(hbg/"host/orchestration"),
             "-I"+str(prefix), "-I"+str(prefix/"usr/include"), "-Isrc/common/worker"]
    print("building",suite,flush=True)
    subprocess.run(["g++",*flags,*files,"-L"+str(library),"-Wl,-rpath,"+str(library),
                    "-lgtest_main","-lgtest","-o",binary], check=True)
    subprocess.run([binary,"--gtest_color=no"], check=True)
    if cpu:
        dispatch = prefix / "test_dispatch"
        subprocess.run(["g++", *flags, "-I"+str(sched), "../tests/dispatch_test.cpp", *stubs,
                        "-L"+str(library), "-Wl,-rpath,"+str(library),
                        "-lgtest_main","-lgtest","-o",dispatch], check=True)
        subprocess.run([dispatch,"--gtest_color=no"],check=True)
    if not cpu:
        wire = prefix / "test_prg_wire"
        subprocess.run(["g++", *flags, "../tests/prg_wire_test.cpp", hbg/"host/prg/archive.cpp",
                        hbg/"device/graph_execution.cpp", *stubs,
                        "-L"+str(library),"-Wl,-rpath,"+str(library), "-lgtest_main","-lgtest","-o",wire], check=True)
        subprocess.run([wire,"--gtest_color=no"], check=True)
