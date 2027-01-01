"""Standalone gate explorer. All timings and comparisons come from signed attempts."""
from html import escape
from html.parser import HTMLParser
import json
import sys

from fast_tables import OUT, LABELS, RULES, name, label, SCENES, ARMS
from evidence import ROOT, csvin, insist

CSS="""
:root { color-scheme: light; --dark:#102f44; --muted:#496071; --teal:#006b60;
--rule:#d4dfe5; --brick:#a73920; --soft:#eff5f6; }
* {box-sizing:border-box} body {margin:0;background:#f5f8f9;color:var(--dark);
font:15px/1.55 system-ui,"Microsoft YaHei",sans-serif; font-variant-numeric:tabular-nums}
a {color:#125c8b;text-underline-offset:4px} a:hover {color:var(--teal)}
header {background:var(--dark);color:white;padding:24px 0 26px;border-top:5px solid #3eae9c}
main,header>div {margin:auto;max-width:1450px;padding:0 3%}
small {font-size:13px} header small {letter-spacing:.11em;color:#a7e0dc}
h1 {margin:6px 0 7px;font-weight:650;font-size:clamp(22px,3.5vw,33px)}
header p {margin:0;max-width:88ch;color:#dbe8ef} p {max-width:97ch;margin:12px 0}
nav {display:flex;align-items:center;flex-wrap:wrap;gap:12px 24px;margin:18px 0}
nav label {display:flex;gap:10px;align-items:center} select,button {font:inherit;color:var(--dark);
background:white;border:1px solid #a3b5c1;border-radius:6px;padding:6px 12px}
input {accent-color:var(--teal);width:17px;height:17px} select,button,summary {cursor:pointer}
button:hover {background:var(--soft)} :focus-visible {outline:3px solid #107b9e;outline-offset:3px}
.card,details {background:white;margin:15px 0;border:1px solid var(--rule);border-radius:11px;overflow:hidden}
.head,summary {padding:17px 20px} h2 {font-size:19px;margin:0 0 5px} .head p{margin:2px 0}
summary {font-weight:650;font-size:16px} details[open] summary {border-bottom:1px solid var(--rule)}
.summary {display:flex;gap:12px;align-items:center;flex-wrap:wrap}
.summary span {border-radius:5px;font-weight:600;padding:5px 10px;background:#eff4f7}
.summary .bad,.bad {color:var(--brick);background:#fceee7}.summary .good,.good {color:var(--teal);background:#e4f3ee}
.muted,small {color:var(--muted)}.scroll {overflow:auto;max-height:70vh}table {width:100%;border-collapse:separate;
border-spacing:0;white-space:nowrap;font-size:14px}td,th {padding:10px 14px;border-bottom:1px solid #e4ebef;text-align:right}
th {background:#edf3f6;color:#355065;font-size:13px;position:sticky;top:0;z-index:2}
td:first-child,th:first-child {text-align:left;position:sticky;left:0;z-index:1;background:#f9fbfc;font-weight:600}
th:first-child {background:#edf3f6;z-index:3} tr:hover td {box-shadow:inset 0 0 0 100px #3d74920c}
td+td {border-left:1px solid #fff} td small {display:block;font-size:12px;color:inherit} .links{display:flex;
flex-wrap:wrap;gap:10px 24px;padding:12px 20px 16px;font-size:14px}.status {padding:0 20px 12px}
footer {margin:20px 0 45px;color:var(--muted)}.notice {margin:1em 0;padding-left:16px;border-left:3px solid var(--brick)}
[hidden]{display:none!important} @media(max-width:620px){ .head,summary{padding:12px}td,th {padding:8px}
nav{gap:10px}body {font-size:14px}}@media print{nav{display:none}.scroll{overflow:visible;max-height:none}details{break-inside:avoid}}
"""

