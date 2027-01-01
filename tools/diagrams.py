"""Illustrate the admitted operator and target using counted links from the gate."""
import argparse
from pathlib import Path
from evidence import ROOT, csvin, insist
from ink import Sheet, INK, MUTED, TEAL, TEAL_L, ORANGE, ORANGE_L, BLUE, BLUE_L, GRAY, GRID, WHITE


def dependency(source, dest):
    # This is the official parameter point. Re-check every level and budget
    # against the compiled record, rather than applying the formula to a sketch.
    point="128x2x250x4"
    t,k,g,loop=map(int,point.split("x"))
    measured=[r for r in csvin(source/"structure.csv") if r["suite"]=="bgemm_graph" and r["shape"]==point]
    insist(len(measured)==6,point,"missing structure")
    counts={}
    for r in measured:
        level=int(r["level"])
        value=int(r["cross_csr"])
        insist(value==(1+int(level==1))*g*(k-1) and int(r["graphs"])==g*k,
               point,level,"cross-step check")
        counts[level]=value
    title="Ordering a shared C tile across two K steps"
    fig=Sheet(1320,584,title,"The original ADD ordering survives while the next GEMM is decoupled. "
              "Each diagram shows one group. The caption counts CSR edges over all groups.")
    fig.text(40,51,title,32,INK,700)
    fig.text(40,84,f"Official BGEMM    /    tile {t}    /    grid_k {k}    /    {g} groups    /    incore_loop {loop}",19,MUTED)
    for left,level in [(40,1),(674,2)]:
        old=level==1
        label="U-O1" if old else "U-O2 and U-O3"
        shade,light=(ORANGE,ORANGE_L) if old else (TEAL,TEAL_L)
        fig.rect(left,112,606,382,WHITE,GRID,12,1.3)
        fig.rect(left+1,113,604,6,shade,radius=2)
        fig.text(left+24,154,label,22,shade,700)
        fig.text(left+24,181,"Completion of the previous shell" if old else "Only conflicting C updates are ordered",18,MUTED)
        for step,top in [(0,209),(1,353)]:
            fig.text(left+20,top+32,"K"+str(step),16,MUTED,700)
            fig.badge(left+62,top,144,54,"GEMM_TILE",BLUE_L,BLUE)
            fig.badge(left+258,top,146,54,"TILE_ADD",light,shade)
            fig.badge(left+458,top,122,54,"Join "+str(step),GRAY,MUTED)
            for a,b in [(206,258),(404,458)]:
                fig.arrow([(left+a+5,top+27),(left+b-6,top+27)])
        if old:
            fig.arrow([(left+504,268),(left+504,292),(left+134,292),(left+134,347)],shade,3)
            fig.arrow([(left+540,268),(left+540,321),(left+331,321),(left+331,347)],shade,3)
        else:
            fig.arrow([(left+331,268),(left+331,347)],shade,3)
            fig.text(left+352,315,"INOUT on C",17,shade,700)
            fig.text(left+134,315,"No wait on C",17,BLUE,700,"middle")
        fig.line(left+22,433,left+584,433,GRID)
        fig.text(left+24,469,f'{counts[level]:,} cross-shell CSR edges',20,INK,700)
        fig.text(left+579,469,"2 g (k - 1)" if old else "g (k - 1)",19,shade,700,"end")
    fig.text(40,535,"Each panel shows one group. Edge counts cover all groups and both thread budgets give the same result.",17,MUTED)
    fig.text(40,563,"Arrows express ordering, not durations. Within-shell transitive edges are omitted. Actual starts also require resources.",17,MUTED)
    fig.save(dest/"inout.svg")


