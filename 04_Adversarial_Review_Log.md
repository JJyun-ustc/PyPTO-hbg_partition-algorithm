# 04　独立审查、返工与证据索引

每道审查均由另起上下文的审稿人执行。以下区分原始意见、作者的处理和验证范围。原稿与复审意见分别保留，后续修改不回填到前一版。提交号均指本机 `delivery/.git`，UTC 时间以远端记录为准。

## Gate 1　大规模实现之前

两名审稿人并行审阅 14:40 UTC 冻结的 [01](reviews/gate1/01_V1_to_V3_Synthesis_and_Audit.md)、[02](reviews/gate1/02_HBG_Unified_Architecture.md) 和原仓库。[任务记录](reviews/gate1/assignments.txt)和原始返回如下。

|视角|首审|二审|
|---|---|---|
|编译与形式化安全|[A 拒绝，5 个 P0 和前沿验证 P1](reviews/gate1/A.md)|[A 通过设计](reviews/gate1/v2/A.md)|
|系统、硬件与 ARM64|[B 暂不通过，3 个 P0、3 个 P1](reviews/gate1/B.md)|[B 通过设计，留 1 个 P2](reviews/gate1/v2/B.md)|

[逐条修订](reviews/gate1/revision.md)与[复审稿](reviews/gate1/v2/02_HBG_Unified_Architecture.md)保留了完整争议。二审后在[02 第 5 节](02_HBG_Unified_Architecture.md)补上 `covered` 的精确定义，已领取且尚未可见的物化不算覆盖。`7c090f0` 记录编码前设计冻结。设计复审只允许进入实现，不能替代下两道门禁。

|编号|能破坏结论的情况|落地修正与可检查位置|
|---|---|---|
|A1|显式边与数据边去重后再删边，可能丢失控制语义|捕获来源、原 PARAM instance 与显式整序，见 [capture.h](simpler/src/common/host_build_graph/host/prg/capture.h)。|
|A2、A3|壳内 WAR 漏边、重叠写以及不同宽度视图，最近写者又可能不同于分配者|[memory.h](simpler/src/common/host_build_graph/host/prg/memory.h) 核对真实字节租约和独立 heap，逐实例修补，手工并行限定在同壳的调用者契约。|
|A4、A5|谓词变量被覆盖、跳过伪造已定义值，先依赖后物化导致重复终结|[liveness.cpp](simpler/src/common/host_build_graph/host/prg/liveness.cpp) 区分必写与可能访问。[resolver](simpler/src/a2a3/runtime/host_build_graph/runtime/scheduler/release_resolver.cpp) 使依赖与可见性共同决定唯一释放。|
|A6|只检查相邻壳，或只校验优化器自己保留的边|[verify.cpp](simpler/src/common/host_build_graph/host/prg/verify.cpp) 独立计算冲突与成品闭包。原始访问声明仍是共同输入，不能发现未声明副作用。撤去全局最早性推断。|
|B1、B2|旧提前派发跨 owner 写门铃，完成汇合缺少可见性|新路径唯一调度写者，区分同步同启和 MIX，汇合链、代次、命令冻结、授权、MMIO 和 GM 屏障分开处理。见 [scheduler](simpler/src/a2a3/runtime/host_build_graph/runtime/scheduler/release_scheduler.cpp)。|
|B3|配置 key 跨代复用、未对齐重定位和悬挂引用|录制串行化、回调保活、精确类型和值、代次与行列几何、帧内对象和整段边界。见 [recipe.h](simpler/src/common/host_build_graph/host/prg/recipe.h)。|
|B4、B5|启动上限误当作实际预算，分配移到重录或隐藏在标准库|分别核对占用集合、启动日志、入场 CPU、核握手与每壳完成计数。预载分配探针从实际 `Worker.run` 入口覆盖所有主机线程，包括重录和双地址切换。|
|B6|启动豁免反复重入、缺少启停和退避的可检验定义|冻结统一估计量、驻留与滞回，验证预算上界和进展。把候选、授予和实际完成的壳数分开。|

## 工程记录

### 编码与验证

