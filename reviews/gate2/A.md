# Gate 2 首审意见

**拒绝，需返工。暂不准入正式计时。** 审查基点为 `c9d1ca8`，基座为 `d2a7c26`。已确认一个可重复触发的热态堆分配问题，以及两个需要补齐的准入条件。未发现四套负载存在替换 InCore、模型分支或人为缩减计时工作量的证据。

## P0　官方 HostStaged 路径每次仍申请系统堆

直接复核 `/data/hbg/unified-v4/scratch/hostBefore/{stdout.log,stderr.log,sites.txt}`，两份二进制清单与原资格证据相同。官方 PA Graph、`child_memory=False`、4T、O1、batch 16、context 1024，共 18 次 Golden 通过且探针无丢失。首窗 HBG 申请 213 笔，随后 **17 窗每窗 8 笔、608 字节**，其中 15 次精确命中、2 次重新链接。仅凭精确命中样本已经足以否定成功热路径的零系统堆主张。

|每热窗|来源及证据|
|---|---|
|4 笔，480 B|`simpler/src/common/host_build_graph/runtime.h:496–502` 使用默认 `std::vector<TensorLease>`。`a2a3/runtime/host_build_graph/host/runtime_maker.cpp:1508–1595` 为上传参数追加租约。`common/host_build_graph/host/retained_prepare_plan.h:44–59` 只在同一次调用内转移所有权。`common/platform/onboard/host/c_api_shared.cpp:2465–2487` 释放后析构 Runtime，下次重新构造。对象外壳入池并未保留 vector 容量。|
|1 笔，24 B，加 1 笔，32 B|`common/platform/include/host/workspace_manager.h:1312–1318` 新块的 `refs.resize` 及 `common/platform/onboard/host/device_runner_base.cpp:1123–1124` 的分配器登记节点。|
|1 笔，24 B，加 1 笔，48 B|`workspace_manager.h:764` 的 `BackingReference`，以及 `device_runner_base.cpp:1172–1187,4092–4095,6164–6167` 延迟回读引发的 `TemporaryStorage` 脱离与新建。|

这是公开接口可达路径。`common/utils/program_tensor_args.h:33–66` 接受 HOST/H2D，`simpler/simpler_setup/scene_test.py:798–845` 有对应官方入口。原探针漏检的原因可定位到 `tools/cases.py:25–32` 和 `tools/operators.py:24–35` 对输入统一改成设备驻留。

整改需同时覆盖租约、工作区登记和延迟观察生命周期，不能在前一读取者退出前复用地址。建议保留上述失败证据，加测仅 query 取 HOST/H2D、输入输出均 HostStaged 和全驻留三种模式，覆盖精确命中、换址、回访、4T/6T、O1–O3。另核实 `workspace_manager.h:1318` 对后端的真实申请次数，避免只消除主机记账分配。

## P1　两处准入缺口

1. **A6 缺少来自原始记录的强制顺序独立复核。** `common/host_build_graph/host/prg/verify.cpp:49–52,73–103` 从成品反建邻接并与 `inputs` 比较，闭包另查 `elided` 和访问冲突。若 `archive.cpp:244–249,278–283,394–407` 生成 `inputs` 之前漏掉不产生内存冲突的显式等待、PARAM 真实 owner，或者 `compiler.cpp:35–41` 缺了一条终结依赖，这三类检查均可能通过。`tests/prg_contract_test.cpp:194–202` 测的是伪造删边凭据。建议只在审计模式从原始 Graph fanin、PARAM 等待、外层显式来源和壳成员独立列出强序，再查成品闭包。补无数据冲突等待、换 owner、漏 join 的负例。当前代码可见这些边的生成逻辑，尚无证据表明已测四套发生错序。
2. **资源查询失败时仍以平台固定上限推导优化拓扑。** `common/platform/onboard/host/device_runner_base.cpp:2016–2020,2059–2063,2262–2280,3875–3913` 保留原生回退。任一查询失败或返回零时，资源计数记零，`max_block_dim_` 却取 `PLATFORM_MAX_BLOCKDIM`。`runtime_maker.cpp:986–993,1099–1107` 据此建立优化计划。设备 `release_executor.cpp:32–53` 有真实握手复核，但已经进入启动阶段。建议优化级在缺少有效流资源时提前拒绝，保留兼容级原行为，补查询失败、零值、不完整簇和正常 20/40、24/48 的测试。现卡资格记录均为实际 24/48，没有证据表明它们触发回退。

