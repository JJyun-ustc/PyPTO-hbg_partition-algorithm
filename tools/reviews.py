"""Preserve original reviewer responses in 04 and verify the embedded text byte for byte."""
import argparse
import json
from pathlib import Path

from evidence import ROOT, insist, sha

REPORT=ROOT/"04_Adversarial_Review_Log.md"
HEADER="## 附录　独立审稿意见全文"
SOURCES=[
    ("Gate 1 A　编译与形式化安全，首审","gate1/A.md"),
    ("Gate 1 B　系统与硬件，首审","gate1/B.md"),
    ("Gate 1 A　编译与形式化安全，复审","gate1/v2/A.md"),
    ("Gate 1 B　系统与硬件，复审","gate1/v2/B.md"),
    ("Gate 2　源码与官方负载，首审","gate2/A.md"),
    ("Gate 2　源码与官方负载，复审","gate2/A2.md")]


def appendix():
    parts=[HEADER,"以下为各轮交回的原文。保留当时的版本判断和审稿人表述，事实更正与处置记录在上文。"]
    sources=SOURCES.copy()
    if json.loads((ROOT/"results/fast/r2gate/decision.json").read_text())["passed"]:
        sources.extend([("快速版　代码与实验审查","fast/code.md"),("Gate 3　统计与归因，首审","gate3/A.md")])
    for g in (2,3):
        for k in range(3 if g==2 else 2,100):
            candidate=f"gate{g}/A{k}.md"
            if not (ROOT/"reviews"/candidate).is_file():
                break
            index=next((i for i,(_,name) in enumerate(sources) if name.startswith(f"gate{g+1}/") or (g==2 and name.startswith("fast/"))),len(sources))
            sources.insert(index,(f"Gate {g}　第 {k} 轮",candidate))
    for title,name in sources:
        src=ROOT/"reviews"/name
        body=src.read_text(encoding="utf-8")
        insist(body.strip() and "</details>" not in body and HEADER not in body,src)
        parts.append(f"<details>\n<summary>{title}</summary>\n\n[原文件](reviews/{name}) · SHA256 `{sha(src)}`\n\n"+body+"\n</details>")
    return "\n\n".join(parts)+"\n",len(sources)


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--append",action="store_true")
    args=p.parse_args()
    extra,count=appendix()
    report=REPORT.read_text()
    if args.append:
        insist(HEADER not in report,"appendix already present")
        REPORT.write_text(report.rstrip()+"\n\n"+extra,encoding="utf-8")
    actual=REPORT.read_text(encoding="utf-8")
    insist(actual.count(HEADER)==1 and actual.endswith(extra),"review excerpt drift")
    print(count,"original reviewer responses in 04")
