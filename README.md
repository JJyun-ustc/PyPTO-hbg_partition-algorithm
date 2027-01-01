# HBG-Unified v4.1　·　Ascend 910B2

单一 Host Build Graph 运行库上的五级消融、字节区间定值证明、模 2 内存重命名和连续请求实验。实际执行地点为 `jin_ver` 的物理 NPU 2。使用 24 AIC、48 AIV、6 AICPU 参与者的实测拓扑，不以芯片名称推导核数。

**先看数据。** [离线交互图](results/v41/index.html)含 21 个场景、209 个条件、全部 12,122 个计时点和 4T/6T 配对差值。将 HTML 下载后直接打开即可，页面没有网络依赖。[完整主表](results/v41/tables.md)可以直接在 GitHub 查看。

Qwen m 的 4T 绑定从 O0 的 0.3880 ms 降至 O1 的 0.2428 ms，固件时间在 O1→O2 缩短 6.80%，O2→O3 另缩短 0.59%。细粒度 BGEMM 的 8 步包在 O4 下从 4T 增至 6T 时，固件速度比 1.625×，墙钟吞吐比 1.043×。两个块的墙钟降幅分别为 0.22% 和 5.99%。

**零命中也要报告。** C++ 见证中模重命名消去 2 条边中的 1 条，保留同色复用依赖。官方录制未给任何候选提供充分的纯写覆盖证明。实机重命名 0 B，单独消边 0 条。O3 的其他结构增量和时间变化不能归给模重命名。

## 如何读证据

|材料|回答的问题|
|---|---|
|[01　迁移与源码审计](01_V1_to_V3_Synthesis_and_Audit.md)|哪些历史机制可迁移，哪些实际参数带旧值|
|[02　编译与运行时](02_HBG_Unified_Architecture.md)|什么证据能让整个别名闭包换槽，同色复用如何保证正确|
|[03　910B2 正式实证](03_Official_Workloads_910B2_Evaluation.md)|逐级归因、单步与 K8、真实对照和反例|
|[04　独立审核与复现](04_Adversarial_Review_Log.md)|停止点、审批、两份生产树、回执、资源与使用边界|
|[结果索引](results/README.md) · [原始计划](raw/v41/study_v41/design.json) · [首个 U 条件前的修订](raw/v41/study_v41/amendment.json)|从数字回到受测源码、原始时钟和不可替换的前序回执|

## 开关和兼容性

`HBG_OPT_LEVEL` 未设或 0 时走兼容路径。1 仅启用定义缓存、重定位和原生完成环的保留存储。2 加入资源分区与自治调度。3 加入跨壳前沿、合并、谓词及有证明的模换槽。4 允许曝光度驱动的备用线程。单次运行期间不要修改环境。传入的访问标签与地址范围必须真实、完整。请先读[调用者契约](simpler/src/common/host_build_graph/prg/README.md)。

升级保持 `simpler/examples`、`workloads`、InCore 和原始数学参考不变。K8 从参数签名机械生成入口，所有可写参数独立，读入相同的标量与只读张量。它模拟连续独立请求，不推断相邻 token 有前后依赖的解码性能。

## 复现

常规验证只需要 Linux、Bash、Git、Python 3.10+ 和标准 Unix 工具。请使用含历史的完整 Git 克隆或最终离线包，在干净工作树执行。无需 NPU、权重、网络或第三方 Python 包。

```bash
git switch --detach v4.1-modulo-renaming-final
bash reproduce.sh
bash reproduce.sh analyze
```

默认入口复核文件清单、源历史、回执链、计时、数值、发布表和图表。`analyze` 另把重算数据写入私有临时目录。只下载 GitHub 源码 ZIP 仍能浏览图表，缺失 Git 历史时不能做完整的版本验证。可选 QuickJS 检查见[控制项测试](tests/v41_ui_test.py)。

硬件重放只在已有原始基座、工具链和固定夹具的 `/data/hbg/unified-v4/delivery` 中启用。`bash reproduce.sh build` 在临时独立克隆内构建四棵被测树并运行 CPU 测试。`check`、`probe`、`study` 分别执行数值矩阵、分配检查、带预检的正式双块。这些显式模式会消耗相应资源。先取得硬件独占并通过空闲检查后才使用设备。所有原始数据只读保留。设备重放的新样本自然可能与发布值不同。

## 历史版本

[v4.0 的完整标签](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/tree/v4.0-60339ea-verified)与[基线分支](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/tree/v4.0-baseline)均为 `61384ad`。`raw/fast` 和 `results/fast` 属于旧版四级筛查，`prg-stopped` 属于较早的中止版本。它们不参与本版两块估计。`SHA256SUMS` 覆盖索引中的其余文件，不含虚拟环境、二进制缓存或大权重。
