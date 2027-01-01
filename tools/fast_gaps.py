"""Side by side, the same calls as seen at the worker and on the device."""
import math
import statistics as st
from collections import defaultdict

from ink import Sheet,GRID,GRAY,TEAL,TEAL_L,MUTED,INK,ORANGE,ORANGE_L,BLUE,BLUE_L,WHITE
from evidence import ROOT,csvin,csvout,insist


def plot(tag):
    root=ROOT/"results/fast"/tag
    groups=defaultdict(list)
    for item in csvin(root/"calls.csv"):
        if (item["suite"]=="bgemm_graph" and item["level"] in ("0","3") and int(item["index"])>=4):
            key=(item["shape"].split("x")[-1],item["level"],item["threads"])
            groups[key].append((int(item["wall_ns"])/1e6,int(item["device_ns"])/1e6,
                                (int(item["runner_ns"])-int(item["device_ns"]))/1e6))
    assert len(groups)==8 and all(len(x)==25 for x in groups.values())
    maximum=math.ceil(max(t[0] for group in groups.values() for t in group)/5)*5
    fig=Sheet(1460,928,"BGEMM: all 25 consecutive calls","Wall and device clocks have independent origins. "
              "The frequency of long runner gaps changes across arms.")
    fig.text(45,55,"BGEMM   /   how the two clocks diverge",32,INK,700)
    fig.text(45,95,"128 × 128 tiles    /    250 groups    /    2 K-steps    /    same 25 steady calls in each row",18,MUTED)
    fig.dot(1005,50,6,ORANGE)
    fig.text(1023,56,"Worker wall",17)
    fig.dot(1195,50,6,TEAL)
    fig.text(1213,56,"Device window",17)
    fig.line(45,123,1415,123)
    left=264
    width=690
    for pos,title in ((45,"Condition"),(left,"Invocation order  →"),(1082,"Wall"),(1212,"Device"),(1400,"Gap > 5 ms")):
        fig.text(pos,164,title,18,MUTED,700,"end" if pos>left else "start")
    records=[]
    for j,(key,a) in enumerate(sorted(groups.items())):
        loop,level,threads=key
        top=186+79*j
        if j in (0,4):
            fig.line(45,top-8,1415,top-8,BLUE,1.5)
        fig.text(45,top+36,f"loop {loop}    O{level}    {threads}T",19,INK,700)
        fig.rect(left,top,width,60,GRAY)
        fig.text(left-15,top+12,f"{maximum}",13,MUTED,400,"end")
        fig.text(left-15,top+60,"0",13,MUTED,400,"end")
        for i,(wall,dev,gap) in enumerate(a):
            x=left+width*(i+.5)/25
            wy=top+60-60*wall/maximum
            dy=top+60-60*dev/maximum
            fig.line(x,dy,x,wy,GRID,2)
            fig.dot(x,wy,3.7,ORANGE)
            fig.dot(x,dy,3.1,TEAL)
        medians=[st.median(values) for values in zip(*a)]
        n=sum(g>5 for _,_,g in a)
        for x,v,color in ((1082,medians[0],ORANGE),(1212,medians[1],TEAL)):
            fig.text(x,top+39,f"{v:.3f}",20,color,700,"end")
        fig.text(1400,top+39,f"{n} / 25",19,INK,600,"end")
        records.append(dict(loop=loop,level=level,threads=threads,wall_ms=medians[0],device_ms=medians[1],
                            median_gap_ms=medians[2],gap_over_5ms=n))
    fig.line(45,824,1415,824)
    fig.text(45,862,"Axis and medians in ms. Gap = runner time minus the paired firmware interval, before any rounding.",17,MUTED)
    fig.text(45,895,"The gap includes launch, synchronization and other work. Its duration does not identify a single cause.",17,MUTED)
    fig.save(root/"gaps.svg")
    csvout(root/"gaps.csv",records)


if __name__=="__main__":
    import sys
    for tag in sys.argv[1:]:
        plot(tag)
