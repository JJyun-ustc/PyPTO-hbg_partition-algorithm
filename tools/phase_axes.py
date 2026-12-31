"""Index the four one-variable sweeps and two additional points in the frozen BGEMM design."""
from collections import defaultdict
import argparse
from evidence import ROOT, SHAPES, csvin, csvout, insist

AXES=("tile","grid_k","groups","incore_loop")
DEFAULT=(128,2,250,4)
ORIGIN=(128,2,32,1)
AXIS_NAMES=dict(tile="Tile size",grid_k="K steps",groups="Groups",incore_loop="Tiles per kernel")


def classify(shape):
    values=tuple(map(int,shape.split("x")))
    insist(len(values)==len(AXES),shape)
    differences=[key for key,a,b in zip(AXES,values,ORIGIN) if a!=b]
    if not differences:
        return "shared_origin",list(AXES)
    if len(differences)==1:
        return "sweep",differences
    return ("official" if DEFAULT==values else "joint"),[]


def axes(items):
    result=defaultdict(list)
    for r in items:
        label,choices=classify(r["shape"])
        for axis in choices:
            result[axis].append(r)
        if not choices:
            result[label].append(r)
    for name in AXES:
        result[name].sort(key=lambda r:int(r[name]))
    return result


def design(gate):
    source=ROOT/"results"/gate
    records=csvin(source/"geometry.csv")
    seen=[]
    for row in records:
        if row["suite"]!="bgemm":
            continue
        shape=row["shape"]
        t,k,g,l=map(int,shape.split("x"))
        role,axis=classify(shape)
        shells=k*g
        flops=l*(2*t**3+t**2)
        gm=l*24*t*t
        unique=4*g*l*(2*k+1)*t*t
        insist(flops*shells==int(row["flops"]) and gm*shells==int(row["logical_bytes"]) and
               unique==int(row["distinct_tensor_bytes"]) and shells==int(row["graphs"]),shape,"geometry")
        seen.append(dict(shape=shape,role=role,axes=" ".join(axis),tile=t,grid_k=k,groups=g,incore_loop=l,
                         shells=shells,step_flops=flops,step_logical_bytes=gm,total_flops=shells*flops,
                         logical_bytes=shells*gm,distinct_tensor_bytes=unique,interface_ops_per_byte=flops/gm))
    insist([r["shape"] for r in seen]==SHAPES["bgemm_graph"] and
           SHAPES["bgemm_graph"]==SHAPES["bgemm_flat"],"axis coverage")
    series=axes(seen)
    for key in AXES:
        print(key, [r[key] for r in series[key]])
    remaining=series["official"]+series["joint"]
    insist(len(series["official"])==1 and len(remaining)+sum(len(series[k])-1 for k in AXES)+1==len(seen),
           "unaccounted points")
    print("additional points",[r["shape"] for r in remaining])
    return seen


def attach(name,gate):
    folder=ROOT/"results"/name
    index={r["shape"]:r for r in design(gate)}
    phase=csvin(folder/"phase.csv")
    controls={x["shape"]:x for x in csvin(folder/"controller.csv") if x["family"]=="bgemm"}
    interactions={x["shape"]:x for x in csvin(folder/"interaction.csv")
                  if x["family"]=="bgemm" and x["metric"]=="wall_median_ns"}
    effects={(x["shape"],x["contrast"]):x for x in csvin(folder/"paired.csv")
             if x["family"]=="bgemm" and x["metric"]=="wall_median_ns"}
    output=[]
    for row in phase:
        if row["implementation"]!="U-O3":
            continue
        shape=row["shape"]
        base=index[shape].copy()
        m=controls[shape]
        insist(int(row["shells"])==base["shells"]==float(m["graphs"]) and
               int(row["flops_per_shell"])==base["step_flops"] and
               bool(int(row["primary_sweep"]))==("incore_loop" in base["axes"].split()),shape,"phase axes")
        for key in ("wall4_ns","wall6_ns","device4_ns","device6_ns","wall4_per_shell_ns","wall6_per_shell_ns"):
            base[key]=row[key]
        for item in ("scaling_U-O3","scaling_U-O2","O2_to_O3_4T","O2_to_O3_6T","interaction","flat_to_O3_6T"):
            value=interactions[shape] if item=="interaction" else effects[shape,item]
            for key in ("ratio","lo","hi","wins","minimum","maximum","negative","interval_below_one"):
                base[item+"_"+key]=value[key]
        for key in ("avg_m","active_fraction","shell_fraction","average_changes"):
            base[key]=m[key]
        output.append(base)
    insist(len(output)==len(index)==len({r["shape"] for r in output}),"incomplete phase records")
    csvout(folder/"transition.csv",output)


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("gate")
    p.add_argument("--timed")
    args=p.parse_args()
    if args.timed:
        attach(args.timed,args.gate)
    else:
        csvout(ROOT/"results"/args.gate/"axes.csv",design(args.gate))
