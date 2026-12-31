"""Export only normalized, synthetic descriptor images. No tensor data, host pointers
or function identities. Compare independent processes and the observer receipts."""
from pathlib import Path
from hashlib import sha256
import json,re,struct,sys
def digest(b):return sha256(b).hexdigest()
def parse(b,c):
    key,heap,size,n,e,nr,nb,nbs,nt,ns,np,space,*pos=struct.unpack_from('<2Q21I',b)
    assert not key and size==len(b) and not np and not nbs and space and nt>0
    assert len(c)==64*nb and 1<=n<=1024 and nr<=n and nb<=32
    off=104
    for p,items,elem,align in zip(pos,[n+1,e,n+1,e,nr,n,n,nt,ns,ns,0],
            [4,2,4,2,2,8,80,96,8,4,120],[4,2,4,2,2,8,8,8,8,2,8]):
        if not items:
            assert p==0
            continue
        off=(off+align-1)//align*align
        assert p==off and p+items*elem<=size,(p,off,items,elem)
        off+=items*elem
    assert off==size
    def take(num,ty,count):return struct.unpack_from('<'+str(count)+ty,b,pos[num])
    fwd=take(0,'i',n+1)
    rev=take(2,'i',n+1)
    src=take(1,'H',e)
    dst=take(3,'H',e)
    for v in (fwd,rev):assert v[0]==0 and v[-1]==e and list(v)==sorted(v)
    outgoing=[(i,j&0x7fff) for i in range(n) for j in src[fwd[i]:fwd[i+1]]]
    incoming=[(j&0x7fff,i) for i in range(n) for j in dst[rev[i]:rev[i+1]]]
    assert all(i<j<n for i,j in outgoing) and sorted(outgoing)==sorted(incoming)
    assert list(take(4,'H',nr))==[i for i in range(n) if rev[i]==rev[i+1]]
    bindings=[]
    for i in range(nb):
        length,start,*z=struct.unpack_from('<QQ10IH5B',c,64*i)
        alias,nd,tag,ty,manual,cont=z[-6:]
        assert alias<=i and nd in (1,2) and ty in (0,2,5,6) and cont<=1 and manual<=1,(i,alias,nd,ty,z)
        bindings.append((length,start,ty))
    params=0
    for i in range(nt):
        addr,length,owner,start,v,nd,ty,manual,cont,mem=struct.unpack_from('<4Qi5B',b,pos[7]+i*96)
        who,local=owner>>62,owner&0xffffffff
        assert who in (1,2) and mem==1 and 1<=nd<=5 and ty in (0,2,5,6),(i,who,mem,nd,ty)
        if who==2:
            assert not addr and local<nb
            cap,base,dtype=bindings[local]
            assert cap==length and dtype==ty,(cap,length,dtype,ty)
            params+=1
        else:
            assert local<n and addr+length<=heap
            base=0
        geom=struct.unpack_from('<'+str(nd)+'I',b,pos[7]+i*96+44)
        pitch=struct.unpack_from('<'+str(nd)+'I',b,pos[7]+i*96+72)
        assert min(geom)>0
        units=base+start+sum((q-1)*s for q,s in zip(geom,pitch))+1
        assert units*{0:4,2:4,5:1,6:2}[ty]<=length,(i,local,units,length,geom,pitch,start,base,ty)
    assert not any(take(9,'I',ns)) and all(v<(1<<32) or v>=(1<<64)-(1<<31) for v in take(8,'Q',ns))
    tasks=[];ct=cs=0
    for i in range(n):
        q=struct.unpack_from('<3i4BhhH2x5i',b,pos[6]+80*i)
        ks=q[:3]
        mask,attrs,flags,plan,blocks,need,pred,t,s,out,tx,sx=q[3:]
        assert not pred and 0<=t<=128 and 0<=s<=128 and out>=0 and tx==ct and sx==cs,(i,q,ct,cs)
        assert all(-1<=a<37 for a in ks)
        ct+=t;cs+=s
        tasks.append(dict(i=i,ks=ks,mask=mask,attrs=attrs,flags=flags,plan=plan,blocks=blocks,
                   need=need,tensors=t,scalars=s,output=out,fanin=[x&0x7fff for x in dst[rev[i]:rev[i+1]]]))
    assert ct==nt and cs==ns
    return dict(bytes=size,sha=digest(b),boundary=digest(c),tasks=tasks,edges=e,roots=nr,heap=heap,
                relative=nt-params,params=params,scalars=ns,bindings=nb,space=space)
def main():
    root=Path(__file__).resolve().parents[1]/'work'
    tag,*selector=sys.argv[1:]
    assert tag.isalnum() and selector and root.resolve()==root
    d=root/'logs'/tag
    d.mkdir()
    items=[]
    for pair in selector:
        src,label=pair.split('_')
        assert src.isalnum() and re.fullmatch('Z[A-Z0-9]+',label)
        log=(root/'logs'/src/'geometry.log').read_text()
        assert log.endswith('OBSERVED '+src+'\n')
        segment=log.split('SYMBOLIC '+label+' ')[1].split('OBSERVATION PASS '+label)[0]
        program=segment.splitlines()[0]
        keys=re.findall('^IDENTITY 0 s([0-9]+)\\.img ',segment,re.M)
        assert keys
        for i in keys:
            blobs=[]
            for suffix in ['img','key']:
                name='s'+i+'.'+suffix
                files=[root/'tmp'/src/label/str(j)/name for j in range(4)]
                assert all(p.resolve()==p for p in files)
                b=files[0].read_bytes()
                for j,p in enumerate(files):
                    assert b==p.read_bytes() and f'IDENTITY {j} {name} {len(b)} {digest(b)} 0 []' in segment
                blobs.append(b)
            z=parse(*blobs)
            assert re.fullmatch('[0-9a-f]{64}',program)
            items.append(dict(src=src,arm=label,phase=int(i),program=program,**z))
            for postfix,b in zip(['descriptor','layout'],blobs):
                with (d/(label+'_'+i+'_'+postfix+'.bin')).open('xb') as q:q.write(b)
            print('LAYOUT',label,i,z['bytes'],z['params'],z['relative'],z['scalars'],z['sha'][:10],flush=True)
    with (d/'definition_map.json').open('x') as f:json.dump(items,f)
    print('SYMBOLIC MAP PASS',len(items))
if __name__=='__main__':main()
