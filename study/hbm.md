# 独立 HBM 采样的时钟与覆盖

[计数口径](counters.md)给出逻辑流量的条件模型。本页说明如何用同一套官方程序约束该模型。单次额外运行缺少配对随机化，无法用于估计版本胜负。采样不与正式计时共用进程。不会把开着剖析的调用添加到稳态表。

## 采集与来源

[采集脚本](../tools/supplement.sh)分别启动四个独占进程。每点为同一形状的 1 次首次、5 次预热、101 次连续调用，最后重做正确性检查。m3 和 m0 分别是 Qwen m 的 U-O3 6T 和 U-O0 4T。large 与 small 是 BGEMM Graph U-O3 6T，固定 tile 128、K 2、groups 32，incore_loop 依次为 128 和 1。两项 Qwen 同时改变优化级别和线程预算，作用是考察相同输入的字节量级。

[调用入口](../tools/arm.sh)只在 profile 模式打开 msprof 的 `--sys-hardware-mem=on` 与 `--sys-hardware-mem-freq=100`。频率取 [CANN 9.0.0 参数说明](https://www.hiascend.com/doc_center/source/zh/canncommercial/900/devaids/Profiling/atlasprofiling_16_0012.html)列出的上界。HBM 通道与时间字段见[数据表说明，表 39](https://www.hiascend.com/doc_center/source/en/CANNCommunityEdition/900/devaids/Profiling/atlasprofiling_16_1144.html)。采样覆盖整卡。硬件空闲检查排除了开始时已有的其他用户进程，驱动、控制、初始化和拷贝本身也可以产生流量。

## 三路核对

1. [解码器](../tools/counters.py)先核验每个归档文件、原始切片及顺序，核对资格进程的库与 callable 清单和所有测量进程的返回状态。只保留与分析有关的机器元数据、采集参数及原文件摘要。运行工具中 HBM parser 与 model 源文件的摘要见[环境快照](../audit/platform.json)。
2. 按该版本的二进制格式 `<QQII` 解码微秒时标、区间计数、方向、通道号。每个时标必须有每个通道的读和写各一份，首个时标只定原点。每个方向每次事务计 32 B。按**实测的前后时标差**恢复每通道速率，逐项核对原生 SQLite 的 `HBMOriginalData` 和 `HBMbwData`。再按原厂聚合方式复算 `hbm_*.csv` 的逐通道和 Average 两个方向。导出表标记为 MB/s，实际相符的除数为 $2^{20}$。正文中的 GB/s 一律使用 $10^9$ B/s。
3. 表中 Average 混合通道及整个采集过程，包含加载模型的时间。分析先按方向汇总所有通道的字节，再在指定窗口取字节总量除以已覆盖时间总量。禁止用进程级 Average、单个最高读数或名义 10 ms 代替这一步。短段与长段均保留。

## 跨时钟与包络

只在独立进程中，[同步调用](../tools/trial.py)的单调时钟前后额外记录一对 `time.time_ns()`。它们包围正式口径的 `perf_counter_ns` 窗口。设 $H$ 为 host_start 的 MONOTONIC_RAW 加计数器差值校正，$D$ 为 dev_start 的 MONOTONIC_RAW，$E$ 为 start_info 的起始历元减去同点原始单调时钟。将微秒时标 $s$ 映射到历元纳秒，

$$t(s) = D + 10^3 s + (H-D) + E.$$

$D+10^3s$ 用于原始 SQLite 交叉核对。`clocks.csv` 保存校正参数、首尾时钟差漂移以及实际采样间距范围。`windows.csv` 的 offset_ns 还包含从调用外侧到 chip.run 的开销，不能当作同步误差。额外包络与 wall 的偏差和 offset 的极差在 `coverage.csv`。这些检查不能排除固件内部固定延迟。

记第 $i$ 个完整区间为 $(t_{i-1},t_i]$，字节数为 $b_i$。假定事务归属以上一时标开始、当前时标结束的区间且无遗漏。若该假设不成立，下列界只描述采样积分。

* `inside` 要求整个区间位于**一次**稳态同步调用包络之内。另将每端收紧 0.5、1 和 2 ms，观察对齐敏感性。覆盖率的分母为 101 个包络的时长和。缺少完整片段的调用不参加该项速率计算，表中计入贡献的调用数。短调用会系统性漏掉边缘阶段或完全没有可用片段。
* `series` 只要求整个区间落入从首个稳态开始到末个结束的连续区间 $W$。分母换成 $|W|$ 计算覆盖率。`run_fraction` 是 101 个包络占 $W$ 的时间比例。`series` 包含复位、拷贝与调用间隙，只能解释为同一整段工作过程的观测。
* `bounds.csv` 采用完整包络下界与相交包络上界。每端时钟容许误差 $u$ 时，内缩 $u$ 的窗口中完全包含的片段贡献下界，外扩 $u$ 的窗口中有交集的任意片段贡献上界。各自求和后除以 101 得到**含间隙的每次摊销字节**，除以实测 $|W|$ 得到对应的整段速率界。边缘不做线性插值。$u$ 是敏感性参数，并非测得的置信上限。

[原部署 A](../raw/profile_a/receipts.csv)仅有三项完成。第四项在分析输出后中断，虽已有 107 次调用记录，却缺少包装层成功、退出码与完整事件提取，已[单独封存](../raw/engineering/placement-a-small/exclusion.json)。A 的三项[解码结果](../results/profile_a/coverage.csv)与正式部署的剖析分开解释。不同机器之间不补点、不配对、不合并。