* C++ 合约测试分别走优化版与 ASan、UBSan，覆盖多核簇、稀疏编号、边界容量、别名、谓词、字节视图、重定位、物化交错和自适应状态机。[源码](tests/prg_contract_test.cpp)与[运行记录](raw/tests/unit7.log)可复查。其中构造的边界对象仅用于单元断言。性能研究没有人工图。
* [原版和扩展测试记录](raw/tests/native8.log)包括 50 项原始图缓存测试、[5 项 PRG 图像测试](tests/prg_wire_test.cpp)和 6 项原生调度诊断及完成测试。截短仓库缺少一份原生辅助头，按同一版本的测试文件验证后恢复，依赖处理见 [native_deps.py](tools/native_deps.py)。这些测试不证明所有硬件故障交错。主机并发模拟也不能替代在设备上注入丢铃和异常中断。
* [运行时新增行索引](audit/runtime-review.csv)列出每个待查容器和分配点，文件全集见[路径清单](audit/runtime-files.csv)。[设备直接调用](audit/device-allocation-sites.csv)和[间接调用](audit/device-indirect.csv)为静态审查的线索，不能据此宣称动态拦截了 AICPU 堆。业务层的真实模型维度、官方 kernel ID、拓扑单元测试常量和离线工作量定义与生产编译决策分开审查。

### 失败、修正与冻结

1. 首次单卡堆栈提取中，输入和输出视图分散在不同外层张量，触发原版边界匹配失败。改为同一真实状态银行的互斥连续分段，并导出每层，重跑兼容路径。[内部错误](raw/tests/ds-stack-ref1.stderr)出现在驱动返回前，该次[包装脚本](raw/tests/ds-stack-ref1.log)另有运行中修改后的语法报错。整次废弃并重新生成。该失败与[成功的参考采集](raw/inputs/stack/card.log)分别留存。参考采集早于最终运行库，刻意保留当时的独立库摘要。正式验证使用最终重编译的同一 U 产物。
2. 初版主机探针在 PagedAttention 热绑定记录到 110 个来自 HBG 的分配，包括日志字符串、每次录制的容器和临时对象。[归址记录](raw/tests/pa-heap1.counts)保留。修正采用定长或按水位复用的容器、分 slot 计划和保留容量的元数据。调用驱动和 Python 层仍可能申请堆。
3. 新的严格指针核验一度[拒绝真实 Qwen](raw/tests/lease1.stderr)，因为把最近写者当成分配者。恢复按入口及外层实际分配的租约、分别检查合法前缀和写者，保留越界与跨对象拒绝。单元测试另曾错误要求一个 owner 接收超位图容量的全部簇。[错误断言](raw/tests/tests_u5.log)改为预期该准入失败。
4. 只进行了两轮结构调整。第一轮按可达性裁撤冗余直接前驱，验证删边义务，合并同 owner 派发屏障，收紧定位与读取过程。第二轮固定可嵌套的调度器和解析者 CPU 集，隔离授权行并使不工作的参与者在适当的终结门退出。代码检查点为 `d22c4da` 与 `b360a57`。每一步均以原版数学核为准。冻结后不按计时挑选变体。
5. 我在中间诊断进程 `primary3` 执行时为启动脚本增加可选剖析模式。Bash 继续读取已变化的文件，在 Python 完成 64 次调用和 192 项输出检查后出现语法错误，外层返回 1。[原始退出证据](raw/engineering/primary3/card.log)保留。由原 stdout、stderr 和未改动的设备日志恢复活动记录，只用来解释结构调整，标记 `recovered`。见[三阶段记录](audit/structural-rounds.csv)和[提取器](tools/rounds.py)。最终资格门禁从头独立重跑。正式执行冻结启动脚本和驱动摘要，失败进程不能按这种方式进入主表。

### 独立目录重建

在 `ba9778c` 处创建无硬链接的私有克隆。真实执行 `tools/fresh.sh build`，从空 .venv、build 和独立代码路径重新构造 O、F、C、D2、ZW2、U，重新提取五个单卡与 Graph 单元、构建全部 callable。两套优化与消毒器合约、50 + 5 + 6 项原生和图像测试、设备直接调用审计均通过。[原始构建日志](raw/tests/first/clean-build.log)、[逐项载荷](raw/tests/first/rebuilt-callables.csv)和[对照结果](raw/tests/first/rebuilt.csv)可复查。原目录和新目录的 1,338 个子 callable 条目完全一致，包括签名与二进制有效载荷。该证据没有宣称含调试路径的宿主 DSO 在不同目录也逐字节相同。

