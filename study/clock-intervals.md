# 为什么在设备变快时，wall 仍然会退化

## 可直接观察的量

[STRACE 记录](../raw/fast/r2gate/002/receipt.json)中，`chip.run.runner_run` 提供主机单调时钟区间，`chip.run.runner_run.aicpu_launch` 给出调用 AICPU 发射接口前的时间标记，`chip.run.runner_run.device_wall` 给出固件的起止周期与频率。主机发射标记在 [A2/A3 DeviceRunner](../simpler/src/a2a3/platform/onboard/host/device_runner.cpp#L988-L995) 中，固件与主机窗口分别由 [C API](../simpler/src/common/platform/onboard/host/c_api_shared.cpp#L1297-L1320) 与[同文件的主机包络](../simpler/src/common/platform/onboard/host/c_api_shared.cpp#L1442-L1446)输出。

先对同一次调用计算 runner 时长减去按记录频率换算的固件窗口，保留所有正负值。它不涉及跨时钟的零点。这个量包括提交、设备进入、主机等待、退出及两种时钟的偏差。它不能单独区分这些成分。`wo_end` 未提供的调用不插值。AICore 起始标记仅作辅助，下面的时序界不依赖它。

## 条件区间

以一个进程为一组，调用 $i$ 的 runner 主机起止为 $b_i,e_i$，单位 ns。固件原始周期为 $s_i,t_i$，不先换算成整数微秒。记 $L_i$ 为主机准备调用 AICPU 接口时的时间戳。假定该组内同一设备自由计数器与主机单调时钟满足正斜率仿射映射 $H(x)=ax+c$，且固件时段落在对应 runner 包络内。时钟每组独立，不假设标称频率恰好等于相对斜率，也不把跨进程绝对时间相减。

$$b_i \leq as_i+c \leq at_i+c \leq e_i.$$

固定 $a$ 时，平移量必须同时满足 $c\ge b_i-as_i$ 和 $c\le e_j-at_j$。对所有有序对取交集，可消去 $c$。

$$a(t_j-s_i) \le e_j-b_i.$$

对正分母取最小上界，对负分母取最大下界，零分母必须满足右侧非负。保留两端的整数分子、分母做交叉乘法。设结果为 $[a_-,a_+]$。所求区间为空就不能用该模型定位。非空只说明记录允许至少一个这样的时钟映射，不能证明真实时钟没有抖动或非线性。

对任意目标时标 $x$，在每个锚点上选择允许的最小或最大斜率，给出外包界

$$
 B_-(x) = \max_j \left[b_j+\min_{a\in\{a_-,a_+\}} a(x-s_j)\right],
 \qquad
 B_+(x) = \min_j \left[e_j+\max_{a\in\{a_-,a_+\}} a(x-t_j)\right].
$$

下界向下、上界向上取整至 ns。为每个锚点分别放宽斜率只会使包络变宽。将 $x=s_i$ 代入再减去 $L_i$，即可界定从**发射接口前的主机标记**到**固件时钟起点**的时长。区间跨零时不强判，表中保留负的保守下界。类似地用 $e_i-B_+(t_i)$ 和 $e_i-B_-(t_i)$ 约束固件结束后的时间。分位数是逐元素单调函数，故取每个窗口下界的中位数仍为实际中位数的下界。所有跨钟结论都以这两个假设为前提。

## 最终版本与敏感性

[程序](../tools/fast_alignment.py)对每个计时进程分别解算。最终 U 的 1,856 次调用共同允许约 19.999745–19.999834 ns/tick。[可行性表](../results/fast/r2gate/clock-ranges.csv)含进程、主导端点和设备频率。[逐次界](../results/fast/r2gate/clock-bounds.csv.gz)包含首调、预热和稳态。[聚合表](../results/fast/r2gate/clock-localization.csv)只取预登记稳态。

|失分臂|整个 U 进程约束的中位数外包界 ms|仅同形状 232 次调用约束的中位数外包界 ms|整进程约束下至少超过 5 ms 的次数|
|---|---:|---:|---:|
|BGEMM loop 1，O3-4T|9.501–9.714|9.420–9.727|18 / 25|
|BGEMM loop 4，O3-6T|8.170–8.419|8.031–8.432|25 / 25|

为检验整进程假设，另在同一输入形状的八个臂、每臂 29 次内独立求一个映射，见[局部界](../results/fast/r2gate/clock-local.csv)。两组失分点的外包界略宽，仍覆盖相同量级的固件启动前延迟。主机标记在发射 API 之前，因此包含调用本身。没有独立证据区分主机被调度出去、驱动排队、固件控制任务启动和其他平台等待。不得据此把整段归给某一模块，也不能把它从端到端 wall 中扣掉。

这是观察到异常后增加的诊断，用来确定问题落在哪段可观测时间。它没有修改既定性能判据、样本集合或统计公式。