def architecture(source,dest):
    data=[r for r in csvin(source/"validation.csv") if r["label"]=="U" and r["level"]=="3"]
    devices={(r["cubes"],r["vectors"],r["owners"]) for r in data}
    insist(len(devices)==1,"figure requires one device")
    c,v,k=map(int,next(iter(devices)))
    budgets=sorted({int(r["threads"]) for r in data})
    def assignment(t):
        options={x["cpu_list"] for x in data if int(x["threads"])==t}
        insist(len(options)==1,"different affinities in one budget")
        ids=next(iter(options)).split()
        return ids[:k],ids[k:-1],ids[-1]
    schedules=[assignment(t) for t in budgets]
    insist(len(budgets)==2 and schedules[0][0]==schedules[1][0] and schedules[0][-1]==schedules[1][-1],
           "stationary roles")
    s,low,p=schedules[0]
    high=schedules[1][1]
    title="One release graph, four lowering passes"
    fig=Sheet(1320,744,title,"The input comes from official tasks, boundary records and actual device resources. "
              "The linked image, scheduler partitions and activity counters have one common contract.")
    fig.text(40,49,title,31,INK,700)
    fig.text(1278,47,"HBG-Unified   /   PRG-IR",19,TEAL,700,"end")
    fig.line(40,72,1280,72)
    fig.badge(40,98,290,53,"Recorded tasks and graphs",BLUE_L,BLUE,18)
    fig.badge(990,98,290,53,"Measured resource limits",BLUE_L,BLUE,18)
    fig.arrow([(338,125),(398,125)],BLUE,2.5)
    fig.arrow([(982,125),(922,125)],BLUE,2.5)
    fig.rect(406,91,508,68,INK,radius=8)
    fig.text(660,119,"Parameterized and predicated release graph",20,WHITE,700,"middle")
    fig.text(660,144,"Views, guards, mandatory order, resource demand",16,WHITE,400,"middle")
    fig.path([(660,159),(660,188),(186,188)],MUTED,2)
    fig.arrow([(186,188),(186,216)],MUTED)
    passes=[
        ("01","Prove ordering","Check identity and leases","Find conflicting byte ranges"),
        ("02","Lower predicates","Preserve guard operands","Retire skipped members"),
        ("03","Plan release sets","Fit groups to capacity","Route blocks to owners"),
        ("04","Link the image","Relocate definitions","Reserve reader workspaces")]
    for i,(num,name,line1,line2) in enumerate(passes):
        x=40+316*i
        fig.rect(x,222,292,119,GRAY,GRID,8)
        fig.text(x+18,256,num,18,TEAL,700)
        fig.text(x+56,256,name,20,INK,700)
        fig.text(x+18,289,line1,17,MUTED)
        fig.text(x+18,315,line2,17,MUTED)
        if i!=3:
            fig.arrow([(x+296,281),(x+312,281)],TEAL,2,8)
    fig.arrow([(1134,344),(1134,376),(660,376),(660,403)],TEAL,2.4)
    fig.text(40,386,"Execution on the audited device",23,INK,700)
    fig.rect(40,412,1240,224,WHITE,GRID,10,1.4)
    fig.text(70,450,f"{c} AIC + {v} AIV",21,INK,700)
    fig.text(70,481,f"K = {k} disjoint owners",18,MUTED)
    fig.text(70,510,"S publishes to its own cores.",17,MUTED)
    fig.text(70,538,"P checks completion and order.",17,MUTED)
    fig.text(70,566,"M may prepare upcoming graphs.",17,MUTED)
    fig.text(70,594,"S can prepare when idle.",17,MUTED)
    fig.line(368,439,368,611)
    columns=[(509,"Owner threads",BLUE,BLUE_L),(795,"Resolver",TEAL,TEAL_L),(1081,"Candidates",ORANGE,ORANGE_L)]
    for x,name,color,_ in columns:
        fig.text(x,451,name,19,color,700,"middle")
    for i,(budget,(own,extra,parser)) in enumerate(zip(budgets,schedules)):
        y=471+i*75
        for (center,_,color,light),label in zip(columns,
              [f'S   CPU {", ".join(own)}',f'P   CPU {parser}',f'M   CPU {", ".join(extra)}' if extra else "No spare worker"]):
            fig.badge(center-113,y,226,51,label,light,color,18)
        fig.arrow([(676,y+25),(630,y+25)],TEAL,2)
        if extra:
            fig.arrow([(914,y+25),(960,y+25)],ORANGE,2)
        fig.text(1260,y+32,f"{budget}T",18,INK,700,"end")
    fig.text(40,682,"U-O3 keeps the same dispatch and resolution CPUs at both budgets on this host.",19,TEAL,700)
    fig.text(40,713,"The resolver authorizes M from estimated exposed preparation time. A candidate may poll without claiming work.",17,MUTED)
    fig.save(dest/"architecture.svg")


def routing(source,dest):
    """Display the actual per-expert receive counts. Zeros remain visible."""
    routes=csvin(source/"routes.csv")
    n,={len(r["distribution"].split()) for r in routes}
    sites,={int(r["task_sites_per_expert"]) for r in routes}
    pitch=800/n
    left=170
    columns=(1044,1150,1262)
    title="The local expert count and the routed row count differ"
    height=241+len(routes)*48
    fig=Sheet(1320,height,title,"Each column is a local expert. A nonzero entry enables all the guarded "
              "tasks on that tile. Native is the captured local route, the other rows vary its payload mapping.")
    fig.text(40,49,title,30,INK,700)
    fig.text(40,83,f"DeepSeek-V4 Flash    /    rank 0    /    {n} local experts    /    {sites} predicate sites per expert",18,MUTED)
    fig.line(40,105,1280,105)
    fig.text(42,138,"Input",17,MUTED,700)
    for index in range(n):
        if index%4==0 or index==n-1:
            fig.text(left+(index+.5)*pitch,139,index,15,MUTED,400,"middle")
    for x,label in zip(columns,("Experts","Rows","Skipped")):
        fig.text(x,138,label,17,MUTED,700,"end")
    for i,r in enumerate(routes):
        counts=list(map(int,r["distribution"].split()))
        active=sum(x>0 for x in counts)
        skipped=(len(counts)-active)*sites
        insist(active==int(r["active"]) and sum(counts)==int(r["rows"]) and
               skipped==int(r["skipped"]) and skipped+int(r["passed"])==int(r["predicates"]),
               r["shape"],"route geometry")
        top=154+i*48
        native=r["shape"]=="native"
        shade=TEAL if native else BLUE
        if native:
            fig.rect(31,top-6,1258,45,TEAL_L,radius=7)
        fig.text(42,top+23,"Native" if native else "Target "+r["shape"],17,shade,700)
        for j,value in enumerate(counts):
            x=left+j*pitch
            fig.rect(x+1,top,pitch-2,32,shade if value else GRAY,radius=3)
            if value:
                fig.text(x+.5*pitch,top+22,value,16,WHITE,700,"middle")
        for x,value in zip(columns,(active,sum(counts),skipped)):
            fig.text(x,top+23,value,18,shade if native else INK,700,"end")
    fig.line(40,height-78,1280,height-78)
    fig.text(40,height-46,"Cells give the actual receive count by expert ID. Empty cells receive zero rows. Skipped counts refer to task sites.",17,MUTED)
    fig.text(40,height-19,"Only Native uses the captured local assignments. The other inputs redistribute real payloads on the same expert grid.",17,MUTED)
    fig.save(dest/"routing.svg")


if __name__=="__main__":
    cli=argparse.ArgumentParser()
    cli.add_argument("gate")
    cli.add_argument("--preview",type=Path,help="separate working directory for layout checks")
    a=cli.parse_args()
    origin=ROOT/"results"/a.gate
    dest=a.preview or origin
    dependency(origin,dest)
    architecture(origin,dest)
    routing(origin,dest)
