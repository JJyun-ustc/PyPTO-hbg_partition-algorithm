"""Architecture overview populated from the final qualification, never timing estimates."""
from evidence import ROOT, csvin, insist
from ink import Sheet,INK,GRID,MUTED,TEAL,TEAL_L,BLUE,BLUE_L,GRAY,WHITE,ORANGE,ORANGE_L,VIOLET


def overview(tag):
    observed=csvin(ROOT/"results/fast"/tag/"calls.csv")
    cases=[r for r in observed if r["level"]=="3" and r["threads"]=="6"]
    first,=[r for r in cases if r["suite"]=="qwen"]
    fine,=[r for r in cases if r["shape"]=="128x2x250x1"]
    owners=int(first["owners"])
    cpu=first["cpu_list"].split()
    vectors,cubes=int(first["vectors"]),int(first["cubes"])
    assert all(r["owners"]==str(owners) and r["cpu_list"].split()==cpu for r in cases)
    left,right=52,1396
    fig=Sheet(1448,1010,"HBG-Unified   /   execution of a release graph",
              "Assembly and dynamic scheduling on the observed accelerator. One owner per physical cluster.")
    fig.text(left,63,"From a retained definition to a physical lane",34,INK,700)
    fig.text(left,100,f"jin_ver    /    final qualification    /    {cubes} AIC  +  {vectors} AIV    /    {len(cpu)} AICPU participants",19,MUTED)
    fig.line(left,125,right,125)
    fig.text(left,161,"HOST     •     ONE EXECUTABLE, FOUR OPTIMIZATION LEVELS",16,BLUE,700)
    def panel(x,y,w,h,title,lines,fill,color):
        fig.rect(x,y,w,h,fill,radius=10)
        fig.text(x+20,y+34,title,21,color,700)
        for i,line in enumerate(lines):fig.text(x+20,y+67+25*i,line,17,INK)
    detail=[
        ("Identity",["Code generation + Config","Checked alias partition","Current addresses and waits"]),
        ("Template",["Byte ranges and local CSR","Release sets at O2 and O3","Capacity from stream limits"]),
        ("Instance links",["Last touch and first conflict","Preserve required joins","Check guarded versions"]),
        ("One publication",["Immutable frames + offsets","Per-invocation gate storage","Private completion counters"])]
    for i,(heading,lines) in enumerate(detail):
        x=left+i*346
        panel(x,184,306,142,heading,lines,BLUE_L,BLUE)
        if i<3:fig.arrow([(x+310,256),(x+342,256)],BLUE,2,9)
    fig.text(left,364,f'Qwen m    /    {int(first["nodes"]):,} logical nodes    /    {int(first["stored_nodes"]):,} stored records    /    {first["graphs"]} graph invocations    /    {first["cross"]} inter-shell references',18,MUTED)
    fig.line(left,393,right,393)
    fig.text(left,429,"AICPU     •     PUBLISH ONLY WHEN THE INPUTS AND THE BODY ARE READY",16,TEAL,700)
    panel(left,450,396,144,"P   /   coordination",[
        "Visibility, events and retirement",
        "Cohort epochs and window progress",
        "No ordinary per-task mailbox"],TEAL_L,TEAL)
    panel(524,450,398,144,"Readiness",[
        "One arrival  →  direct notification",
        "Many arrivals  →  final writer",
        "False predicate  →  no launch"],GRAY,INK)
    panel(999,450,397,144,"M   /   permitted materialization",[
        "Claim once and publish visibility",
        f'Qwen m   {first["m_graphs"]} / {first["graphs"]} by M',
        f'BGEMM loop 1   {fine["m_graphs"]} / {fine["graphs"]} by M'],TEAL_L,TEAL)
    fig.arrow([(451,521),(520,521)],TEAL,2)
    fig.arrow([(994,521),(926,521)],TEAL,2)
    fig.line(723,596,723,629,INK,2)
    spacing=(right-left+30)/owners
    first_center=left+(spacing-30)/2
    fig.line(first_center,629,first_center+(owners-1)*spacing,629,INK,2)
    for i in range(owners):
        x=left+spacing*i
        w=spacing-30
        mid=x+w/2
        fig.arrow([(mid,629),(mid,660)],INK,2)
        fig.rect(x,664,w,180,GRAY,radius=9)
        fig.text(x+19,696,f"Owner {i}    /    CPU {cpu[i]}",21,INK,700)
        fig.text(x+19,723,"Local L0 + remote ready batches",17,MUTED)
        for j,(label,fill,ink) in enumerate([("Cube",BLUE_L,BLUE),("Vector",TEAL_L,TEAL),("MIX",ORANGE_L,ORANGE)]):
            fig.badge(x+19+j*(w-30)/3,742,(w-30)/3-8,38,label,fill,ink)
        held=list(range(i,cubes,owners))
        fig.text(x+19,819,f"{len(held)} exclusive clusters    /    {len(held)*(1+vectors//cubes)} physical lanes",17,INK,600)
    fig.text(left,890,"AICore FIN  →  local credits  →  final owner  →  direct or cross-owner release",22,TEAL,700)
    fig.line(left,914,right,914)
    fig.text(left,948,"A synchronous cohort reserves exactly its lane quota. The last owner authorizes launch after every payload is staged.",17,INK)
    fig.text(left,978,"Here the CPU IDs and M counts describe specific validation calls. They are not fixed policy parameters.",16,MUTED)
    fig.save(ROOT/"results/fast/architecture.svg")


if __name__=="__main__":
    import sys
    overview(sys.argv[1])
