# HBG-Unified · 单卡 910B2 快速准入交付

**工程冻结，性能未准入。** 按用户要求停止了旧研究。保留四类官方用例和原判据，完成重构与两轮定向修正。最终候选 `60339ea` 的 64 项单卡资格调用全部通过，快速性能判据通过 **76 / 82**。因此没有启动 `study_fast`，也没有把早期的独立代码审查当作快速版的过线复审。

[查看交互结果](results/fast/index.html)　·　[查看全部 66 格](results/fast/r2gate/tables.md)　·　[查看失分项与解释](03_Official_Workloads_910B2_Evaluation.md)　·　[查看证据索引](results/README.md)

|最终摸底|观察到的结果|
|---|---|
|Qwen m|六个优化臂 36.453–36.819 ms，热 bind 0.201–0.223 ms，首次 wall 41.05–47.21 ms。本轮 F-4T 36.721 ms，O1-4T 未追平。O3-6T 比同级 4T 多 0.021 ms|
|DeepSeek|43 层注意力栈与本地专家的 O2/O3 均优于同预算 U-O0。O3 两个专家密度的 6T 相对 4T 未过线|
|PA|wide 和 ragged 的 O2/O3 均优于同预算 U-O0。完整六档 Graph 对 Flat 的正式比较没有启动|
|BGEMM|两个端点的 O3 设备窗口均缩短。loop 1 的 4T 与 loop 4 的 6T 同步 wall 退化。两点不足以识别相变|
|计时与独占|每臂 1 首次、3 预热、25 稳态。含正确性、测量、诊断和分配检查的 17 个新增上卡进程合计 37 分 51 秒，已释放所有锁|

表中时间均是本轮短试验，无独立重复块。原 O 只允许 4 个活动线程。O、F、U 的 Qwen 宿主编排相同。C、D2、ZW2 保留在来源与重建验证中。正式横表所需的全部分布和对照没有以旧数据补齐。

## 技术报告

1. [01　V1–V3 资产、文献和反证](01_V1_to_V3_Synthesis_and_Audit.md)复核保留机制、失败方向及 F-4T 的代码分支。
2. [02　架构与安全边界](02_HBG_Unified_Architecture.md)第 10 节说明当前实际实现。早期章节用于对应当时的两轮设计与源码审查。
3. [03　官方工作负载实证](03_Official_Workloads_910B2_Evaluation.md)给出每项判据、消融、时钟、尾部、未达到的目标和原始数据入口。
4. [04　对抗性审查和返工记录](04_Adversarial_Review_Log.md)区分历史 Gate 1、Gate 2 原文和快速版实证，说明中断、排除与条件未触发的阶段。

## 一键复现

在原目标 jin_ver 直接进入以下目录。下面两条命令都不使用 NPU。

```bash
cd /data/hbg/unified-v4/delivery
bash reproduce.sh verify
bash reproduce.sh analyze
```

|模式|实际操作|
|---|---|
|`verify`|校验 [SHA256SUMS](SHA256SUMS)、Git 文件集、审查原文、相对路径、快速试验的回执链、计时分位数与硬阈值|
|`analyze`|创建私有副本，按各次采集所用的源码版本重读原始日志，重新生成测量表、图、网页、ARM 交接和时钟界。比对全部结果文件，gzip 按解压后内容验收|
|`build`|新建私有工作目录，重新构建 O、F、C、D2、ZW2 和 U，生成官方 callable，运行 C++ 合约、消毒器和原生测试，核对载荷、21 份拓扑表与算子输入|
|`check`|包含 build，再按最终资格方案独占上卡，重新核验 8 输入 × 8 个 U 条件|
|`gate`|包含 check，然后重新跑一轮 66 格的短门槛，结果位于副本 `results/fast/regate/`。检查屏幕上的准入判定，测量程序正常退出不代表达标|
|`probe`|包含 check，再用分配拦截器跑 48 次驻留检查。该路径不参与时延统计|