另将当时版本的运行时补丁应用到私有 O 的完整 src 副本，验证 56 个变更文件摘要并递归比较整个源码目录。官方 examples 和 simpler_setup 自输入基座以来没有改动。源跨度核验、提交点核验与数值门禁分别承担不同责任，任一项通过均不能单独证明程序等价。

## Gate 2　正式计时之前

一名独立代码审计员按[委托全文](reviews/gate2/assignment.txt)审阅 `d2a7c26..c9d1ca8` 的工程差异、工作负载、实编载荷和门禁。[首审全文](reviews/gate2/A.md)结论为**拒绝，需返工**。首轮驻留矩阵已经通过，仍不足以覆盖公开的传输模式。[首轮回执](raw/gate2_initial/receipts.csv)与[首轮复算](results/gate2_initial/summary.csv)留作审稿证据，不用于正式计时。下列变更均属于正确性、内存和可审计性修复，无计时筛选或增设调度策略。

### P0　从公开传输反例到存储生命周期修复

1. [原始试验程序](reviews/gate2/host_staged.py)选取 PA 的官方 HostStaged。首审写为 O1/4T 的 18 次。核对 [逐项数据](results/transfer/transfers.csv)后更正为 O1/4T、O2/4T 和 O3/6T 各 6 次。第一次以后 15 次命中、2 次重链，每窗均有 8 笔共 608 B 的申请。该更正不改变拒绝结论。根据[栈和二进制回执](raw/transfer/receipts.csv)，默认 vector 承担其中 4 笔，临时区、引用和工作区登记承担另 4 笔。
2. 首先改为复用容器并延后临时区脱离，仍有一次 128 B 申请出现在第一个热命中，未通过。随后改为从 `CHIP_MAX_TENSOR_ARGS` 推导内联租约容量，有界的 park/resume 交接取代每次生长。每个入口张量至多产生一项租约。只有准备资源持有同一临时区时才保留缓存别名。后继非空写者在锁内检查共享代，必要时分离。未证实同代时保持原退役路径。见 [runtime.h](simpler/src/common/host_build_graph/runtime.h)、[retained_prepare_plan.h](simpler/src/common/host_build_graph/host/retained_prepare_plan.h) 和 [device_runner_base.cpp](simpler/src/common/platform/onboard/host/device_runner_base.cpp)。
3. 扩展验证第一次错误地向 L2 Worker 传入了仅对 L3 及以上有效的 pipeline_depth。[参数错误](raw/tests/hostAfter2.stderr)在实际执行前发生，未出现在通过样本中。改用该接口本身的 submit、done 和 wait。按相反顺序消费两份不同种子的输出，证实退役与回读之间的存储独立。另在三种传输策略下完成 144 次同步校验。141 个后续窗口全部满足 HBG 零系统堆与被跟踪的 rtMalloc/rtFree 零调用。详细分母、首次开销和限制见 [03 第 2.4 节](03_Official_Workloads_910B2_Evaluation.md)。

### P1　强序独立性与资源准入

* [order_audit.h](simpler/src/common/host_build_graph/host/prg/order_audit.h) 从定义 fanout 逆向核对 fanin 降低的结果。对每一实例的 PARAM 位另取实际实参 owner。外层强序要求每个真实任务都位于该前驱的传递闭包内。[verify.cpp](simpler/src/common/host_build_graph/host/prg/verify.cpp) 再逐一核查壳成员对 join 的可达性。五类无冲突漏序反例与无缺失阳性例见 [audit_omissions](tests/prg_contract_test.cpp)。两条检查仍共享原始录制和 ABI，无法发现越出声明的核行为。
* 新路径要求 [measured_partition](simpler/src/common/platform/include/host/scheduler_affinity.h) 通过。[宿主准入](simpler/src/a2a3/platform/onboard/host/device_runner.cpp) 只要缺少有效流核数或可用完整簇就拒绝优化启动。兼容分支沿用平台行为。[测试](raw/tests/g2unit2.log)含零值、缺簇、过多 owner、20/40 与 24/48，以及官方 Qwen 同启请求在两者下的不同结果。此项属于 CPU 合约测试，没有在硬件上人为破坏流资源。

### P2　证据与计时防护