JS="""
const $=id=>document.getElementById(id);
const rounds=Array.from(document.querySelectorAll('section[data-series]'));
function update() {
  const chosen=$('campaign').value, key=$('metric').value, filter=$('filter').value;
  rounds.forEach(box=>{
    box.hidden=chosen!=='all' && chosen!==box.dataset.series;
    if(box.hidden) return;
    const failOnly=$('bad').checked;
    box.querySelectorAll('tbody tr').forEach(row=>{
      row.hidden=(filter!=='all' && filter!==row.dataset.family) || (failOnly && row.dataset.failed!=='1');
    });
    box.querySelectorAll('[data-measures]').forEach(cell=>{
      const metrics=JSON.parse(cell.dataset.measures);
      const [value,base]=metrics[key];
      const pct=(value/base-1)*100;
      const content=value.toFixed(4);
      let hint=cell.dataset.level==='0'?'同预算基准':((pct>=0?'+':'')+pct.toFixed(2)+'%');
      cell.textContent=content;
      const sub=document.createElement('small'); sub.textContent=hint; cell.append(sub);
      cell.className=cell.dataset.level==='0'?'':pct<0?'good':pct>0?'bad':'';
    });
    box.querySelector('.unit').textContent=$('metric').selectedOptions[0].textContent+' · ms';
    box.querySelectorAll('.scroll').forEach(area=>{
      const empty=!Array.from(area.querySelectorAll('tbody tr')).some(r=>!r.hidden);
      area.nextElementSibling.hidden=!empty;
    });
  });
}
function reset() {
  $('campaign').value=rounds[rounds.length-1].dataset.series;
  $('metric').value='wall_ms';$('filter').value='all';$('bad').checked=false;update();
}
document.querySelectorAll('select,input').forEach(x=>x.addEventListener('change',update));
$('reset').addEventListener('click',reset);
reset();
"""


def grid(titles,rows):
    heading="".join("<th scope='col'>"+escape(s)+"</th>" for s in titles)
    return ('<div class="scroll"><table><thead><tr>'+heading+'</tr></thead><tbody>'+''.join(rows)+
            '</tbody></table></div><p hidden class="status">当前筛选没有匹配行。</p>')


def tr(suite,failed,content):
    return f'<tr data-family="{suite}" data-failed="{int(failed)}">'+content+'</tr>'


def cells(values):
    return "".join("<td>"+escape(str(v))+"</td>" for v in values)


METRICS={"wall_ms":"稳态 wall 中位数","device_ms":"设备中位数","bind_ms":"热 bind 中位数",
         "wall_mean_ms":"稳态 wall 均值","wall_p99_ms":"稳态 wall P99","cold_ms":"首次 wall","cold_bind_ms":"首次 bind"}

def section(tag,number):
    folder=OUT/tag
    spec=json.loads((ROOT/"raw/fast"/tag/"design.json").read_text())
    result=json.loads((folder/"decision.json").read_text())
    data=csvin(folder/"cells.csv")
    rules=csvin(folder/"thresholds.csv")
    failed=[r for r in rules if not int(r['passed'])]
    bad={(r['suite'],r['shape'],r['level'],r['threads']) for r in failed}
    idx={(r['suite'],r['shape'],int(r['level']),int(r['threads'])):r for r in data if r['label']=='U'}
    assert len(data)==66 and len(idx)==64 and len(rules)==82
    summaries=[]
    for s,x in SCENES:
        output=cells([name(s,x)])
        for l,t in ARMS:
            r,ref=idx[s,x,l,t],idx[s,x,0,t]
            meta={k:[float(r[k]), float(ref[k])] for k in METRICS}
            val,base=meta["wall_ms"]
            tagclass=('good' if val<base else 'bad') if l else ''
            output+=f'<td class="{tagclass}" data-level="{l}" data-measures=\'{json.dumps(meta)}\'>{val:.4f}</td>'
        summaries.append(tr(s,any(k[:2]==(s,x) for k in bad),output))
    table=grid(["输入"]+[f"O{l} · {t}T" for l,t in ARMS],summaries)
    flags=[]
    for r in failed:
        value=float(r.get('value_ms') or r['value_ratio'])
        bound=float(r.get('bound_ms') or r['bound_ratio'])
        flags.append(tr(r['suite'],True,cells([name(r['suite'],r['shape']),RULES[r['test']],
                        'O'+r['level']+'-'+r['threads']+'T' if r['threads'] else '比值',
                        f"{value:.5f}",r["op"]+f" {bound:.5f}"])))
    misses=grid(["输入","判据","条件","实测","要求"],flags)
    details=[]
    for r in data:
        s,x=r['suite'],r['shape']
        issue=r['label']=='U' and (s,x,r['level'],r['threads']) in bad
        line=cells([name(s,x),("U-" if r['label']=='U' else "历史 ")+label(r),r['first_inv']]+
                   [f"{float(r[k]):.4f}" for k in ("cold_ms","cold_bind_ms","bind_ms","wall_ms","wall_mean_ms",
                                                  "wall_p99_ms","device_ms")])
        receipt=f'../../raw/fast/{tag}/{int(r["job"]):03d}/receipt.json'
        details.append(tr(s,issue,line+f'<td><a href="{receipt}">{int(r["job"]):03d}</a></td>'))
    detail=grid(["输入","条件","调用号","首次 wall","首次 bind","热 bind","中位数","均值","P99","设备","回执"],details)
    title="重构首版" if not number else f"第 {number} 轮修正"
    verdict="通过" if result['passed'] else f"未过线 · {len(failed)} / {len(rules)} 项未通过"
    intro=f'<span class="{"good" if result["passed"] else "bad"}">{verdict}</span>'
    intro+=f'<span>{spec["base"][:9]}</span><span>{result["invocations"]:,} 次调用</span>'
    intro+=f'<span>{result["checks"]} 项末次比较</span><span>占卡 {result["elapsed_s"]:.1f} s</span>'
    out=[f'<section data-series="{tag}"><div class="card"><div class="head"><h2>{title} · {tag}</h2>',
         '<div class="summary">'+intro+'</div></div><div class="status"><b class="unit">稳态 wall 中位数 · ms</b>',
         '　<span class="muted">同预算较 O0 的耗时变化，负数更快。颜色不代表门槛是否通过。</span></div>',
         table,'<div class="links">']
    for k,file in [("全表","tables.md"),("逐格","cells.csv"),("跨级与扩展","ratios.csv"),
                   ("嵌套时钟","spans.csv"),("逐次时长","gaps.svg"),("跨钟区间","clock-localization.csv"),
                   ("每次调用","calls.csv"),("输出","checks.csv"),
                   ("判据","thresholds.csv"),("运行清单","processes.csv")]:
        out.append(f'<a href="{tag}/{file}">{k}</a>')
    out.extend(['</div></div>',f'<details open><summary>{title}的未过线项</summary>{misses}</details>',
                f'<details><summary>逐臂时长与原始回执 · 全部指标单位为 ms</summary>{detail}</details></section>'])
    return "".join(out)


