# 01　从 V1–V3 到 v4.1 的迁移审计

**结论**　实际录制的读写契约决定可用的编译变换。对同一存储，显式纯写能否支配后续访问、能否确保没有读者依赖上一步的值，决定了能否分配新的物理版本。任务名、计算结果看起来像初始化、某次运行两份结果相等，都不能补足缺失的访问契约。

[v4.0 基线](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/tree/v4.0-60339ea-verified)锁定提交 `61384ade926fd2461e3351c295f6c512ec268a62`。v4.1 继承该版的模板、拓扑探测、排他所有权和同步协议。下文保留来源、历史对照与相关工作，再单列此次升级的证据。原快速版 O1、O2、O3 的职责大体对应新版 O2、O3、O4，旧时间不能直接平移。五级统一用当前二进制重新实测。

## 1　来源、硬件与历史证据

实验根为 `/data/hbg/unified-v4`。新树从 `/data/hbg/repo/work/O` 的源码创建。另三个测例及 DeepSeek 共用的 TMR 内核取自本盘 `official_simpler_examples`，Git 提交 `8c8e5041dd71fa56aabbe3fdf9f8b4e127dc08e8`。两个快照的 ISA pin 分别为 `83b1b2b52ded9ec5d91e02532a57cd95e497ba86`、`755ef847716d6270484636953c6b0c418285447a`。实验以 O 的运行时、头文件和已安装的前一个 ISA 为共同构建基座。兼容性由原版算子的真实编译与数值验证判定。没有从 910C 获取文件。

[逐文件清单](audit/lineage.csv)和[候选点](audit/candidates.csv)由 [inventory.py](tools/inventory.py) 复算。范围为 src、examples、python、simpler_setup、cmake、tests，剔除生成的 compile_commands 和 Python 字节码。O/F/C/D2/ZW2 分别含 724/730/758/763/738 个文件。相邻比较有 35/50/21/65 处差异，最后一项是跨分支比较。F 没有更换 Qwen 编排，C、D2、ZW2 都改了 HBG 的 `decode_fwd_layers.cpp`。Qwen 示例中共享的核文件在五棵树逐字节相同。[官方文件表](audit/official.csv)覆盖原始驱动、编排和共享核，目录中的辅助文件数与 callable 的函数数分开统计。DeepSeek 有 368 个内核源文件，单卡切片不会声称执行其中全部。原样基线与新系统比较的是整个框架，只有 U 内的相邻级差才是同一编排上的消融。

**核数冲突**　[部署 A 的加锁探针](audit/placement-a/topology.txt)与[部署 B 的独立复测](audit/topology.txt)中 npu-smi 报 910B2、65536 MiB，aclrtGetSocName 报 Ascend910B2。aclrtGetStreamResLimit 的 Cube/Vector 和 aclrtGetDeviceInfo 的两项设备属性独立得到 **24/48**，AICPU 属性为 6。此前 `run/work/logs/extraO4/1_O4/stderr.log` 也记录 `max_block_dim=24 (cube=24, vector=48)`。板型名不能用作容量表索引。20/40 覆盖属于路由和约束单测，除非另有实机回执，不能标为实机数据。实际调度仍要核对本次握手、流限制和允许的 CPU 集。

[历史单次检查](audit/historical-smoke.csv)为原 `logs/all-13.csv` 的原样副本，仅 m，seed=1234，每臂一次。下表为设备窗口 ms，非稳态、非配对，不能推断均值、P99 或正扩展。

|历史臂|4T|6T|对新工作的约束|
|---|---:|---:|---|
|O|39.76992|未提供|原始接口主动线程上限为 4|
|F|36.41800|37.31324|分域与远端补位未消除争用|
|C|37.12942|38.10112|有模板并不保证缩短关键路径|
|D2|37.21582|38.00808|减少到达次数可能被预处理或核尾部抵消|
|ZW2|36.22868|36.20960|差距约 0.053%，低于熔断阈值|

