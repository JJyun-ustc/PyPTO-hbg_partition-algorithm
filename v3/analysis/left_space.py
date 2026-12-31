"""Layout feasibility for a single-writer BF16 L0A tile. Quantify
what instruction issue might save, without treating instruction counts as time."""
from common import *
def offset(m,k,h,w,layout):
    assert h%16==w%16==0 and 0<=m<h and 0<=k<w
    i,r=divmod(m,16);j,c=divmod(k,16)
    assert layout in ('NZ','ZZ')
    tile=j*(h//16)+i if layout=='NZ' else i*(w//16)+j
    return 512*tile+2*(16*r+c)
def run():
    out=[]
    for h in (16,32,48,64):
        for kw in (16,32,64):
            w=1024
            n=w//kw
            assert 0<n<=64 and h*kw*2%512==0
            seen=set()
            errors=[0,0]
            for segment in range(n):
                for r in range(h):
                    for j in range(kw):
                        k=segment*kw+j
                        nz=offset(r,k,h,w,'NZ')
                        zz=offset(r,k,h,w,'ZZ')
                        view=2*h*kw*segment+offset(r,j,h,kw,'ZZ')
                        assert zz not in seen
                        seen.add(zz)
                        errors[0]+=nz!=zz;errors[1]+=view!=zz
            assert seen==set(range(0,h*w*2,2))
            assert bool(errors[0])==bool(errors[1])==(h>16)
            out.append(dict(height=h,segment=kw,fragments=n,left=h*w*2,fits=int(h*w*2<=65536),
                        elements=len(seen),nz_zz=errors[0],mismatch=errors[1],
                        eligible=int(not errors[1] and h*w*2<=65536)))
    write('left_layout',out)
    rows=[]
    for size in [1,2,4,8,16,32,64]:
        # A consecutive group contains "size" 16-column fragments.
        count=64//size
        calls=255*40
        missed=(64-count)*calls
        q=35000*24/missed if missed else ''
        rows.append(dict(per_batch=size,commands=calls,left_extracts=count*calls,
                  right_extracts=64*calls,bytes_per_command=32768,load_bytes=calls*32768,
                  suppressed=missed,ns_full=q,ns_25pct=q*4 if q else ''))
    write('left_budget',rows)
    print('Layout controls',len(out),'budget',rows[-1])
if __name__=='__main__':run()
