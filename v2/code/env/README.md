# V2 的环境与复现

在 910C 站点用任务队列复测。离线复算和板端实验均见[实验报告](../../03_experiment_report.md)。初版的[环境记录](observed.json)与本次重建时输出的[版本行 · 公开记录](../../evidence/excerpts/buildC/build.txt)分别保留。Python 包清单见 [requirements.txt](requirements.txt)，另需匹配的 CPU 版 Torch、CANN、PTOAS、PTO-ISA、aarch64 编译器和任务队列。源码包不包含商业工具链、登录配置或缓存的已编译动态库。

| 项目 | 本次配置与核验 |
|---|---|
| 硬件 | Ascend 910C，a2a3，24 Cube、48 Vector，4 或 6 个 AI CPU 线程，设备由队列分配。每组 run.log 保存预检结果 |
| 编译环境 | Linux aarch64，Python 3.10.9，GCC 10.3.1，Ninja 1.11.1，命令行 CMake 3.24.3，Python 环境中的 cmake 4.3.4 |
| Python | Torch 2.8.0+cpu，NumPy 2.2.6，cloudpickle 3.1.2，nanobind 2.13.0，scikit-build-core 0.12.2，PyYAML 6.0.3，pip 22.3.1 |
| Ascend 工具链 | 初版快照 CANN 9.3.0，BiSheng 和 ccec 15.0.5。任务由站点 `pypto-setup --export` 初始化。队列按默认选择 PTOAS，本次构建进程的 Python 包元数据为 0.70。包版本不能替代编译器可执行文件版本 |
| PTO-ISA | 每个版本从干净的本地工作树复制到独立的 build/pto-isa，校验 [83b1b2b5](https://github.com/hw-native-sys/pto-isa/tree/83b1b2b52ded9ec5d91e02532a57cd95e497ba86) 完整提交及工作树 |
| 并行度 | 计时进程 OMP、OpenBLAS、MKL、Torch 各 4，参考值 Torch 6，构建并行 6。CPU 工作均由无卡队列执行 |

## 在授权目录准备依赖

`HBG_PROJECT_ROOT` 表示当前账号获准使用的项目根目录。请在这个目录内创建空的复现实验副本。建议将完整的 `v2` 目录复制到新路径两次，每套实验一个副本，保留 `scripts`、`evidence/v1/steady_edges.csv` 和 `code` 的相对位置。站点应提供 TaskQueue、CANN 和匹配的软件包。客户端不在卡上安装依赖或拉取仓库。

将 [site.example.sh](site.example.sh) 复制为 `code/env/site.local.sh`。按站点配置初始化工具链、设置 `ASCEND_HOME_PATH`、命令搜索路径和库路径。该文件由作业内的 Shell 加载，不会纳入 Git 或源码清单。默认 Python 为 `python3`，可设置 `HBG_PYTHON`。虚拟环境继承已有系统包，需要额外 Python 包路径时可令 `HBG_PTH` 指向已有的 .pth 文件。

### 离线依赖

准备 [PTO-ISA](https://github.com/hw-native-sys/pto-isa) 干净的本地 Git 工作树或裸仓库，各自 HEAD 必须与下表一致。从公开驱动直接重建时，可以将依赖保存在 `code/deps` 下，实际路径按本地设置。原 V2 单独复现只需第一行。每版单独复制依赖并核对提交。

| 变量 | 适用版本 | 提交 |
|---|---|---|
| `PTO_ISA_SRC` | 原 V2 及补测中的 O、S、V、C、F、D2 | `83b1b2b52ded9ec5d91e02532a57cd95e497ba86` |
| `PTO_ISA_SWITCH` | 官方物化改造前后 U、R | `45435c0624c1d0d056bf38aa60d4f56dc0ef3b6b` |
| `PTO_ISA_CURRENT` | 12 月 30 日的官方快照 L | `755ef847716d6270484636953c6b0c418285447a` |

### 从客户端启动

在授权副本的 `v2` 目录运行。第一组演示官方对照，第二组为原 V2。两组各需全新的 `code/work` 路径，目录由客户端创建。

~~~bash
export HBG_PROJECT_ROOT=/absolute/path/to/your/project
python3 -B code/reproduce.py --native --dry-run
python3 -B code/reproduce.py --native
~~~

~~~bash
export HBG_PROJECT_ROOT=/absolute/path/to/your/project
python3 -B code/reproduce.py --dry-run
python3 -B code/reproduce.py
~~~

客户端使用 `task-submit --no-device` 编译和分析，设备作业使用 `--device auto` 和 `$TASK_DEVICE`，上一份分配完成后才申请下一份。不在队列任务内部再调用客户端。原版重跑见[实验序列](../experiments.json)，补测见[实验序列](../native/experiments.json)。后者重建初版 C、F 和 D2，复核所有官方版本，先做数值验证，再执行正式配对，最后输出 `code/work/native_tables`。原 V2 报表保存在 `code/work/tables`。两种模式均保存 `code/work/logs`。

客户端意外中断后，保留全部工作文件，在相同命令上添加 `--resume`，只续查已记录的任务。任务返回失败或状态不明时先核对现场队列，不要自动重复提交。技术栈、缓存、机器负载与浮点累加顺序会影响新测数字。
