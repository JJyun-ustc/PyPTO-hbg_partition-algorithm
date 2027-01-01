# 01　V1–V3 的可移植机制与失效条件

**研究问题**　同一份已录制的真实 HBG 子图，怎样在不改核函数、不靠人工分相的条件下，把壳边界细化到可证明安全的局部放行点？队列、重定位和多线程的成本能否小于实际释放的关键路径？本文把已存在的证据、设计迁移和待检验的预测分开。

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

## 4　验证约束

* Qwen 的手工 scope 里有 `params_t3.add_input(attn_out_inline282)` 之类的初始化，内层 tag 单独不足以断言只读。对可写边界的触碰向上取权限，保留手工 scope 内原有并行归约契约。禁止按节点序号任意取最后一个。
* PagedAttention 的手工依赖穿过 OnlineUpdate。封装必须把上一轮 update 到下一轮 update 的显式数据流留在图内或以等价边表达。BGEMM 每次测量需要独立的零初值。DeepSeek 单卡结果限于声明的无通信切片，不能声称验证了跨卡 MoE 整网。
* 统计以独立重启的配对块为单位。把 `T6 ≤ T4` 作为需要被证伪的实验目标。任何超额都按原样列出。两次结构修正为总预算，不为追逐 0.5% 以下的差值改动参数。

## 5　中止长跑后的反证与取舍

本节修订前四节中对迁移效果的预期，区分“实现过”和“该配置确实走了这条路径”。原始中断片段在[封存目录](raw/study1)，只有 33 个完整进程，[逐配置观测](results/stopped/cells.csv)由[回执校验器](tools/stopped.py)恢复。只有正序块的一部分，不能与后续试验合并。

|核查问题|复核证据|修订后的设计判断|
|---|---|---|
|把 F-4T 的收益归给双簇本地唤醒|F 的 `scheduler_cold_path.cpp` 第 1253 行在活动线程至少为 6 时才启用 `dual_cluster_enabled`。`scheduler_completion.cpp` 第 189 行附近的本地完成依赖该开关|F-4T 提供同编排的系统级速度参照。不能拿它证明双簇快路径解释了该收益。F 的 `scheduler_dispatch.cpp` 第 1882、2048 行还保留独占的准备票据及前望窗口，原生路径也会使用|
|F 与 O 的业务编排是否相同|[源文件清单](audit/lineage.csv)中 HBG 的 `decode_fwd_layers.cpp` 在 O 和 F 的 SHA256 前缀同为 `250bee77f`，交付 U 也保留这份文件。C、D2、ZW2 对应前缀为 `2f1f777d7`、`cd8dba005`、`a2ac60aba`|O、F、U 可以对比同一编排下的框架。其他历史臂还包含宿主编排差异。改变业务核后的观测不得替代该比较|
|少量 CSR 项能保证更快|旧 U-O2-6T 在 m 的单块稳态 wall 中位数为 40.093 ms、设备 38.534 ms，F-4T 为 36.885、35.472 ms。W2B native 由 U-O0-4T 的 3.120 ms 升至旧 U-O2-4T 的 3.513 ms|必须分开检查主机和设备。在每个 owner 内按 AIC、AIV、MIX 分队，沿用原生 FIN 归并，由得到最后完成的 S 直接兑现本地依赖|
|所有 40 次同启均可与任意任务重叠|Qwen 每层同启请求 24 个 MIX block，恰好需要本次实测的全部完整簇|按实际 lane 掩码与配额预留。若任务本来就覆盖所有相关 lane，会等待它们空闲。不能由删除全局排空控制直接推出该模型有 40 个可完全收回的停顿|
|同一 `graph_key` 可直接跨绑定复用|旧注册表按插入序号赋值且每次清空，两个绑定的序号可能相同但定义不同|按模块代码代次和精确 Config 身份保留版本。边界几何、别名分区和相对位移验证不移除。旧 ABI 或不规则依赖保留保守路径|

[新登记](study/fast.md)把单卡性能门槛置于正式研究之前。诊断时间和单次探测只用于筛查机制。时延的变化不能直接推导 HBM 饱和或队头阻塞占据的绝对时间。