13 项状态均 PASS，采样最大 HBM 约 38.49 GiB。已改业务内核的 ZKO / ZFD3 只保留在原始附证，排除出框架排名、消融与统计。历史 `formal/analysis/ch01.md` 至 `ch07.md` 中的时钟、争用和反例属于前序工作。这里不把跨机器的微秒差拼入 B2 的测量。

## 2　源码路径和机制取舍

记 G 为 `src/common/host_build_graph`，S 为 `src/a2a3/runtime/host_build_graph/runtime/scheduler`。表中行号指 `repo/work/<臂>` 输入快照。`候选点` 是正则筛查，既包含容量和 ABI 常数，也会漏掉语义特化，不能当成验收证明。

|臂与入口|核查到的机制及边界|统一方案|
|---|---|---|
|O　G/host/graph_submit.cpp 237、514、822，graph_recording.cpp 292–581|外壳基于 boundary 和显式依赖，内部录制保留分配者、TensorMap 与显式边。手动 scope 绕过自动推断。定义有张量重定位、标量继承和独立谓词表，缺少可由运行时查询的逐参数访问模式|保留正版录图及参数传递。记录访问模式、手工契约及强顺序来源，避免从 kernel ID 反推|
|O　G/device/graph_execution.cpp 75、306、360，S/scheduler.h 1387–1628|逐执行复制并校验 CSR，物化与 external-ready 双门，挂首个未满足生产者。已采用按簇排他的物理归属，所有权本身并非 V3 首创|按读者取当前有效镜像。节点可见性与执行完成独立，保留完整退役条件|
|O　host/runtime_maker.cpp 537、726、1313、1638，S/scheduler_cold_path.cpp 1184|本轮构造 vector、unordered_map、shared plan、host arena，逐 S 申请完成队列。retained prepare 只保证一次 prepare 跨资源等待的寿命|按 pipeline slot 留住容量，冷建、热重绑和并发租约分开。验证整条调用路径的分配来源|
|F　S/e15b_policy.h，scheduler_cold_path.cpp 1253，scheduler_dispatch.cpp|HDS 划分两域，局部优先、共享溢出，核心数随线程扩张。E15B 追踪 NORMAL/ARMED/ADVANCED，远端的可用性有观测延迟|不从远端抢已派工核。所有者和可分配工作分开，M 永不触碰 MMIO|
|C　G/host/elastic_ir_builder.h 100–178、elastic_schedule_calendar.h、elastic_schedule_verify.h|先拟直线，再按断点拟内外循环，在全成员上重放。静态保留与动态修复共享入口。回边依赖与资源日历给出不同 II 下界|仿射只压缩已完全验证的序列。任一值不合即回到显式记录。以真实数据估计迭代上界，不将静态估计当作时间|
|C　S/scheduler_cold_path.cpp 1419，D2 同文件 1474|仅在指定两种 S 数和 24/48 下准入。C 的角色、解码布局、DCR 到下一层投影的回边依赖来自特定编排|删除形状枚举、固定核数准入和手编跨层偏移，保留拓扑探测和精确验证|
|D2　G/host/release_emit.h 32–147、release_cohort.h|按前驱和 lane 聚合同步、按 owner/lane/word 发布，Cohort 先投票再放行。但首节点必须为指定 MIX，局部块数、几何统计、队伍宽度被固定|按同一就绪条件、运行时容量和发布域分批。投票绑定本轮代次，扩展至任意可容纳的同启集合|
|ZW2　G/v3_shape.h、v3_args.h、v3_schema.h、v3_layout.h，G/host/graph_recording.cpp 556，S/scheduler.h 1144、1311|显式角色、行号、节点数、参数尺寸、最后一字掩码与切口共同充当证明。虽然核对严格，换图就失效。发布最后一批块也不等价于这些块完成写回|完整图语义来自录制和区间映射。跨壳释放以冲突完成事件为准。末字掩码取自实际长度|
|ZTP/ZCL/ZW2　G/v3_archive.h、v3_protocol.h，v3/v3/revisions/ZCL，G/device/graph_execution.cpp|有验证过的 CSR、图像重定位、延迟触碰和专用队列的工程经验。Archive 仅接收无标量、最多 32 张量、小于固定容量的指定 phase。`match.tensors.assign` 仍可能扩容|预链接每种定义，地址和形状分别管理，利用既有 ABI 上限与实际需求计算布局。跨读者只共享有效期贯穿本次执行的只读区|
|ZW2　S/scheduler_cold_path.cpp 835、1429–1459，scheduler_dispatch.cpp 2298–2476|写死 3 个 S。历史 `extraZW26/1_ZW26/events.log` 为 `sched=3 prep=0 tail=0 route=1 topo=1 cache=1`。该臂并未证明专用物化线程有益|用现场 H 推 K。按暴露窗口发出有限物化工作，统计真实 M 工作量、失效、退出和关键等待|

