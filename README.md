# PyPTO-hbg_partition-algorithm

针对 HBG 图优化的架构机制与 910C 单卡实验。这里比较三种 Host Build Graph 实现，固定 Qwen3-14B Decode、40 层、batch 16、序列长度 3,500 和 seed 1234。4T 与 6T 分别使用 1 个推进线程加 3 个与 5 个调度线程，均使用 24 个 Cube 和 48 个 Vector。

## 设备稳态延迟

单位为 ms，每个进程预热后取中位数，再对各进程的中位数取中位数。越低越好。

| 版本 | 4T | 6T | 来源 |
|---|---:|---:|---|
| [原生扩容基线 V](versions/V/) | 36.672 | 37.207 | final |
| [新架构 C](versions/C/) | 35.204 | 35.813 | final |
| [已有最佳优化 F](versions/F/) | **34.958** | **35.567** | strict |

**F 的 4T 配置在这组任务上最快。** 表中数值来自两组独立实验。直接比较 F 与 C 时请使用 strict 组，其中 C 为 35.290 / 35.789 ms。以同组配对方式计算，C 相对 V 分别节省 3.99% / 3.83% 的设备时间，相对 F 分别多用 1.13% / 0.75%。三版在这两组测试中都是 4T 更快。

- [三版机制与执行流程](docs/mechanisms.md) 说明 V 的线程布局、F 的图切分与队列选择、C 的跨层流水。
- [C 的七项机制和八个模块](docs/compiler.md) 给出源码入口、约束推导、运行时协议及适用边界。
- [实验设计与结果解读](docs/experiments.md) 配有 [逐调用计时](results/samples.csv)、[配对统计](results/paired.csv)、[正确性记录](results/accuracy.csv) 和 [逐层诊断](results/period_summary.csv)。
- [环境配置和复现步骤](env/README.md) 涵盖依赖、离线构建、单卡队列与结果采集。实验顺序见 [matrix.json](bench/matrix.json)。

## 在本地核对

Python 3.10 及以上，含标准库 lzma。前三条命令无需 NPU、CANN 或 PyTorch。最后一条会在空的 `work/` 中还原三个可编译的源码目录。

```bash
python3 -B bench/materialize.py --check
python3 -B bench/results.py
python3 -B bench/trace.py
python3 -B bench/materialize.py V F C
```

## 代码如何组织

[公共源码包](versions/base.tar.xz) 由 [simpler](https://github.com/hw-native-sys/simpler) 实验基线 `657b38dcf8042f136b9c483aebb2c6106f12a954` 的 A2/A3 构建所需文件组成，包含公共运行时、Python 入口、Qwen 示例及测试支持。仓库保留了这条实验路径，未打包完整上游开发环境或历史。

| 还原目录 | 依次应用的源码 | 本层新增或替换 | 文件总数 |
|---|---|---:|---:|
| work/V | base → V | 2 | 732 |
| work/F | base → V → F | 24 | 735 |
| work/C | base → V → F → C | 50 | 763 |

各层保存完整变更文件，可在 GitHub 直接读。单独拷贝某层会缺少它继承的文件。[还原程序](bench/materialize.py) 按顺序合并并检查 [SHA-256 清单摘要](versions/digests.json)，支持只还原某个版本，如 `python3 -B bench/materialize.py C`。已存在的目标目录不会被覆盖。完整硬件复现需要 F 生成公共输入。

发布前已在 910C 主机的无卡任务中分别还原和构建 V、F、C，核对预编译缓存标识，运行 [8 项主机测试](versions/C/tests/elastic/) 并从既有实验日志复核 4,720 次调用。表格使用原单卡实验数据。未分发设备驱动、工具链、预编译二进制、权重或机器私有配置。源码许可见 [LICENSE](LICENSE)。