[入口](tools/trial.py)显式检查 `__debug__` 和锁描述符。[计时进程](tools/arm.sh)拒绝预载、观察器或 Python 优化变量。[运行器](tools/run_study.py)冻结实际安装目录的运行产物、原版 Python 包、比较器与辅助代码。单独说明 Qwen 的 24 块同启限制、不发生的设备异步分支和[分配观测范围](audit/allocation-boundaries.md)。无后端动态拦截之处按静态可达性陈述。

### 返工后的独立重建

`626aff3` 包含上述运行时与门禁修复。另在 `8e5336a` 从无硬链接的私有克隆重新生成所有源码差异、构建六棵树和全部 callable。[运行时补丁](audit/runtime.patch)从原版 O 应用到单独的源码副本，整树对照一致，共 60 个源文件、261,208 字节。原始基座相对最终生产代码的统计为新增 3,763 行、删除 222 行。此次重建的补丁、来源摘要、官方文件清单、提取跨度、提交参数顺序、栈展开表和全部子 callable 清单与交付树逐字节相同。

* [独立构建与测试原文](raw/tests/clean-build.log)、[签名与载荷指纹](raw/tests/rebuilt-callables.csv)和[按程序比对](audit/rebuilt.csv)记录 13 份程序、1,338 项逐一相同。首次和复建的宿主动态库均保留各自的路径与调试信息，未作跨目录逐字节同一主张。
* 合约测试在优化和 ASan/UBSan 构建均通过，另有 50 项原始图测试、5 项图像测试和 6 项调度诊断及完成测试。交付目录内的[直接构建](raw/tests/g2build2.log)、[扩展负载](raw/tests/g2cases.log)、[最终合约测试](raw/tests/g2unit2.log)与[原生套件](raw/tests/g2native1.log)另附。
* [活动线程准入](audit/thread-limits.csv)从各原始版本的上限和真实入口 guard 生成。复审时发现原 652 份 Python 源码未覆盖 HBG 动态加载的 TMR 驱动。已将六套安装的 `examples/a2a3` 全部纳入，逐件比对 666 份项目 Python 源码，另冻结 6 个 editable 加载器与 12 个随包构建配置。解析实际 editable 目标，核对映射集合、扩展模块与搜索路径。六套解释器、激活入口、.pth、环境配置及全局激活脚本也纳入摘要。整个环境共 768 项安装记录，另列全局激活脚本。共享的第三方包未全部封存。另记录父进程单调时钟边界。该增补不修改 Worker.run、用例、同步位置、剂量、排程或估计量。

### 探针日志并发失败与数据取舍

复审前第六个驻留探针进程在 4T、O1 的 PA 下完成 24 次同步调用，解析器退出 1。原记录第 1,950 行的 HEAP 栈头和后台 `proof.stream_wait` 写入同一行，接着又插入了一次 `observe_return`。[原始 stderr](raw/engineering/interleaved-stack/stderr.log.gz)、[退出和解析栈](raw/engineering/interleaved-stack/collector.log)保留。这 24 个窗口整体排除，未拆接断行或补写计数。此前五个完整 6T 进程各自可通过独立的闭合检查。

[诊断器](tests/alloc_watch.cpp)在关闭窗口后把分配记录改写到独立的 `heap.log`。采样点、归属和业务计时代码不变。此后重新执行完整的 4T PA 和 4T 注意力栈探针。新旧格式按[回执的源目录](raw/verified/receipts.csv)分辨。[读取器](tools/qualification.py)强制每窗无丢样、总计等于聚合、序号与 Worker 调用一一对应。该次返工只改观察器与记录，未更换运行库。

### 最终资格矩阵

[完整 394 格](results/verified/gate-summary.csv)复核通过。保留五套历史臂的原始有效回执，72 次，不宣称重新执行。U 的 716 次及其强序见证、7 个分配探针进程均在修复后重新取得。93 个热窗中 HBG 系统堆、rtMalloc 和 rtFree 均未观测到调用。另有 [24 次相同设备输入复测](results/precision/summary.csv)。W1 和 W3 存在通过原容差但位模式不同的输出，兼容或 Flat 路径也有此现象。详见 [03 第 2 节](03_Official_Workloads_910B2_Evaluation.md)。正式进程另对实际生成的 W3、W4 张量与 Golden 逐项核验摘要，放在 `Worker.run` 窗口之外。

### 复审中的动态加载补漏

