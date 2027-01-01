# 原生完成队列的补充核查

## 发现过程与截点

原本已在 `ae21fae` 通过 Gate A。主机探针没有覆盖 AICPU 上的 C++ 堆。逐函数追踪初始设备库发现 `SchedulerContext::on_graph_attached` 的兼容分支经 `CompletedTaskQueue::init` 调用 `operator new[]`。首次 Gate A 的探针数字仍有效，但仅靠它不能推出 O1 原生完成队列零分配。

在前三个独立对照进程进行期间，暂停了提交下一进程的父程序，让当前 ZW2 正常结束。保留 `004/HOLD.txt` 作为新进程目录的排他占位，随后恢复父程序回收第 003 进程并写完回执。独占建目录检查如预期阻断第 004 次发车，见[原始停止日志](../raw/v41/study_v41/stop-before-u.log)与[占位说明](../raw/v41/study_v41/HOLD.txt)。第 003 进程的计时回执还包含父程序收尾等待。没有中断运行中的 NPU 内核。前三个进程只运行 O、F、ZW2，145 次正式调用全部保留，无 U 调用被替换。

## 修改与回放

`815ab06` 对 O1 沿用原有队列数和环长，预留 `(T−1) × max(256, next_power_of_two(外层任务数)) × sizeof(pointer)` 字节。主机预留在池内的非上传尾段。设备检查大小和对齐，重置游标，在启动栅栏之前挂接。O0 的兼容路径仍可调用 `new[]`。不能将整个设备库中出现该符号视为 O1 动态调用的证据。O2–O4 仍使用 PRG 完成路径。

[新的队列测试](../tests/dispatch_test.cpp)核对最小容量、跨幂次扩容、计数上界、多次回绕、再次挂接和借用内存的释放。`tools/v41_read.py` 将主机侧的 `HBG-image-rings` 和设备侧的 `HBG-image-attach` 按队列数及容量交叉核对。旧验证 `check1 / stream2 / probe1` 与新验证 `check2 / stream3 / probe2` 均保留。新主表只引用新 U 运行库。

## 证据连续性

[中断前安装指纹](../raw/tests/v41/installation-before.json)与[修复后安装指纹](../raw/tests/v41/installation-rings.json)的 517 个文件仅有 U 的 `libhost_runtime.so` 和 `libaicpu_kernel.so` 两项不同。相同机器、激活环境、测量程序、核函数、编排、81 个输入文件及对照进程均保留。复测前再次检查全部输入哈希。

[继续入口](../tools/v41_run.py)在确认前三个进程的回执、顺序和文件摘要后，要求第 004 至 008 个进程目录均不存在。计划必须与初始 [design.json](../raw/v41/study_v41/design.json) 完全相同。只允许 U 运行库摘要变更。`amendment.json` 的上一个摘要指向第 003 个回执。第 004 个回执引用该修订条目。审计器分别核对两个版本的安装信息并重放完整的正反序列。
