"""Recover conservative intervals when two dispatch paths share a diagnostic counter."""
from common import *
def run():
    observations=[]
    for row in read('v2_ops'):
        arm=row['arm'];s=int(row['team'])
        v=lambda name:int(row[name])
        helped=v('all_assist_blocks');miss=v('all_retries')
        won=v('requested')-v('lost');other=v('issued')-won
        assert won in (0,16245) and other in (25,16270)
        # Only Cube words can have multiple consumers in release mode. The largest
        # owner has ceil(24 / s) Cube slots in either dispatch pass. Vector words
        # have just one consumer and cannot be stolen between snapshot and RMW.
        cap=1 if arm[0]=='P' else (24+s-1)//s
        lo=(v('lost')+cap-1)//cap
        hi=min(v('lost'),miss,v('attempts'))
        a=max(0,helped-other)
        b=min(won,helped)
        assert 0<=a<=b<=won and 0<=lo<=hi<=miss
        if arm[0] in 'SGM':
            assert not a and not v('lost')
            b=0
        observations.append(dict(arm=arm,inv=v('inv'),all_assist=helped,all_retry=miss,release_blocks=won,ordinary_blocks=other,
            lost_bits=v('lost'),bits_per_contended_rmw_cap=cap,release_assist_lb=a,release_assist_ub=b,
            release_retry_lb=lo,release_retry_ub=hi,ordinary_assist_lb=helped-b,ordinary_assist_ub=helped-a,
            ordinary_retry_lb=miss-hi,ordinary_retry_ub=miss-lo))
    write('counter_scopes',observations)
    fields=[x for x in observations[0] if x not in ['arm','inv']]
    write('counter_bounds',summarize(observations,['arm'],fields,median))
    print('counter scopes',len(observations))
if __name__=='__main__':run()