在 `89cf6ff` 的复核中，审计员另指出 HBG 的 [Qwen 入口](simpler/examples/a2a3/host_build_graph/qwen3_14b_decode/main.py) 动态加载 [TMR 驱动](simpler/examples/a2a3/tensormap_and_ringbuffer/qwen3_14b_decode/main.py)。原冻结范围没有包括后者。以下为复审中的即时意见原文。

> 89cf6ff 复查，首审 P0、两项 P1 的实际修正和 141+93 热窗已核实有效。计时冻结仍有一处可直接补齐，run_study.py:91 的 652 份 Python 文件漏了六树 examples/a2a3/tensormap_and_ringbuffer/qwen3_14b_decode/main.py。HBG main.py:19,25–35 明确动态载入该文件，真正 _compare_tensor、_build_config 与参数驱动都在这里。请将 6 个该文件加入 installed()，或整 examples/a2a3 加入，并同步 04 的计数，建议同时加各 .venv 的 _simpler_editable.py 与 .pth 和 activate 入口摘要。我将继续看实际安装映射和强序明细，可同轮复查增量。

`5358b95` 扩展了[安装检查](tools/run_study.py)和[原始来源对照](tools/collect.py)。对交付树与两份独立私有重建[分别复核](raw/tests/import-paths.csv)，三次均为 768 项安装记录、666 份项目 Python 源码。

另据复审时的时间边界核对，03 第 2.6 节已分清计算摘要和比对摘要的时机。以下是审计员第二条即时反馈。

> 5358b95 的安装项、历史原树、editable 字典、6 个 TMR 入口和 584 项计划均已独立重算通过。03:156 的末句建议更精确写成“正式试验在每个进程、每个配置计时前计算实际生成输入和 Golden 的摘要，进程结束后、回执接纳前逐项比对。摘要计算和比对均不进入计时。”实际代码 operators.py:43–47 生成，run_study.py:126–144、220–234 再比对。这是表述细节，不阻断准入。

### 复算及工作区记录

在独立克隆移开全部结果，按[复算入口](reproduce.sh)逐个调用资格分析脚本，34 份文件重新生成，递归比较一致。[复算日志](raw/tests/gate-regenerate.log)保留。第一次启动这个辅助检查时，子 shell 未继承工作区变量，导致 `/tmp/verified-reparse` 空目录误建。Git 因空的来源路径退出，未写入项目文件。确认实际绝对路径、非符号链接和创建时间后用 `rmdir` 移除该空目录，修复启动器并检查根目录。后一次的独立克隆、所有安装和测量都在 `/data/hbg/unified-v4` 下。

### Gate 2 复审结论

同一位源代码审计员受[复审委托](reviews/gate2/recheck.txt)检查实际增量，并复查中途补正的动态加载路径。[复审全文](reviews/gate2/A2.md)给出 **通过，可进入正式计时**。编译器与运行时保持 `626aff3` 的修复，冻结测量入口到 `5358b95`。所有计时只在收到该结论后启动。资格与正式证据分库保留。

## 两次单卡部署的分界

**正式实验前的中断。** 初次部署 A 在 Gate 2 复审通过后进行独立 HBM 采样。三个进程有完整成功标记。[第四个进程](raw/engineering/placement-a-small/exclusion.json)的 107 对调用与外层包络确实写出，原生工具也导出了表，随后会话中断。没有发现该进程的外层 `SUCCESS`、返回码和完整 `events.log`。保留原始标准输出、错误输出、卡状态、运行库摘要和带宽文件，整项排除。正式试验尚未启动，无正式样本需要接续。原因未知，不能由中断推断驱动或程序故障。

**原目标重连。** 容器暂时失联后只重连原目标 jin_ver。底层新分配的设备与主机标识均已变化。程序及数据目录保留。连接期间未转用其他服务器，也未修改云端实例设置。恢复时交付仓库 HEAD 为 `c081ca8`。生产源码、官方编排与定时驱动仍在原准入范围内，预登记顺序和剂量保持不变。两次部署各自只使用一张卡。

**主机复核。** 在部署 B 原样执行此前构建的优化、消毒器与原生 C++ 测试程序。两次合约套件和 50 项图测试、5 项图像测试、6 项调度与完成测试全部通过。[运行记录](raw/tests/placement-b/placement_cpu.log)与[程序摘要](raw/tests/placement-b/host-units.sha256)可核查。另从生产 ELF 核对发布与读取的源码位置，见 [02 第 8 节](02_HBG_Unified_Architecture.md)。本次静态检查没有更换上卡的任何程序。

