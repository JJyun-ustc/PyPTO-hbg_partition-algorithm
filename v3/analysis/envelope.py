"""End-to-end cycle split in the single AI Core clock domain.
Overlapped cut points can yield signed durations. None is a marginal alone.
"""
from common import *
INDEX='tag arm level layer'.split()
def join():
    av=matrix(read('availability_layers'),INDEX)
    la=matrix(read('launch_wave'),INDEX)
    result=[]
    for c in read('cadence_cycles'):
        k=tuple(c[i] for i in INDEX)
        a=av[k]; m=la[k[:-1]+(str(int(k[-1])+1),)]
        begin=float(c['period'])-float(c['mix'])
        assert abs(begin-float(a['post_mix']))<1e-5
        get=lambda key:float(a[key])
        assert abs(get('qa')+get('qready_wait')-get('qoffset'))<1e-5
        assert abs(get('after')-float(m['startQ']))<1e-5
        assert abs(float(m['duration'])+get('after')-float(m['tailQ']))<1e-5
        # end MIX(i) -> last Down -> last Exit -> first QKV -> last QKV ->
        # first start MIX(i+1) -> last start -> last completion of this MIX.
        q_span=get('qspan')
        exit_to_q=get('qoffset')
        last_to_exit=get('exit_hi')
        after=get('after')
        until_down=begin-last_to_exit-exit_to_q-q_span-after
        mix=float(m['duration']);skew=float(m['skew'])
        pieces=dict(until_down=until_down,last_to_exit=last_to_exit,exit_to_q=exit_to_q,
                    projection=q_span,first=after,spread=skew,remaining=mix-skew)
        assert min(until_down,q_span,after,skew,mix-skew)>=0
        assert abs(begin+mix-sum(pieces.values()))<1e-5
        assert abs(after+skew-float(m['lastQ']))<1e-5
        assert abs(begin-get('busy')-sum(get(k) for k in ('empty','scarce','other','next')))<1e-5
        result.append(dict(zip(INDEX,k),**pieces,cycle=begin+mix,release=after+skew,
                           launch_end=after+mix,tail=begin+mix-until_down,service=get('busy'),
                           empty=get('empty'),other_idle=get('idle')-get('empty'),
                           started=get('started'),early=get('early'),before_down=get('before_down'),
                           end_contrast=float(m['band_diff']),max_service=float(m['longest']),
                           tail_pad=mix-float(m['longest'])))
    fields=[k for k in result[0] if k not in INDEX]
    steady=summarize(result,INDEX[:-1],fields)
    assert all(r['n_rows']==39 for r in steady)
    write('envelope_layers',result)
    write('envelope_steady',steady)
    # Keep each tag separate. Repeated levels are not replicates of a ranking trial.
    from itertools import combinations
    pairs=[]
    for (tag,level),rows in groups(steady,['tag','level']).items():
        for x,y in combinations(rows,2):
            p={k:39*(x[k]-y[k]) for k in fields}
            assert abs(p['cycle']-p['until_down']-p['tail'])<1e-5
            assert abs(p['tail']-p['last_to_exit']-p['exit_to_q']-p['projection']-p['launch_end'])<1e-5
            pairs.append(dict(tag=tag,level=level,base=x['arm'],candidate=y['arm'],**p))
    if pairs:write('envelope_pairs',pairs)
    print('Joined end cycles',len(result),'same-trace pairs',len(pairs))
if __name__=='__main__':join()
