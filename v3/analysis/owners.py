"""Sensitivity of frozen domain opportunity to unknown block-to-record identity."""
from common import *
from micro import get_shells,plan,owner,domain
def analyze():
    model,_,tickets=plan('D6')
    old=matrix(read('v2_regions'),['tag','arm','layer','part'])
    out=[]
    for tag in ['l1core2','l1ab2']:
        shells=get_shells(V2/tag/'D6')
        for i in range(39):
            h=shells[i+7]
            high={t:max(e for c,b,e in h[t]) for t in h}
            tail=min(e for t,e in high.items() if model[t]['head'][1]==13)
            events=defaultdict(list)
            capacity={}
            left=10**30;right=0
            for t,v in h.items():
                if not t or v[0][0]>=24:continue
                assert all(c<24 for c,b,e in v)
                count=len(v)
                ready=max(high[j] for j in model[t]['pred'])
                cuts=[1-domain(s,5) for s,c,b,f in tickets[t]]
                assert len(cuts)==count
                capacity[t]=(sum(cuts),count-sum(cuts))
                actual=sum(1-domain(owner(c,5),5) for c,b,e in v)
                events[ready].append((t,count,actual,sum(cuts),sum(cuts),0,0))
                for j,(c,b,e) in enumerate(sorted(v,key=lambda r:(r[1],r[0],r[2]))):
                    assert b>=ready
                    first=1-domain(owner(c,5),5)
                    left=min(left,b);right=max(right,e)
                    events[b].append((t,-1,-first,-cuts[j],-cuts[count-j-1],-first,first-1))
                    events[e].append((t,0,0,0,0,first,1-first))
            assert sum(a+b for a,b in capacity.values())==375
            events[tail]
            wait=Counter();prev=min(events)
            f0,f1=10,14
            total=real=ticket=reverse=low=high=0
            result=defaultdict(Counter)
            for now,changes in sorted(events.items()):
                if left<=prev<now<=right:
                    any_w=min(f0+f1,total)
                    def extra(u):
                        assert 0<=u<=total
                        return any_w-min(f0,u)-min(f1,total-u)
                    # extra is convex piecewise affine with slopes changing only at f0,total-f1.
                    points={low,high,max(low,min(high,f0)),max(low,min(high,total-f1))}
                    vals=list(map(extra,points))
                    assert min(vals)<=extra(ticket)<=max(vals)
                    assert min(vals)<=extra(reverse)<=max(vals)
                    rates=dict(actual=extra(real),ordered=extra(ticket),reversed=extra(reverse),
                               min_plan=min(vals),max_plan=max(vals))
                    for name in ['all','pre' if prev<tail else 'post']:
                        result[name].update({k:(now-prev)*v for k,v in rates.items()})
                for t,d,ac,mode1,mode2,a,b in changes:
                    f0+=a;f1+=b
                    x,y=capacity[t];old_w=wait[t];w=old_w+d
                    assert 0<=w<=x+y
                    low+=max(0,w-y)-max(0,old_w-y)
                    high+=min(w,x)-min(old_w,x)
                    wait[t]=w;total+=d;real+=ac;ticket+=mode1;reverse+=mode2
                prev=now
            assert f0==10 and f1==14 and total==low==high==real==ticket==reverse==0
            for name,vals in result.items():
                row={k:a/1200 for k,a in vals.items()}
                assert abs(row['actual']-float(old[tag,'D6',str(i),name]['far']))<1e-6
                out.append(dict(tag=tag,layer=i,part=name,**row))
    write('owner_intervals',out)
    write('owner_sensitivity',summarize(out,['tag','part'],list(row)))
    print(len(out),'domain comparisons')
if __name__=='__main__':analyze()
