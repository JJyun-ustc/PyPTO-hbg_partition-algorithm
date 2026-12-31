"""Conservative Host cost envelopes. Count the pages and stages that vanish
under one-slot ownership exchange, without assuming that page faults move
with the instruction or that copy elimination is free.
"""
from common import *
from itertools import product
def up(n,align=16):
    assert n>=0 and align>0
    return (n+align-1)//align*align
def exercise():
    # Prefix, retained tail, shrink, expand, abort, and fall back to a copy.
    # This model represents vectors by Python byte strings and a buffer ID.
    n=0
    ops=[(l,h) for l in (1,16,127) for h in (0,1,2)]
    for seq in product(ops,repeat=4):
        src=(0,b'');dst=(1,b'');live=0
        for i,(length,action) in enumerate(seq):
            before=dst
            size=192+up(32+length)
            image=bytearray(src[1].ljust(max(size,192+up(32+16)),b'\x00'))
            # Fresh frames, definition, and tail on every epoch.
            row=bytes([i+1])*32+bytes([16+i])*length
            image[192:size]=row.ljust(size-192,b'\x00')
            src=src[0],bytes(image)
            assert src[0]!=dst[0] and dst==before
            if not action:
                live=0
                src=src[0],b''
                continue
            if action==1:src,dst=dst,src
            else:dst=dst[0],bytes(192)+src[1][192:size]
            live=size-192
            assert len(dst[1])>=192+live and dst[1][192:192+live]==row.ljust(live,b'\x00')
            assert src[0]!=dst[0]
        n+=1
    return n
def run():
    assert up(32+117620)==117664 and 192%16==0
    n=exercise()
    rs=[x for x in read('host_time_phase') if x['study']=='four_cell']
    cold=[];summary=[]
    for (tag,arm,step),lines in groups(rs,['tag','arm','step']).items():
        opts=matrix(lines,['stage'])
        def v(k,field='wall'):return float(opts[k,][field])
        assert v('staging','bytes')==v('publish','bytes')==117664
        cold.append(dict(tag=tag,arm=arm,step=step,first=int(step=='1'),seed=int(arm[:-1] in ['ZHCA','ZHCS']),
            frame=v('frame'),publish=v('publish'),retained=v('staging'),stamps=v('frame')+v('publish'),
            warm_copy=v('publish'),cold_max=v('publish')+v('staging')+v('frame'),
            publish_faults=int(v('publish','faults')),retain_faults=int(v('staging','faults'))))
    assert len(cold)==192
    for first,seed in product([0,1],['all','yes','no','both']):
        rows=[r for r in cold if r['first']==first and (seed=='all' or (r['arm'][:-1]=='ZHCS' if seed=='both' else r['seed']==(seed=='yes')))]
        for k in ['frame','publish','retained','stamps','cold_max']:
            mask='retain_faults' if k=='retained' else 'publish_faults'
            values=[r[k] for r in rows]
            spike=[r[k] for r in rows if r[mask]>=20]
            summary.append(dict(first=first,seed=seed,phase=k,n=len(values),low=min(values),mid=median(values),
                avg=mean(values),high=max(values),faulted=len(spike),fault_mid=median(spike) if spike else ''))
    write('buffer_samples',cold);write('buffer_costs',summary)
    print('Checked',n,'short scratch/package sequences and',len(cold),'historical spans')
if __name__=='__main__':run()
