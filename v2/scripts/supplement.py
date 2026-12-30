"""Regenerate the numerical appendix only from verified measurements."""
from common import *

def f(v,d=3):
    if v is None or v=='':return '—'
    return f'{float(v):.{d}f}'
def table(header,values):
    return '\n'.join(['| '+' | '.join(header.split())+' |','|'+('---|'*len(header.split()))]+
          ['| '+' | '.join(map(str,row))+' |' for row in values])+'\n'
def rtable(header,path,keys,ok=lambda x:True,d=3):
    def one(k,x):
        col,_,digits=k.partition(':')
        raw=x.get(col)
        if digits=='s':return raw
        return f(raw,int(digits or d))
    return table(header,[[one(k,x) for k in keys.split()] for x in rows(path) if ok(x)])

def render():
    out=[]
    def heading(title,body):out.extend(['## '+title,body])
    out.extend(['# 实验数据附表',
        '所有表由对应 CSV 自动生成。带负号的节省表示回退。C 和 F 是本次重建的独立对照。p 为六轮正式实验，a 为消融，s 与 d 为两个补充输入，x 为迭代筛查。末尾数字是当轮 D 版本。例 D1 的一次主实验里标签 D6 表示 D1 采用 6 个 AI CPU 线程。D0D6 表示强制使用对应旧版的 6T。'])
    heading('01　无泳道调用','时延为毫秒。设备中位为各进程热中位数的中位，进程尾为各进程 P95 的中位，合池尾为汇总所有热调用后取 P95。完整时间为原生 chip.run。首次值额外包含冷路径。')
    out.append(rtable('组 配置 进程 热调用 设备中位 进程尾 合池尾 token/s 完整中位 完整合池尾 热绑定 首次绑定 首次完整',
       'groups','family:s label:s n_proc:0 hot_samples:0 dev_p50 dev_p95 dev_pooled_p95 tps:2 wall_p50 wall_pooled_p95 bind_p50 bind_first wall_first'))
    heading('02　逐轮节省','百分比逐对计算后再汇总。下表保留所有组，端到端列仍在同卡分配内配对。胜数为严格大于 0 的次数。')
    arr=rows('pairs')
    data=[]
    for r in rows('contrasts'):
        vals=[x for x in arr if all(x[k]==r[k] for k in ['family','base','candidate'])]
        assert len(vals)==int(r['n'])
        data.append([r['family'],r['base'],r['candidate'],' / '.join(f(x['dev_p50_pct']) for x in vals),
                     f(r['dev_p50_pct']),r['dev_p50_wins']+'/'+r['n'],f(r['dev_p95_pct']),f(r['wall_p50_pct'])])
    out.append(table('组 参考 候选 逐轮设备节省% 中位% 胜次 P95节省% 完整节省%',data))
    heading('03　物理核时间','每组每个配置一个带泳道的完整调用，每项是 39 个相邻 MIX 起点间隔的均值。时间单位 µs。相对差由两均值之比计算，窗口气泡率按核时汇总。')
    out.append(rtable('组 配置 I_obs L_obs 差额 相对差% MIX 全核起点散布 非MIX 换壳 Cube工作/24 气泡率% 末Down QKV尾',
       'layers_mean','tag:s label:s ii lb slack relative_pct mix mix_skew local gap c_work bubble_pooled down_last qkv_tail'))
    out.append('首、间、尾均相对非 MIX Cube 的共同窗口，以 24 核归一。可匹配、无就绪、部分不足构成同一空闲量的另一种分解。可匹配只使用父核结束这一必要条件，未验参数、发布位或真实槽。老化列是至少等待 8 µs 的可匹配子集。')
    out.append(rtable('组 配置 窗长 首 间 尾 可匹配 无就绪 部分不足 老化 首SiLU输入齐 最晚SiLU输入齐 首SiLU启动 首Down 首QKV',
       'layers_mean','tag:s label:s cube_window head inter tail win_match win_none win_partial win_aged silu_ready_first silu_ready_last silu_launch_first down_first qkv_first'))
    heading('04　执行位置','组的实际最后来源使用父核结束作为代理。若计划或实际有并列，无法确定唯一最后块，则不进入唯一配对分母。跨域字仅计算最后贡献的域可判明的组，跨域并列字另列。每项为 39 个稳态壳的平均数。')
    out.append(rtable('组 配置 非空字 计划跨域 计划歧义 观察跨域 观察歧义 可配对组 最后父异 最后S异 最后域异',
        'routes_mean','tag:s label:s words plan_cross plan_ambig seen_cross seen_ambig unique_pair different_pred different_owner different_domain'))
    out.append('下表只报可按任务唯一定位的块。不可识别的多块均进入“多块”列，改派率分母不含它们。锚边只含可识别的 Gate、Up、Down 的两个向量邻居。每项为每层均值。')
    owners=rows('owners_mean')
    moves=[]
    for (tag,label),g in groupby(owners,lambda x:(x['tag'],x['label'])):
        z=list(g)
        def sm(k,roles=None):return f(sum(float(x[k]) for x in z if roles is None or x['role'] in roles),2)
        moves.append([tag,label,sm('multi'),sm('unique'),sm('moved'),sm('cross'),sm('moved',('SiLU',)),
                    sm('moved',('DCR',)),sm('anchors'),sm('plan_cross'),sm('seen_cross')])
    out.append(table('组 配置 多块 单块 改派 跨域 SiLU改派 DCR改派 锚边 计划跨域锚边 观察跨域锚边',moves))
    heading('05　时钟与覆盖','差分按单次调用内的核号和 reg_task_id 对齐，保留负值。前两列时钟差相关指标仅用于检查对齐。末三列为同一 S 观察到最后父完成至首次子发射批次的样本，不含并列落在不同 S 的项。各图的任务粒度及构成不同。')
    out.append(rtable('组 配置 物理条目 最大ID 负可见条目 最小刻度差 共用批时间戳条目 同核共用完成条目 同S样本 同S中位µs 同S尾µs',
        'alignment','tag:s arm:s n:0 max_id:0 finish_negative:0 finish_min_ticks:0 shared_dispatch:0 shared_finish_core:0 same_n:0 same_p50 same_p95'))
    out.append('以每个 S 记录的首段开始到末段结束为各自分母，汇总各自的 µs 后再相除。P 单列。drain 内已嵌套的 prepare、publish 不重复加总。未覆盖包括轮询、未记录的空段和仪器成本。')
    out.append(rtable('组 配置 有效跨度µs 段数 丢弃 嵌套段 完成% 发射% 准备% 同启% 覆盖% 未覆盖%',
        's_aggregate','tag:s arm:s active committed:0 dropped:0 child_records:0 complete_us_pct dispatch_us_pct graph_prepare_us_pct drain_us_pct union_pct unknown_pct'))
    out.append('下表使用独立冷进程，用相同 Worker.run 外围计时，并把四个探针级别按配置和位置轮换。增量相对于同组同配置的 0 档。单位 ms。单样本，不用于版本选择。')
    out.append(rtable('组 配置 档位 设备 增量 完整 增量 Worker.run 增量','overhead','tag:s arm:s level:0 device device_extra wall wall_extra worker worker_extra'))

    heading('06　全核同步启动','逐 S 取进入 drain 至 prepare 开始、prepare、publish、publish 完成至 drain 返回的本地时间。只在记录完整时保留，按稳态 39 层与全部 S 求均值。第一段也含核状态与块号申请。后续存在准备按该 S 的整次调用中还有图准备记录计算，不表明此刻仍在准备当前壳。两种口径都不等于外部许可的纯开销。')
    out.append(rtable('组 配置 S×层 准备前µs 准备µs 发布µs 收尾µs 启动前µs 总计µs 本S后续存在准备的比例',
        'drains_mean','tag:s label:s count:0 pre_agree prep publish post_wait pre_issue duration prepare_inflight'))
    out.append('同一 L3 轨迹，按物理工作者归属 S。首末从 72 个子槽最早开始计起，最终列为该 S 有任一子槽在全局最后结束的比例，并列同时记入。')
    out.append(rtable('组 配置 S 首µs 末µs 组内跨度µs 最终比例',
        'mix_s_mean','tag:s label:s thread:0 first last intra final'))
    heading('07　程序、静态周期和图像','单个稳态模板。下表用声明的整数成本，单位为模型拍。与设备 µs 不是同一时钟。开销按本次编译记录，两个线程规模的程序和扩展都进镜像。')
    out.append(rtable('组 配置 日历 递归 资源 窗口 下界 差额','prediction',
        'tag:s label:s period:0 rec:0 res:0 window:0 lb:0 excess:0',lambda x:x['phase']=='2'))
    out.append(rtable('组 配置 点 张量 标量 图字节 IR字节 日历3 日历5 扩展3 扩展5 存储区字节 编译µs',
        'budget','tag:s label:s n:0 tensors:0 scalars:0 graph:0 ir:0 schedule3:0 schedule5:0 ext3:0 ext5:0 arena:0 compile_us',
        lambda x:x['phase']=='2'))
    out.append('下一表按序言 1、稳态 39、尾声 1 汇总，字节计。图和镜像为逐壳展开口径，存储区为 ABI 验证的预留，状态在其中复用。编译时间仅累加三个未命中的函数跨度，不重复乘层数。')
    out.append(rtable('组 配置 图 镜像 总预留 任务槽 参数 计数 头 状态 三次编译µs',
        'per_call_budget','tag:s label:s graph:0 image:0 arena:0 slots:0 args:0 counters:0 header:0 state:0 cpu_compile_sum_us'))
    heading('08　设备事件及原子探针','每个样本一整次调用。协助和跨域包括序言。扩展组和位操作覆盖 39 个稳态和 1 个尾声。绑定后到列显示组数和受影响块。时间戳只在有序样本上求和，单位为计数器刻度。空值表示未启用或无有效分母。')
    data=[]
    for x in rows('audit'):
        key='tag label round assist cross pending groups blocks late affected samples dt writes attempts requested lost'.split()
        rate='lost_pct post_ns claim_ns'.split()
        data.append([x[k] or '—' for k in key]+[f(x[k]) if int(x['blocks'] or '0') else '—' for k in rate])
    out.append(table('组 配置 次 协助 跨域 pending 组数 块 后到 影响 可用 总刻度 发布 认领 请求 失位 失位% 发布ns/块 认领ns/块',data))

    heading('09　Host 微基准','U1 与 U2 均在无卡队列执行。表中各列分别取去首次后的中位数。多线程有竞争，线程数是工作者数量。保留最初测试与修正测试驱动后的完整复测。')
    out.append(rtable('作业 模式 相位 S n 轮 IR(ns) 调度(ns) 核验(ns) 编码(ns) 扩展(ns) 合计(ms) 编码前B 最终B',
        'host_median','tag:s mode:s phase:0 S:0 n:0 count:0 ir_ns:1 sched_ns:1 verify_ns:1 encode_ns:1 release_ns:1 net_ms bytes_pre:0 bytes:0'))
    out.append(rtable('作业 矩阵 轮 n 参考 新值 ms','replay_median','tag:s path:s count:0 n:0 old:0 new:0 ms'))
    out.append(rtable('作业 S 组宽 字宽 轮 每块ns 发布 计数 认领 失位 失位%',
        'atomic_median','tag:s workers:0 group:0 width:0 count:0 perblock posts:1 counter_ops:1 claims:1 lost:1 contention'))
    heading('10　数值重算','直接对 C 的位一致率排除 C 固定样本与自身的比较。最大值为 BF16 还原后绝对误差。所有比较均额外逐元素检查容差。')
    out.append(rtable('版本 输入 配置 张量 次 位一致率% 最低% 最高% 最大差-C 最大差-Torch',
         'accuracy_nonself','build:s shape:s arm:s tensor:s passes:0 pct min_pct max_pct max_c:7 max_golden:7'))
    heading('11　首次至第 105 次的累计成本','补充统计，保留前五次调用，未进入设备接受条件。正数为参考用时减去候选用时。六组分别求和后再取中位。每列独立取中位，故分量不可直接相加。曾领先包含从第 1 次至任意前缀的累计收益为正，期末胜数使用全部 105 次。')
    out.append(rtable('组 参考 候选 首次完整ms 后100完整ms 累计完整ms 累计完整% 曾领先 期末胜 设备累计ms 绑定累计ms',
        'break_even_summary','family:s base:s candidate:s wall_first wall_hot100 wall_total wall_pct wall_any_wins:0 wall_total_wins:0 device_total bind_total'))
    out.append('热调用合池尾部，含最慢完整调用的位置、当次设备和当次绑定，单位 ms。绑定超 1 ms 是描述性计数，所有慢调用仍在统计中。')
    out.append(rtable('组 配置 热调用 绑定超1ms 完整P99 完整最慢 最慢作业 调用号 当次设备 当次绑定',
        'host_tail','family:s label:s n:0 over1ms:0 wall_p99 wall_max worst_tag:s worst_inv:0 same_device same_bind'))
    heading('12　按最终发射线程拆分','事后分析。对固定轨迹积分，取 24 核归一的 µs。按最终执行核反查 S。前为首个 DCR 核结束之前，后包括结束以后的部分。此时不保证调度器已经观察到该事件。')
    out.append(rtable('组 配置 窗口 长度 空闲 同S 同域新增 跨域新增 未匹配 总匹配',
        'issuer_mean','tag:s label:s part:s span idle owner domain_extra global_extra insufficient match'))
    heading('13　纯同一调度线程与模型刻度','原先同 S 端点口径仍需在不同 S 上选首末点。下表只保留本任务和直接父任务全部物理记录都属于同一 S 的项。时间从最后一次父项调度完成记录，到第一批子项派发记录。不能拆出忙碌等待与其他排队。单位 µs。')
    out.append(rtable('组 配置 样本 中位 P95 负差',
        'alignment','tag:s label:s strict_n:0 strict_p50 strict_p95 strict_negative:0'))
    out.append('下表让 1 模型拍在数值上暂取 1 µs，残差只用于拒绝这项简单标定。静态下界、日历周期为模型拍，实测间隔和冻结下界为 µs。两种下界对应不同问题。')
    out.append(rtable('组 配置 静态下界 日历周期 冻结下界 实测间隔 II减日历',
        'calibration','tag:s label:s lb_plan:0 calendar:0 lb_frozen i_obs residual'))
    return '\n\n'.join(out)+'\n'
if __name__=='__main__':
    dst=OUT/'appendix.md'
    dst.write_text(render(),encoding='utf-8',newline='\n')
    print('Wrote',dst)
