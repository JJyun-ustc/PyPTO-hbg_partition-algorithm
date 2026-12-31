# 分类探针对照

登记于 2026-12-30 18:26:32 UTC。全部为观察制品。ZQPH 在同步窗口内每个线程第一次接触图时输出两条 ABI 日志，实际持续时间未知，可能造成大部分约 80 µs 未解释差额。按第二轮的分类定位计划，把它做成明确的阳性对照。只允许如下五个观察器，无新的性能版本。

| 观察臂 | 父臂 | DIAG | 改动 |
|---|---|---:|---|
| ZGLO | ZKA2 | 5 | Clock outer classification operations, no inline ABI reports |
| ZGLI | ZKA2 | 6 | Same clock, record the two per-worker ABI reports in classification |
| ZGLW | ZWK | 5 | Clock outer classification operations on W2, no inline reports |
| ZGLS | ZWS2 | 5 | Clock W2 ordered S intake without inline reports |
| ZGLD | ZWM2 | 5 | Clock W2 dual materializer intake without inline reports |

每人只写自己的独立记录，结尾在已有的全部写者离场屏障后汇总。除 ZGLI 的两次 ABI 输出，测量窗内不插入日志。ZGLI 与 ZGLO 源码除 DIAG 完全相同。保留常规产品本身的输出和同步，两侧同样记录首次图定位、复用定位、入队、fan-in 扫描、直接路由、挂唤醒链和 ED 的边界。比较每次分类开始到全部分类结束的跨度、从入口到放行的跨度、在时长固定时减去内联 ABI 输出再重新寻找最长者。还比较 W2 的竞争入队、有序单方入队和双 M 不入队。时钟和编译布局也会扰动，禁止把新观察器的时间直接充作无探针生产时间。单独做 Host、制品、五输入准入后只做 m 的 L3，全部顺序如下。

- glAp3　ZGLO4 ZGLI4 ZGLI6 ZGLO6
- glBp3　ZGLI4 ZGLO6 ZGLO4 ZGLI6
- glCp3　ZGLO6 ZGLI6 ZGLI4 ZGLO4
- glDp3　ZGLI6 ZGLO4 ZGLO6 ZGLI4
- glEp3　ZGLW4 ZGLS4 ZGLW6 ZGLS6 ZGLD6
- glFp3　ZGLD6 ZGLS6 ZGLW6 ZGLS4 ZGLW4

前四行是四臂 Williams，各行内作差，最后两行只反向定位。保留全部记录，不应用热程晋级规则。
