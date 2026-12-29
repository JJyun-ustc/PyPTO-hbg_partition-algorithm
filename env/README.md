# 环境与复现实验

离线核对可直接运行 [首页](../README.md) 的前三条命令。下面的构建和设备步骤针对 910C 的 Linux aarch64 主机。按原环境约定，把编译、参考值、主机测试和日志汇总放在无卡队列里。带卡任务每次只占一张卡。

## 版本与前置条件

完整版本记录在 [observed.json](observed.json)，用于还原实验环境。Python 包清单在 [requirements.txt](requirements.txt)。这两个文件分别记录环境和可安装的依赖子集。

| 部件 | 使用的配置 |
|---|---|
| 平台 | 910C，a2a3，24 Cube + 48 Vector，AI CPU 线程数 4 或 6 |
| 工具链 | CANN 9.3.0，BiSheng / ccec 15.0.5，GCC 10.3.1，Ninja 1.11.1 |
| 构建 | 命令行 CMake 3.24.3，Python 环境另有 cmake 4.3.4，Git 2.39.1 |
| Python | 3.10.9，torch 2.8.0+cpu，NumPy 2.2.6 |
| PTOAS | Python 包元数据 0.70。构建还要求主机提供可执行的 ptoas |
| PTO-ISA | [固定提交](https://github.com/hw-native-sys/pto-isa/tree/83b1b2b52ded9ec5d91e02532a57cd95e497ba86)，由各版 pto_isa.pin 指定 |
| 并发 | OMP、OpenBLAS、MKL 和计时进程 PyTorch 各设 4 线程，生成参考值用 6 线程，编译并行度 6 |

先在任务环境启用匹配的驱动、CANN、PTOAS 和 Python。原主机通过站点工具 `pypto-setup --export` 初始化工具链。其它环境可在任务中加载 CANN 的环境脚本，确认 `ASCEND_HOME_PATH`、`PATH`、`LD_LIBRARY_PATH` 生效。驱动和任务队列由运行站点提供。准备足够的主机内存和磁盘用于 40 层 CPU 参考值及输入。诊断时设备上传后已用约 38.2 GiB，应给执行过程留出额外空间。

复制 [site.example.sh](site.example.sh) 为 `env/site.local.sh` 后按本机情况填写。该文件和 `work/` 均已忽略。可选项如下。

- `HBG_CANN_SETUP` 为要 source 的工具链初始化脚本。
- `HBG_PYTHON` 为创建虚拟环境的解释器路径。执行构建时默认用 python3。
- `PTO_ISA_SRC` 为本地干净的 PTO-ISA Git 工作树绝对路径，HEAD 要等于上述提交。提供后可复用本地对象。未提供时由 simpler 尝试联网获取。
- `HBG_ARCH_CHECK` 可指定站点自己的架构预检脚本，参数为 a2a3。自带 [预检](../bench/check_arch.sh) 在同型号节点内查询板型和 CANN 配置。设备执行只使用任务分配的编号。混合节点或限制枚举的站点应使用分配范围内的预检。

## 准备源码与依赖

以下命令在仓库根目录发起。使用 task-submit 的主机上，每步先查看 `task-submit --status <任务号>`，确认退出码为 0 再继续。查看一次性输出可用 `task-submit --log <任务号>`。非队列主机可直接运行无卡命令的单引号内部分。

```bash
task-submit --no-device --max-time 240 --timeout 5 'python3 -B bench/materialize.py V F C'
```

[构建脚本](../bench/build.sh) 默认按版本创建带 system-site-packages 的虚拟环境，禁用用户 site 和自动安装依赖。若系统已提供要求的包，可直接构建。否则在无卡环境下对每个版本预建虚拟环境，在其中安装依赖。以下为 V 的示例，F、C 也各做一次。

```bash
task-submit --no-device --max-time 600 --timeout 5 'python3.10 -m venv --system-site-packages work/V/.venv'
task-submit --no-device --max-time 600 --timeout 5 'work/V/.venv/bin/python -m pip install -r env/requirements.txt'
```

还需在每个环境中提供与机器和 Python 匹配的 CPU 版 torch，以及站点提供的 PTOAS。可用 `work/V/.venv/bin/python -m pip install torch==2.8.0+cpu` 从提供对应 aarch64 wheel 的已配置源安装。单独安装 requirements.txt 不会安装这些组件。发布前复核使用了主机已有的 Python 包和本地固定版 PTO-ISA。

## 无卡构建和输入

```bash
task-submit --no-device --max-time 1200 --timeout 5 'bash bench/build.sh V'
task-submit --no-device --max-time 1200 --timeout 5 'bash bench/build.sh F'
task-submit --no-device --max-time 1200 --timeout 5 'bash bench/build.sh C'
task-submit --no-device --max-time 240 --timeout 5 'bash bench/unit.sh'
task-submit --no-device --max-time 1000 --timeout 5 'bash bench/inputs.sh 1234 3500'
```

每版先核对源码，再构建 build_package_a2a3，记录 Host 和设备库校验和，预编译 Qwen 的 37 个内核，并记录 callable 的缓存键。八项主机测试使用 C 的实际编译参数。输入脚本用 F 的 CPU golden 为三版生成同一份数据。扩展组还需要分别生成以下两份。

```bash
task-submit --no-device --max-time 1000 --timeout 5 'bash bench/inputs.sh 2027 2049'
task-submit --no-device --max-time 1100 --timeout 5 'bash bench/inputs.sh 7301 2113'
```

## 单卡运行与结果

每次只提交下面的一行，等该次任务结束再提交下一行。保留单引号，让队列在作业内部展开 `$TASK_DEVICE`。先用 smoke 检查六个配置，再做性能对照。运行脚本校验源码和动态库，缓存缺失时退出，不在设备作业中编译。

```bash
task-submit --device auto --max-time 360 --timeout 5 'bash bench/run.sh smoke $TASK_DEVICE'
task-submit --device auto --max-time 360 --timeout 5 'bash bench/run.sh final1 $TASK_DEVICE'
task-submit --device auto --max-time 360 --timeout 5 'bash bench/run.sh final2 $TASK_DEVICE'
task-submit --device auto --max-time 360 --timeout 5 'bash bench/run.sh final3 $TASK_DEVICE'
task-submit --device auto --max-time 360 --timeout 5 'bash bench/run.sh final4 $TASK_DEVICE'
task-submit --no-device --max-time 120 --timeout 5 'python3 -B bench/results.py --collect final'
```

[矩阵](../bench/matrix.json) 固定标签、进程顺序、轮数、seed 和序列长度。按上面同样方法依次替换标签，结束后按组汇总。

| 目标 | 依次运行的标签 | 汇总参数 |
|---|---|---|
| F 与 C 直接比较 | strict1、strict2、strict3、strict4 | --collect strict |
| 较短输入 | short1、short2 | --collect short |
| 分层权重 | distinct1、distinct2 | --collect distinct |
| C 诊断 | trace | 单独采集，排除在统计之外 |

运行日志写入 `work/logs/<标签>/`，驱动泳道在对应版本输出目录。新汇总写入 `work/results/<组名>/`，不会覆盖 [归档结果](../results/)。未带 --collect 的 `bench/results.py` 与 `bench/trace.py` 校验归档数据。勿用 Python -O 关闭断言。标签目录和输入文件拒绝覆盖，重复实验请用新的工作副本或先归档已有数据。不要混用不同版本的编排、Host 库和设备镜像。
