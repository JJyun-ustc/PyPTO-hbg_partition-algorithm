### 8.2　把设备准备与清理的时间从调度主循环分离

**先从调用参数预测实际复制。** 在 [localize.py](analysis/localize.py) 中从 v3gm 设备原始记录取外层任务总数，以 v3prof0 的图号集独立检查任务范围。[逐线程分片](tables/reader_threads.csv) 依据 `scheduler_cold_path.cpp:1463–1483` 的整除公式 $[\lfloor Nt/n\rfloor,\lfloor N(t+1)/n\rfloor)$。F 的 47 个任务中图号为 6–45。C、D2 共有 48 个，6 为序言，7–45 稳态，46 尾相。注意这里使用全部 AI CPU 线程 n，含 P。每次分类均在栈上新建 Reader，同一线程连续命中相同定义时只复用最近一次 view。F 的 `graph_execution.cpp:80` 复制并核对图拓扑。D2 的 `graph_execution.cpp:81–166,181–184,429–486` 在 Reader 未命中时读入程序、绑定 view、核验子任务的输出堆、参数、块和核种、核对总数。即使命中也初始化可写的依赖与退出状态。这里不把命中称为免初始化。

| 版本 | 序言 / 稳态 / 尾相字节 | 线程数 | 复用次数 | 首次读入次数 | 各线程读入字节之和 | 最忙读者的字节 |
|---|---|---:|---:|---:|---:|---:|
| C4 | 5442 / 58526 / 51430 | 4 | 35 | 6 | 290976 | 109956 |
| C6 | 同上 | 6 | 33 | 8 | 408028 | 109956 |
| D4 | 5458 / 73646 / 64422 | 4 | 35 | 6 | 364464 | 138068 |
| D6 | 同上 | 6 | 33 | 8 | 511756 | 138068 |

[原始记录交叉验证](tables/reader_images.csv)。D2 在 4T 和 6T 都是末线程同时读稳态和尾相。所有线程都要读一次稳态。因而每次调用复制 $5458+n\times73646+64422$ 字节，两个 D2 结果与开、关 V2 计数探针的 copied 字段都相等。C 以实测镜像尺寸和复用计数重建，没有单独 copied 数。这里的“最忙”仅按第一次读入的程序字节数排序。扩容没有降低这项最大值，还提高了总传输。读入量并不包含所有的执行状态写或缓存流量。

**用新副本测相位。** [timestamps.py](code/bench/timestamps.py) 从已核验清单逐字节重建 PF、PC、PD，只在共同执行入口和分类源码打点。借用平台已有的九个标签，见 `device_phase_aicpu.h:68–92`、`device_phase.h:154` 和 `c_api_shared.cpp:1324–1351`。每个线程只写自己的相位记录，主机对有起止的记录取最早开始、最晚结束。它们是跨度，不是线程时长之和。

| 日志中 device_wall 的后缀 | 本诊断的真实边界 |
|---|---|
| preamble / config_validate | 全部 init / 其内 handshake_partition |
| arena_wire | 进入 run 到看到 classify_ready |
| sm_reset | 自身 seed_work_queues_partition |
| graph_build / so_load | classify_partition / 各自第一个 graph_execution_localize 的联合包络 |
| sched | 分类大屏障后至各自退出分派或解析循环，含进入 shutdown 前的代码 |
| post_orch | 各自的 shutdown |
| orch | 闭合完成门的线程，snapshot_run_terminal 到销毁运行时，包括任务计时尾区检查 |

取从设备 run_wall 起点到最晚 init 结束为初始段。之后依次取最晚挂接结束、最晚种队结束、最晚分类结束、最早进入调度、最晚退出调度、最晚 shutdown 结束、唯一终结区末和设备终点。按相邻切点之差精确望远镜相消。线程在屏障前后的记录本身有先后偏斜，保留有符号差。握手和首次定位分别嵌套在两个主段内，不再加到总量。SoLoad 借作首次定位，**不代表动态加载**。在共同的 `aicpu_executor.cpp:429–461`，终结记录经过 `log_hds_summary`。D2 的 `scheduler_cold_path.cpp:1185–1322` 在正常调度无错误时检查各图退出、完成、计数和释放等不变量。关闭 INFO 打印不等于省去整段检查。终结区还有别的工作，缺少内部二次分解时不能把整个差额指派给某一行。

#PHASE_VALUES#