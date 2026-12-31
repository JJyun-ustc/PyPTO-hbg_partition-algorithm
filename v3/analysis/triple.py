"""Fixed 3-way composition model and lane ownership. Only an arithmetic
sensitivity analysis. Not an instruction-accurate or BF16 device simulation."""
from common import *
from itertools import product
from struct import pack,unpack
import merge_arithmetic
def f(z):return unpack('<f',pack('<f',z))[0]
def total(v):return f(f(v[0]+v[1])+v[2])
def check(values,coords):
    assert len(values)==len(coords)==3
    m=max(values)
    full=[math.exp(z-m)for z in values]
    exact=math.fsum(u*x for u,x in zip(full,coords))/math.fsum(full)
    v=[f(math.exp(f(z-m))) for z in values]
    s=total(v)
    assert 1<=s<=3
    a=f(f(math.log(s))+m)
    old=[f(math.exp(f(z-a)))for z in values]
    direct=[f(x/s) for x in v]
    def calc(weights):return total([f(x*y)for x,y in zip(weights,coords)])
    norm_last=f(calc(v)/s)
    assert min(coords)-1.e-11<=exact<=max(coords)+1.e-11
    return exact,calc(old),calc(direct),norm_last,math.fsum(old),math.fsum(direct)
def numerical():
    samples=[];details=[]
    for offset in [0,4,16,128,1024,16384,1048576,16777216]:
        err=defaultdict(list);diff=0
        vals=[-180,-98,-41,-13,-6,-2,-1,-0.5,-0.125,-1/512,0]
        for i,j in product(vals,repeat=2):
            scores=list(map(f,[offset,offset+i,offset+j]))
            for shift in range(3):
                scores=scores[1:]+scores[:1]
                for x in [(1,1,1),(1,-1,.5),(-1,-.125,1),(.125,0,-.125),(f(-1/3),f(.05),f(1/7))]:
                    exact,old,new,end,z,w=check(scores,x)
                    err['old'].append(abs(exact-old))
                    err['direct'].append(abs(exact-new))
                    err['last'].append(abs(exact-end))
                    err['old_mass'].append(abs(1-z))
                    err['new_mass'].append(abs(1-w))
                    diff+=int(new!=old)
                    if scores==[offset]*3 and x==(1,1,1)and shift==0 and i==j==0:
                        details.append(dict(offset=offset,reference=exact,logadd=old,direct=new,last=end))
        assert max(err['direct'])<4.e-7 and max(err['last'])<4.e-7
        samples.append(dict(offset=offset,n=len(err['old']),different=diff,
                          **{k:max(v)for k,v in err.items()}))
    assert len(details)==len(samples)
    assert details[-1]['logadd']!=1 and details[-1]['direct']==1
    return samples,details

def footprint(lanes):
    # All offsets below are in 32-bit elements except the BF16 destination.
    # Rebuild writes independently from the block-rank layout.
    assert lanes in (16,40)
    z={};a={}
    for t in merge_arithmetic.layout(3):
        h=t['reducer_group'];r=t['rank']
        c=t['vector'];start=2*c;n=2+c
        for j in range(n):
            key=(r,5*h+start+j)
            z[t['z']//4+j]=key
            for k in range(128):a[(t['o']-6144)//4+128*j+k]=(*key,k)
    assert len(z)==120 and len(a)==15360
    covered=Counter();reads=Counter();loads=Counter()
    lanes_out=[]
    for u in range(lanes):
        if lanes==16:
            h,sub=divmod(u,2);i=2*sub;rows=2+sub
        else:
            h,i=divmod(u,5);sub=int(i>=2);rows=1
        first=5*h+i
        loc=i-2*sub
        block=2+sub
        assert 0<=loc<=loc+rows-1<block
        L=3*h*64+32*sub
        O=3*h*640+128*i
        assert L%32==0 and O%32==0
        widths=rows*128
        bcast={};source={};dst={}
        for r in range(3):
            for t in range(block):
                # 2D load total GM stride including the gap.
                addr=L+r*(block+(64-block))+t
                assert z[addr]==(r,h*5+2*sub+t)
                reads[addr]+=1
            # BRCB for 8 FP32 scalars per repeat into 8 complete 32-byte blocks.
            for t in range(8):
                for col in range(8):
                    bcast[(r*8+t)*8+col]=z[L+64*r+t] if t<block else None
            for d in range(widths):
                addr=O+r*(widths+(640-widths))+d
                source[r*widths+d]=a[addr]
                loads[addr]+=1
        for r in range(3):
            for base in range(0,128,64):
                for y in range(rows):
                    for j in range(64):
                        # BinaryRepeatParams(1,1,0,16,16,1)
                        d=r*widths+base+y*16*8+j
                        k=r*64+loc*8+y*8+j%8
                        assert source[d]==(*bcast[k],base+j)==(r,first+y,base+j)
                        assert d not in dst
                        dst[d]=source[d]
        for j in range(widths):
            target=15*40*128+first*128+j
            assert [dst[r*widths+j]for r in range(3)]==[(r,first+j//128,j%128)for r in range(3)]
            covered[target]+=1
        lanes_out.append(dict(lanes=lanes,id=u,first=first,n=rows,local=loc,L=L,O=O,
            read_lse=block*3*4,read_values=widths*3*4,write=widths*2,
            lse_skip=(64-block)*4,value_skip=(640-widths)*4,repeat=rows))
    assert loads==Counter(range(15360)) and set(reads)==set(z)
    assert covered==Counter(range(15*40*128,16*40*128))
    assert all(v==1 for v in reads.values())if lanes==16 else set(reads.values())=={2,3}
    return lanes_out

def ub():
    live=[('lse',0,24*4),('max',6144,8*4),('exp',3*6144,24*4),('den',4*6144,8*4),
          ('brcb',6*6144,3*8*8*4),('weight',7*6144,24*4),('scaled',8*6144,3*3*128*4),
          ('go',8*6144+32768,3*128*4),('partials',8*6144+65536,3*3*128*4),
          ('out',8*6144+65536+8192,3*128*2)]
    prev=0;rows=[]
    for k,a,n in live:
        assert prev<=a and a%32==n%32==0
        rows.append(dict(region=k,begin=a,size=n,end=a+n))
        prev=a+n
    assert prev<=8*6144+3*32768
    return rows

def run():
    samples,equal=numerical()
    locations=footprint(16)+footprint(40)
    mem=ub()
    print('Triple weights',sum(r['n']for r in samples),'input triples,',len(locations),'output workers')
    if '--selftest' not in sys.argv:
        write('triple_sensitivity',samples)
        write('triple_equal',equal)
        write('triple_readers',locations)
        write('triple_ub',mem)
if __name__=='__main__':run()
