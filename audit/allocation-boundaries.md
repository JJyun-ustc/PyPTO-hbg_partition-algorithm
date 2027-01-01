# 热路径堆分配的判定与反例

主张范围为运行时库及其编排库的已准入 PRG 成功路径。区分系统分配器调用、池内对象分配与重置、设备内存传输。后两者有成本。可操作的热态定义是当前在用 slot、任务容量、图像及重定位空间、已录制线程和对象尺寸类别已有足够水位。地址与谓词值变化仍然计入。一个以前没运行过的更小工作量也可能要求新的尺寸类别。因此用回访和双地址实验验证，不依据调用总字节数猜测。实际启动的兼容 O0、Flat 与历史基线有原生的分配路径，不适用这一断言。

以上结论要求普通成功执行、空 `output_prefix`，不启用 `HBG_VERIFY_ORDER` 的完整闭包和外部诊断输出。超出池化范围的任意用户配置、回调内部的动态行为及错误报告另算。所有首次与政策首次样本仍报告，不能通过预热次数掩盖冷申请。主张不包括 Python、绑定和驱动自身的堆。探针跟踪 CANN 的 `rtMalloc` 与 `rtFree` 公开入口，可识别本实现经 `MemoryAllocator::Reservation::commit_alloc` 发起的申请。不能检出所有驱动内部内存管理。

## 反查路径

[增量索引](runtime-review.csv)以源码行定位，旧代码中原来就有的分配还需沿调用关系再核对。表中 `G` 为 `simpler/src/common/host_build_graph`，`A` 为 `simpler/src/a2a3/runtime/host_build_graph`。`C` 为 `simpler/src/common`。

|范围|普通已预热调用|会扩大申请或打破假设的路径|
|---|---|---|
|A/host/runtime_maker.cpp，`acquire_prepare_plan`、`run_host_orchestration`、publication|以 slot 持有 scratch 和计划，复用已提交且独占的计划。复用 metadata、host arena 及图录制状态。每次仍重建实际对象与应用输入|首次、失败后未提交、task capacity 改变、前一个读者仍在、并发数量上升，以及首次启用归档都会分配。|
|G/host/graph_submit.cpp、graph_recording.cpp、graph_host_state.h|固定边界表，按序号首次创建 entry 后原地重构。录制数组按 ABI 和录制线程保留，录制完成后再由主线程打包|首次 recorder、更多定义、稠密内依赖超过已有容量。staging 容量不足走 `record.spill.assign`，上传时扩至所需总大小。`graph_claimed_keys` 的排序和字符串只用于超上限报错。|
|G/host/bounded.h、prg/capture.h、prg/archive.cpp|定长数组的 resize、emplace 不扩容。按定义保存效果表，按出现的最大外层序号保存摘要。已生成的计划和签名字节保留其容量|新录制的定义、更多壳、更长的签名和图像可扩容。额外的逐核枚举与闭包只在 `HBG_VERIFY_ORDER` 打开时运行。|
|G/host/orchestration/graph_config.h|按编排库持有受互斥锁保护的 PMR 池和注册表。配置与回调引用保留到 recorder 清场|首次尺寸类别、超出 PMR 池化尺寸的任意大配置、调用方自带动态成员的复制或自定义哈希均可能申请。不能替任意用户 C++ 函数作零堆保证。|
|G/host/prg/{compiler,liveness,verify}.cpp、memory.h|每次链接的临时 PMR 容器从同一 `Scratch` 取空间，绘制新程序之前回到已持有的页。访问事实、别名与前驱数组在时序上不共用仍然活跃的旧对象|`compiler.h` 的新页与页目录在逼近水位时可增长。真实 relink 仍有排序、分析、复制和校验开销。|
|C/utils/run_storage.h、C/worker/native_run_context.h、prepared_run_resources.h、runtime_launch_image.h|按对齐和尺寸类别缓存，最后读者归还块。`run_unique`、`run_shared` 仍构造、析构对象。异常构造归还储存。整次发布的缓冲区保留容量|新尺寸和新增并发会触发 `operator new`，池留存内存。主机池锁不在 AICPU 调度热环，主机调用本身有锁。|
|G/runtime.h、G/host/retained_prepare_plan.h、C/platform/onboard/host/device_runner_base.cpp|入口 ABI 有界的 TensorLease 记录保存在 Runtime 与准备计划中。完成时核对读者持有的临时区代。保留容量，写者进入前按共享状态分离，避免提前覆盖待回读结果。|主机传输首次、尺寸增长、不同尺寸类别、新 slot 以及待观察的结果仍持有同一临时区时，必须允许申请。见[公开接口反例和复查](../results/transfer/transfers.csv)。|
|a2a3/platform/onboard/host/device_runner.cpp、scheduler_affinity.h|首次探测拓扑时缓存许可列表、锚定排列和日志字段。不同预算在已有表中选择|首次探测及创建新的 worker。|
|A/runtime/scheduler/release_executor.cpp、G/device/graph_execution.cpp|`new (address)` 是在已经予以对齐、校验和分区的 workspace 里启动对象生命周期。PRG attach 成功后 `on_graph_attached` 在旧队列 `init` 之前返回|旧调度、诊断参数转存、异常栈、加载器、第三方库以及未检查的间接调用不能由静态可达性排除。|

