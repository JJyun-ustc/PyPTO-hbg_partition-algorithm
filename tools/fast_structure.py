"""Expand final host topology evidence independently of the lowering implementation."""
from collections import Counter,defaultdict
from pathlib import Path

from evidence import ROOT,csvin,csvout,insist,rows,positive
from fast_protocol import SHORT


def check(base,suite,shape,level,observations):
    name="U" if suite=="qwen" else suite
    field=base/f"{name}-{shape}-o{level}.csv.gz"
    nodes=csvin(field)
    assert len(nodes)==int(observations["nodes"])
    closures=[]
    external=set()
    groups=defaultdict(list)
    joins=0
    blocks=0
    for j,r in enumerate(nodes):
        assert j==int(r["node"]) and j==int(r["local"])+int(r["first"])
        parents=[int(x) for x in r["parents"].split()]
        assert len(parents)==len(set(parents))
        bits=0
        for source in parents:
            assert 0<=source<j
            bits |= closures[source] | (1 << source)
            if nodes[source]["shell"]!=r["shell"]:
                assert int(nodes[source]["shell"])<int(r["shell"])
                external.add((source,int(r["group"])))
        closures.append(bits)
        groups[int(r["group"])].append(j)
        blocks+=int(r["lanes"])*int(r["blocks"])
        if r["graph"]=="1" and (j+1==len(nodes) or nodes[j+1]["shell"]!=r["shell"]):
            required=((1<<int(r["local"]))-1)<<int(r["first"])
            assert r["kind"]=="0" and required & ~bits==0
            joins+=1
    facts={k:int(observations[k]) for k in ("groups","graphs","cross","edges","single_arrivals")}
    assert joins==facts["graphs"] and len(groups)==facts["groups"]
    # In the version-aware fallback, cross counts the pre-reduction
    # obligations. Check final CSR explicitly on BOTH lowering paths.
    assert len(external)==observations["actual_cross"]
    if int(observations["templates"]):
        assert len(external)==facts["cross"]
    else:
        assert 0<=facts["cross"]-len(external)<=observations["elided"]
    total=0
    single=0
    for g,members in groups.items():
        types={(nodes[i]["parents"],nodes[i]["shell"],nodes[i]["kind"],nodes[i]["blocks"]) for i in members}
        assert len(types)==1 and len(members)==int(nodes[members[0]]["members"])
        incoming=nodes[members[0]]["parents"].split()
        total+=len(incoming)
        single+=len(incoming)==1
    assert total==facts["edges"]
    # A cross-shell delivery is counted per target group, even if several
    # of its members share that same external dependency.
    cross=Counter((int(nodes[i]["kind"]),int(nodes[groups[g][0]]["kind"])) for i,g in external)
    if suite=="bgemm_graph":
        tile,k,n,loop=map(int,shape.split("x"))
        assert k==2 and joins==n*k
        wanted=(0,1) if level==1 else (2,2)
        assert cross=={wanted:n*(k-1)}
        for i,g in external:
            a,b=nodes[i],nodes[groups[g][0]]
            assert int(a["shell"])+1==int(b["shell"]) and int(a["shell"])//k==int(b["shell"])//k
            first=int(a["first"])
            second=int(b["first"])
            assert nodes[first]["kind"]==nodes[second]["kind"]=="1"
            assert nodes[first+1]["kind"]==nodes[second+1]["kind"]=="2"
            assert closures[second+1] & 1<<(first+1)
            assert bool(closures[second] & 1<<(first+1))==(level==1)
    return dict(suite=suite,shape=shape,level=level,logical_nodes=len(nodes),groups=len(groups),joins=joins,
                edges=total,reported_cross=facts["cross"],cross_csr=len(external),single_input=single,eligible_direct=facts["single_arrivals"],
                hardware_slots_before_predicates=blocks,stored_nodes=observations["stored_nodes"],
                stored_groups=observations["stored_groups"],image_bytes=observations["image"],
                private_bytes=observations["work"],sync_cohorts=observations["sync"],
                internal_repeated=observations["internal"],unproven_internal=observations["live_in"],
                cross_classes=" ".join(f"{k[0]}->{k[1]}={v}" for k,v in sorted(cross.items())))


def run():
    base=ROOT/"raw/tests/fast/topology"
    target=ROOT/"results/fast"
    matrix=csvin(target/"r2verify/calls.csv")
    source=ROOT/"raw/fast/r2verify/001/stderr.log.gz"
    proofs=[positive(x.split("[PRG-audit]",1)[1]) for x in rows(source) if "[PRG-audit]" in x]
    for trial,proof in zip([x for x in matrix if int(x["level"])],proofs,strict=True):
        assert proof["encoded"]==int(trial["edges"])
        trial["actual_cross"]=proof["cross_csr"]
        trial["elided"]=proof["redundant"]
    observed={(r["suite"],r["shape"],int(r["level"]),int(r["threads"])):r for r in matrix}
    assert len(observed)==len(matrix)==64
    entries=[]
    for suite,shapes in SHORT.items():
        for shape in shapes:
            for l in (1,2,3):
                a,b=(observed[suite,shape,l,t] for t in [4,6])
                stable="nodes groups graphs cross actual_cross edges single_arrivals stored_nodes stored_groups sync defs".split()
                assert all(a[k]==b[k] for k in stable)
                if suite=="local" and shape!="native":
                    prior=observed[suite,"native",l,4]
                    assert all(a[k]==prior[k] for k in stable)
                    continue
                entries.append(check(base,suite,shape,l,a))
    assert len(entries)==len(list(base.glob("*.csv.gz")))==21
    csvout(target/"compiled.csv",entries)
    print("recovered",len(entries),"instantiated graphs;",sum(x["logical_nodes"] for x in entries),
          "nodes across the CPU cases;",sum(x["joins"] for x in entries),"checked joins")


if __name__=="__main__":
    run()