入口不提供未经准入的正式实验，也不会重启中止的 `study1`。所有副本位于 `/data/hbg/unified-v4/replays/`。上卡必须经 [env.sh](tools/env.sh) 激活和 [onboard.sh](tools/onboard.sh) 取得 `/data/hbg/check.lock`，且卡健康空闲。重跑是新的测量，不保证复现相同时延或相同判定。严禁在原始历史树直接打补丁。

[全新构建日志](raw/tests/fast/full_cpu.log)与[逐件比对](audit/clean-rebuild.csv)对应 31 份关键产物。重建和独立解析均已在隔离克隆执行。

本包针对该容器的已有安装和文件布局。离线分析需要 Python 3.11、Git、bash、coreutils 及完整历史。重建依赖 CANN、编译工具、`/data/hbg/env`、`isa`、`repo/work`、`official_simpler_examples` 及 `unified-v4/work` 的 [81 份冻结输入](raw/inputs/inputs.sha256)。独立副本只读引用输入目录，不重复传输权重。原始仓库缺少的测试依赖由 [native_deps.py](tools/native_deps.py) 与 [sanitizers.py](tools/sanitizers.py) 在隔离目录校验，首次获取可能需要网络。新上卡验证会核对部署 B 的主机、卡和激活身份。重新分配的机器需要单独准入和新证据目录，不能与已签收记录合并。

## 集成与适用范围

[运行时补丁](audit/runtime.patch)以本机原 O 为基座，路径从 `src/` 开始，含必需的宿主编排 ABI、设备运行库和调用者约束。已在私有 O 副本上先检查后应用，并对整棵 src 树逐文件比较。[改动清单](audit/runtime-files.csv)和[需审阅的行](audit/runtime-review.csv)覆盖 62 个文件。补丁不含模型权重、测试负载、InCore 修改或测量数据。主干若已偏离该基座，应核对 ABI 后重编宿主运行库、编排与 AICPU 运行库。

* 先读[调用者契约](simpler/src/common/host_build_graph/prg/README.md)。未设置 `HBG_OPT_LEVEL` 或设为 0 保留兼容路径。1–3 在同一构建内选择，线程预算来自 `CallConfig.aicpu_thread_num`。
* `HBG_VERIFY_ORDER=1` 开启高开销的独立强序和冲突闭包验证。计时关闭它。无效图像、未获租约或不安全谓词不得静默通过。不能把已产生部分副作用的提交自动重放。
* [分配边界](audit/allocation-boundaries.md)区分 HBG 宿主堆、驱动、Python 绑定和设备 API。40 个驻留热窗和 141 个传输热窗的零计数不推广到所有上下文。
* 本次实测拓扑为 24 AIC、48 AIV、6 AICPU，20/40 为 CPU 覆盖。本版不能让要求 24 个完整 MIX block 同时启动的原始 Qwen 在 20 个簇上保持相同语义。

历史封存点为 `prg-stopped`，测量前代码状态可按 [Git 与进程索引](results/fast/sources.csv)回查。数据清单排除 Git 元数据、可再生的虚拟环境、构建缓存、外部输入和校验表自身。本机哈希支持一致性和来源追查，不提供独立的第三方签名。

## 无权重的归档副本

在同一服务器另存 `/data/hbg/unified-v4/exports/HBG-Unified-60339ea.bundle`，旁边的 `.bundle.sha256` 用于核对整个包。Git bundle 包含完整项目历史、发布清单和 `prg-stopped` 标签。文件名中的 `60339ea` 指实测的最终候选，包内 HEAD 还包含其后的说明、复核和重建记录。

可在同一容器创建只读验证副本。下面的命令不会替换交付目录，也不会启动设备试验。

```bash
cd /data/hbg/unified-v4/exports
sha256sum -c HBG-Unified-60339ea.bundle.sha256
out=$(mktemp -d /data/hbg/unified-v4/replays/view-XXXXXXXX)
git clone HBG-Unified-60339ea.bundle "$out/delivery"
cd "$out/delivery"
bash reproduce.sh verify
```

如需检查结论来源，`bash reproduce.sh analyze` 会从这个副本再创建独立解析目录。安装与上卡操作仍由原发布树发起。
