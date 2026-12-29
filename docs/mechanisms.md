# 三种 HBG 执行流程

这三个版本共享同一推理场景。变化集中在 Host 如何表示依赖、AI CPU 如何选择工作、以及相邻层何时能并行。4T 中的 P 负责全局推进，三个 S 负责调度和回收。6T 把 S 增至五个，计算核总数保持不变。

```mermaid
flowchart TD
  A["Host 绑定参数和输入"] --> B{"构建版本"}
  B -->|V| V["按层录图，生成任务和显式依赖"]
  B -->|F| F["按阶段切分 DAG，生成簇归属和局部完成标记"]
  B -->|C| C["重定时并生成序言、稳态、尾声"]
  V --> Q["就绪队列"]
  F --> L["本地与全局队列仲裁"]
  C --> E["按 3S 或 5S 选择局部程序"]
  E --> H{"实参、依赖、可用核和信用满足"}
  H -->|等待| E
  H -->|可以发射| K["Cube / Vector 计算"]
  E -->|动态任务| L
  Q --> K
  L --> K
  K --> D["收取 FIN，更新依赖和剩余工作"]
  D -->|图仍有工作| R["继续调度或推进下一图"]
  D -->|已排空| T["返回结果，进程末核对输出和 KV"]
```

## V · 保留原生依赖管理，允许 6 个 AI CPU 线程

[平台配置](../versions/V/src/a2a3/platform/include/common/platform_config.h) 把活跃线程上限提到 6，默认值保持 4。[CPU 亲和性选择](../versions/V/src/a2a3/platform/onboard/host/aicpu_affinity_select.cpp) 优先把线程放在同一 L3 域。若单域放不下，则选可用 CPU 最多的域为主域，容量相同优先高编号。次域 S 占前面的槽位，P 留在主域最后一槽。本机典型 6T 布局是次域 2S、主域 3S + 1P。

1. Host 录下任务、实参和依赖，生成可复用的图定义。每层的图通过边界张量连接。
2. 设备为图实例建立可变状态，分片绑定实参。前驱条件满足且参数到位的任务进入可发射路径。
3. S 按核类型和可用位置发射。FIN 推动后继，P 处理全局推进及需要额外条件的完成。同步组仍要等待有关核。
4. 线程扩容增加可同时推进的调度者，也可能增加共享队列访问和跨域交接。它本身没有改变层间数据依赖。

还原后可对照 `work/V/src/common/host_build_graph/host/graph_recording.cpp`、`device/graph_execution.cpp` 和 `work/V/src/a2a3/runtime/host_build_graph/runtime/scheduler/`。

## F · 按图结构分配工作，运行时调节队列优先级

### Host 的 HDS 切分

[录图及分区代码](../versions/F/src/common/host_build_graph/host/graph_recording.cpp) 为每份图定义缓存计划。按正向拓扑识别同步、高扇入、较大分叉以及 AIC/AIV 切换形成的阶段，反向计算剩余关键路径。用并查集合并受限汇合和独占链，检查每阶段容量，避免把可并行的宽分支并在一起。

候选组按剩余关键路径、工作量、最早阶段排序。双域容量模型按 10/14 个 AIC、20/28 个 AIV 分配。为每个候选比较两侧增量，组合代价为

```text
0.55 × 阶段完工代价 + 0.20 × 全局负载代价
+ 0.15 × 跨域通信代价 + 0.10 × 关键汇合尾部代价
```

输出包含归属、弹性标记、局部链或局部汇合资格及局部完成许可。分配给一个域和允许在该域直接处理后继是两个独立条件。完成路径见 [scheduler_completion.cpp](../versions/F/src/a2a3/runtime/host_build_graph/runtime/scheduler/scheduler_completion.cpp)。

### 设备的 E15B 仲裁

[配置](../versions/F/src/a2a3/runtime/host_build_graph/runtime/scheduler/e15b_config.h) 启用模式 1。[状态机](../versions/F/src/a2a3/runtime/host_build_graph/runtime/scheduler/e15b_policy.h) 按线程分别记录 AIC、AIV 状态。[发射循环](../versions/F/src/a2a3/runtime/host_build_graph/runtime/scheduler/scheduler_dispatch.cpp) 在队列、核类型、同步和 pending 条件允许时进行选择。

- 两侧都有资格竞争时，按实际成功发布的本地块累加。以该类型容量 Q 为基准，默认达到 Q 后使下次竞争优先尝试全局工作。有轻重提示时阈值分别为 ceil(Q/2) 和 2Q。
- 全局发射成功后清空本地累计数并进入 ADVANCED，持续竞争下再累计到 4Q 触发救援。阈值控制尝试顺序，不构成完成时间保证。
- 连续两次有效单侧服务或两队列确认皆空后结束竞争周期。F 在只有全局侧成功时保留单侧计数，因此连续两次服务可以正确复位。

## C · 让本层完成的一列提前供给下一层

[解码前端](../versions/C/examples/a2a3/host_build_graph/qwen3_14b_decode/kernels/orchestration/decode_fwd_layers.cpp) 将 5,120 宽的状态分为五列。每列 17 份 Down 贡献完成后即可执行该列 DCR，并在投影累加区清零后发出下一层的 Q、K、V。其他列可以继续本层工作。40 层映射为序言、39 个稳态图和尾声。

Host 将每种图型压缩为参数化任务族和符号关系，为 3S 与 5S 分别安排块。设备据实参及前驱事件发布就绪位，S 依据信用和可用核领用任务，收到 FIN 后归还信用、通知后继。MIX 仍占满全核，下一图仍受排空约束。显式解码镜像的契约验证失败会拒绝执行。

详见 [七项机制与八个模块](compiler.md)。要判断 6T 能否带来收益，还要看 [逐层计算时间、核间空闲及配对结果](experiments.md)。
