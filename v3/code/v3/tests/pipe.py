"""Dependency and address simulator for the straight-line PTO programs.
Model four independent in-order pipes. No source-level barrier across independent commands is presumed.
"""
import sys,re,random,json,hashlib
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from kernels import *
from make import read_arm
def run(ops,tile,rand,wide=False):
    w,pa,pb,a,b,c,ks,ns,base,ra,d=tile
    t=16384//w;piece=4*t
    # Byte extents of actual assignments, each memory checked separately.
    spaces=[(524288,[(0,32768)]+[(32768+131072*i,131072) for i in range(d)]),
            (65536,[(0,t*32),(t*32,t*32)]),(65536,[(0,32768),(32768,32768)]),
            (131072,[(i*16384,w*64) for i in range(2 if w==256 else 1)])]
    if wide:
        assert (w,t,d,ra)==(1024,16,2,True)
        spaces[1]=(65536,[(0,32768)])
    for limit,slots in spaces:
        end=0
        for origin,length in slots:
            assert origin>=end and not origin%512 and length>0 and origin+length<=limit
            end=origin+length
    pipes=('MTE2','MTE1','M','FIX')
    stream={p:[] for p in pipes}
    seg=0
    for x,*v in ops:
        if x=='begin':
            assert v==[seg]
            continue
        if x=='end':
            for p in stream.values():p.append(('sync',seg))
            seg+=1;continue
        p=v[0] if x=='put' else v[1] if x=='get' else dict(a='MTE2',b='MTE2',extract='MTE1',whole='MTE1',multiply='M',store='FIX')[x]
        stream[p].append((x,*v))
    assert seg==(2 if w==256 else 1)
    ptr=dict.fromkeys(pipes,0)
    token=set();A=set();left=set();B={};L={};seen=[];done=part=0
    while not all(ptr[p]==len(stream[p]) for p in pipes):
        front={p:stream[p][ptr[p]] for p in pipes if ptr[p]<len(stream[p])}
        if all(x[0]=='sync' for x in front.values()):
            assert len(front)==4 and not token and not B and not L and not A and not left
            assert all(x[1]==part for x in front.values()) and done==part+1 and seen==list(range(0,1024,t))
            for p in front:ptr[p]+=1
            part+=1
            seen=[]
            continue
        eligible=[(p,x) for p,x in front.items() if x[0]!='sync' and (x[0]!='get' or x[1:] in token)]
        assert eligible
        p,(x,*v)=rand.choice(eligible);ptr[p]+=1
        if x=='put':
            assert tuple(v) not in token and 0<=v[2]<=2
            token.add(tuple(v))
        elif x=='get':token.remove(tuple(v))
        elif x=='a':
            o,h=v
            assert h==(1024 if ra else piece) and not (32*o)%512 and 0<=o<=1024-h
            z=set(range(o,o+h,t))
            assert not A.intersection(z)
            A.update(z)
        elif x=='b':
            idx,j=v
            assert idx not in B and idx==j%d and 0<=j<1024//piece
            B[idx]=(j,set(range(4)))
        elif x=='whole':
            assert wide and A==set(range(0,1024,t)) and not left and not v
            left.update(A)
            A.clear()
        elif x=='extract':
            r,j,i=v
            assert r==i%2 and r not in L and i//4==j and j%d in B
            assert B[j%d][0]==j and i%4 in B[j%d][1]
            B[j%d][1].remove(i%4)
            if not B[j%d][1]:B.pop(j%d)
            if not wide:A.remove(i*t)
            L[r]=i*t
        elif x=='multiply':
            r,i=v
            assert L.pop(r)==i*t and i==len(seen)
            if wide:left.remove(i*t)
            seen.append(i*t)
        else:
            assert x=='store' and seen==list(range(0,1024,t)) and v[0]==done==part
            done+=1
    assert done==seg==part and not token
def check(name,flags):
    tile=config(name,flags)
    ops=program(name,flags)
    rand=random.Random(8937)
    wide=tile[0]==1024 and flags['PIPE']&7==5
    assert ops.count(('whole',))==int(wide)
    for t in range(32):run(ops,tile,rand,wide)
    for kind in ['put','get','a','b','extract','multiply','store']+(['whole'] if wide else []):
        bad=ops[:];del bad[next(i for i,v in enumerate(bad) if v[0]==kind)]
        try:run(bad,tile,rand,wide)
        except (AssertionError,KeyError):continue
        raise AssertionError((kind,'accepted'))
    return len(ops)
def emit_test(root,label):
    flags=read_arm(label)['flags']
    tested=set()
    for path,name in replacements(flags).items():
        content=(root/path).read_text()
        assert content==emit((root.parent/'F'/path).read_text(),name,flags)
        cfg=config(name,flags)
        if cfg not in tested:
            length=check(name,flags)
            print('K PROFILE',name,cfg[0],int(cfg[-2]),cfg[-1],length,
                  hashlib.sha256(content.encode()).hexdigest())
            tested.add(cfg)
    print('EMITTER PASS',label,'kernels',len(replacements(flags)),'event_schedules',len(tested))
if __name__=='__main__':
    assert __debug__
    if len(sys.argv)>1:emit_test(Path(sys.argv[1]),sys.argv[2])
    else:
        for mode in [1,2,3,4,5,12,13,20,28]:
            f=dict(PIPE=mode,SPLIT=0)
            for name in ['down_proj','gate_proj','out_proj','q_proj']:
                if name in replacements(f).values():print(name,mode,check(name,f))
