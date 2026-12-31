"""Write phase tables in 01 from the same conditional witnesses; prose is reviewed separately."""
from common import *
def format_rows():
    r=matrix(read('phase_table'),['arm'])
    q=matrix(read('phase_delta'),['a','b'])
    ar='F4 C4 D4 F6 C6 D6'.split()
    def line(row,names):
        return ' | '.join(f'{float(row[c]):.3f}' for c in names.split())+' |'
    s=['三份副本逐一通过 m、s、d、w 全输出和 KV 校验。六行 Williams，每行在同一次分配中分别跑六臂，每臂独立进程 29 次，去前 5 次。共 1,044 次带稀疏相位戳的调用，保留 864 个热样本。下表按设备中位数两层选择，方案名均指计时副本。设备起点至调度首入为准备，调度末出至设备终点为退出。握手、首图为嵌套跨度，其他分项按上述边界作差。',
       '','| 臂 | 设备 | 准备 | 调度 | 退出 | 分类 | 首图跨度 | 握手跨度 | 终结 |',
       '|---|---:|---:|---:|---:|---:|---:|---:|---:|']
    for a in ar:s.append('| '+a+' | '+line(r[a,],'device setup run cleanup classify first_graph handshake handback'))
    s+=['','| 后者减前者 | init | 挂接 | 种队 | 分类 | 屏障 | 调度 | 退核 | 终结 | 余项 | 设备合计 |',
        '|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|']
    for k in [('F4','C4'),('C4','D4'),('F4','D4'),('F4','F6'),('D4','D6'),('F6','D6')]:
        s.append('| '+'→'.join(k)+' | '+line(q[k],'init attach seed classify barrier run retire handback outer device'))
    s+=['','[逐次标记与九段账本](tables/phase_calls.csv) · [进程见证](tables/phase_centers.csv) · [全样本平均](tables/phase_means.csv) · [各段独立中位](tables/phase_marginals.csv) · [按总量选择的差额](tables/phase_delta.csv)。']
    return '\n'.join(s)+'\n'
if __name__=='__main__':
    s=format_rows()
    if '--build' in sys.argv:put(ROOT/'analysis/phase_values.md',s)
    else:assert (ROOT/'analysis/phase_values.md').read_text(encoding='utf8').startswith(s)
