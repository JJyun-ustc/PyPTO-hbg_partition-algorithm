"""Check the source spans around submissions, explicit fences and predicates."""
from collections import Counter, defaultdict
import hashlib
import json
from pathlib import Path
import re

from evidence import ROOT, csvout, sha, insist

BASE = ROOT/"simpler/examples/a2a3/host_build_graph"
UNITS = ROOT/"workloads"
CALL = re.compile(r"\b(rt_submit_(?:aic_task|aiv_task|task|dummy_task)|"
                  r"\w+\.set_(?:dependencies|predicate))\s*\(([^;]+)\)\s*;",re.S)


def body(source,name):
    start=source.index("void "+name+"(")
    stop=source.index("\n}",start)+2
    return source[start:stop]


def events(source):
    for m in CALL.finditer(source):
        yield m[1], re.sub(r"\s+","",m[2]), source.count("\n",0,m.start())+1


def audit():
    census, spans = [],[]
    ds=BASE/"deepseek_v4_flash_decode/kernels/orchestration/decode_fwd_graph.cpp"
    pa=BASE/"paged_attention_unroll_manual_scope/kernels/orchestration/paged_attention_orch.cpp"
    bg=BASE/"benchmark_bgemm/kernels/orchestration/bgemm_orch.cpp"
    for key,upstream in (("attention_graph",pa),("bgemm_graph",bg),("stack",ds),("local",ds),("routing",ds)):
        path=UNITS/(key+".cpp")
        source=upstream.read_text()
        result=path.read_text()
        upstream_events=list(events(source))
        selected=list(events(result))
        if upstream==ds:
            meta=json.loads((UNITS/(key+".json")).read_text())
            insist(meta["sha256"]==sha(upstream),key,"source mismatch")
            for f in ["swa_attn_block","csa_attn_block"]+(["hca_attn_block"] if key=="stack" else []):
                original=body(source,f)
                subset=body(result,f)
                insist(original==subset,key,f,"changed body")
                n=Counter(kind for kind,_,_ in events(original))
                spans.append(dict(unit=key,body=f,original=source.count("\n",0,source.index(original))+1,
                                  copy=result.count("\n",0,result.index(subset))+1,lines=1+original.count("\n"),
                                  sha256=hashlib.sha256(original.encode()).hexdigest(),
                                  aic=n["rt_submit_aic_task"],aiv=n["rt_submit_aiv_task"],mixed=n["rt_submit_task"],
                                  control=n["rt_submit_dummy_task"],submits=sum(v for k,v in n.items() if k.startswith("rt_"))))
        else:
            insist([x[:2] for x in selected]==[x[:2] for x in upstream_events],key,"submission order changed")
        references=defaultdict(list)
        for kind,args,i in upstream_events:
            references[kind,args].append(i)
        counts = Counter((kind,args) for kind,args,_ in selected)
        for kind,args,j in selected:
            lines=references[kind,args]
            insist(lines and len(lines)>=counts[kind,args],key,kind,args,"new statement")
            census.append(dict(unit=key,line=j,kind=kind,args=args,
                               origin=str(upstream.relative_to(ROOT)),possible_lines=" ".join(map(str,lines))))
        print(key,len(selected),"matched submit, dependency and predicate declarations")
    csvout(ROOT/"audit/source-spans.csv",spans)
    csvout(ROOT/"audit/submissions.csv",census)


if __name__ == "__main__":
    audit()
