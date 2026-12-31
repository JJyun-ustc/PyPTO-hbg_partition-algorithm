# Gate 1 首轮答辩

初稿 SHA-256 为 `d7a5a4f482eaec1c6bf8eb48e174aec43f00eab0d28d9a203e714dc62a608b65`。复审稿为 `318a6b117d2642ef23f367c9fc2864ed3fac7109aa85741f1925d97e97cd6167`。

## P1-01　计数归属

接受。原表把两条路径累积到同一个线程计数器的两个量误标为 release 独占。逐行核对两处写入和统一汇出后做了四项实质修改。

1. [operations.py](../analysis/operations.py) 把字段改为 `all_assist_blocks` 和 `all_retries`。在每次调用核对序言 mode=0、words=0、local=25，检查带 release 各相标志与 16245 块。新增 [v2_ops_scope.csv](../tables/v2_ops_scope.csv) 给每个字段标注数据源和口径，适用于逐次和中位表。
2. 对 G6 第三次 `lost=0, all_retries=2, all_assist_blocks=3` 及 M6 三次 3、2、2 块做回归断言。保留 14 和 266 位、8505 和 10282 次、3982 和 5205 字及累计线程时间。混合 miss 不作为位图精确失败率的分子。
3. [scopes.py](../analysis/scopes.py) 按每次 lost 与每次可见的容量上界推导区间，再利用中位单调性。D4、D6 位图未全得次数的中位分别在 [2,11]、[54,163]，协助块分别在 [113,138]、[489,514]。还保留普通路径自身可能范围，包括未启用尾协助的负对照。见 [counter_scopes.csv](../tables/counter_scopes.csv) 和 [counter_bounds.csv](../tables/counter_bounds.csv)。
4. 同步修改 §4.1 中的显式计数行名 与 H05 原始阅读卡、合并索引和渲染文本。H05 仅使用 release 专用字段量化冲突，单次委托的净收益需要另测。

## 三项非阻断意见

- §3.3 明确共用发布戳，不能辨认顺序写入与实际可见时间。§4.1 明确均价计算和循环、寻址支出。
- §4.2 的原归组仍按最终执行者。另实现 [owners.py](../analysis/owners.py)，给出按票序与逆序的两个例子，并对所有可能的多块双射求逐时段保守外界。l1core2、l1ab2 后缀约为 [0.079,0.614] 和 [0.122,0.770] µs。评审举出的 0.200、0.316 均在界内。未知真实物理编号对应关系时无法声称任何一个例子唯一正确。逐层断言原归组与旧积分一致。
- §8.2 将中位分量相减统一到未舍入精度，P 残差为 −36.51475 µs。另以 [weight_work.csv](../tables/weight_work.csv) 补充同工作量的 Cube 服务占比。只做逻辑工作量归一化，不推断 HBM 硬件带宽。

申请仅复核阶段一、二。此时尚未启动阶段三。