## P2　证据边界与试验防护

- 官方 Qwen `decode_fwd_layers.cpp:497,519–521` 明确要求 24 个 MIX block 同启。`prg/compiler.cpp:126–128` 在 20/40 正确拒绝。通用路由覆盖这两种拓扑，不足以证明原版 Qwen 可在 20/40 运行。03 应明示这一限制。
- 全部 456 次 PRG 资格调用的 `deferred=0`。`release_resolver.cpp:196–221`、`scheduler.h:1723–1826` 有延迟完成汇合，尚无本矩阵实际触发证据。`compiler.h:63–70`、`compiler.cpp:128–136` 也没有按运行时发现的异步标识预先分族。应限定相关表述。`tools/device_static.py:16–53` 只覆盖可解析的直接调用，无法替代设备 CPU 动态拦截。
- `tools/arm.sh:19,49–57` 仍可继承堆观察器环境，`tools/trial.py:24` 的 `assert __debug__` 本身也会被 Python 优化模式删除。建议正式计时显式拒绝观察器、优化关闭断言的环境，冻结实际导入的官方比较器和辅助 Python 文件。零堆口径宜明确排除非空诊断输出路径和大于池化范围的自定义配置。

## 独立核验结果

- 亲自检查目录、`git diff d2a7c26 c9d1ca8 -- simpler/src` 和新增源码。生产差异 56 文件、增加 3,583 行、删除 204 行。新增行未发现模型名、固定 20/40、24/48 路由或新增 `#define`。`prg/protocol.h:21–79` 确实按资源求 owner 和块划分。`archive.cpp:86–168,479–508` 精确比较实际绑定。一个 slot 保留最近一份计划，计划内多定义同时驻留，每次仍重录。`runtime_maker.cpp:551–643` 和 `device/graph_execution.cpp:277–298,540–590` 确实打包与重定位。`liveness.cpp:101–176,218–243` 可见跨壳冲突和守卫检查，未发现 BGEMM INOUT 被去除或缓存谓词真值。
- 独立读取 140 份资格证据并核对摘要。788 次调用、1,252 次输出检查、784 份状态比对、96 次局部专家跳过检查。456 次 PRG 记录中 228 次命中，逐次节点完成数和组发放数均对齐。原 104 个堆窗口的 11 个首次窗口共 1,601 笔 HBG 申请。其余 93 窗为 59 次重复、26 次换址重链、6 次回访、2 次新 payload，HBG 和编排库归属共零笔，驱动 67,045 笔，绑定及 Python 2,559 笔。池内构造仍有成本。这个结果只支持原驻留测例。
- 比对官方源码、五份历史源树，并直接解析 13 个 `callable.bin` 的 1,338 个子记录，核对 ID、签名、大小及载荷，同系列相同。Qwen 五套历史和 U 各 37 核，C、D2、ZW2 的历史编排有变化。`tools/qwen.py:11–37,62–101` 的 m 是原参考，s 改输入，d/w 逐层移位，均使用原 Golden 和 KV 保留检查。
- `workloads/stack.cpp:3317–3349,4143–4151` 为 43 层注意力子栈。`local.cpp:1623–1638,1671–1875` 每个本地专家有六个实际谓词点。`tools/ds_run.py:32–58,105–136` 使用真实切点 payload，native 有 20 条本地路由，其他为显式重映射压力输入。这里证明与 U-O0 一致，未证明端到端 EP2 数学等价。PA `attention_graph.cpp:181–210,265–304` 保留手工依赖，四个官方几何、两个扩展。BGEMM `bgemm_graph.cpp:100–125` 边界和 ADD 都是 INOUT，21 点仅 `128x2x250x4` 为官方原点。
- `tools/trial.py:86–98` 主时钟覆盖同步 `Worker.run`。`tools/design.py:9–36,57–85` 与计划一致，584 进程、394 格、8 块反序配对，计划 337,264 次调用。各臂计时范围一致，正式只验末次的限制已预登记。尚未开展正式计时，本审不作性能判断。

本次只读查源、比对产物并重算已存在的记录，未编译、运行项目或使用 NPU。补充 HostStaged 数据由主审方采集，我独立复核了原始栈和清单。**P0 与 P1 闭环、重新构建并通过资格复核后再决定准入。**
