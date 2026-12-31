"""Normalize service and timing to logical weight elements. Not a hardware bandwidth estimate."""
from common import *
def run():
    h=5120;m=17408
    weights={'O':h*h,'QKV':h*(h+2*1024),'GateUp':2*h*m,'Down':m*h}
    blocks={'O':50,'QKV':70,'GateUp':170,'Down':85}
    assert all(weights[k]==blocks[k]*1024*(512 if k in ('O','QKV') else 1024) for k in weights)
    raw=matrix(read('flow_role'),['arm','role'])
    vals=[]
    cuts=matrix(read('flow_summary'),['arm'])
    for arm in ('F4','D4','F6','D6'):
        whole=sum(float(raw[arm,k]['work']) for k in weights)
        item=cuts[arm,]
        period=float(item['period'])
        post=period-float(item['mix'])
        for role,num in weights.items():
            t=raw[arm,role]
            assert int(t['n'])==blocks[role]
            we=float(t['work'])
            vals.append(dict(arm=arm,role=role,weights=num,bytes=2*num,blocks=blocks[role],
                    flop=32*num,mean=float(t['mean']),normalized=we/24,share=we/whole,
                    effective_gb_s_per_busy_cube=.002*num/we,
                    per_mille_of_work_us=.001*we/24))
        units=sum(weights.values())
        assert units==330301440
        assert whole/24<=post
        vals.append(dict(arm=arm,role='total',weights=units,bytes=2*units,blocks=375,flop=32*units,
                normalized=whole/24,share=1,effective_gb_s_per_busy_cube=.002*units/whole,
                effective_gb_s=.002*units/period,cycle=period,cycle_post=post,occupancy=whole/24/post,
                complement=post-whole/24,per_mille_of_work_us=.001*whole/24))
    write('weight_work',vals)
    print(len(vals),'capacity rows')
if __name__=='__main__':run()