class Verify(HTMLParser):
    def __init__(self):
        super().__init__()
        self.measures=self.tables=self.links=0

    def handle_starttag(self,tag,attrs):
        d=dict(attrs)
        if tag=="a":
            path=(OUT/d["href"]).resolve()
            assert path.is_relative_to(ROOT) and path.exists(),d
            self.links+=1
        elif tag=="table":
            self.tables+=1
        elif tag=="td" and "data-measures" in d:
            self.measures+=1
            record=json.loads(d["data-measures"])
            assert record.keys()==METRICS.keys() and all(a>0 and b>0 for a,b in record.values())


def selector(label,identity,values):
    items="".join(f'<option value="{value}">{key}</option>' for value,key in values)
    return f'<label>{label}<select id="{identity}">{items}</select></label>'


def build(tags):
    controls=selector("试验","campaign",[(t,t) for t in tags]+[("all","全部并列")])
    controls+=selector("指标","metric",METRICS.items())
    controls+=selector("负载","filter",[("all","全部负载"),*LABELS.items()])
    sections="".join(section(t,i) for i,t in enumerate(tags))
    html=f"""<!doctype html><html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>HBG-Unified · 快速性能准入</title><style>{CSS}</style><header><div>
<small>HBG-UNIFIED　/　JIN_VER　/　ASCEND 910B2</small>
<h1>单卡快速性能准入</h1><p>切换版本与计时窗口，区分设备执行、热绑定和端到端时长。每次独占进程均有回执。O 和 F 的同轮参照在逐臂表中。</p></div></header>
<main><nav>{controls}<label><input type="checkbox" id="bad">只看失分行</label><button id="reset">复位</button></nav>
<noscript>下方为各版本稳态 wall 中位数。开启本地脚本可切换窗口和筛选。</noscript>
{sections}<footer>1 次首次调用、3 次预热、25 次稳态。短试验的 P99 是所观测的最大值。无跨轮拼样本或挑选最优臂。<br>
<a href="../../study/fast.md">登记与判据</a>　<a href="ledger.csv">占卡明细</a>　<a href="../../03_Official_Workloads_910B2_Evaluation.md">实证报告</a></footer></main>
<script>{JS}</script></html>"""
    check=Verify()
    check.feed(html)
    assert check.measures==64*len(tags) and check.tables==3*len(tags)
    (OUT/"index.html").write_text(html,encoding="utf-8")
    print(check.measures,"interactive cells",check.tables,"tables",check.links,"local links")


if __name__=="__main__":
    build(sys.argv[1:])
