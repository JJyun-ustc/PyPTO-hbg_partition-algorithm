"""Critical-path envelope of the classify barrier on the separate observations.
Time is read in the common AI CPU counter domain. No attribution to a particular
instruction inside classify_partition; all counterfactuals are labelled explicitly.
"""
from common import *
def run():
    ws=groups(read('meter_worker'),['tag','arm','parent'])
    summary=[];stress=[];costs=[]
    for row in read('meter_boot'):
        key={s:row[s] for s in ('tag','arm','parent')}
        block=ws[tuple(key.values())]
        assert {int(r['tid']) for r in block}==set(range(int(row['arm'][-1])))
        start=min(float(r['entry']) for r in block)
        first=min(float(r['startClass']) for r in block)
        last=max(float(r['endClass']) for r in block)
        release=max(float(r['released']) for r in block)
        dur=last-first
        assert abs(float(row['class_span'])-dur)<1.e-6
        assert abs(float(row['start_to_release'])-release+start)<1.e-6
        ends=[]
        for r in block:
            tid=int(r['tid'])
            begin=float(r['startClass'])
            end=float(r['endClass'])
            ready=float(r['released'])
            assert first<=begin<=end<=ready and last<=ready+0.06
            g=int(r['graphs']);full=int(r['full']);reuse=int(r['reuse'])
            assert g==full+reuse and abs((end-begin)-float(r['class_us']))<1.e-6
            ends.append((end,tid,begin,full))
            costs.append(dict(**key,tid=tid,role=r['role'],g=g,full=full,reuse=reuse,
                         work=end-begin,finish=end-first,slack=max(0,last-end),
                         spin=ready-end,remainder=ready-last))
        ends.sort(reverse=True)
        rank=ends[0][1]
        wait=sum(last-t[0] for t in ends)
        # Counterfactual 1. Remove classify on the slowest thread only, respecting
        # its arrival time. Every remaining partition still needs its own result.
        unilateral=last-max(ends[1][0],ends[0][2])
        summary.append(dict(**key,n=len(ends),before=first-start,span=dur,
                      full=sum(t[3] for t in ends),last=rank,role=next(x['role'] for x in block if int(x['tid'])==rank),
                      surplus=wait,only_last=unilateral,post=release-last,total=release-start))
        # Counterfactual 2. Uniform hypothetical x microseconds per full definition.
        # Clip each partition at its measured arrival. Re-max after every change.
        previous=0
        for charge in (0,1,2,5,10,20,25,35,50,75,100,125,150,175,200,225,250,300,500):
            limit=max((max(b,e-charge*n),i) for e,i,b,n in ends)
            delta=max(0,last-limit[0])
            assert delta+1.e-5>=previous and delta<=dur+1.e-5
            stress.append(dict(**key,assumed=charge,span=limit[0]-first,last=limit[1],gain=delta))
            previous=delta
    assert len(ws)==len(summary)>0
    write('class_threads',costs)
    write('class_envelope',summary)
    write('class_hypothetical',stress)
    print('Barrier instances',len(summary),'participant windows',len(costs))
if __name__=='__main__':run()