**在 B 独立重建。** 从 `da443b1` 在独立目录重建全部基线、U 及官方用例。自 `626aff3` 起生产源码保持不变。优化和消毒器版合约、原始 50 + 5 + 6 项测试全部通过。独立生成的 27 份 W3/W4 输入和参考摘要，分别按 Graph 与 Flat 对照正式清单。13 份程序的 1,338 条核载荷、参数和签名记录逐项一致。对重新生成的 ELF 再提取 56 个同步相关指令位置、按方法统计和 11 对交接，与先前保存的三份表逐字节相同。该检查不要求不同工作目录的完整 ELF 相同。重建用于检验复现性。重新准入和正式计时使用已通过 Gate 2 的同一组安装。

[构建、测试和比较日志](raw/tests/placement-b/clean-build.log)及其[退出码](raw/tests/placement-b/clean-build.rc)、[新建核记录](raw/tests/placement-b/rebuilt-callables.csv)、[逐程序比较](raw/tests/placement-b/rebuilt.csv)与前次记录分别存放。在交付根目录运行 `python3 -B tools/rebuild_record.py --verify` 即可核对两份重建摘要、测试计数和对应源码版本，直接检查文件内容时无需保留两个私有构建目录。

**部署身份。** [A 的环境](audit/placement-a/platform.json)与[B 的环境](audit/platform.json)除采集时间和主机名摘要外，各记录项相同。[A 的空卡快照](audit/placement-a/topology.txt)为 NPU 3、PCI `0000:02:00.0`，[B 的复测](audit/topology.txt)为 NPU 2、PCI `0000:C2:00.0`。两次均为 65,536 MiB，ACL 流资源与设备属性为 24 AIC、48 AIV，AICPU 属性为 6。B 的 456 次 PRG 资格调用分两个预算各 228 次，实际三个 S 为 CPU 4、5、6，P 为 CPU 7，6T 另外有 CPU 2、3。首次矩阵的[启动总日志](raw/tests/placement-b/placement_b.log)和[返回码](raw/tests/placement-b/placement_b.rc)保留。

[迁移检查](tools/placements.py)在正式计时前重算 81 份输入的完整摘要，记录[迁移后指纹](audit/placement-b.json)。它含 768 项安装内容，其中 666 份是项目 Python 源码，另有激活脚本摘要与 48 项测量驱动、输入清单和构建清单的摘要。复核生产代码、用例边界与登记协议相对 `5358b95` 无变化。主机名摘要和现场证据足以在本项目内发现混用，不构成对外的机器身份证明。

**重新准入。** [部署 B 的 147 份记录](raw/placement_b/receipts.csv)覆盖 12 个完整矩阵进程和 7 个分配探针进程，均重新执行。所有历史臂也重新启动，不沿用 A 的数值检查。另行执行[主机传输](raw/transfers_b/receipts.csv)、[同输入复测](raw/precision_b/receipts.csv)和[四个独立剖析](raw/profile_b/receipts.csv)。[104 项最终清单引用](results/identity/admissions.csv)与准入指纹一致。[按来源划分的设备记录](results/identity/placements.csv)含工程异常和共享的历史资格回执，其行数不代表独立试验次数。覆盖范围、同输入差异和未覆盖的异步任务详见 [03 第 2.8 节](03_Official_Workloads_910B2_Evaluation.md)。

**带宽解析的两次非零退出。** [第一份总日志](raw/tests/placement-b/placement_sub.log)显示所有单卡进程正常完成，离线解析在最后一项 CSV 的 Average 读速率检查处退出。原解析器把各通道全部值直接平均，未复现厂商的中间舍入。按本机 CANN 的两层十进制舍入重建后，改为逐个核验导出小数精确相等。[第二次检查](raw/tests/placement-b/placement_decode.log)因旧结果的 gzip 容器时间不同而在 Git 比对处退出。复核确认只有四字节时间戳改变，解压后 954,118 B 完全相同。保留原 A 压缩文件，所有表按解压内容验收。[最终日志](raw/tests/placement-b/placement_decode2.log)对应[正常退出](raw/tests/placement-b/placement_decode2.rc)。未重跑、删减或手工拼接任何计数样本。

