# 结果与原始记录

本次发布使用 [v4.1 完整逐格主表](v41/tables.md) 与[独立离线交互图](v41/index.html)。若在 GitHub 浏览，下载 HTML 后在本地打开。图表内嵌所有点，不加载第三方资源。

| 数据文件 | 观察单位 |
|---|---|
| [cells.csv](v41/cells.csv) | 每格 50 个稳态点，209 格 |
| [blocks.csv](v41/blocks.csv) | 每块每格 25 个稳态点，418 行 |
| [calls.csv.gz](v41/calls.csv.gz) | 每次调用，含冷态、预热、稳态与原始 ns |
| [comparisons.csv](v41/comparisons.csv) | 级间、线程间、Flat、历史、单步对 K8 的全精度速度比与反转标记。paired 为事后块内速度比的等权几何平均，pool_disagrees 标示合并方向与两块均相反 |
| [output_checks.csv](v41/output_checks.csv) | 正式每格最后一次调用的输出检查，K8 逐步列出 |
| [clock_fits.csv](v41/clock_fits.csv) · [clock_windows.csv.gz](v41/clock_windows.csv.gz) · [clock_summary.csv](v41/clock_summary.csv) | 同一个 U 进程、负载和形状内的主机与设备时间包络可行性、逐调用界限、汇总 |
| [processes.csv](v41/processes.csv) | 进程标签、块、墙钟秒数与回执摘要 |
| [mechanisms.csv](v41/mechanisms.csv) · [topology.csv](v41/topology.csv) | 独立资格调用的投影与 CPU 二次展开 |
| [verify.csv](v41/verify.csv) · [stream.csv](v41/stream.csv) · [probe.csv](v41/probe.csv) | 新运行库的单步验证、批次验证与堆探针 |
| [preflight_checks.csv](v41/preflight_checks.csv) · [preflight_processes.csv](v41/preflight_processes.csv) | 三个前置检查进程的数值结果与进程明细 |

从汇总追溯一次调用，可按 `suite,shape,label,level,threads,block` 找到 `job,inv,index`，再查 [原始进程目录](../raw/v41/study_v41)。`inv` 从 1 开始，`index` 从 0 开始。`stdout.log.gz` 是 Python 事件，`stderr.log.gz` 含主机阶段、链接表和固件时间，`events.log.gz` 含独立采集的设备事件。计时进程与 INFO 审计进程的日志级别不同。`receipt.json` 保留命令、时间与原始文件摘要。

`raw/v41/stream1` 是打包 API 拒绝的尝试。`check1 / stream2 / probe1` 为早一版 U 的通过记录。新主表使用 `check2 / stream3 / probe2` 对应的 U。历史 `fast`、`placement_*`、`profile_*`、`verified` 等目录保留原证据及旧口径。它们不能与 v4.1 或其他卡的调用拼接。
