# 证据索引与复算方法

从 [快速结果浏览器](fast/index.html) 或 [03 技术报告](../03_Official_Workloads_910B2_Evaluation.md) 开始。主结论按最后一个已冻结候选作判断。此前各轮只用于溯源和诊断，不把不同轮次的快点合成一个版本。以下路径均相对于本文件。

## 哪一项数据支持哪一个判断

|需要核实的内容|证据|
|---|---|
|当前调用链、版本与设备|[源码与安装指纹](fast/sources.csv)、[互斥进程时间账](fast/ledger.csv)、[结束时空卡记录](../raw/tests/fast/final-idle.txt)|
|最终 64 项逐次验证|[逐调用矩阵](fast/r2verify/calls.csv)、[112 项输出及状态核验](fast/r2verify/checks.csv)、[配置、指纹与原始回执](../raw/fast/r2verify)|
|最终快速判定|[结论](fast/r2gate/decision.json)、[逐项判据](fast/r2gate/thresholds.csv)、[全部 66 格](fast/r2gate/tables.md)、[中位数概览](fast/r2gate/overview.svg)|
|重写首版|[正确性](fast/baseverify/decision.json)、[摸底全表](fast/basegate/tables.md)、[嵌套时间](fast/basegate/spans.csv)|
|第 1 轮修正|[正确性](fast/r1verify/decision.json)、[摸底全表](fast/r1gate/tables.md)、[嵌套时间](fast/r1gate/spans.csv)|
|冷热与尾部|[逐格首次及稳态](fast/r2gate/cells.csv)、[逐调用计时](fast/r2gate/calls.csv)、[每臂末次比较](fast/r2gate/checks.csv)、[明细时钟](fast/r2gate/spans.csv)|
|消融及预算扩展|[逐级和同预算比值](fast/r2gate/ratios.csv)、[正式准入前的固定计划](../study/fast.md)、[所有配置生成器](../tools/fast_protocol.py)|
|BGEMM 长间隔|[25 个调用的实测图](fast/r2gate/gaps.svg)、[各臂计数](fast/r2gate/gaps.csv)、[跨钟条件与推导](../study/clock-intervals.md)、[进程内定位](fast/r2gate/clock-localization.csv)、[逐形状敏感性](fast/r2gate/clock-local.csv)|
|主机分配和延迟回读|[48 次探针](fast/finalprobe/calls.csv)、[144 次传输](final_transport/transfers.csv)、[两个不同代次的回读](final_transport/delayed.csv)、[分配归属](../audit/allocation-boundaries.md)|
|调度、CPU 和 ARM64|[最终架构](fast/architecture.svg)、[发布后拓扑](fast/compiled.csv)、[静态同步指令](fast-elf/r2verify/arm-sites.csv)、[交接端点](fast-elf/r2verify/arm-handoffs.csv)、[读改写对](fast-elf/r2verify/arm-rmw.csv)|
|第二轮修正前的任务诊断|[三批采集](diagnostic/workers.csv)、[逐节点](diagnostic/nodes.csv.gz)、[逆向还原链](diagnostic/chain.csv)、[时段概要](diagnostic/summary.csv)、[原始时标与 CSV](../raw/diagnostic)|
|未修改的真实算子|[核载荷](../audit/core-callables.csv)、[官方源码](../audit/official.csv)、[原始提交](../audit/submissions.csv)、[参数顺序](../audit/argument-order.csv)、[独立生成的短网格输入和答案摘要](../raw/operators/short.csv)|
|修改范围|[运行库补丁](../audit/runtime.patch)、[逐文件改动](../audit/runtime-files.csv)、[全新构建逐件对照](../audit/clean-rebuild.csv)、[分配与配置审计行](../audit/runtime-review.csv)、[历史版本逐文件来源](../audit/lineage.csv)|
|已终止研究|[33 个完整进程](../raw/study1)、[初步单块单元](stopped/cells.csv)、[被排除的第 34 个进程](../raw/stopped/0034-1)。这些来自 `prg-stopped`，只解释为何需要重构|

## 从一格还原到一次同步调用

1. 在 `cells.csv` 选取 `suite, shape, label, level, threads`。同一进程内序号由 `job` 和 `first_inv` 提供。`process_first=1` 表示同时位于进程第一次调用。新注册会产生新的链接代次，预热能力和宿主上下文可以跨注册保留。
2. 在 `calls.csv` 选择相同条件。`inv` 是该进程的同步调用序号，从 1 开始。`index` 是该配置的序号，从 0 开始。首次取 0，3 次预热取 1–3，稳态取 4–28。`checks.csv` 的 `job,call` 对应 `calls.csv` 的 `job,inv`。一个同步调用可能触发多个输出比较。
3. 按 `job` 补零到三位，在 [raw/fast/r2gate](../raw/fast/r2gate) 查看同名子目录。`card.log` 是独占启动边界，`stdout.log.gz` 保存工作负载、路由、材料摘要和原始 wall。`stderr.log.gz` 按 `inv` 连接 STRACE。`events.log.gz` 是装置相关日志的摘录。`receipt.json` 包含本次命令、前项摘要、单调时钟、结果文件与实际退出码。`closed.json` 连接最后一份回执。
4. `wall_ns` 是同步 `Worker.run` 入口到返回。`chip_ns` 为底层调用，`bind_ns`、`publish_ns`、`runner_ns` 和 `device_ns` 为嵌套窗口。差值必须先在同次调用内求，再取稳态中位数。相加各列中位数没有数学一致性保证。`spans.csv` 使用 μs，`cells.csv` 使用 ms，`clock-bounds.csv.gz` 使用 ns。
5. `same_budget` 与 `previous_level` 分别取同预算 O0 或前一级时长除以本级。`wall_4_over_6` 与 `device_4_over_6` 分别以同级 6T wall 或设备时长作分母。大于 1 表示候选更快。`observed_prepared_m` 是物化图数，`observed_changes` 是许可改变次数。它们不是隐藏的时间。

## 历史材料的范围

[首次代码审查前](gate2_initial)、[部署 A 的复审](verified)、[部署 B 的复测](placement_b)、[硬件切换证据](identity/placements.csv)、[位模式检查](precision_b/summary.csv)和[独立带宽剖析](profile_b/coverage.csv)对应旧版运行库。尤其不能把旧版带宽换算为新程序的硬件峰值。[历史重放器](../tools/legacy_replay.sh)在独立副本中恢复原代码，只执行 CPU 解析。旧版的采集异常、未覆盖场景和审稿原文见 [04](../04_Adversarial_Review_Log.md)。

完整复算使用 [reproduce.sh](../reproduce.sh)。[独立原始计时核验](../tools/direct_check.py)不调用主解析器，逐次提取时长并使用整数纳秒重算全部硬阈值。另以有理数检查时钟斜率上下边界的内点与外点，及每次调用的区间覆盖。一般读者无需安装额外网页运行环境。可选的 [QuickJS 筛选测试](../tests/fast_ui_test.py)只验收页面控件逻辑和实际输出数字。它不验证浏览器字体、排版与设备渲染。