**迁移后的离线重算。** 从 `95ad75c` 独立克隆，移走先前生成的结果和五份可再生审计表。两个部署的全部资格数据、强序、结构、活动、内存、传输、同输入、带宽和机器身份恢复，计 83 份结果与 5 份审计记录均一致。保留[复算日志](raw/tests/placement-b/reparseb.log)和[返回码](raw/tests/placement-b/reparseb.rc)。

增加[按调用检查带宽采样选择偏差](results/profile_b/coverage-calls.csv)后，从 `dfd0487` 再做独立克隆。两组剖析各多一份逐调用表，全部 [85 份结果、5 份审计表](raw/tests/placement-b/reparsec.log)按内容复原，[返回码为零](raw/tests/placement-b/reparsec.rc)。

### Gate 2 在部署 B 的增量结论

同一审查员收到[迁移核验委托](reviews/gate2/placement.txt)，独立检查 `dfd0487` 的 25 个新进程和两次复算。[原始回复](reviews/gate2/A3.md)明确同意在 B 启动正式计时，未发现新增 P0 或 P1。审查员核对了 768 项安装路径，独立重算其中 762 份内容，未跟随六个指到系统解释器的软链接。主运行器按实际安装指纹对全部 768 项重算，并核对激活文件。此后单独开展正式试验，限定在当前主机和设备。

## 应急中止与重新登记

用户检查初期数据后明确撤销八块计划。核对 PID、完整命令行和工作目录后，仅向 `run_study.py study1 --blocks 8` 的控制进程发送 TERM。控制进程返回 143。第 34 个已取得卡锁的 worker 正常完成，未再启动下一个。没有删除锁文件、重置设备或中断运行中的硬件命令。[系统检查](raw/stopped/study1-stop-idle.txt)显示两把锁可以同时重新取得，NPU 2 健康空闲，检查结束后再验证释放。

[调度日志](raw/stopped/run1.log)对应 [33 个已签收进程](raw/study1)，172 组、18,404 次调用。第 [34 份启动和输出](raw/stopped/0034-1)虽有 worker 成功标记，但父进程已退出，没有回执，不并入任何数字。`prg-stopped` 标签将旧状态固定在 `dba4e79`。对旧初步记录的复核确认了新执行器的多个真实退化。审查合格只支持当时的代码与数值准入，不能替代性能验证。

[短试验登记](study/fast.md)及[判据](tools/fast_analyze.py)在首次快速计时前冻结。原版比较器、固定输入、Host 计时窗口与独占入口保留。快速批次以 Callable 重新注册代替为每一臂重启容器内的整个 Python Worker。首次时钟与进程首次在每格单列。独立记录每次查询的物理卡与包络。受限的 5 分钟目标与实际外层耗时分开。

### 重写版的 CPU 验收和第一轮门槛

真实编排的宿主回放先抓到一处错误。旧 `graph_commit_inner` 在没有录制线程时直接退出；新缓存全命中时仍有等待确定虚拟堆位置的壳。已在该分支恢复有序的延迟保留，并用真实编排覆盖首次、热复用、带独立闭包的重新链接和再复用。另修正测试本身对 PA 额外标量的输入计数方法，张量签名与随入口递交的标量单独核对。初版压缩链接把 O2 的 Qwen 跨壳引用扩到 66,351 条。改用逐壳对的位关系和闭包删边后，卸下冗余要求，保留 1,418 条，并重新验收全部真实冲突、强序与 join。这些检查发生在第一次设备性能准入前。

`2f23ecd` 完成首轮重写。[编译](raw/tests/fast/build_fast.log)、[核载荷核查](raw/tests/fast/versioncallables.log)、[优化和消毒器测试、67 项 C++ 测试](raw/tests/fast/new_units.log)通过。[设备正确性](results/fast/baseverify/decision.json)通过。首次[快速门槛](results/fast/basegate/decision.json)有 17 项条件不满足。计时中有 196 次 runner 与固件时长之差超过 1 ms，127 次超过 5 ms，全部保留。[窗口分解](results/fast/basegate/spans.csv)只给出共现线索，不能分离系统调度和驱动等各项贡献。

### 第 1 轮定向修正