## 动态交叉验证

[分配探针](../tests/alloc_watch.cpp)在单独进程预载，拦截 glibc malloc、calloc、realloc、memalign、aligned_alloc、valloc 和 posix_memalign。记录区由静态数组提供，所有线程共享。回溯期间嵌套的观察器申请被抑制。开启前先预热 backtrace，关闭后才 dladdr 和符号化。每一个窗口都要求槽位丢失数为零、聚合计数与总计一致。归属是略过观察器、libc、libgcc 和 libstdc++ 后最靠近分配点的代码模块。若由 driver 或 Python 直接发起，即使更深的栈帧含运行时，仍归到前两者。未识别者单列。原始栈和离线地址解析均随包保存。

* 主机边界从 `Worker.run` 前到返回后。探针包含后台线程，不能分辨同时发生的无关库申请。它也无法覆盖直接系统调用、独立内存分配器、所有 C 库内部私有入口或设备 CPU。
* `first` 为某个未见配置的首次未命中，`process_first` 进一步标记进程首次。`repeat` 是同一配置后续精确命中，`relink` 在同一配置内改变地址。`revisit` 指访问另一拓扑后回到已有配置，`new_payload` 指新输入在第一次出现时就匹配。同一进程中不同形状的首次未命中仍须列出其申请数与字节。
* AICPU 的[直接调用表](device-allocation-sites.csv)从产物 objdump 建图。[间接调用表](device-indirect.csv)保留未解析项。去除断言及栈展开后，在列出的 PRG 入口和 localize 路径上检查直接可达分配点。表的阴性证据只对可解析路径有效。
* 按以上范围，一次热调用归到 HBG 的申请即使只有 1 字节也判失败。可用 [check_alloc.sh](../tools/check_alloc.sh) 重新驱动。干净资格矩阵与正式计时均不预载此探针。

### 日志完整性

旧数据把按调用输出的栈和 STRACE 一起写入标准错误流。复审前一批 PA 4T 的[日志](../raw/engineering/interleaved-stack/stderr.log.gz)出现后台完成线程插入堆记录的情况，整个进程的 24 次调用排除。新版仅改变观测结束后的输出方向，独立写入 `heap.log` 并在写入或关闭失败时退出。核验时读取原始记录对应的格式，按进程内顺序关联调用与窗口，不能从破损记录修补数量。首次的 `rtMalloc` 正例同时验证驱动拦截生效。`rtFree` 只跟踪同名接口，不能由这两个接口的零值推断驱动内部所有途径也没有分配。

## 快速版的实际检查范围

`60339ea` 在 `Archive` 中保留每次录制的 Definition、效果表、已匹配的版本，以及打包后的程序与定义帧。`TemplateLink` 的端点、关系和排序缓冲使用相同的编译 Scratch。未命中可增长到当前需要的水位。新版本的调度消息、每个 owner 的 FIN 份额和门计数按已校验的布局置于 workspace。AICPU 的普通分发路径不构造队列堆。三组静态证据分别对应[重构首版](../raw/fast-elf/baseverify)、[修正一](../raw/fast-elf/r1verify)、[修正二](../raw/fast-elf/r2verify)。未解析的间接调用仍是证明边界。

|探针|非首次窗口|精确命中|重链|HBG / rtMalloc / rtFree|驱动与 HAL|绑定与 Python|其余|
|---|---:|---:|---:|---:|---:|---:|---:|
|[驻留 O3-6T](../results/fast/finalprobe/calls.csv)|40|32|8|0 / 0 / 0|35,518|1,105|2|
|HostStaged|71|60|11|0 / 0 / 0|5,464|1,636|2|
|QueryHost|35|18|17|0 / 0 / 0|2,124|981|10|
|ChildMemory|35|18|17|0 / 0 / 0|4,448|980|0|

驻留探针按每个实际输入的序号 0 划分首次，因此也包含一次已命中的新路由 payload。传输探针按每种策略第一次出现划分。传输测试的后续级别和预算切换均在分母内。[传输记录](../results/final_transport/transfers.csv)和[延迟回读](../results/final_transport/delayed.csv)关联到[原始分配栈](../raw/final_transport/final/heap.log.gz)。另一份[驻留分配栈](../raw/fast/finalprobe/001/heap.log.gz)来自单独的预载进程。其余来源均有日志库调用，不能将它们解释为进程零申请。以上各热窗的丢样计数均为零，分配观察器没有进入任何性能臂。