**不可迁移的捷径**　M5 在线匹配求的是局部代理目标，搜索成本与控制端延迟同量级。均分任务掩盖多块与单块、MIX 与单 lane 的差异。ZT 尾部提示付出了扫描和共享行写回却不负责关键路径必需的工作。ZA/ZY 的在线 DP 与高频子毫秒窗口冲突。统一主干不引入这些策略，也不沿用 Z 系宏矩阵。每项新行为只由统一级别、实际硬件与图性质决定。

## 3　五篇定向补读

与既有 ch07 的条目去重，以下只引入五篇。各自提供一个可检验的设计要求。

1. Lattner 等，[MLIR，CGO 2021](https://rcs.uwaterloo.ca/~ali/cs842-s23/papers/mlir.pdf)，渐进降低及验证钩子。保留带类型的区间、谓词和显式边，直到最后一个消费者使用完，再降到 CSR 与重定位表。验证点要能定位失效 pass。本文没有把 HBG 迁移到 MLIR。
2. Knobe 与 Sarkar，[Array SSA，POPL 1998](https://homes.luddy.indiana.edu/achauhan/Teaching/B629/2006-Fall/CourseMaterial/1998-popl-knobe-arrayssa.pdf)，数组部分写与逐元素合并。一次子视图写不能杀死另一段的值。采用端点切分，证明依赖时保留所有不可比较的末端读者。验证部分覆盖后再读未覆盖尾段。
3. Bauer 等，[Legion，SC 2012](https://theory.stanford.edu/~aiken/publications/papers/sc12.pdf)，区分逻辑分区、权限、物理实例和重叠分区。HBG 的参数序号、Tensor 版本与所有者 ID 不能当作物理不相交证明。对同一底层存储的视图取保守包络，对来源不明的映射禁用提前释放。
4. Yu 等，[Dynamic Control Flow in Large-Scale Machine Learning，EuroSys 2018](https://www.cl.cam.ac.uk/~ey204/teaching/ACS/R244_2019_2020/papers/Yu_EUROSYS_2017.pdf)，控制流的死值与迭代标识。HBG dispatch predicate 的 false 表示本次不写，仍结清控制债务。不把它解释成生成了一个有效张量，也不擅自把所有消费者判死。测试跳过后仍读旧 INOUT、后续覆盖和无效消费者。
5. Ng 等，[Paella，SOSP 2023](https://kelvin-ng.github.io/assets/sosp2023-final224.pdf)，细粒度调度的关键路径代价和运行时占用反馈。保留低开销观察与定向通信，明确排除内核插桩。比较物化服务时间、可覆盖设备区间与端到端效果，检验辅助线程是否只搬移了开销。

## 4　把反例变成准入条件

| 旧风险或待检验解释 | 本次处理 | 可驳倒该解释的记录 |
|---|---|---|
| 仅按分配首址统计会把状态与临时区折叠 | 扫描字节端点，跨实例按完整张量描述符的交叠闭包决定可迁移性 | [三壳正反例](tests/prg_contract_test.cpp)含同一分配上的相邻状态段与跨界别名 |
| 手动 scope 排斥所有纯写 | 将是否自动补边与访问的读写契约拆开。对每段检查严格先行关系 | [模板投影](simpler/src/common/host_build_graph/host/prg/templates.h)和[真实标签统计](raw/tests/v41/link42.log) |
| 以初始化核的名字恢复纯写 | 必须有显式纯输出契约。可写边界的手工输入仍可能携带写效应 | [Qwen 原始编排](simpler/examples/a2a3/host_build_graph/qwen3_14b_decode/kernels/orchestration/decode_fwd_layers.cpp)可直接检索 `q_seed`、`mlp_out_seed` |
| “增加控制线程就会获益” | 保持 Owner 数由资源决定，区分 M 核准、实际物化和轮询次数。按 K 步包内摊销测量 | [固件证据](results/v41/mechanisms.csv)、[逐格主表](results/v41/cells.csv) |
| 减少跨壳 CSR 就等于更快 | 用实际序列化边、发出时点、固件窗口、墙钟与绑定五个独立观测量核对 | [CPU 图展开](results/v41/topology.csv)与[配对差值](results/v41/comparisons.csv) |

## 5　原始编排实际允许了什么

下面是对真实调用的二次读取。计数单位是壳内非控制任务的参数出现次数，筛选为 `PARAM` 且外层实参位于已登记内部堆。图内新建、不能跨壳复用的 `SUB_TASK` 输出和调用方张量不计入此表。对 `add_output(TensorCreateInfo)` 和 `add_output(Tensor)` 都检查纯写语义。后一种在 [API](simpler/src/common/host_build_graph/types.h) 中叫 `OUTPUT_EXISTING`。

| 真实入口 | 出现次数 | 纯写 | INOUT | INPUT | 审计含义 |
|---|---:|---:|---:|---:|---|
| Qwen m，40 层 | 23,320 | 0 | 11,080 | 12,240 | 两个 seed 均用 `add_inout`。用名字断言初始化会丢弃潜在旧值 |
| DeepSeek Stack，43 层 | 253 | 0 | 0 | 253 | 复用的是外层建立、壳内消费的参数。壳内其他纯写不能替这些字节定值 |
| DeepSeek Local，native | 13 | 0 | 0 | 13 | 有可跳过的专家任务，采取按实例的谓词分析 |
| PA wide、ragged 和 BGEMM 两个 500 壳点 | 0 | 0 | 0 | 0 | 图内局部临时量已随壳分离。调用方输出不具备私有化权限 |

[CPU 回放脚本](tests/official_link.py)对每个入口和 O1–O4 都读入原可调用体，分别经历普通冷、普通热、审计冷、审计热四次绑定。实际值来自 [C++ 录制观察器](tests/official_link.cpp)。Qwen 的 10 个粗粒度重复分配细分为 22 个闭包，每个仍有不可证明覆盖的字节。Stack 的 10 个闭包还都存在图外触及。这个结果否定了“只要解除手动作用域限制就会产生大量重命名”的预测。

## 6　学术贡献的边界

本工作的可验证增量是把**局部定值证明、跨实例别名闭包、模槽物理平移与重建冲突图**串成一条可以相互核对的编译路径，并将模板、调度、释放与物化按四个增量分别测量。模变量扩展、双缓冲和静态单赋值都有先例。没有进行足以支持世界首次的优先权检索。

目前正向消边发生在明确定义的 C++ 证明见证中。官方套件提供的是强制拒绝和防止伪加速的实证。要在不改变模型编排的条件下扩大覆盖面，下一项可检验工作是从有类型的核 IR 获得经独立验证的完整写集合及不读旧值证明。现行 ABI 的 `INOUT` 单独不能支持这个结论。

[下一篇给出安全命题和执行协议](02_HBG_Unified_Architecture.md) · [实测和逐格结果](03_Official_Workloads_910B2_Evaluation.md) · [审核及恢复](04_Adversarial_Review_Log.md)
