"""Independent audit of official workload boundaries. Does not load a runtime."""
import argparse
from collections import Counter
import csv
from pathlib import Path
import re
from evidence import ROOT, csvin, csvout, insist, sha
from slices import BASE, UNITS, body


def compare_payloads():
    result = []
    stmt=re.compile(r"\b((?:params_\w+)(?:\.launch_spec)?\.\w+|rt_submit_\w+_task|alloc_tensors)\s*\(([^;]*?)\)\s*;",re.S)
    def tokens(s,mode):
        for m in stmt.finditer(s):
            if m[1].startswith("rt_submit_graph"):
                continue
            line=s.count("\n",0,m.start())+1
            raw=re.sub(r"\s+","",m[2])
            norm=raw
            if mode=="attention":
                norm=norm.replace("args.scalar(0)","scale_value")
                norm=norm.replace("args.scalar(1+bn/N_UNROLL)","b_idx*block_num+bn")
            yield (m[1],norm,raw,line)
    for key, ref in [("attention","paged_attention_unroll_manual_scope/kernels/orchestration/paged_attention_orch.cpp"),
                     ("bgemm","benchmark_bgemm/kernels/orchestration/bgemm_orch.cpp")]:
        upstream=(BASE/ref).read_text()
        graph=(UNITS/(key+"_graph.cpp")).read_text()
        if key=="attention":
            insist(graph.count("boundary.add_scalar(scale_value)")==1 and
                   graph.count("boundary.add_scalar(b_idx * block_num + bn)")==1 and
                   graph.count("args.scalar(1 + bn / N_UNROLL)")==2,key,"scalar interface changed")
        flat=list(tokens(upstream,key))
        cut=list(tokens(graph,key))
        insist(flat and [f[:2] for f in flat]==[c[:2] for c in cut],key,"changed arguments or order")
        for i,(f,c) in enumerate(zip(flat,cut),1):
            result.append(dict(operator=key,ordinal=i,origin_line=f[-1],graph_line=c[-1],
                               method=f[0],origin_arguments=f[2],graph_arguments=c[2],equal=f[:2]==c[:2]))
    return result


def stack_census():
    code=(UNITS/"stack.cpp").read_text()
    call=re.compile(r"\b(rt_submit_aic_task|rt_submit_aiv_task|rt_submit_task|rt_submit_dummy_task|alloc_tensors)\(")
    loop=re.compile(r"for \(int64_t (g_inline\w+) = 0; \1 < (\d+); \1 \+= 1\) \{(.*?)\n            \}",re.S)
    outer=body(code,"aicpu_orchestration_entry")
    repeat=int(re.search(r"for \(int64_t (loop_i_inline\w+) = 0; \1 < (\d+);",outer)[2])
    # Upstream invokes two distinct sliding-window layers, one pair in
    # each iteration and the final compressed sparse attention layer.
    insist(outer.count("rt_submit_graph(&swa_attn_block")==2 and
           outer.count("submit_csa_attn_block(")==2 and
           outer.count("submit_hca_attn_block(")==1,"changed layer schedule")
    for name,weight in [("swa_attn_block",2),("csa_attn_block",repeat+1),
                        ("hca_attn_block",repeat),("aicpu_orchestration_entry",1)]:
        text=body(code,name)
        sites=Counter(call.findall(text))
        total=sites.copy()
        for m in loop.finditer(text):
            for k,n in Counter(call.findall(m[3])).items():
                total[k]+=(int(m[2])-1)*n
        kernels=total["rt_submit_aic_task"]+total["rt_submit_aiv_task"]+total["rt_submit_task"]
        control=total["rt_submit_dummy_task"]
        reserved=total["alloc_tensors"]
        joins=int(name!="aicpu_orchestration_entry")
        extra=0
        for m in re.finditer(r"MixedKernels \w+ = \{([^}]+)\}",text):
            extra+=m[1].count(",")
        insist(len(re.findall(r"MixedKernels \w+ =",text))==total["rt_submit_task"],name,"unknown MIX")
        yield dict(body=name,layers=weight,submission_sites=sites.total()-sites["alloc_tensors"],
                   kernels=kernels,phase_fences=control,alloc_tensors=reserved,joins=joins,
                   graph_nodes=weight*(kernels+control+reserved+joins),lane_calls=weight*(kernels+extra))


def verify(workload, expected):
    selected=[r for r in csvin(ROOT/"results"/workload/"validation.csv")
              if r["suite"]=="stack" and int(r["level"])]
    for row in selected:
        insist(int(row["nodes"])==sum(r["graph_nodes"] for r in expected),"unexplained nodes")
        if row["hit"]=="0":
            insist(int(row["lanes"])==sum(r["lane_calls"] for r in expected),"lane count")
        insist(int(row["graphs"])==sum(r["layers"]*r["joins"] for r in expected),"instance count")
    insist(len(selected)==12,"incomplete stack")
    print("validated expanded stack against the twelve PRG calls")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--matrix")
    args=p.parse_args()
    operations=compare_payloads()
    census=list(stack_census())
    csvout(ROOT/"audit/argument-order.csv",operations)
    csvout(ROOT/"audit/stack-census.csv",census)
    print("verified",len(operations),"argument and submission records")
    if args.matrix:
        verify(args.matrix,census)
