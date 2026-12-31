"""Independent LSE composition identities, conditioning and workspace ownership.

The calculations do not emulate chip reductions or claim any device precision.
A sample has one scalar value per key. Vector coordinates combine independently.
"""
from common import *
from decimal import Decimal as D, localcontext
from functools import lru_cache

@lru_cache(maxsize=None)
def exp(x):return x.exp()

def reduce_log(records):
    assert records and all(n>0 and z.is_finite() and y.is_finite() for n,z,y in records)
    top=max(z for n,z,y in records)
    u=[(D(n)*exp(z-top),y) for n,z,y in records]
    den=sum(x for x,y in u)
    assert den>=1
    return top+den.ln(),sum(x*y for x,y in u)/den

def sharp(d):
    a=exp(-d)
    b=exp(d)
    # Tilt with e^d and e^-d. Choose the exact two-point distribution
    # with mean tilt one. Opposite bounded values attain the variation bound.
    p=(1-a)/(b-a)
    assert abs((p*b+(1-p)*a)-1)<D('1e-48')
    limit=2*(b-1)/(b+1)
    witness=((p*b-(1-p)*a)-(p-(1-p)))
    assert abs(limit-witness)<D('1e-48')
    return limit,p,witness

def test(k,seq,profile):
    n=(seq+511)//512
    cuts=[512*(a*n//k) if a<k else seq for a in range(k+1)]
    assert cuts[0]==0 and cuts[-1]==seq and min(y-x for x,y in zip(cuts,cuts[1:]))>0
    blocks=[]
    for i in range(n):
        size=min(512,seq-512*i)
        if profile=='equal':z=D(0)
        elif profile=='tiny_last':z=D(0 if i<n-1 else -1100)
        elif profile=='huge_last':z=D(0 if i<n-1 else 1100)
        elif profile=='ramp':z=D(3*i-n)/D(4)
        elif profile=='shift':z=D(3*i-n)/D(4)+D(3000)
        else:raise ValueError(profile)
        # Two distinct populations in each ordinary tile, singleton tail allowed.
        blocks.append([(1,z,D(i%7-3)/D(4))]+([(size-1,z-D('0.375') if profile!='equal' else z,
                                      D((-1)**i))] if size>1 else []))
    assert sum(p[0] for b in blocks for p in b)==seq
    one=reduce_log([p for b in blocks for p in b])
    parts=[reduce_log([p for b in blocks[left//512:(right+511)//512] for p in b])
           for left,right in zip(cuts,cuts[1:])]
    merged=reduce_log([(1,l,x) for l,x in parts])
    assert max(abs(x-y) for x,y in zip(one,merged))<D('1e-45')
    average=sum(y for z,y in parts)/k
    dx=D(1)/512;dz=D('0.001')
    worst=0
    for mask in range(1<<k):
        h=reduce_log([(1,z+(dz if mask>>j&1 else -dz),y+dx) for j,(z,y) in enumerate(parts)])
        worst=max(worst,abs(h[1]-one[1]))
    cap=dx+sharp(dz)[0]
    assert worst<=cap+D('1e-45')
    def display(v):return str(v.quantize(D('1e-12')))
    return dict(seq=seq,k=k,pattern=profile,cuts=' '.join(map(str,cuts)),value=display(one[1]),
            merged=display(merged[1]),plain_avg_error=display(abs(average-one[1])),
            max_sample_perturbation=display(worst),bound=display(cap))

def workspaces(k):
    # Byte offsets relative to params.workSpace (not a device address).
    # flash_attention_regular.h 155..167 and qwen_fai_runtime_tiler.hpp 312..319.
    assert k in (0,2,3)
    elements=24*128*512*3
    blocks=[('lse',8*k*256),('partial',8*k*5*128*4),('S',elements*4),
            ('P',elements*2),('OTmp',elements*4),('Update',elements*4)]
    bound=66_132_544
    last=0
    result=[]
    for part,size in blocks:
        assert last%128==size%128==0 and last+size<=bound
        result.append(dict(k=k,part=part,begin=last,end=last+size,size=size))
        last+=size
    assert last==66_060_288+8*k*2816
    for row in result:row.update(workspace=last,remaining=bound-last)
    return result

def layout(k):
    # Independently enumerate GM producer and reducer byte spans.
    geometry=workspaces(k)
    base=geometry[0]["begin"]
    partial_bytes=8*k*2*128
    data_bytes=8*k*5*128*4
    end=base+partial_bytes+data_bytes
    assert base==0 and partial_bytes==geometry[1]["begin"] and end==geometry[2]["begin"]
    tiles=[]
    for c in range(8*k):
        rank,h=divmod(c,8)
        slot=h*k+rank
        for sub in [0,1]:
            start=2*sub
            count=2+sub
            lanes=(start,start+count)
            x=base+256*slot+128*sub
            y=base+partial_bytes+(slot*5+start)*512
            assert x%128==y%128==0
            tiles.append(dict(k=k,producer_group=c,vector=sub,reducer_group=h,rank=rank,heads=f'{lanes[0]}..{lanes[1]-1}',
                   z=x,zend=x+4*count,o=y,oend=y+count*512,partial_limit=end,limit=geometry[-1]["end"],remaining=geometry[-1]["remaining"]))
    for src in ['z','o']:
        cells=sorted((v[src],v[src+'end']) for v in tiles)
        assert all(y<=w for (x,y),(w,z) in zip(cells,cells[1:]))
        assert all((y-1)//128<w//128 for (x,y),(w,z) in zip(cells,cells[1:]))
        assert cells[-1][1]<=(base+partial_bytes if src=='z' else end)
        if src=='o':assert cells[-1][1]-cells[0][0]==data_bytes==sum(y-x for x,y in cells)
        else:assert cells[0][0]==base and sum(y-x for x,y in cells)==8*k*5*4
    outputs=Counter()
    for h in range(8):
        for sub in [0,1]:
            n=2+sub
            relevant=[x for x in tiles if x['reducer_group']==h and x['vector']==sub]
            assert len(relevant)==k
            for rank in range(k):
                t=one(x for x in relevant if x['rank']==rank)
                # The LL load is n floats plus a (64-n)-float GM skip.
                assert base+4*(h*k*64+sub*32+rank*(n+64-n))==t['z']
                assert base+partial_bytes+4*((h*k+rank)*640+sub*256)==t['o']
            for col in range(n):outputs[h*5+sub*2+col]+=1
    assert outputs==Counter(range(40))
    return tiles

def main():
    out=[];proof=[]
    with localcontext() as ctx:
        ctx.prec=55
        for q in ['0.000001','0.00001','0.0001','0.001','0.01','0.1','1','10']:
            d=D(q);limit,p,witness=sharp(d)
            proof.append(dict(d=q,p=str(+p),limit=str(+limit),witness=str(+witness)))
        for t in read('mix_stack_scenarios'):
            k=int(t['splits'])
            if k==1:continue
            x=[dict(shape=t['shape'],**test(k,int(t['seq']),p)) for p in ('equal','tiny_last','huge_last','ramp','shift')]
            assert x[-2]['value']==x[-1]['value']
            assert max(D(v['plain_avg_error']) for v in x)>D('0.001')
            out+=x
    write('merge_math',out)
    write('merge_sensitivity',proof)
    write('merge_workspaces',[r for k in (0,2,3) for r in workspaces(k)])
    lanes=layout(2)+layout(3)
    write('merge_addresses',lanes)
    print('Stable high-precision reference cases',len(out),'two-point limits',len(proof),'producer spans',len(lanes))
if __name__=='__main__':main()