在 `92e9fa2` 封存首版结果后，按三条线索修正。PA wide 的 O2-4T 固件中位数为 0.954 ms，兼容路径为 0.674 ms，旧前望按总节点密度把包含 64 个独立壳的图限制在 19 个可见壳。Qwen 同一预算下 O1 相对 O2 有约 0.41 ms 的设备差距，故将同一所有者的物理完成先在本核合并，发往同一通道的就绪批次合并发布。W2B native 失分时设备中位数基本不变，而提交与返回窗口较大，故改用运行图像携带不可变定义，移除每读者的重复启动载荷。诊断是选择修正方向的依据，不能把联合改动归因成单独机制的收益。

[第 1 轮安装](raw/tests/fast/r1build.log)与[单元测试](raw/tests/fast/r1units.log)通过。新增多生产者多批次的发布与顺序检查后，独立的 C++ 测试共 68 项，另有优化和消毒器两版合约测试。[第一批宿主回放](raw/tests/fast/r1links.log)曾与重新安装并发，测试依赖的构建缓存动态库在安装过程中被重新生成，后续进程加载失败。整批不用。测试改为等待安装完成并链接最终安装库。[第二批完整检查](raw/tests/fast/r1links2.log)重算 1,338 项载荷，执行 21 组真实编排链接，每次按图像偏移核对所有定义，拒绝截断帧。无额外 NPU 调用。

`ff74eb9` 的[64 项资格调用](results/fast/r1verify/decision.json)通过，48 个 PRG 调用中 36,084 条本地直通消息与 70,944 条跨线程消息全部闭合，后者通过 43,422 次批发布送达。这里计的是就绪字，不等于 ALU 指令或实际核心数。[11 组发布交接](results/fast-elf/r1verify/arm-handoffs.csv)和[13 对原子读改写位置](results/fast-elf/r1verify/arm-rmw.csv)来自实际 ELF。文中的静态统计不能证明每条指令的动态执行次数。

### 最后一轮的定向诊断

第二轮修正前，使用第 1 轮安装、同一 Qwen m 及原生芯片时间线。仅检查任务编排，不作为速度样本。一次诊断含四次调用，末次回读核对三个输出。没有在每个中间调用上宣称独立 Golden。

|证据|现象|处置|
|---|---|---|
|[默认采集](raw/diagnostic/legacy)|四次调用正常结束，只有一份完整核记录|保留并排除|
|[跨调用留存](raw/diagnostic/retained)|四份文件齐全，O0 有 19,208 条，O1–O3 文件为空|保留并排除。确认 PRG 调度分支缺少原采集器的启用与收尾刷新|
|[观测修复](raw/diagnostic/observer)|仅恢复诊断入口、核归属和刷新，主机库、模型核与现有调度策略未变。四次各 19,208 条，72 核均有记录|逐一核对元数据、队列丢失计数、调用代次、签收标志与任务多重度。采用此批进行定向分析|

`039f098` 是本轮的观测修复，只用于恢复任务诊断，没有开展额外的性能筛选。采集时的前两批失败指记录完整性失败，均有正常的进程返回。所有批次都计入[设备总时长](results/fast/ledger.csv)。[原始文件清单](raw/diagnostic/receipts.csv)也保留 CPU 侧从同一官方入口导出的发布表。采集器的 `dispatch.status` 为 `unidentified`，没有用外部派发身份作证明。进程、次序、构建、参数与输出摘要仅提供本机内部的可复核链条。

[回算](tools/fast_critical.py)用完整的任务令牌和调用代次切分记录。各占用区间按固件的 50 MHz 时标还原。AIC、AIV 与两类合计使用各自活动区间的并集。O0 仅借 O1 的同一官方任务集合做数量和身份核对，不反推 O0 依赖图。对三个 PRG 级别，从最后完成的节点逆向取实测结束最晚的前驱。控制点取前驱最大完成时刻，硬件点按最早核开始和最晚核结束计包络。间隔非负，沿链的间隔与包络可还原测得的首尾跨度。间隔期间可能有其他有效工作，不能把总和当作纯开销或可收回的时长。O1 有 10,083 个入度为一的组，O2 和 O3 各 2,205 个。这是逻辑入度，实际可免计数还需检查可见性令牌及其他实例的额外输入。[逐点重建](results/diagnostic/nodes.csv.gz)、[链](results/diagnostic/chain.csv)、[汇总](results/diagnostic/summary.csv)均不并入计时表。
