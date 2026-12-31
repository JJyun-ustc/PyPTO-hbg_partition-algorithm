# 910C 运行环境与复现约束

## 实测边界

本项目运行在 Linux aarch64、Ascend 910C 和 a2a3 路径。每份模型用 24 个 Cube 和 48 个 Vector。一个设备作业只向队列申请一张自动分配的卡。配对比较以同一次分配为单位，允许不同行使用不同分配。设备编号不参与运行逻辑，所有 runner 都从本次分配取得设备。CPU 构建和数据准备本身也进队列，使用 `--no-device`。

| 环境项 | 实测或配置 |
|---|---|
| 构建进程 | Python 3.10.9，GCC 10.3.1，Ninja 1.11.1，命令行 CMake 3.24.3 |
| Python 包 | CPU Torch 2.8.0+cpu，NumPy 2.2.6，cloudpickle 3.1.2，nanobind 2.13.0，scikit-build-core 0.12.2，PyYAML 6.0.3，cmake 4.3.4，pip 22.3.1 |
| 站点工具链 | 沿用的[环境快照](observed.json)为 CANN 9.3.0、BiSheng 和 ccec 15.0.5。V3 前六次构建进程均读到 PTOAS 包 0.70，队列采用默认 PTOAS。包元数据不代表每个路径都调用了该编译器 |
| PTO-ISA | 离线本地 Git 源，按每棵工作树中的 `pto_isa.pin` 核对，控制组固定到 `83b1b2b52ded9ec5d91e02532a57cd95e497ba86` |
| 进程控制 | 使用有系统包访问权限的独立虚拟环境，关闭用户 site 和 Python 字节码写入。CMake 并行度 6，OMP、MKL 和 OpenBLAS 各 4。构建目标为 `build_package_a2a3` |

[Python 依赖](requirements.txt) 不包含 CPU 版 Torch、系统工具链、设备驱动、Git 或队列客户端。各版本从相同的已固定源码树构建。依赖源码只读，每版自己的工作目录里检出固定提交，构建完成后从日志留存源码清单、主机库、AI CPU 库和 CPU 预编译 callable 的摘要。执行时严禁缓存未命中回退到编译。

补充官方基线 O 取自 9fbe239f7dff24a79ae4df8a39a80b1099d78c1e，使用上述相同 pin。R 取自 f1ddd45d497343d2576fc0f4c86ed5c043024723，需在站点配置另设 `PTO_ISA_SWITCH`，指向 HEAD 位于 45435c0624c1d0d056bf38aa60d4f56dc0ef3b6b 的离线 [PTO-ISA](https://github.com/hw-native-sys/pto-isa) 镜像。通过 `python -B analysis/native_sources.py` 离线核验构建子集。O、R 分别带有编译所需的 729、784 个上游文件，未用子树只附 Git 对象号，重建的根树必须与各自提交完全一致。两树独立核对，显式标记切换提交和线程数接口。

## 离线复算

在包的根目录运行 `python -B verify.py`。使用 Python 3.10 或更高版本并安装 NumPy。无需登录、设备或工具链。不要用 `-O` 跳过断言。程序将证据展开到进程的临时目录，校验每个被打包文件的摘要，再从记录重建各表。可用 `python -B verify.py --temp-dir <现有目录> --jobs 2` 指定有足够空间的本地目录，并让两个离线分析进程并行。默认串行，最多 4 个进程。Windows 建议选短路径。参数只影响本地复算，不会增加设备并发数。文献复算核对原始题名、页码登记、文件摘要索引和去重条件，不会下载论文。

打开 `read.html` 可离线检索四份报告和 58 篇阅读记录。生成阅读页时使用 Pandoc 把公式转换为 MathML。阅读、离线复算与重跑不需要 Pandoc，也不需要联网加载字体或脚本。报告与图表必须保留原相对路径。请使用支持长路径的解压工具。

## 上卡重跑

1. 使用有权限的全新项目子目录，不可指向已有工作树。解压完整交付物或导出 Git 中的 v3 目录。设置 `HBG_PROJECT_ROOT` 为获准存放该副本的父级路径。不要将 `code/work` 从旧运行复制过来。
2. 站点应有 `task-submit`、匹配的 Ascend 工具链、`npu-smi`、编译器和所需 Python 包。若站点提供 `pypto-setup` 可复用其导出。需要自定义路径时，可参照 [site.example.sh](site.example.sh) 创建未纳入清单的 `site.local.sh`。在作业内选定 `PTO_ISA_SRC`、可选的 `HBG_PYTHON` 或 `HBG_PTH`，不要写入密码、设备号或在线下载逻辑。
3. 从副本根目录执行 `python3 -B reproduce.py --dry-run` 验证冻结清单。随后从登录端启动 `python3 -B reproduce.py`，由它先核对队列，逐条提交并保存任务回执。不要把队列客户端自身嵌套进作业。可用 `--through <tag>` 停在某个完整作业后，随后用 `--resume` 接续。已成功的作业不重复分配。
4. 重跑结果在 `code/work/logs`，原始测量在 `evidence`。若任务编号已生成但网络中断，先查询该编号。遇提交结果不明、任务失败或源码变化就保留现场，不用后一次的部分数据替换原组。原始失败记录另列，不在正式重跑时故意触发。

### 两种重跑范围

`python3 -B reproduce.py --formal-only` 重跑八臂主组与包含 O4 的十二臂直接对照。先使用同源的 F、C、D2、O 和 ZFD3、ZKO、ZW2 七份构建，完成对应 Host 测试、核内检查、12 种配置各 5 个输入的正确性准入和方案冻结，再跑 20 行共 208 个计分进程。每个进程 105 次调用。此范围只需第一份 PTO-ISA 镜像。`python3 -B reproduce.py` 重跑完整成功实验链，包括 R4、R5、初筛和两轮迭代。完整范围耗时和磁盘占用显著更高。两种路径都不运行已撤回的第三轮与 111 个未执行次序。完整重跑包含 d 的单行记录，计分由 `analysis/scored_orders.json` 限定在 24 组短测和六个完成的长测方阵。`analysis/orders.json` 保留原计划便于审计。两种范围均使用保存的决策和顺序，不根据新机器的表现改组。终点由独立的 CPU 作业在 `code/work/logs/replayReport` 写入 `rerun_*.csv`。完整重跑不会向外发布文件。

站点配置文件中的 `ROOT` 指向解压目录下的 `code`。将离线依赖放在交付包根目录下的 `deps`，或任意另外获准的只读位置。不要向 `code`、`analysis` 添加第三方文件，源码指纹也覆盖子目录。公开副本的默认位置为 `deps/pto-isa` 和 `deps/pto-materialize.git`。两份 Git 镜像都必须可作本地完整克隆，且各自 HEAD 位于上述 pin。只有历史站点的完整包沿用原路径模板。复用配置时，检查 `PTO_ISA_SWITCH`、`PTO_ISA_SRC` 和可选 `HBG_PTH`。实际执行用 `site.local.sh` 或队列可见的环境变量设置，修改示例文件本身会改变源码指纹。
