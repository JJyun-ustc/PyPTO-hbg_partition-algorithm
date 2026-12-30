# 01 初版缺陷诊断书与三维文献调研

> 这份报告记录 V2 原实验。官方原生版本的补充测量见[05 原生 4T 对照](05_native_4t.md)。标记为“公开记录”的链接指向去除机器信息后的摘录或对应统计表。

## 第一部分　初版缺陷诊断书

**结论。** 在 910C 上固定 40 层、B16、单步 Qwen3-14B Decode，五个调度者都已发射工作。6T 的计算资源与 4T 相同，额外的两个调度者既要填原有的 24 个 Cube 和 48 个 Vector，又要承担跨域通知、合流和同步。初版 C 已能把下一层的投影提到本层，但没有给出从“某个数据已经产生”到“某个物理核实际开始工作”的有界服务保证。这一缺口与实测的核间空闲、离散放置和壳切换一致。现有数据还不足以把它们单独归因于 AI CPU、内存或某个原子操作。

本文把参数化弹性编译器 **C 定义为 V1**。V 是允许 6T 的原生扩容版，F 是需战胜的强基线。4T 由一个 P 和三个 S 组成，6T 由一个 P 和五个 S 组成。P 处理组织和延迟完成，S 处理核发射和回收。6T 的[域编号](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/a2a3/runtime/host_build_graph/runtime/scheduler/scheduler_context.h#L176)把 S0、S1 和另外三个 S 分开，[开启条件](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/a2a3/runtime/host_build_graph/runtime/scheduler/scheduler_cold_path.cpp#L1335)是线程数至少六。按各自持有的核，两个域的 Cube 容量是 10 和 14，每个 Cube 对应两个 Vector。这里的域按调度源码定义，未用独立硬件测量证明缓存链路延迟。此前三线对比中同名的 C、D、X 是另一组实验，本文不混用。下文分开报告原始观测、模型内结论与有待检验的解释。

### 1　基线和干预对照

以下时间均为设备阶段 ms。标签代表一次同卡分配，标签内进程串行。每进程丢弃 5 轮，先取进程中位数，再取进程间中位数。同标签先算 100 × (1 − 候选 / 基线) 再跨标签取中位数，负数表示增加耗时。不能把同一进程内的 100 轮视为 100 次独立部署。[逐调用](evidence/v1/invocations.csv) · [逐进程](evidence/v1/trials.csv) · [配对](evidence/v1/paired_raw.csv) · [复核代码](scripts/diagnose_v1.py)。运行 `python -B scripts/diagnose_v1.py` 复核了 15,200 次计时、160 个进程、90 行配对汇总。第二个脚本 [audit_v1.py](scripts/audit_v1.py) 逐进程复核首轮与热态的 bind、run 和设备时间，再从物理块独立重算各周期和 390 个按列间隔，见[复核记录 · 公开记录](evidence/v1/summary.csv)。原始版本见 [归档提交](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/commit/a891b65560f38308058b99df429e5bba4e441374)。

| 同一组内对照 | 基线 4T / 6T | C4 / C6 | C 相对基线 4T / 6T | C6 对 C4 |
|---|---:|---:|---:|---:|
| final，V，3500，4 次分配 | 36.672 / 37.207 | 35.204 / 35.813 | +3.988% / +3.833% | −1.789% |
| strict，F，3500，4 次分配 | 34.958 / 35.567 | 35.290 / 35.789 | −1.131% / −0.751% | −1.400% |
| short，V，2049，反向两序 | 33.050 / 33.416 | 31.409 / 32.135 | +4.962% / +3.832% | −2.310% |
| distinct，V，2113，逐层异权两序 | 33.078 / 33.583 | 31.535 / 32.106 | +4.666% / +4.400% | −1.812% |

四组的 12 个同卡 C6/C4 配对全部是 C6 慢。strict 中 C6 相对 F4 配对 −2.546%，不能用跨组的 C 和 F 数值代替。主机端也要区别冷、热。[汇总](evidence/v1/summary.csv) 中 final 的 C6 首次 bind 为 5.028 ms，热态 0.312 ms，V6 为 2.844 / 0.263 ms。strict 的 C6 首次 bind 为 7.726 ms，热态 0.311 ms。首轮绑定包括录制、查找、编译等操作，不能等同于编译函数时间。strict 中 C6 对 F6 的 chip.run 配对节省仅 +0.072%，四次两胜。只报告单一设备中位数会漏掉这些差异。

#### 在 C 的同一运行库里换编排和执行路径

| 组合 | 编排 / 入口 | 4T | 6T |
|---|---|---:|---:|
| DN | F 图 / Native | 35.052 | 35.509 |
| DC | F 图 / Once | 37.772 | 38.361 |
| TN | 提前投影的图 / Native，关闭归档 | 35.110 | 35.701 |
| C | 提前投影的图 / 独立镜像与局部程序 | 35.281 | 35.857 |

factor4 和 factor6 分别四序，每进程 65 轮。对 6T，DC 对 DN 慢 8.033%，C 对 TN 慢 0.407%，TN 对 DN 慢 0.653%，C 对 DN 慢 1.026%。逐序计算 (C−TN)−(DC−DN)，中位数在 4T 为 −2.577 ms，在 6T 为 −2.743 ms。旧图切换到通用 Once 后，设备执行耗时显著增加。特化图与独立镜像同时启用时，设备代价缩小。这个比较不包含主机编译耗时。DN6、DC6 的热 bind 分别为 0.305、0.547 ms，仍混有准备和发布。DC 的 Once 和 C 的独立镜像包含不同的归档、控制与局部路径，故这个差中之差只描述**整套替换的交互**，没有识别出单一 Pass 的因果效应。两列由不同批次测得，禁止跨列直接作配对检验。

### 2　按物理事件算清时间

原始 [C4 · 公开记录](evidence/v1/period.csv) 和 [C6 · 公开记录](evidence/v1/period.csv) 各一份，均为开泳道的诊断调用，和上表的计时独立。每份 19,208 条记录，50 MHz。相邻 MIX 的第一个物理块起点定义 39 个周期，序言和尾声不在分母。一个 MIX 内有 72 个物理完成。各核计算跨度按同核起止差求和，首末空闲相对于第一个和最后一个非 MIX Cube 的共同窗口。以下为 39 个周期的算术均值，单位 µs。[逐层数据](evidence/v1/period.csv)

| 周期分项 | C4 | C6 | 6T − 4T |
|---|---:|---:|---:|
| MIX 跨度 | 295.119 | 296.126 | +1.007 |
| MIX 结束到首个 Cube | 5.865 | 5.234 | −0.631 |
| 每核块内跨度之和 | 530.901 | 527.612 | −3.289 |
| 首块前空闲 | 0.793 | 3.708 | +2.916 |
| 同核块间空闲 | 18.429 | 27.750 | +9.320 |
| 末块后空闲 | 12.589 | 15.671 | +3.082 |
| 末个 Cube 至图壳结束 | 0 | 0 | 0 |
| 图壳完成到下一 MIX | 9.148 | 12.713 | +3.566 |
| **完整周期** | **872.843** | **888.814** | **+15.971** |

首末非 MIX Cube 窗口中，空闲由 31.811 增至 47.129 µs，工作占比从 94.36% 降至 91.81%。这里的工作是核内时长，内部仍可能等存储或指令，不等同于浮点单元忙率。39 个周期里有 36 个是 C6 更长；这些层共享一次运行，不能作为 39 个独立实验。

#### 新复算一　空闲在哪个时段出现

对每个稳态壳，以最后一个 MIX 完成、首次 Gate 或 Up、首次 Down、首次下一层 Q/K/V、最后一个 Cube 完成分为四个**不重叠**时段，各段允许其它任务同时执行，段长不代表同名算子的工期。对照 [479 条边](evidence/v1/steady_edges.csv)，以显式直接前驱最后的物理完成为数据就绪时刻。令 H(t) 为空闲 Cube 数，R(t,d) 为数据就绪已至少 d 微秒但还没开始的 Cube 块数。积分 E(d) = ∫min(H(t), R(t,d))dt / 24。它允许任意核匹配，并包含在 pending 中的块，因此只能描述重叠机会，既不等于可回收时延，也不测量 CPU 占用。

| 分段 | C4 空闲 | C6 空闲 | 差额 | C6 的 E(0) | C6 的 E(8) |
|---|---:|---:|---:|---:|---:|
| MIX 后 → 首个 Gate/Up | 8.495 | 12.699 | +4.204 | 12.271 | 4.318 |
| → 首个 Down | 5.092 | 6.268 | +1.176 | 6.268 | 5.434 |
| → 首个 QKV | 8.131 | 11.033 | +2.902 | 6.439 | 4.095 |
| → 末个 Cube 完成 | 15.957 | 22.362 | +6.405 | 7.693 | 5.627 |
| 合计 | 37.676 | 52.362 | +14.687 | 32.671 | 19.474 |

这里包含等首个 Cube，因此和上节空闲差额相差 −0.631 µs。重算检查了全部 78 个周期的 312 个区间、任务块数与显式前驱，E(0) 和 E(8) 与既有统计一致。[逐段](evidence/v1/stage_layers.csv) · [汇总](evidence/v1/stage_summary.csv) · [阈值敏感性](evidence/v1/age_summary.csv)。C6 尾段平均历时 89.868 µs。H 和 R 都大于零的**墙钟时长**为 56.325 µs。对每个时刻的空闲核数积分后除以 24，得到**每核空闲** 22.362 µs，其中在完全无就绪块时占 13.285 µs，有就绪块时占 9.077 µs。后一部分再拆成宽松条件下可匹配的 7.693 µs 和块数仍不足的 1.384 µs。这里的 E(0) 仅对已记录轨迹作同时刻匹配。提前发射也会改变后续就绪时刻，不能据此限制另一种调度的收益。首段的同口径 E(0) 为 12.271 / 12.699 µs，值得查 MIX 回收、票发布和首批发射。

![V1 周期与就绪空闲分解](figures/v1-period.png)

[绘图脚本](scripts/plot_v1.py) 先匹配已等待至少 8 µs 的块，再用剩余空闲匹配更年轻的块。灰色部分为连这样宽松匹配也填不上的空闲。每一段只统计 Cube。

#### 新复算二　平均工期校准不能代替完成机制

[按角色的服务分布](evidence/v1/role_service.csv) 显示 C6 的 Gate、Up、Down、QKV 块内时长 P50 为 40.10、40.54、38.56、21.34 µs，P95 为 44.20、44.42、45.16、23.56 µs。前端提示值分别是 40、40、37、21，能近似主体，未表达尾部。各 SiLU 的首块从依赖完成到启动的中位数为 4.44 → 6.44 µs，DCR 为 3.64 → 5.46 µs，Down 反而从 104.70 降到 75.24 µs。不同核类型的等待不能合并成固定跨域惩罚。再向后看一跳，按列从 DCR 完成到该列**任一种** Q/K/V 首块启动，中位数为 5.20 → 7.08 µs。[按列时间](evidence/v1/bands.csv)

再取每层五列的极值，然后跨 39 层求均值。相对 MIX 最后完成，第一个 Down 列完成为 469.322 → 476.673 µs，最后列为 504.835 → 514.282 µs。Down 结束等 DCR 的列内最长延迟为 5.653 → 10.270 µs，DCR 结束等 Q/K/V 的最长延迟却从 15.884 **降至** 12.360 µs。最长等待可能属于不同列，不能把这些极值相加当成关键路径。它也提示只凭中位数增大断言所有列都变慢会误判。

两版均有 39/39 的跨层重叠，只算 Down 为 37/39 与 39/39，区间并集求交的总长度却是 1,161.40 与 1,146.48 µs。[切口对照](evidence/v1/cuts.csv) 中，前移投影才产生这类重叠。出现次数、重叠长度、总用时是三个不同指标。

### 3　七项机制的接口审计

| 能力 | 已执行且可核实的事实 | 实际没有提供的能力或接口错位 |
|---|---|---|
| 参数化任务图 | [族提取](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/common/host_build_graph/host/elastic_ir_builder.h#L124) 与[模板实例](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/common/host_build_graph/elastic_templates.h)。每稳态 199 点压为 44 族，643 个张量位置用 159 个模板，独立镜像无原始 CSR | 先枚举录制有限图，再拟合公式并展开验证。没有从任意参数域按需生成无限任务流，也没有消掉每点可写状态。专用前端依赖可信角色和别名契约 |
| 局部执行 | [生成](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/common/host_build_graph/host/elastic_schedule.h#L26) 与[发射](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/a2a3/runtime/host_build_graph/runtime/scheduler/elastic_dispatch.h#L18)。4T/6T 每壳 221/240 条 PC，均覆盖 408 个块 | 编译器分给一个 S 的多块可被邻居改派。PC 入口是就绪位，非必须依时发射的指令流。C6 有 9,789 / 16,270 块改用其它位置，不能据此推算违约时间 |
| 符号依赖 | [双向关系](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/common/host_build_graph/elastic_ir.h#L200)、[贡献和多播](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/a2a3/runtime/host_build_graph/runtime/scheduler/scheduler.h#L751)。479 条边由 111 个关系表达，全程 19,116 条逻辑信号用 14,404 次到达更新 | 关系压缩不会免掉后继遍历、缓存行写入或参量会合。两次 A→Z 逆序对照中，6T 设备耗时增加 0.350%，没有证据支持以最少原子次数代替最低延迟 |
| 静动态混合 | [partition](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/common/host_build_graph/host/elastic_ir_builder.h#L46) 遇到 MIX、谓词、形状不定等条件转动态，按指定汇合点恢复，分析阶段和路径决定区域 | 有路径判定，但未用真实变延迟分布、切口通信或关键尾部代价优化区域。C 全程 7,907 局部点、41 动态点、0 控制点，主用例不能验证通用控制路径收益 |
| 弹性接口 | [邮箱](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/common/host_build_graph/elastic_state.h#L25)、[FIN 归还](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/a2a3/runtime/host_build_graph/runtime/scheduler/scheduler_completion.cpp#L155)。游标、有效位、按实际发射者归还，均 16,270 发出且归还，退出排空 | [额度](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/common/host_build_graph/host/elastic_schedule.h#L113) 为预约峰值的两倍，限制发射者在途数，并非依赖通道容量证明或全网死锁证明。6T 的 3 仅计入候选扫描遇到非零上限、还有剩余块且发射者额度已满的次数。零上限和同一批内刚好耗尽可用额度都可能无记录，未采全部尝试数，不能求阻塞概率或总等待时间 |
| 循环吞吐 | [递推环证书](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/common/host_build_graph/host/elastic_schedule_graph.h#L284)、[窗口界](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/common/host_build_graph/host/elastic_schedule_graph.h#L344)。单位率，壳内 DAG，EXIT → ENTRY 一令牌。最长路加门给下界，逐边势函数给相等上界 | 同一串行壳门让最大环比可解，也封闭了跨壳同时推进的自由。拿掉门就要重做存储复用、相位与可达性证明。没有一般 BDF 的判定器 |
| 跨迭代流水 | [前端摘要](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/examples/a2a3/host_build_graph/qwen3_14b_decode/kernels/orchestration/decode_fwd_layers.cpp#L59)、[重定时](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/common/host_build_graph/host/elastic_pipeline.h#L71) 允许 4 种切口。序言、39 稳态、尾声中确有下一层工作提前 | 前移一次且发生在同一图壳内。[激活](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/a2a3/runtime/host_build_graph/runtime/scheduler/scheduler.h#L697) 只给一个图局部程序槽。多图可动态回退，尚不能同时驻留多份独立局部程序。同步 MIX 不能随意穿越 |

### 4　瓶颈排序与可证伪假说

**D1　释放粒度与尾部。** 以单一任务的最后物理完成计数触发消费。门控和上投影按 3、3、3、3、3、2 分组，最后 85 个 Down 按五列分别汇合。列间可以早放行，列内的 17 项真实归约仍要等齐。尾段 E(0) 远小于空闲，可能是未齐的数据链、波次碎片或最后一核拖尾。应分离“改变工作释放顺序”和“只改变启动选择”的作用，同时核查跨层 QKV 最迟完成及 MIX 到 MIX 周期。

**D2　编译目标与物理拓扑。** [资源模型](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/common/host_build_graph/host/elastic_schedule_graph.h#L35) 按 8/8/8 与 5/5/5/5/4 约束容量，[等价预约交换](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/common/host_build_graph/host/elastic_placement.h#L105) 在等长、同后继集合内减少 PC，只有同分偏好最后生产者。没有显式的域间通信矩阵、FIN 服务尾部和缓存行代价。[周期搜索](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/common/host_build_graph/host/elastic_schedule_calendar.h#L291) 用启发式列表与区间收缩，单次失败不能证明不可行。可重放 II 为 855 / 860，分别比三界最大值 820 / 817 高 35 / 43 个模型刻度。RecMII 439 / 434，ResMII 819 / 816。窗口界占主导，两个额外 S 在此模型只降低 3 个刻度的最强下界。**模型刻度是提示，实测微秒是设备时钟。** 不能直接相减并宣称得到了真实的可优化空间。

**D3　就绪与启动之间的缺口。** [本地及邻居选择](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/a2a3/runtime/host_build_graph/runtime/scheduler/elastic_dispatch.h#L79) 首看本地、限定候选、空闲时可跨域协助，GPU 式“就绪即开始”不成立。5 个 S 发出 3,257、3,400、3,357、3,390、2,866 个块。协助从 622 增至 1,297，其中 792 跨域；全局依赖数不变。这里的跨域是助手和计划所有者所在域不同，并非所有实际通信。核内结束、S 观察到 FIN、票会合、领用和物理开始并非同一时刻。尤其 [pending FIN 判定](https://github.com/JJyun-ustc/PyPTO-hbg_partition-algorithm/blob/a891b65560f38308058b99df429e5bba4e441374/versions/C/src/a2a3/runtime/host_build_graph/runtime/scheduler/scheduler_completion.cpp#L44) 允许从后续状态间接判断完成。若无跨时钟校准和一一匹配，不得把相邻时间直接命名为同步开销。需要独立的无探针计时、控制路径微基准和有探针的因果链抽样。

**D4　壳切换与全核同步。** 一次壳切换差额 +3.566 µs，39/39 同向。但保留门时其规模不足以单独解释整个差额。原子出口汇聚 B→C 的 6T 两次对照方向不同。应先核实从最后一核结束到 MIX 首块启动的完整路径，再判断是否值得承担去门的证明义务。切勿直接删除同步。

**D5　编译、绑定和版本成本。** 旧图在 6T 走通用路径增加约 8% 的设备执行时间，镜像复用也不保证免除重定位、计划切换或首次构建。需要分开测量 Host 首次编译函数、冷绑定、稳态设备、完整调用，保留合法的低成本回退。构建工具时间不能充当在线编译延迟。

原始图像和计数可核对 [C4 设备输出 · 公开记录](evidence/v1/owner_counts.csv)、[C6 设备输出 · 公开记录](evidence/v1/owner_counts.csv)、[各调度者](evidence/v1/owner_counts.csv)、[全部配对汇总](evidence/v1/paired.csv)。上述诊断基于已有的成功实验及负结果。初版历史中还出现过构建、链接、规则过严等开发期失败，不属于计时样本。对 V2 应在首次计时前锁定尝试目录、命令和判定界限，失败亦保留。


## 第二部分　三维调研与可验证的共同表示

**阅读索引。** 先读 §5–8 的推导和取舍。§9 按 T（数学）、A（算法）、E（工程）给出每篇论文的原文、版本、正文定位、机制及迁移边界。编号在全文内固定。[机器可读目录](literature/sources.json) 附所读 PDF 的页数和内容散列。PDF 页码从文件第一页数起，标有“原刊”的按页眉。近三年按 2024–2026 日历年计。相同研究路线的长文与前作分别标识，不将两者当成两次独立效果验证。对首页含 DOI 或已另核对 DOI 的 30 篇另存 [Crossref 出版元数据](literature/crossref.json)，E06 的索引只收主标题，保留 PDF 副标题。其余用所列原刊、作者稿或会议页面。运行 [check_literature.py](scripts/check_literature.py) 可检查条目和编号，原文另备时用 --pdf-dir 验证所读版本。厂商与项目文档另列，未计入论文数。下列示例是检验建模是否自洽的数学反例，不充当芯片测量。

### 5　参数依赖如何成为弹性吞吐问题

#### 5.1　先给事件配上身份和出现次数

DAGuE 和符号分区给出“谁依赖谁”的双向函数，Event Tensor 允许多个 tile 共同实现一个事件。T13、A09、E01、E03 的共同出发点可以写成有限实例域 $D_f(p)\subseteq\mathbb Z^{d_f}$ 和两个带重数的关系：

$$
P\subseteq\{(u,i,e,h)\},\qquad C\subseteq\{(e,h,v,j)\}.
$$

其中 $i,j$ 为源宿坐标，$e$ 为事件族，$h$ 含代、分段、目的范围，$p$ 为本次已绑定的有界参数。贡献带有原始实例和输出端口身份。接收端对完整需求集合做 AND。可选入口还需互斥选择和关闭事件，缺席分支不能靠超时猜测。动态产生者需提供计数或结束标记（E15、E19）。多重集的关系复合要恢复**每一条原图需要的贡献**，包括别名导致的反依赖，不能只比较拓扑可达。坐标仿射时可用整数关系消元。有限实例直接展开核对也是判定方法，代价与实例数和实际关系基数有关。

以 DCR 为例，固定层 k、列 b，需要 $(k,t,b),0\le t<17$ 的 17 项 Down 完成。若存储和数值契约要求这些原子更新全部可见，17 份贡献合为一个带计数的事件，再广播给该列的读取者。把五列合成 85 项会增加不必要的等待。把 17 项误缩成一次通知会过早启动。反例是两个完成者，各自供同一消费者，后者写最后一段。即使两个完成者的后继集合完全相同，第一份通知也不蕴涵第二段可读。MPK 的融合可以减少通知位置，仍需维持正确的开启条件（E04）。如果一个生产者有多个块，先要证明各块输出与读区的交，再决定“某块已完成”能否代替“整个任务已完成”。

#### 5.2　从速率到时差

| 子类 | 编译期能知道什么 | 判定办法和失效点 |
|---|---|---|
| SDF | 每次固定整数生产率、消费率，初始标记明确 | T01 的正整数重复向量 $q$ 满足 $\Gamma q=0$。还要从真实初态找到合法触发轮并检查容量。无初始令牌的两点互等有 $q=(1,1)$，却不能启动 |
| CSDF | 每个 actor 有确定循环相位 | 按 T02 定义 4、6、7 求平衡并记录每次启动所属相位。按 T18 取各端口相位周期的最小公倍数，合计每周期产消求重复次数，再展开各相位，保留最后残片。3、3、3、3、3、2 的单层分段只在每层重置且语义重复时可视为周期。序言尾声单验，整轮一起开火可能引入死锁（T18 图 6） |
| BDF | 令牌数可由运行时布尔值决定 | T03、T04 中相同比例的真、假可以有任意长的真前缀，缓冲峰值不同。一般完整周期存在性和有界内存可调度性不可判定。给出有限状态上界、有限值域及有界队列后，可枚举可达状态，公平性还需检查循环 |
| 有限场景 SADF | 每个模式有局部已闭合的速率和边界令牌，合法切换受 FSM 限制 | T08、T09 的兼容边界可做矩阵与自动机的积，只走可达模式。任意流式谓词、未知跨模式在途状态不能直接套此法。固定容量和固定形状也不自动限制任意整数控制状态 |

**先决条件是令牌身份可恢复。** T02 定义 6、7 允许一个 actor 的多次触发重叠。状态中的在途项是（剩余时间，启动相位）对。一个反例取生产率 2、1，时长 10、1，两相位于时刻 0、1 启动，第二相位到时刻 2 已完成，第一相位到 10 才完成。按可用数量记账的 CSDF 这时已有一个值，不能据此说第一相位的第一个具名值已就绪。

一种可行约束是每个 actor 加单令牌自环，禁止自身重叠。另一种是给每次触发编号，保留独立结果槽，按序提交 $L_i=\max(F_i,L_{i-1})$，其中 F 为实际完成。若提交本身串行耗时则继续加相应的服务边。单次最多 h 个**已预留且尚未按序提交**的触发，每触发最多 w 个值并保留队首的空间，至多需要为这部分预留 hw 个值的位置。已提交但未归还的值还需另计或继续占原槽。仅限制核上在跑的个数无法保证这个界。具名 HBG 还可直接按真实源坐标等待，无需强制整个族按序提交，此时禁止用 FIFO 计数替代坐标。

下面的前缀配对仅对由契约保证按序生产及按序消费、每个周期都回到相同相位、产消平衡且总量为正的 FIFO 通道成立。一次轨迹恰好按序不构成证明。T02 定义 4 以周期数 r 计平衡，触发次数 q 还应乘每轮相位数。设通道初始有 $a$ 个值，消费者 j 取第 $c_{j-1}+1$ 至 $c_j$ 个值。第 r 个需求若 $r\le a$ 则由初值或前代供给，否则用最小 i 使累计生产 $p_i\ge r-a$。设每超周期总产量为 Q。对从第 1 项起算的 r，写 $r-a-1=mQ+j$，$0\le j<Q$，在源周期 m 内找首个累计生产至少 $j+1$ 的相位，结合宿周期得代差。常率时退化为 T14 式 2 的 $\lceil(r-a)/m_{ab}\rceil$，其中 $m_{ab}$ 为每次产量。这里的变率推广是对受限子类的推导。举例，生产率交替 2、1，消费率恒 1。一次相位轮两次生产供三次消费。前两个消费者均可依赖第一相位，第三个必须等第二相位，平均率 1.5 不能推出第三个读者的许可。若这是物理槽的多读广播，还需等该槽**全部实际读者**完成才能归还一次空位。FIFO 消费时刻和异步设备的最后使用可以相距很远。

#### 5.3　把数据、存储和服务放回同一张图

先将一次操作拆成占位、发射、物理完成、可见发布和最后使用。正向边传值，反向边传可用空槽。T05、T07、T11、T12 的共同含义是，每个通道在没有丢失和重复时满足“空闲 + 已预留 + 可读且未归还 = 容量”。读者扇出需要汇合，不能让多个读者各归还整个槽。双缓冲示例中，编号 0、1 各一次写，下一次写 0 必须等第一个 0 的最后读者。若只等发射就重新写 0，旧读者会观察到下一代。若先占完所有输出槽再排队等还没开始的输入生产者，也可能产生新的无令牌环（A11、A14、E14）。

固定每个资源的服务次序、分支、缓冲对应和所有者后，一入一出的单位率库所连接事件，得到带初始令牌的定时标记图。全核同步用与所有所需空位相连的一次原子准入建模。S 择一争领是冲突，须先确定次序，或保留为有仲裁的状态机。**不能把抢占选择写成所有助手完成的 AND。** 对初始标记合法、无冲突、工时有界、运行公平的闭合标记图，任一环的令牌数不变。无令牌环永久相等等待。若每环有令牌，假设存在永久阻塞链，沿永远缺失的输入追溯，有限图中会得到一个不再被服务且无令牌的环，矛盾。此论证还要求外部输入按契约到达、已发射任务最终完成、没有隐藏的资源等待。零延时同代环即使代数上允许同时成立，也应按触发语义拒绝或证明可收缩。

设边 $u\to v$ 带非负代差 $d_e$，从对应前驱事件到允许后继的非负时差 $\ell_e$。同代子图为 DAG。固定服务次序下的最早时间满足

$$
T_v(k)=\max_{e=(u,v)}\{T_u(k-d_e)+\ell_e\}.
$$

初始标记或外部输入给边界条件。有主动等待时等号改为下界不等式。讨论单位时间吞吐和需要相除的所有公式均限定 $I>0$，每个可无限重复的有向环要求总时差为正，时钟在无限执行中持续推进。零时差单令牌自环逻辑上可发，却允许零时间内无限触发，需排除或先证明收缩合法。假定严格周期 $T_v(k)=kI+\phi_v$，得到 $\phi_v-\phi_u\ge\ell_e-d_e I$。对环求和得 $I\ge \max_C\sum_C\ell_e/\sum_C d_e$。反向，在所有环都没有正的调整后权重时，加超级源取最长路势即可满足全部差分约束。给一条紧环和一组势可分别证下界、可行性。在活的强连通自定时图和确定服务下相应渐近周期可达，多个分量要限于能从输入到达且影响目标的路径，取各自速率单位一致后的最大值。离散固定间隔另取上整，允许多相平均时可有分数。未锁定的资源冲突、未建模的抢占或在线慢服务不受该充分性覆盖。T16 在其 HSDF 时间约束语义下先由命题 6.7 检查无令牌环不含正权，再在存在合法计划时用定理 7.1、7.2 分别得到有效性和最早性。它的负延迟是差分约束中的时间上界技巧，不能代入物理计算工作量。

$$
I_{\rm work}\ \ge\ \max_r \frac{\sum_i n_{ir} b_{ir}}{m_r},
\qquad
B_{\rm trace}\ \ge\ \sup_t\{N_{\rm reserve}(\le t)-N_{\rm return}(\le t)+B_0\}.
$$

左式 $n_{ir}$ 是一轮占用 r 的次数，$b_{ir}$ 是不可重叠服务时长，$m_r$ 为容量。服务可流水时区分阻塞间隔与完成延迟，MIX 的共占区间不能重复加到串行路径。右式给指定轨迹重放的槽数要求，$B_0$ 为初占用，同刻归还可先于同刻预留时用半开区间，否则按实际的原子次序取峰值。它不是对一切执行都充分的配置。周期中若每次保留一个独占槽至少 L、每 I 启动一次，则 $B\ge\lceil L/I\rceil$，多读者令 L 延伸至最后完成。若源宿绑定还未确定，这三类界分别是必要条件，不能相加算收益。

#### 5.4　变化的处理时间和有限窗口

T10、T15 可以先在区域内部按拓扑次序消元，用边界向量表示 $x'=G_s\otimes x$，其中加法为 max、乘法为实数加、缺边为负无穷。若各个场景都保持相同的边界令牌身份且各前进一层，把 FSM 的每条合法切换 $q\xrightarrow{s}q'$ 和每个有限矩阵项 $G_s[i,j]$ 组合成 $(q,j)\to(q',i)$。在可达环上求最大均值，得到该**场景集和边界模型**的最坏渐近周期。前进层数不等时以总层数作分母。例子是耗时 4 与 10 的两种标量模式，强制交替的长期均值为 7，允许一直走慢模式才得到 10。有限 39 步须从实际初态做 39 次递推并计尾声。只看长程环会丢失启停和暂态拥塞。

若抖动只有样本，采用 T17 的显式预算集 $\ell_e=\bar\ell_e+\delta_e z_e,\ 0\le z_e\le1,\ \sum z_e\le\Gamma$。固定路径的最坏增量由最大的若干偏差和下一项的分数部分给出，可由把预算从小偏差交换到大偏差证明。全路径或全环仍需取最大。每一行单独加保护可能比同一次共享预算更保守。经验 P95 仅可校准候选，不能承诺硬时限。运行时另需实际完成后再释放、有限容量、无等待环与公平重试。最优性应逐层限域到给定的参数、资源和策略集合，单独报告可行上界、必要下界和实测。

### 6　变延迟下的算法选择

#### 6.1　模调度的承诺究竟有多强

1. **IMS 与 SMS（A01–02）。** 依赖差为 $\ell-dI$。IMS 从下界试 II，失败可以驱逐已有预约再重排。SMS 从双向已经固定的邻居收紧窗口，让接近生产端的操作靠前，靠消费端的靠后，兼顾活跃值。固定 II 下资源 r 的第 a 个余数槽，要对每段实际占用的每一个整数刻度按模 I 叠加，不能只记开始槽。若操作占 3 拍、I=4、两次同资源起点为 0 和 2，启动槽不同仍在第 2 拍相撞。对本机还要检查全核任务与在途槽。
2. **SDC、ILP、SAT（A03–04、A16）。** 固定资源先后后，依赖和窗口可用差分边，$O(VE)$ 的 Bellman–Ford 可以以负环证伪。先后本身是析取，可引入顺序变量，或枚举有限时间、分配和阶段偏移，作精确的小图对照。返还一条经重放的解只证该上界可行。求最小整数 II 可按升序，并逐一证明更小者不可行，求解超时和启发式失败都要保留“未知”。当存在同余或离散约束时，可行性不必随 II 单调。例子是强制两个操作固定间隔 4 且共享单槽，I=3 可行、I=4 相撞。
3. **不同的动态机制（A05–06、A22–24）。** 动态模流水至少有三种可实现含义。Liu 等在入口判定参数并切分冲突区。Dai 等允许停顿后排空，或重对齐到原来的模槽，或在冲突时让旧轮优先。Szafarczyk 等把局部不规则 SCC 中的强制保守 II 改成有阻塞通道的多个局部流水。第一类对静态参数有用，第二类对偶发迟到有用，第三类依赖各区有持续进度能力。这三类都不能把单次预测的发射时间当成执行许可。HBG 上若让某个 S 持有未满足条件的任务并阻塞，可能无人替它回收 FIN。
4. **混合分区与压缩（A09–15、A19–20、A23、E03–04）。** 先从未知写集、动态计数或同步组标出可能无法计划的切口。若一个汇合点不能封住在途存储和跨区数据，它在控制图上支配出口也不足以截断抖动。评估候选需同时计入多播接收者数、每一处 AND 的最后到达、队列峰值和目标核负载。共享前驱可以共享“就绪”判定，共享后继可以共享“贡献”累积。两者都要求相同实例域、代、谓词、重数和可见性。只删除一条传递边还要证明存在一条同等强度的内存序和终止路径。
5. **放置与运行时（A07–08、A17–18、A21、E10、E13、E17）。** 先以残量做容量约束，再考虑关键列完工与跨域写。纯粹绑定到最近接收者会过载小域，纯粹均分项数会把多个最后贡献者留到同一波。可以对小规模有界选择求精确解，大规模保留启发式和可重放证书。编译只规定允许的次序和偏好，运行时以真实容量和事件决定推进。把“等下一波”的代价与远端援助的代价分开测。A07 的软件同步负结果说明，即便调度层并行性提升，吞吐也可能倒退。

#### 6.2　比较策略要同时看平均和最迟

设一列由若干生产者完成，消费者实际可用时间至少为各贡献提交时刻的最大值。减少一个不在这个最大值上的到达，未必提前消费者。减少事件存储量还可能让同一条缓存行由更多 S 写。对每种候选应计算最迟列、已发布未发射工作、空闲核与就绪重叠、控制路径自身占用、窗口下界和可行 II。对用户最终关心的 40 层时间，以无探针、相同工作量的配对结果裁决。模型期望、候选上界和一次实测应单独成列。只有计时器和事件覆盖足以闭合的控制时段才能给出占比，其余报告不可辨识项。

### 7　工程语义沿哪条路径保存

| 层 | 输入到输出的责任 | 独立检查 | 参考 |
|---|---|---|---|
| 原图与效果 | 形状、绑定、合法参数、读写区间、同步组、数值许可 → 族与作用范围 | 源块、参数指针、读写多重集、条件路径闭合 | E05–09、E19、E22 |
| 参数化数据流 | 族、相位、效果 → 贡献、广播、反向空位、不可跨越的同步门 | 展开有限域再对照原图，检查初态、终态及实际存储最后使用 | T01–05、T13–15、E01、E03、E12、E15 |
| 执行计划 | 事件许可、可交换块、资源 → 所有者、备选、就绪索引、预留及回退条件 | 验证一一覆盖、分区边界、物理约束、进度和镜像容量 | A08、A12、A19、E02、E04、E13 |
| 局部程序 | 计划、真实参数与代号 → 发射、观察完成、发布与归还 | 对每个块追到任务和事件，计数守恒，排空后再换代 | A15、A18、E10、E14、E16、E21 |

**四个工程接口的细节。** [MLIR Async](https://mlir.llvm.org/docs/Dialects/AsyncDialect/) 的 async.execute 同时等待 token 和传入的异步值，隐含依赖不能靠代码位置猜，实际是否并行仍由执行器决定。异步运行时的错误还要显式查验。[CIRCT Handshake](https://circt.llvm.org/docs/Dialects/Handshake/RationaleHandshake/) 强制值只有一个使用，分流需显式 fork。普通 fork 能分路交付，lazy_fork 等全部就绪，二者在有界回压下行为不同。store 的无数据完成也可传递控制。把一个多播实现成“逐个成功后继续”时，要记录已成功的收件人，不能在后继阻塞时重复交付给前一个。

[IREE Stream](https://iree.dev/reference/mlir-dialects/Stream/) 把资源访问和时间点分开，stream.async.execute 可逐步降级，stream.timepoint.join 聚合完成。resource.pack 以包含端点的生命期区间判断复用，映射到半开区间需先转换端点。[IREE HAL](https://iree.dev/reference/mlir-dialects/HAL/) 进一步用队列等待与信号 fence 承接，queue.dealloca 有等待条件。结合 Relax 的显式目的缓冲（E09），可避免**为了调度**搬运张量。复用描述符仍有参数重建、缓存可见性、地址校验和最后使用的成本。若地址别名未知或设备完成对下一读者不可见，要退回已知保守边界。不能用一条主机 release/acquire 操作替代设备域所需的写回与屏障。

**反向压力测试。** 顺序推送五份就绪通知，第 3 份遇满，若当前 S 自旋且它恰好也是唯一的回收者，系统可以停住。预先证明容量能容纳该代全部通知、按收件人保留单调的未送达位、或发射前成组预留，都是可能的处理方式。每一种都要回答谁负责重试、何时切代、回收是否先于下一次覆盖以及是否会重复执行。图级零拷贝、局部无锁、系统无死锁是三个不同命题。

### 8　诊断与文献的交叉核查

| 初版问题 | 优先测试的解释 | 竞争解释与推翻方法 | 文献依据 |
|---|---|---|---|
| D1 尾段空闲 | 最后一列的贡献排列延后下一层 | 对照相同内核和数据的另一列顺序。若末列提前却 II 不变，检查同步门及尾块等待 | A02、A21、E03、E17 |
| D2 计划偏差 | 等工作量未平衡 FIN 和跨域发布，静态预约与实际执行背离 | 固定路由换顺序与固定顺序换路由，分别报告计划与实际覆盖。若分域指标改善而空闲不降，查看核内服务尾部分布 | T10、T17、A03、A08、E13 |
| D3 就绪空闲 | 常见通知和寻找任务路径太长 | 相同计划下禁用快速路径，在无探针端到端与带探针控制片段中交叉验证。若只省计数，拒绝归因 | A07、A12、A22、E02、E04 |
| D4 壳切换 | 末个完成到下一组实际开始存在串行段 | 保持同步和全量核参数，分解最后完成、可运行、首核。若只改变层内却改变门时间，核查尾部与探针干扰 | T05、T11、A19、E12 |
| D5 构建成本 | 符号化省图存储，绑定和编译成本反增 | 同时采编译函数、首次绑定、重复绑定、镜像字节、设备时间和完整调用。无足够复用时可能无法摊平 | T15、E05–06、E09、E22 |

以上结论只把可验证的研究问题和约束交给下一阶段。尤其没有证据说明可无代价越过 MIX、强制五个 S 平分所有工作，或现有 6T 必然优于 4T。

### 9　论文精读记录

共 64 篇，按出版年计 2024–2026 年 21 篇。以技术相关性选取，兼顾经典工作、新近系统、负例和可替代实现。

#### T　数学理论和可判定边界

##### T01　[Static Scheduling of Synchronous Data Flow Programs for Digital Signal Processing](https://ptolemy.berkeley.edu/publications/papers/87/staticscheduling/staticscheduling.pdf)

Lee、Messerschmitt，IEEE Transactions on Computers，1987。PDF 4–7，定义 3、定理 3。

用拓扑矩阵的有符号生产、消费率求 Γq=0 的正整数重复向量。连通图的秩条件给一致性；给定初始令牌和 q，逐次选未用完配额且输入充足的 actor，走完一轮可还原缓冲计数。文中的 Class S 定理有已存在可行周期调度的前提。

**可借鉴**　按相位生成检查表，用重复向量保证代际计数闭合，另检查启动标记。

**迁移边界**　平衡并不保证能开火。零令牌的双向等待满足平衡却死锁。原判据也没有引入 S 的争用与 pending 槽。

##### T02　[Throughput-Buffering Trade-Off Exploration for Cyclo-Static and Synchronous Dataflow Graphs](https://sstuijk.estue.nl/publications/tc_csdf_buffersizing.pdf)

Stuijk、Geilen、Basten，IEEE Transactions on Computers，2008。PDF 3–4、8，定义 1–2、4、6–7、18–19。 · [DOI](https://doi.org/10.1109/TC.2008.58)

每个 actor 的第 i 次触发按 i mod N 选生产率、消费率和工期。状态含通道计数、在途触发的（剩余时间，启动相位）多重集和相位指针 η。同一 actor 可并发，也可由单令牌自环串行化。开火、结束、时钟推进是不同转换。无吞吐时从死锁等待构图，正常时考察周期因果。

**可借鉴**　同一参数族尾片宽度按 3、3、3、3、3、2 显式分相，不用平均率覆盖余数。

**迁移边界**　有限序言、尾声需要初末条件。谓词和缓存未命中不服从预定相位，不能编码成固定周期速率。

##### T03　[The Token Flow Model](https://ptolemy.berkeley.edu/publications/papers/92/tokenFlow/tokenFlowAus.pdf)

Buck、Lee，Data Flow Workshop，1992。PDF 9、13、16，§3.2，图 12–13。

用布尔控制比例的符号表达替换常数率。强一致性排不掉 FIFO 的无界前缀。图 12 的控制流只先给一个真值再持续为假，选择器上游可持续积压。有限带注释的完整周期恢复计数，是一种有界实现的充分证据。

**可借鉴**　动态出口必须显式产出结果或取消通知，并检查合法前缀的占用峰值。

**迁移边界**　不能把长程布尔比例相等当作缓冲证书；完整周期搜索也并不覆盖所有有界程序。

##### T04　[Dataflow Process Networks](https://ptolemy.berkeley.edu/publications/papers/95/processNets/proceedings.pdf)

Lee、Parks，Proceedings of the IEEE，1995。作者稿 PDF 26–27、33，Formal Underpinnings。

把过程视作对输入流前缀的因果映射，区分确定性语义与以有限资源求调度。正文说明图灵完备的布尔数据流下，一般有界内存可执行性、完整周期存在性不可判定。

**可借鉴**　把可验证子集、需用户给界的控制及其余动态执行分开，避免把编译失败解释为不可能。

**迁移边界**　抽象中无限 FIFO 的读阻塞与本机还会因输出满而阻塞的双向协议不同，加入回压可能引入新等待环。

##### T05　[Algorithms on marked directed graphs](https://www.cs.ou.edu/~thulasi/misc/Marked_directed_graphs.pdf)

Comeau、Thulasiraman，Canadian Electrical Engineering Journal，1984。原刊 72–75，定理 1、3、4，式 1、7。

用 M₁−M₀=Aᵀσ 描述标记变化。最小触发向量要在初始无令牌有向环所涉及顶点上为零才可执行。沿不可触发前驱回溯将构造出无令牌环。文中还区分合法触发序列与最小切换次数。

**可借鉴**　把每个独占数据槽的空闲凭证连成反向边，结合环令牌不变量检查启动。

**迁移边界**　普通标记图的每个库所单入单出。多个 S 争同一任务是冲突，未经固定绑定或显式仲裁不能套该结论。

##### T06　[Throughput Analysis of Synchronous Data Flow Graphs](https://sstuijk.estue.nl/tools/sdf3/publications/acsd06_throughput.pdf)

Ghamarian 等，ACSD，2006。PDF 4–7，§4.1、同质化及 Max-Plus 递推。

一致、强连通且确定自定时的有限状态执行有暂态和周期段。可计算周期段内按 q 归一化的完成数与时间之比，或在单位率展开图中按生产者工时与初始令牌求最大环比。展开图大小可能激增。

**可借鉴**　对固定资源次序用最大环比作独立校验，对小规模执行再跑完整状态重放。

**迁移边界**　时变服务或未决竞争破坏确定性。不能把一次有限 39 层轨迹直接宣称为渐近不动点。

##### T07　[Exploring Trade-Offs in Buffer Requirements and Throughput Constraints for Synchronous Dataflow Graphs](https://tbasten.estue.nl/papers/final_dac06.pdf)

Stuijk、Geilen、Basten，DAC，2006。PDF 4–5，定义 10、12、14，算法 1。

根据周期性执行中的因果等待环识别真正限制进度的存储依赖。按通道合法步长递增相应容量，保留吞吐对总存储的非支配点，避免所有边同步扩容。

**可借鉴**　做额度微基准时同时测可用核、等待空槽的原因和在途峰值，优先调瓶颈通道。

**迁移边界**　这里的剪枝证明基于 SDF 自定时。HBG 的次序会随容量变化，扩大窗口还可能因远端抢占而恶化时延。

##### T08　[Worst-case Performance Analysis of Synchronous Dataflow Scenarios](https://sstuijk.estue.nl/publications/codes10.pdf)

Geilen、Stuijk，CODES+ISSS，2010。PDF 5、7–8，§5–6，图 8–9、算法 1。

场景 s 把边界令牌时刻 x 更新为 Gₛ⊗x。FSM 模式和令牌位置作笛卡尔积，每个有限矩阵项诱导带权边。对可达循环求最大平均权，避免把不允许的场景组合也计进最坏值。另给归一化状态 BFS。

**可借鉴**　用有限情景估计慢 FIN、短尾和换域的相关性，切换条件所需的初始状态也入模。

**迁移边界**　只有固定边界维度、兼容令牌对应、固定推进单位且工时上界真实时才有保证。P95 不是硬上界。

##### T09　[Scenario-Aware Dataflow: Modeling, Analysis and Implementation of Dynamic Applications](https://sstuijk.estue.nl/publications/samos11.pdf)

Stuijk 等，SAMOS，2011。PDF 3–5，最坏吞吐、随机吞吐、延迟分析。

分析层明确分开最大环均值的最坏保证和约化马尔可夫奖励模型的长期期望。TDMA 与优先级调度能用可预测的服务界换取利用率损失。

**可借鉴**　将稳定性能、分位尾部和确定性的存活条件分别验收，同时留存场景切换。

**迁移边界**　自定时和可预测仲裁是前提。追求吞吐的调度不保证最短首 token 延迟，更不能用未观测的马尔可夫概率填实测。

##### T10　[Parametric Throughput Analysis of Synchronous Data Flow Graphs](https://sstuijk.estue.nl/publications/date08_parametric.pdf)

Ghamarian 等，DATE，2008。PDF 2–4，参数空间与上包络。

固定拓扑且执行时间仿射时，每个环的平均周期是参数的仿射函数。最坏周期为这些函数的逐点最大值。Pareto 剪枝后仍有永远不会达到上包络的冗余平面。

**可借鉴**　为不同核类型及过域传递设参数，检查临界环何时切换，确定优先测量哪些系数。

**迁移边界**　调度变化会改变资源边，参数还可能改变图域本身。单一包络仅对固定图有效，不能由此给真实芯片全局最优排序。

##### T11　[Theory of Latency-Insensitive Design](https://webcluster.cs.columbia.edu/~luca/research/lipTransactions.pdf)

Carloni、McMillan、Sangiovanni-Vincentelli，IEEE TCAD，2001。§III.E 定理 III.1–3，§IV.B，PDF 6–10。

定义信息事件的序列等价，允许插入停顿。能承受停顿的 patient 过程在组合下保持等价，引入 patient buffer 与 relay station 可调整运输延迟而保持信息序。

**可借鉴**　规定等待时保持载荷与标识，只有一次接受才推进，分开物理完成和逻辑提交。

**迁移边界**　HBG 发出的核不可被任意停钟，AtomicAdd 也不必逐位可交换。只能在可控边界做停顿，并独立验证浮点契约。

##### T12　[Buffer Placement and Sizing for High-Performance Dataflow Circuits](https://www.epfl.ch/labs/lap/wp-content/uploads/2020/03/JosipovicFeb20_BufferPlacementAndSizingForHigh-PerformanceDataflowCircuits_FPGA20.pdf)

Josipović 等，ACM/SIGDA FPGA，2020。PDF 4–6，§3.3–3.5，式 5–14。 · [DOI](https://doi.org/10.1145/3373087.3375314)

提取常见循环数据流片段 CFDFC，将数据和空位同时建模。MILP 综合透明性、时钟路径、容量和吞吐，流水单元含 ΘL ≤ 在途量 ≤ L/II。分开独立片段求解可减小模型。

**可借鉴**　将预留、可见与归还分离，给可重叠服务指定独立的延迟、吞吐与在途数。

**迁移边界**　不能把 ready 反传当组合导线。CPU 轮询和核门铃的延迟不可由硬件路径时钟约束推出。

##### T13　[A Practical Automatic Polyhedral Parallelizer and Locality Optimizer](https://www.csa.iisc.ac.in/~udayb/publications/uday-pldi08.pdf)

Bondhugula 等，PLDI，2008。PDF 3–4，式 2、4–6，独立超平面。

用整点迭代域、源宿依赖多面体和仿射调度。对每个关系约束时间差非负并以上界函数约束通信距离。通过仿射 Farkas 表示消去点变量，按字典序求解，逐步构造独立可分块超平面。

**可借鉴**　列、块、层可以用有限整数域与映射生成。以反像验证消费者所需的整列和投影余数覆盖。

**迁移边界**　数据依赖索引和运行时选择的 S 不必仿射。实数松弛的充分条件可能过保守，程序次序也不提供设备内存可见性。

##### T14　[Max-Plus Algebraic Throughput Analysis of Synchronous Dataflow Graphs](https://ris.utwente.nl/ws/portalfiles/portal/5444242/Groote12max.pdf)

de Groote 等，SEAA，2012。PDF 4–6，式 2、8、§V。 · [DOI](https://doi.org/10.1109/SEAA.2012.20)

对常率 SDF，式 2 从第 j 次消费对累计需求减初始令牌再按产率向上取整。把第 j+kq 次触发改写为迭代 k 的固定位置 j。先等比归一同源宿通道，再保留归一后初始令牌最少的最强时间约束。

**可借鉴**　参数域映射到实例序号和代际偏移，按需合成约束图，避免先物化整个跨层 DAG。

**迁移边界**　同源宿的多重依赖可能代表独立贡献或不同访问，不能只按两个端点去重。

##### T15　[Efficient Computation of the Max-Plus Semantics of Synchronous Dataflow Graphs](https://pure.tue.nl/ws/portalfiles/portal/314215799/TCAD-compositional-df-semantics-final.pdf)

Elahi、Geilen、Basten，IEEE TCAD，2023。PDF 7–10，图 4、算法 1。 · [DOI](https://doi.org/10.1109/TCAD.2023.3239538)

先对局部子图符号执行，连接无延迟通道时以输出代入输入，合成为 A⊕B₂⊗C₁ 等块。相同的最终语义可经不同消元顺序求得，以 max 和 plus 的工作量估计编译代价。

**可借鉴**　为同类区域缓存边界响应，优先消除接口小、不会导致稠密化的内部点。

**迁移边界**　反向空槽、别名读者、共享核冲突若尚未建模，先消元会丢失外部可见的限制。

##### T16　[Schedule Synthesis for Synchronous Dataflow Models with Lower and Upper Timing Bounds](https://tbasten.estue.nl/papers/schedule_synthesis_HSDF_with_%20bounds_final.pdf)

van Wanrooij、Basten、Geilen，ACM TECS 24(5)，2025。PDF 9–10、13–17，定义 6.4、命题 6.7、定理 7.1–7.2。 · [卷期核对](https://research.tue.nl/en/publications/schedule-synthesis-for-synchronous-dataflow-models-with-lower-and/)

用含负时间的辅助约束表达两端的时差上界和下界。无令牌路径的最大权决定同迭代的隐含约束，存在合法解时，定理 7.1 证明状态空间计划合法，7.2 进一步证明它最早。

**可借鉴**　以反向差分边检查固定顺序中的合法窗口，区分最晚发布约束与预计工期。

**迁移边界**　负权用于约束，不能被解释成负的物理核时长。资源次序未固定或存在不可控时延时，模型最早解未必在线可实现。

##### T17　[The Price of Robustness](https://www.mit.edu/~dbertsim/papers/Robust%20Optimization/The%20price%20of%20Robustness.pdf)

Bertsimas、Sim，Operations Research，2004。原刊 37–38，式 4、7–8，定理 1。 · [DOI](https://doi.org/10.1287/opre.1030.0065)

一行约束只允许总偏离量 Γ，最坏项取最大的 floor(Γ) 个偏差再加下一项的分数部分。对偶把保护项线性化为 Γz+Σp，约束 z+pⱼ≥偏差幅度乘变量绝对值。

**可借鉴**　静态规划可为延迟抬升设预算，在关键路径或所有者预算中比较名义与保守方案。

**迁移边界**　Γ 来自明确的扰动集。任意并发拖慢可能突破该集合，相关延迟也未必满足其概率假设，不能把经验 P95 当最坏情形。

##### T18　[A Comparison of Synchronous and Cyclo-Static Dataflow](https://ptolemy.eecs.berkeley.edu/publications/papers/95/csdfVSsdf/csdfVSsdf.pdf)

Parks、Pino、Lee，Asilomar Conference on Signals, Systems and Computers，1995。PDF 3–4、6–7，图 4、6、13–14。

对 actor j 取各端口模式长度的最小公倍数 Pⱼ，总率等于各端口一轮之和乘 Pⱼ 与端口周期之比。图 4、6 显示若合并后要求所有输入同时到齐，会平添等待环。图 14 显示错误地给无状态节点加顺序也能遮蔽并行性。

**可借鉴**　只用周期合计来求重复数，保留各相位触发、输出和副作用。合并前验证是否推迟本应先发布的事件。

**迁移边界**　多相滤波中已知无状态的 actor 可以交换。HBG 的存储别名、原子累加和延迟观察还需要效果与可见性约束。

#### A　编译、调度与运行算法

##### A01　[Iterative Modulo Scheduling: An Algorithm for Software Pipelining Loops](https://web.eecs.umich.edu/~mahlke/courses/583f12/reading/rau_micro94.pdf)

Rau，MICRO，1994。原刊 65、67、69–70，图 2、5，表 3。

从 MII 递增 II。前驱约束以延迟减 II×距离调整最早时间，模预约表只需试一整周期的连续槽。失败时可挤出占用冲突者或不再满足依赖的后继，尝试预算与图大小相关。表 3 的基准中 II−MII 为零的比例高，但分布有长尾。

**可借鉴**　保留已验可行解，再对最后瓶颈块做带预算的挤出修复，终止条件显式化。

**迁移边界**　简单或复杂预约表、可替代执行单元的 ResMII 不等价。预算用完仅是一种启发式失败，不能证明某个 II 不可行。

##### A02　[Swing Modulo Scheduling: A Lifetime-Sensitive Approach](https://upcommons.upc.edu/bitstreams/a90677c0-9f85-4a0b-8573-a170b09f0555/download)

Llosa 等，PACT，1996。PDF 4–6，§4，ASAP、ALAP、MOV。

对已固定前驱和已固定后继分别收紧合法窗口。靠前驱时尽早放，靠后继时尽晚放，按深度、高度和可动范围组织正反摆动次序。目标兼顾 II、最大活跃值和级数。

**可借鉴**　推迟非关键清零或预取，把暂存生命周期作为次目标，优先安排汇合前窗口小的工作。

**迁移边界**　前移一个值可能拉长后一个值的生命期。寄存器活跃数没有计及 HBG 多读者的最后实际 FIN 与重定位。

##### A03　[SDC-Based Modulo Scheduling for Pipeline Synthesis](https://www.csl.cornell.edu/~zhiruz/pdfs/sdcmod-iccad2013.pdf)

Zhang、Liu，ICCAD，2013。§4.3.1–4.3.2，PDF 5–6。

固定 II 后用差分约束表达依赖和期望窗口，负环测试可行性。先安排资源受限操作，临时加入不等式，按增量最短路受影响的顶点数估计扰动，避免局部修复传遍全图。

**可借鉴**　对少量被迟到事件影响的块尝试窗口收紧，在 Host 维护可撤销约束。

**迁移边界**　SDC 本身表达不了资源互斥的析取，插入优先级不等价于精确求解。全图增量求路不能放入 S 热路径。

##### A04　[Exact and Practical Modulo Scheduling for High-level Synthesis](https://www.esa.informatik.tu-darmstadt.de/assets/publications/materials/2019/2019_TRETS_JO.pdf)

Oppermann 等，ACM TRETS，2019。§3，表 2，§5.5，PDF 8–11、19。 · [DOI](https://doi.org/10.1145/3317670)

Moovac-S 将开始时刻分解成 II 的商与余数，显式选择资源编号。比较布尔量用于排除同余且同资源。Moovac-I 将 II 纳入目标。实验把时限和计划长度界作为独立变量。

**可借鉴**　对缩小后的切片给精确解与不可行证书，区分可行上界、数学下界、时限内未知。

**迁移边界**　原模型针对充分流水化算子。HBG 一块可以占用多拍，MIX 还同步占用多个资源，仅排除相同启动槽会接受错误计划。

##### A05　[Dynamic C-Slow Pipelining for HLS](https://jianyicheng.github.io/assets/pdf/ChengFCCM22.pdf)

Cheng、Wickerson、Constantinides，FCCM，2022。§IV，PDF 4，式 1–4，PDF 8 的带宽讨论。

在依赖与资源允许的外层迭代中交织内层工作，C=min(P,M) 限制并行上下文。改变字典序前逐类检查依赖仍向前。共享内存仲裁导致的序列化能够吞掉收益。

**可借鉴**　只在可证明独立或已发布的列之间交织，引入有界在途上下文并实测拥塞。

**迁移边界**　相邻 Transformer 层有真依赖和全核同步，不能按互不相关的外层迭代做 C 份复制。

##### A06　[Compiler Discovered Dynamic Scheduling of Irregular Code in High-Level Synthesis](https://eprints.gla.ac.uk/303044/2/303044.pdf)

Szafarczyk、Nabi、Vanderbauwhede，FPL，2023。PDF 4–6，算法 1，Inter-Loop Pipelining。 · [DOI](https://doi.org/10.1109/FPL60245.2023.00009)

在数据与控制依赖图中识别造成最坏 II 的条件子区，允许把 SCC 内局部变为独立模调度问题，以阻塞通道衔接。只有真实依赖出现才停顿等待，实现随运行条件变化的有效 II。

**可借鉴**　把编译时固定相位和运行时实际可见的依赖分开，对无法预测的接口保留阻塞状态。

**迁移边界**　SYCL 管道和硬件 LSQ 有专门执行资源。不能让 AI CPU 自旋等待自己必须回收的核，也不能仅凭延迟不定就剪掉存储边。

##### A07　[Decoupled Software Pipelining with the Synchronization Array](https://liberty.princeton.edu/Publications/pact04_dswp.pdf)

Rangan 等，PACT，2004。PDF 3–6、9，图 2–3。

沿递推切分遍历和计算，生产者、消费者通过有界队列解耦。文中先展示 Pentium 4 Xeon 软件同步抵消分工收益，再引入专用同步阵列，通过生产和消费指令降低切换开销。

**可借鉴**　只有当跨区消息有明确成本预算时才切出新角色，保留同所有者直通路径，并报告负结果。

**迁移边界**　910C 上没有该文的专用同步阵列，把每个核的完成逐个转给 P 很可能重新引入它试图消除的代价。

##### A08　[A NUMA-Aware Provably-Efficient Task-Parallel Platform Based on the Work-First Principle](https://www.cse.wustl.edu/~angelee/home_page/papers/locality.pdf)

Deters 等，IISWC，2018。§III.B，图 5，PDF 7–10。

优先对本域受害者窃取。在窃取等低频路径按亲和提示懒推送至单槽邮箱，推送失败有界重试。保留跨域选中概率支撑其工作量加跨度的期望时间证明。

**可借鉴**　把远程协助放在真正空闲的路径上，明确一次扫描预算与最终跨域服务。

**迁移边界**　证明依赖其任务结构和随机选取模型，不能直接移植给带 AND 汇合、令牌和同步组的 HBG，也不能永远禁止远端救援。

##### A09　[Symbolic Partitioning and Scheduling of Parameterized Task Graphs](https://www.labri.fr/perso/ejeannot/publications/icpads98.pdf)

Cosnard、Jeannot 等，ICPADS，1998。§2.2 与后续符号聚类，PDF 3–5。

先按参数化依赖中具有一一对应性质的规则将关联边置零，建立符号线性簇，再给簇编号并分配处理器。未消除的通信规则决定数据如何打包。

**可借鉴**　先消化能证明封闭的短链，再对残余边计算传输和均衡代价，保留正反向访问式。

**迁移边界**　多对一的 DCR 或一个 SiLU 供五个 Down 读取的关系不满足简单双射，不能套用单后继消除。

##### A10　[Scheduling Synchronous Elastic Designs](https://webdiis.unizar.es/~julvez/pub/09acsd.pdf)

Carmona 等，ACSD，2009。PDF 3–5，§2.1、式 9、定理 2。

同步弹性标记图假定所有变迁等延迟 δ。定理 2 的充分条件是两目标各存在一条同为正向或同为反向的紧输入弧，紧标记相等且均为 δΘ，源相同或可递归合并。通过初始化序列使实际标记相等后合并。

**可借鉴**　将共享控制从纯结构聚类提升为带行为条件的优化。对等价任务先证明输入、释放点、反向许可都一致。

**迁移边界**　所有变迁等延迟及可达的初始化是关键。若两个目标延迟为 1、2，正吞吐下两弧分别紧只给 Θ、2Θ，推不出相同标记。不能凭同步到达频率合并。

##### A11　[Dynamically Scheduled High-level Synthesis](https://www.epfl.ch/labs/lap/wp-content/uploads/2018/11/JosipovicFeb18_DynamicallyScheduledHighLevelSynthesis_FPGA18.pdf)

Josipović、Ghosal、Ienne，ACM/SIGDA FPGA，2018。PDF 3、5–6，图 2、6–7。 · [DOI](https://doi.org/10.1145/3174243.3174264)

用 Fork、Join、Branch、Merge 等构造握手图。LSQ 要额外接收原始基本块顺序以便分配，图 7 展示缓冲若延误分配通知，下一块就能抢先入队。

**可借鉴**　对有别名或副作用的任务显式携带分配序和完成序，变换后都要验证。

**迁移边界**　门铃和设备缓存没有自动消歧队列，隐藏的副作用必须保守排序。

##### A12　[DASS: Combining Dynamic & Static Scheduling in High-Level Synthesis](https://jianyicheng.github.io/assets/pdf/ChengTCAD21.pdf)

Cheng 等，IEEE TCAD，2022 卷 41 期 3，2021 在线。作者稿 PDF 5–8，图 5–6。 · [期刊版](https://doi.org/10.1109/TCAD.2021.3065902)

在动态数据流中包裹静态子电路，用有效位延迟链区分有效事务和空转，输出有效而下游不接收时维持状态并传播回压。共享内存通过仲裁器协调预排访问与动态访问。

**可借鉴**　发射前预留所有不可撤回的资源，保留未被消费的有效位，明确定义何时可以复用存储。

**迁移边界**　静态电路能以时钟使能停止流水。已经送到 AI Core 的任务无法照此停钟，必须在发射前拒绝，或允许完成后有界暂存。

##### A13　[Suppressing Spurious Dynamism of Dataflow Circuits via Latency and Occupancy Balancing](https://www.research-collection.ethz.ch/server/api/core/bitstreams/5ae51bd7-243d-417c-a131-839cbc64257c/content)

Xu、Josipović，ACM/SIGDA FPGA，2024。§4–6，表 2，式 8、13–14，PDF 6–9。 · [DOI](https://doi.org/10.1145/3626202.3637570)

先平衡到达延迟，再以各循环所需占用取通道最大值，最小化位宽乘最大令牌数之和。两步合并会出现延迟除以可变 II 的非线性。只有在无停顿的局部区域内才适合简化握手。

**可借鉴**　先找同输入、同释放任务，再分开解相位与最大在途窗口，按字节和缓存行计价。

**迁移边界**　真实主机线程存在抖动和迁移，即便历史上无停顿也不能删除最终 FIN 校验。

##### A14　[Dynamic Loop Fusion in High-Level Synthesis](https://robertszafa.github.io/files/fpga25_szafarczyk.pdf)

Szafarczyk、Nabi、Vanderbauwhede，ACM/SIGDA FPGA，2025。PDF 5–7，图 6。 · [DOI](https://doi.org/10.1145/3706628.3708871)

解耦地址生成、执行及依赖检查。条件 store 若一直不执行，确认位置不推进，后续 load FIFO 可填满并锁死。通过投机发送请求并由计算端给出有效提交位，使进度信息独立于实际写入。

**可借鉴**　动态分支应消费一次代际许可，失败或缺席也有受控终态；用该反例测漏通知和等待环。

**迁移边界**　发送占位请求可行不代表允许错误的 KV 写入。HBG 侧有副作用的计算必须等真实权限。

##### A15　[Latency Insensitivity Testing for Dataflow HLS Designs](https://www.pure.ed.ac.uk/ws/portalfiles/portal/486717247/ChengEtalFPGA2025LatencyInsensitivityTesting.pdf)

Cheng 等，ACM/SIGDA FPGA，2025。PDF 5–6、8–10，图 4、11。 · [DOI](https://doi.org/10.1145/3706628.3708872)

PEDIA 在通道插入按概率或模式延迟的单元，依据 HLS 计划缩小延迟范围，用相同输入改变到达次序。案例中不恰当的 Merge 序列化能导致死锁。文中明确覆盖率建模仍是问题。

**可借鉴**　在主机状态机上对同一输入扰动先后次序、迟到、取消和满槽，检查最终事件及输出。

**迁移边界**　测试能发现反例，不能代替内存模型证明。不能把人为加延迟的结果当裸机性能。

##### A16　[SAT-Based Exact Modulo Scheduling Mapping for Resource-Constrained CGRAs](https://arxiv.org/pdf/2402.12834)

Tirelli 等，ACM JETC，2024。作者稿 PDF 8–11、16，表 2，C1–C3。 · [卷期核对](https://dblp.uni-trier.de/rec/journals/jetc/TirelliSAFDAMAP24.html)

Kernel Mobility Schedule 枚举节点在周期内的候选时空位置。布尔约束依次保证每个节点映射一次、同处理单元同拍互斥以及依赖邻接可达。论文还讨论寄存器分配后置带来的次优。

**可借鉴**　精确子问题必须同步写清被编码的资源和遗漏的资源。独立验证操作唯一、容量和边合法性。

**迁移边界**　CGRA 邻接与 HBG 共享缓冲不同。寄存器、网络、在途槽不在公式内时，SAT 只能证明抽象模型可行。

##### A17　[Pipeline Parallelism with Controllable Memory](https://papers.neurips.cc/paper_files/paper/2024/file/527dad0b9159805289906d5740a0bdd3-Paper-Conference.pdf)

Qi 等，NeurIPS，2024。§2.1–2.3、§3.2，表 1，PDF 3–6。

用构件、设备放置和阶段偏移表示周期流水，先设计构件再逐个检验重复后是否碰撞。V 形计划以不同前后向间隔调节激活峰值和气泡。

**可借鉴**　以一个重复体加填充排空表示循环，验证相邻周期复用而非只验单周期图。

**迁移边界**　训练微批具有可选反向阶段，单步推理的 MIX 和数据链不同。其零气泡构型不能直接迁移。

##### A18　[Fast Concurrent Queues for x86 Processors](https://www.cs.tau.ac.il/~mad/publications/ppopp2013-x86queues.pdf)

Morrison、Afek，PPoPP，2013。PDF 4–6，CRQ 出队、关闭与修复流程。 · [DOI](https://doi.org/10.1145/2442516.2442527)

用 fetch-and-add 取得逻辑位置，环槽附带轮次和安全状态。遇到尚未发布的位置时使用状态转换防止旧生产者覆盖新轮次；关闭与修复避免满空边界失效。

**可借鉴**　对重复使用的槽明确区分索引、代际、发布和消费，不把分配号等同于有效通知。

**迁移边界**　原方案针对 x86 和双字原子操作。不能直接照搬到 AI CPU，额外一致性通信可能比位图更重。

##### A19　[Resource Sharing in Dataflow Circuits](https://www.epfl.ch/labs/lap/wp-content/uploads/2024/02/JosipovicDec23-Resource-Sharing-in-Dataflow-Circuits-TRETS.pdf)

Josipović 等，ACM TRETS，2023。§4.2–4.3，图 5，PDF 8–9。 · [DOI](https://doi.org/10.1145/3597614)

跨基本块的令牌进入共享单元时维持执行次序来避免死锁。同一基本块内的次序进一步影响性能，尤其是共享造成关键环上的操作多推迟一拍。

**可借鉴**　同一批任务可交换也要用关键尾部决定先后，验证死锁和缩短关键环是两个不同义务。

**迁移边界**　证明依赖特定的控制流和缓冲拓扑。AI CPU 助手会改变所有者，不能把排序结论扩展到任意多队列。

##### A20　[DORADD: Deterministic Parallel Execution in the Era of Microsecond-Scale Computing](https://scofieldliu.com/doradd.pdf)

Liu 等，PPoPP，2025。PDF 5–7，图 4。 · [DOI](https://doi.org/10.1145/3710848.3710872)

可见共享资源上的顺序把请求全序转成部分序。分派者动态建图，无未决冲突的过程直接送工人。显式前提是分派前必须知道该次请求访问哪些资源。

**可借鉴**　用访问集确定最小必要顺序，避免让计算线程占着核去等前驱。

**迁移边界**　HBG 的实际页号和运行时指针未必在 Host 获知，且 P 可能成为串行瓶颈。适合把可知部分提前编译。

##### A21　[MARLIN: Mixed-Precision Auto-Regressive Parallel Inference on Large Language Models](https://research-explorer.ista.ac.at/download/19877/19883/2025_PPoPP_Frantar.pdf)

Frantar 等，PPoPP，2025。PDF 6–7，算法 1、图 5。 · [DOI](https://doi.org/10.1145/3710848.3710871)

尺寸无法整除 SM 数时用跨输出列的连续条带来均衡总块数，尽量减少必须全局归约的分割点。文中将局部规约和跨条带顺序规约分开。

**可借鉴**　以连续块和汇合次数联合衡量放置代价，处理 24 无法均分给五个 S 的余数。

**迁移边界**　这里实验必须保留原精度、块号映射与 AtomicAdd。不能引入 INT4 或改变归约顺序保证后宣称是纯调度优化。

##### A22　[Flushing-Enabled Loop Pipelining for High-Level Synthesis](https://www.csl.cornell.edu/~zhiruz/pdfs/pipeflush-dac2014.pdf)

Dai 等，DAC，2014。§3.2–3.4、算法 1、定理 1，PDF 3–6。 · [DOI](https://doi.org/10.1145/2593069.2593143)

停顿后可以等到同余槽再启动，或在冲突时优先旧迭代让其排空，也可在编译时把同一资源上的操作压进紧邻窗口。定理 1 对固定慢到达间隔 R>II 的重对齐方案给出长程 1/R。表 1 中 D1 动态与对齐同为 102 周期，时钟周期却不同。

**可借鉴**　允许旧轮在新轮阻塞时推进，分开测预约冲突、实际等待和控制路径自身的成本。

**迁移边界**　常速输入和硬件仲裁不适用于有抖动的 S。局部任务起点的重对齐不能代替真实 FIN，监测也可能本身抵消收益。

##### A23　[Dynamic Inter-Block Scheduling for HLS](https://johnwickerson.github.io/papers/jianyi_FPL22.pdf)

Cheng 等，FPL，2022。§IV.B–D，图 6–7，PDF 4–7。

在相同嵌套深度找连续循环，用 Boogie 检查跨子图访问是否独立，保留数据握手，解除已证明冗余的控制串行。轮转分配共享 LSQ 仍可能让后序操作占满队列，挡住前序生产者。

**可借鉴**　先以作用域和地址关系证明允许乱序的集合，再验证空间预留是否引入新的资源环。

**迁移边界**　HBG 没有通用硬件 LSQ 和自动别名查询。未知写区必须保持原序或拒绝优化，轮转公平也救不了已满的槽。

##### A24　[Polyhedral-Based Dynamic Loop Pipelining for High-Level Synthesis](https://johnwickerson.github.io/papers/looppipelining_TCAD17.pdf)

Liu 等，IEEE TCAD 37，2018，2017 在线。定义 5、算法 1、§IV.D，PDF 5、7–9、12。 · [卷期核对](https://dblp.org/rec/journals/tcad/LiuWBC18)

逐对求写读流关系的字典序最早宿，计算迭代距离，结合目标 II 与访问延迟建冲突域。取各对安全参数集之交的补集。冲突参数下切分迭代域，其余走快速流水。表 III 显示并行度伴随硬件资源增加。

**可借鉴**　在绑定时选择已验证的快路径或分段路径，区分已知参数冲突与执行中不可预测的服务变化。

**迁移边界**　需要受支持的仿射访问和可用的流水时延信息。页表间接寻址、动态抢占和 FIN 抖动不能只靠一次入口判断。

#### E　系统、IR 和执行工程

##### E01　[DAGuE: A generic distributed DAG engine for High Performance Computing](https://icl.utk.edu/files/publications/2010/icl-utk-417-2010.pdf)

Bosilca 等，Parallel Computing 38，2012，期刊扩展版。原刊 40–41，§3.1 及调度小节。 · [期刊版](https://doi.org/10.1016/j.parco.2011.10.003)

JDF 将任务域、输入输出依赖与计算体分开，链接 prologue 和 epilogue，按实例反推前驱并从完成点生成后继。线程优先把就绪任务放本地有界列表，溢出进入共享 deque，再做 NUMA 感知窃取。

**可借鉴**　让参数化依赖生成双向迭代器，核参数和调度标识从同一坐标生成。

**迁移边界**　分布式节点中可有无界溢出队列和粗粒度通信。核上共享区固定大小，不能让设备分配无界队列，也不能丢失溢出任务。

##### E02　[Rammer: Enabling Holistic Deep Learning Compiler Optimizations with rTasks](https://www.usenix.org/system/files/osdi20-ma.pdf)

Ma 等，OSDI，2020。PDF 5、8–9，图 5、9，§4.1。

rOperator 显露算子内部 rTask，rProgram 将它们静态编入虚拟执行单元。barrier-rTask 读取对方的进度数组，等待必要序号，作者还讨论了提前退出跳过屏障而死锁的风险。

**可借鉴**　把每个 S 的常用路由编为连续程序，记录具体释放者而不是每次遍历所有图节点。

**迁移边界**　GPU 持久线程块与可驻留保证不能套给 AI CPU。S 不能同步等待一个只有自己继续轮询才会完成的任务。

##### E03　[Event Tensor: A Unified Abstraction for Compiling Dynamic Megakernel](https://arxiv.org/pdf/2604.13327)

Jin 等，MLSys，2026。PDF 3–6、16，§3.1–3.2，附录 A 算法 2、附录 B 图 15。 · [MLSys 录用页](https://mlsys.org/2026/papers/46ef4a0a-9d6a-5a42-acc4-808b04aec6c2)

生产 tile 经映射给事件坐标贡献，事件再映射到消费者，既能表达规则索引，也能借运行值生成不规则区间。静态变换物化调度，动态变换在持久程序生成 pop、分派、计算以及完成时 push 的代码。

**可借鉴**　用符号关系统一前驱数、释放去向和消费者覆盖，规则域静态生成，动态域在运行时补全。

**迁移边界**　向队列推入合法 tile 并不表示绑定已完成、设备存储可见或同步组有空位。动态集合必须有闭合条件，不能把第一个到达者误作最后一个。

##### E04　[MPK: A Compiler and Runtime for Mega-Kernelizing Tensor Programs](https://www.cl.cam.ac.uk/~ey204/teaching/ACS/R244_2026_2027/2026_papers/MPK_2026.pdf)

Cheng 等，OSDI，2026。PDF 6–10，定义 4.1–4.2、§5.2–5.3，图 8。 · [USENIX 录用页](https://www.usenix.org/conference/osdi26/presentation/cheng)

tGraph 以相同后继或相同前驱集合融合事件。数据相关工期的算子及其下游一直到全局汇合使用 JIT，余者轮转预排为 AOT。工人优先 JIT，再查 AOT 队首的激活条件。另用分页共享存储支持跨任务预取。

**可借鉴**　把计划放置和数据许可分开，共享条件必须验证全部生产者、消费者及其重数。对不可预测的关键路径保留动态通路。

**迁移边界**　局部 AND 汇合未必消除全局偏差。HBG 只有有限的在途槽，未就绪的 AOT 不能占住推进前驱的唯一资源。

##### E05　[MLIR: Scaling Compiler Infrastructure for Domain Specific Computation](https://rcs.uwaterloo.ca/~ali/cs842-s23/papers/mlir.pdf)

Lattner 等，CGO，2021。PDF 4–6、8–9，Progressive Lowering、Traits、Interfaces。 · [DOI](https://doi.org/10.1109/CGO51591.2021.9370308)

操作、区域、类型和属性分层建模，不同方言可暂时共存。verifier 检查局部不变量，trait 表示静态性质，interface 给通用 Pass 提供可查询的语义。

**可借鉴**　让参数域、依赖和调度定义逐步降级。保留能够重放的源任务和约束映射；缺少必需接口时明确回退。

**迁移边界**　方言框架不会推导 FIN 可见性或代际复用正确性，MVP 不必把 MLIR 库带入 AI CPU。

##### E06　[The MLIR Transform Dialect: Your Compiler Is More Powerful Than You Think](https://steuwer.info/files/publications/2025/CGO-2025-2.pdf)

Lücke 等，CGO，2025。PDF 5–6，变换错误处理、句柄与副作用。 · [DOI](https://doi.org/10.1145/3696443.3708922)

将变换程序与被变换 IR 分开。可静默失败允许上层改选策略，确定性错误必须上抛。变换通过副作用声明是否令操作数失效。一旦失效，同一对象及其内部对象的相关句柄也失效。原地反转循环可保留句柄，重建循环则可返回新句柄，跟踪替换也能更新映射。

**可借鉴**　计划调优只生成候选副本，验证成功才替换。对可选优化失败和输入契约损坏设置不同退出。

**迁移边界**　运行时已经发出不可撤销的内核时没有通用回滚，不可将编译期试探机制套到已发出的命令。

##### E07　[Halide: A Language and Compiler for Optimizing Parallelism, Locality, and Recomputation in Image Processing Pipelines](https://people.csail.mit.edu/jrk/halide-pldi13.pdf)

Ragan-Kelley 等，PLDI，2013。图 2–3，§4.2，PDF 4、6–7。

把计算位置和存储位置分开，沿消费者需要的范围逆推生产域。滑窗复用减少重算但会引入跨迭代依赖；分块改变工作量、局部性与并行度。

**可借鉴**　将下一层的投影从保存上一层的整块存储里解耦，显式核查按列访问域和最后使用。

**迁移边界**　故意重算可用于纯函数，不能复制带 KV 写、清零和原子累加的算子。

##### E08　[TVM: An Automated End-to-End Optimizing Compiler for Deep Learning](https://www.usenix.org/system/files/osdi18-chen.pdf)

Chen 等，OSDI，2018。PDF 6–8，图 6、8。

调度中标注内存层级和虚拟线程，降低时将并行循环交错成可执行指令流，对读后写、写后读分别插入显式同步。

**可借鉴**　统一建模 RAW 数据正向流与 WAR 空位反向流，给后端留下选择实际同步原语的空间。

**迁移边界**　目标芯片的依赖队列与 HBG 就绪位、核门铃不同，不能假设逐任务信号免费或队列容量无限。

##### E09　[Relax: Composable Abstractions for End-to-End Dynamic Machine Learning](https://yuchenjin.github.io/papers/asplos25-relax.pdf)

Lai 等，ASPLOS，2025。§3.1、图 2、10，算法 3，PDF 4、9。 · [DOI](https://doi.org/10.1145/3676641.3716249)

结构信息保存符号维度，数据流块与 call_tir、目的传递外部调用可以交错。内存规划先将调用展开成分配与写入，再根据符号形状和活跃区间复用存储。

**可借鉴**　保留形状表达式、基址的别名类和实际写范围，将绑定与内存回收分别验证。

**迁移边界**　其算法按顺序遍历操作。异步 HBG 的最后一个主机使用点不能替代实际设备最后一个读者完成。

##### E10　[Taskflow: A Lightweight Parallel and Heterogeneous Task Graph Computing System](https://tsung-wei-huang.github.io/papers/tpds21-taskflow.pdf)

Huang 等，IEEE TPDS 33(6)，2022。§4.4、PDF 7–9，异构 worker 调度算法。 · [DOI](https://doi.org/10.1109/TPDS.2021.3104255)

条件任务显式选分支，设备流编排合并同一队列可传递的等待。每个域在有活跃工作且未全忙时保留窃取尝试者，唤醒按目标域处理。

**可借鉴**　将任务可见性、空闲探测和跨域通知拆开，窃取要有停止条件并保留服务者。

**迁移边界**　CPU 工作线程可以休眠，S 仍承担 FIN 回收。照搬休眠策略可能让硬件已完成而永无人处理。

##### E11　[Welder: Scheduling Deep Learning Memory Access via Tile-graph](https://www.usenix.org/system/files/osdi23-shi.pdf)

Shi 等，OSDI，2023。§3.2，图 7，PDF 6–7。

先给算子间边选择复用的存储层级以建立连接计划，再为解耦出来的子图搜索 tile 形状。通过传播分块计算工作集大小与流量。

**可借鉴**　先确定哪些访问能只传描述符，继而选择局部块顺序，用流量作约束而非只数节点。

**迁移边界**　融合搜索能改变算子实现。公平的调度对照要固定实际内核，不能把改变乘加、布局或精度的收益记给调度器。

##### E12　[PipeThreader: Software-Defined Pipelining for Efficient DNN Execution](https://www.usenix.org/system/files/osdi25-cheng.pdf)

Cheng 等，OSDI，2025。PDF 7–9，图 9 第 24–29 行。

从输出 tile 向前推导 sTask 子图，在 EU 间分配，再按子执行单元的可用时间和测得的代价安排就绪集。除数据前驱，还为刚释放内存的非前驱插入 Wait。

**可借鉴**　把资源归还作为独立边，记录其源头，禁止使用只验证数据边的重排器。

**迁移边界**　sEU 级异步 load/compute 的权限不等于 HBG 能控制核内阶段。当前可观察边界是发射、执行和 FIN。

##### E13　[FlashInfer: Efficient and Customizable Attention Engine for LLM Inference Serving](https://proceedings.mlsys.org/paper_files/paper/2025/file/dbf02b21d77409a2db30e56866a8ab3a-Paper-Conference.pdf)

Ye 等，MLSys，2025。PDF 7–8，算法 1 及 §3.3。

由 query tile 数、KV 长度和 CTA 数得到切分上限，按长度降序将块分配给当前累计 α·q+β·kv 最小的 CTA。plan 阶段产生索引，再由 run 使用，以支持图重放。

**可借鉴**　不改变计算时也可按工期而非块数配额，先安排决定最后一波的长块，同一输入复用已验计划。

**迁移边界**　注意力分段涉及部分结果合并。单卡同步 MIX 的可分性须由核实现提供，不能仅靠 Host 拆分。

##### E14　[Ripple: Asynchronous Programming for Spatial Dataflow Architectures](https://souradipghosh.com/files/2025.pldi.ripple.pdf)

Ghosh 等，PLDI，2025。PDF 8–9、12–13，§5.3–5.5。 · [DOI](https://doi.org/10.1145/3729256)

push 原语将异步任务输入入队并保留顺序。编译器识别需溢出的队列，满时转入后备存储。持有原子地址的生产者若因回压无法释放，会与消费者形成隐式环。

**可借鉴**　检查等待图时加入未释放输入、排队项和实际持锁者，拒绝持有关键资源后等自己的消费者。

**迁移边界**　硬件能提供动态后备队列。HBG 共享区有硬上限，必须用预留、保留原地未发标志或受控拒绝处理满队。

##### E15　[Streaming Tensor Programs: A Streaming Abstraction for Dynamic Parallelism](https://weiya711.github.io/publications/asplos2026step.pdf)

Sohn 等，ASPLOS，2026。PDF 4–6、10，§3.2.3、§5.2。 · [DOI](https://doi.org/10.1145/3779212.3790229)

以带秩的 stop token 标记多维流结束。Reassemble 只取选择器选中的输入。多选时可按可用性依次取到指定秩的终止标志，段内不得与其它流交错。动态 tiling 在执行时决定 MoE 维度的分块长度。

**可借鉴**　变长产出也要结束通知，空段区分无工作和未到达。固定图只需预先算好的闭合计数。

**迁移边界**　HBG 当前输入长度变化没有改变 40 层图的分支数，额外序列协议不应无条件进入热路径。

##### E16　[Let It Flow: A Formally Verified Compilation Framework for Asynchronous Dataflow](https://arxiv.org/pdf/2608.05451)

Lin 等，PLDI，2026。§5.2–5.4，定理 5.7、5.9，PDF 15、17–19。 · [DOI](https://doi.org/10.1145/3808263)

先构造控制流转换的模拟与链接，再以幽灵权限检查共享效果。定理 5.7 假定有一条受保护的 k 步轨迹，终点在去保护语义下也终止。任意去保护的 k₁ 步前缀都能再用 k−k₁ 步到同一终态。5.9 再连接到编译后输出的确定性。

**可借鉴**　区分找到一条成功轨迹与所有合法调度正确。MVP 可以小图穷举并为所有权转移设不变量。

**迁移边界**　原证明依赖语言限制。浮点归约非严格结合、手写设备代码和跨域内存模型都不自动满足其定理。

##### E17　[Syncopate: Efficient Multi-GPU AI Kernels via Automatic Chunk-Centric Compute-Communication Overlap](https://www.usenix.org/system/files/osdi26-qiang.pdf)

Qiang 等，OSDI，2026。PDF 7–9，Dependency Parsing、核内分块次序。

将通信 chunk 的逻辑依赖与物理后端分开，借 tile 坐标标注导出 wait，按通信到达顺序改变计算波次，保持原位数据而避免额外重排拷贝。

**可借鉴**　按 DCR 实际完成列释放 QKV，优化的是执行顺序和元数据，保持权重及输出地址不动。

**迁移边界**　单卡跨 CPU 域不是网络通信，消息的传输模型、通信核和 GPU 专用信号成本均须重测。

##### E18　[Chimera: Communication Fusion for Hybrid Parallelism in Large Language Models](https://jyhuang91.github.io/papers/isca2025-chimera.pdf)

Qin 等，ISCA，2025。PDF 5–7，图 7 及成对融合表。 · [DOI](https://doi.org/10.1145/3695053.3731025)

将复合集体通信化成基本操作，先检查计算重排条件，再逐对分析哪些组合可以消除、变为其它模式或保持同一通信量。Reduce-Scatter 与点到点可改写成多对多通信。

**可借鉴**　对同步压缩分别检查功能等价和真正减少的流量；一次逻辑信号消失可能只是换了收件人。

**迁移边界**　跨进程张量通信代数不支持随意合并共享地址上的写操作。HBG 局部票还承担可见性和生命期义务。

##### E19　[From C/C++ Code to High-Performance Dataflow Circuits](https://www.epfl.ch/labs/lap/wp-content/uploads/2022/06/JosipovicJul22_FromCCCodeToHighPerformanceDataflowCircuits_IEEETCAD.pdf)

Josipović、Guerrieri、Ienne，IEEE TCAD，2022。PDF 5、9，图 5、11。 · [DOI](https://doi.org/10.1109/TCAD.2021.3105574)

将 SSA 变成流图时，不同分支的值可能乱序到达 φ 点，必须有控制选择信号。LSQ 以基本块启动信号建立分配序，和数据到达顺序分离。

**可借鉴**　带谓词的不同生产者要由明确选择或取消事件闭合。把纯 AND 汇合与择一合流分开表示。

**迁移边界**　固定 Qwen 图不包含任意 SSA 控制流。此文与 2018 年的动态 HLS 工作有继承关系，不能当独立实验重复计票。

##### E20　[TileFlow: A Framework for Modeling Fusion Dataflow via Tree-based Analysis](https://sizezheng.github.io/files/micro23-101.pdf)

Zheng 等，MICRO，2023。PDF 5–7，§5、图 4、6。 · [DOI](https://doi.org/10.1145/3613424.3623792)

树表示区分 Seq、Shar、Para、Pipe 及节点内空间和时间映射。层级间是否可直传决定经父级回流的流量，再按加载、计算、存储三段建成本模型。

**可借鉴**　对同步组、共享核和独立核明确采用何种资源组合，给出实际拷贝路径。

**迁移边界**　流量除带宽是模型值，不能还原等待 S 处理或末块回收的延迟。

##### E21　[FlashAttention-3: Fast and Accurate Attention with Asynchrony and Low-precision](https://proceedings.neurips.cc/paper_files/paper/2024/file/7ede97c3e082c6df10a8d6103a2eebd2-Paper-Conference.pdf)

Shah 等，NeurIPS，2024。§3.1，PDF 4–5，生产和消费算法。

第 j 次取 j mod s 的环形槽，先等上一代消费再传输，数据就绪后计算。通过不同 warpgroup 交替矩阵和 softmax 工作覆盖互补瓶颈。

**可借鉴**　区分读者消费和下一代填充，缓冲地址可以复用，完成标记必须分代。

**迁移边界**　依赖 Hopper 的 TMA、WGMMA 及核内异步能力，HBG 没有权力仅根据外部时间拆开 MIX。

##### E22　[Slapo: A Schedule Language for Progressive Optimization of Large Deep Learning Model Training](https://www.csl.cornell.edu/~zhiruz/pdfs/slapo-asplos2024.pdf)

Chen 等，ASPLOS，2024。图 2、§3.1–3.6，PDF 4–9。 · [DOI](https://doi.org/10.1145/3620665.3640399)

在模块树上先下高层原语，按需跟踪子图再部分替换。执行前先查变换序列前置条件，再对变换后的模块做数值对照。

**可借鉴**　支持独立启停特定子图的重排，让消融方案共享一份源码和同一验证器。

**迁移边界**　模型数值通过不能证明竞态和回压安全，还需独立的协议状态测试。
