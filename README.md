# HBG-Unified

本目录是 jin_ver 上的交付仓库，实验根为 `/data/hbg/unified-v4`。生产改动在 [simpler/src](simpler/src)，输入基座为该机 O 的源码与同盘补齐的官方测例。历史库、数据和编译缓存留在原位。本目录不包含权重副本。

## 阅读入口

|文档|用途|
|---|---|
|[01　来源、文献与去特化审计](01_V1_to_V3_Synthesis_and_Audit.md)|还原 O/F/C/D2/ZW2 的差异、数据出处与五篇定向文献|
|[02　PRG-IR 与运行时](02_HBG_Unified_Architecture.md)|定义、反例、内存与进展不变量、四级实现和退化边界|
|[03　单卡正式评测](03_Official_Workloads_910B2_Evaluation.md)|正确性、冷绑定、稳态与 P99、配对消融、4T/6T、相变和限制|
|[04　独立审查日志](04_Adversarial_Review_Log.md)|原始审稿意见、返工和异常处理|
|[统计登记](study/preregistration.md)、[计数口径](study/counters.md)与[辅助诊断](study/secondary.md)|先验计划、采样单位、停止规则、带宽假设与不能推出的结论|

## 一键复现

以下命令在 jin_ver 容器中运行。验证和重算均无需 NPU。发布物、分析副本以及每次重新构建和上卡的结果相互隔离。所有复现副本在 `/data/hbg/unified-v4/replays/` 下独立创建。入口会显示具体目录。

```bash
cd /data/hbg/unified-v4/delivery
bash reproduce.sh verify
bash reproduce.sh analyze
```

|命令|作用|
|---|---|
|`bash reproduce.sh verify`|校验 [SHA256SUMS](SHA256SUMS) 的文件清单与实际内容，并对照当前 Git 索引，再核对[两次重建](tools/rebuild_record.py)、审稿原文、本地引用和正式主表|
|`bash reproduce.sh analyze`|克隆到独立目录，移开已有结果表，从封存的日志、配置与回执重新生成，比较每张表的实际内容，压缩表解压后比对|
|`bash reproduce.sh build`|从源码重新生成边界包装、重建 O/F/C/D2/ZW2/U、编译官方 callable、运行优化版与消毒器测试、原生测试、静态调用和核载荷核验，交叉核对两次完整生成的 W3 和 W4 数据|
|`bash reproduce.sh qualify`|包含 build，重建输入与单卡参考，执行独立数值门禁、[同输入逐位复测](tests/repeatability.py)、不同主机传输策略和延迟回读测试、LD_PRELOAD 分配审计与逐项证据核验|
|`bash reproduce.sh full`|包含 qualify，按相同顺序、剂量与完整双块数重新上卡，再还原统计。新的结果在副本 `results/replay/`，不能期望硬件时延逐位相同|

保留 Git 历史以支持离线克隆、集成补丁和基座比较。校验表覆盖受版本控制的文件，不循环签入自身，也不包含可再生的 .venv、build、外部宿主工作区和 Git 元数据。输入与首次参考另有[完整清单](raw/inputs/inputs.sha256)。外层 HBG 原始工作区内可运行 `cd /data/hbg/unified-v4 && sha256sum --quiet -c delivery/raw/inputs/inputs.sha256` 逐件验证。构建依赖本机已安装的 CANN、Python 环境、编译工具、`/data/hbg/isa`、`repo/work` 与 `official_simpler_examples`。m 的原始 fixture 来自 `/data/hbg/run/work/tmp`。裁剪版缺少部分 C++ 测试工具，依赖脚本在私有目录校验上游文件和发行版软件包，首次获取可能需要对上游和 openEuler 镜像的只读网络访问。

所有上卡入口通过 [onboard.sh](tools/onboard.sh) 与 [env.sh](tools/env.sh) 串行准入，每次读取设备健康和空闲见证。若锁冲突或设备在用则退出。CPU 构建不会启动计时。中断的完整研究保留旧进程及尝试编号，查明原因后才可在同一复现副本按 [run_study.py](tools/run_study.py) 的 `--retry` 协议启动完整替代进程。同一标识拒绝混合不同机器、输入、驱动或二进制。

## 合入与使用

[仅运行时补丁](audit/runtime.patch)的路径从仓库根的 `src/` 开始，不带模型驱动、测量工具或原始数据。已将补丁在单独的 O 源码副本上先检查再应用，并对整个 src 树逐文件比较。[导出与验收脚本](tools/export_patch.py)说明具体过程。主干若已偏离这份 O，应先核对 ABI、设备和主机端字段布局，再一起重编。不要向原始基线目录应用补丁。

* [调用者契约](simpler/src/common/host_build_graph/prg/README.md)是启用优化的前提。未设置 `HBG_OPT_LEVEL` 或设置为 0 时使用兼容路径。1、2、3 在同一构建内选择优化级别。线程预算由现有 `CallConfig.aicpu_thread_num` 提供。
* `HBG_VERIFY_ORDER=1` 打开昂贵的闭包验证，只用于审查。实际计时清除此变量。图定义超过 ABI 容量、图像越界、未知地址或者无法验证的谓词依赖可能被拒绝。不要在已经执行过部分任务后自动回退重放。
* [源码分配边界](audit/allocation-boundaries.md)区分保留容量、进程内新申请、主机绑定、外部驱动和设备路径。主机池本身有锁，排他核组协议位于设备控制面。
* 单元测试通过 [test.sh](tools/test.sh) 及 [native_test.py](tools/native_test.py) 运行。性能路径不使用单元测试对象或替代 InCore。
