"""A second verifier of the emitted PTO event program, independent of FIFO simulation.
For each pipeline all commands execute in program order. The nth wait follows
the nth set on that directional channel. A PIPE_ALL joins all four tails.
Check reachability (all legal extensions), not a random schedule.
"""
from pathlib import Path
import sys,json,hashlib
from collections import Counter,defaultdict
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from kernels import config,program,emit,replacements
from make import read_arm,HERE,F
pipes=['MTE2','MTE1','M','FIX']
class Unsafe(Exception):pass
def prove(name,flags,cut=None):
    w,*_,resident,depth=config(name,flags)
    t=16384//w
    tile=4*t
    wide=w==1024 and flags['PIPE']&7==5
    fragments=1024//tile
    masks=[0]
    tail={k:0 for k in pipes}
    history={}
    events={}
    signals=Counter()
    cmds=Counter()
    kicks=[];first=[];opened=False;seen=[]
    deps=eventpairs=checks=0
    def before(a,b):return a==0 or bool(masks[b]>>a&1)
    def follows(a,b,reason):
        nonlocal checks
        checks+=1
        if not before(a,b):raise Unsafe((reason,a,b))
    def append(ps,more=()):
        nonlocal deps
        pp={tail[p] for p in ps}|set(more)
        current=len(masks)
        bits=0
        for x in pp:
            assert 0<=x<current
            if x:
                bits|=(1<<x)|masks[x]
                deps+=1
        masks.append(bits)
        for p in ps:tail[p]=current
        return current
    def slot(resource,i,value,write):
        key=tuple(resource)
        stamp,writer,reads=history.get(key,(None,0,[]))
        if write:
            for a in [writer]+reads:
                if a==i:assert a!=writer and key[0]=='Acc'  # one read-modify-write instruction
                else:follows(a,i,('overlap',key))
            history[key]=(value,i,[])
        else:
            assert stamp==value,(resource,stamp,value)
            follows(writer,i,('stale',key))
            reads.append(i)
    for opn,(kind,*args) in enumerate(program(name,flags)):
        if kind=='begin':
            part=args[0]
            assert not opened and part==len(seen)
            opened=True
            continue
        if kind=='end':
            assert opened
            if part==0 and cut=='alias':append(pipes[:3])  # isolate delayed FIX, still order all other pipes
            elif not (part==0 and cut=='missing'):append(pipes)
            opened=False
            continue
        if kind in ('put','get'):
            direction=tuple(args)
            a,b,ev=direction
            assert 0<=ev<3
            if cut in ('alias','missing') and (a,b)==('FIX','M') and part==0:continue
            last_put,last_wait=events.get(direction,(0,0))
            if kind=='put':
                i=append([a])
                assert last_put==0
                follows(last_wait,i,('lost set',direction))
                events[direction]=(i,0)
                signals[direction]+=1
            else:
                assert last_put
                i=append([b],[last_put] if cut!=direction else [])
                events[direction]=(0,i)
                eventpairs+=1
            continue
        cmds[kind]+=1
        if kind=='a':
            i=append(['MTE2'])
            off,size=args
            assert size==(1024 if resident else tile)
            for k in range(off,off+size,t):
                slot(('A',k),i,(part,k),True)
        if kind=='b':
            i=append(['MTE2'])
            s,j=args
            assert s==j%depth
            for k in range(4):slot(('B',s,k),i,(part,4*j+k),True)
        if kind=='whole':
            assert wide and cmds[kind]==1 and not args
            i=append(['MTE1'])
            for k in range(64):
                slot(('A',k*t),i,(part,k*t),False)
                slot(('Left',k),i,(part,k),True)
        if kind=='extract':
            i=append(['MTE1']);r,j,k=args
            if not wide:slot(('A',k*t),i,(part,k*t),False)
            slot(('B',j%depth,k%4),i,(part,k),False)
            slot(('Right' if wide else 'LeftRight',r),i,(part,k),True)
        # Each atom represents a 16 KiB Acc interval. A 1024-wide FP32
        # tile occupies four intervals with a shared lifetime.
        idx=0 if cut in ('alias','missing') else part
        if kind=='multiply':
            i=append(['M']);r,k=args
            if wide:slot(('Left',k),i,(part,k),False)
            slot(('Right' if wide else 'LeftRight',r),i,(part,k),False)
            if k==0:
                first.append(opn)
                kicks.append((cmds['a'],cmds['b'],cmds['extract'],eventpairs))
            for j in range(idx,idx+w//256):
                if k:slot(('Acc',j),i,(part,k-1),False)
                slot(('Acc',j),i,(part,k),True)
        if kind=='store':
            i=append(['FIX'])
            for j in range(idx,idx+w//256):slot(('Acc',j),i,(part,1024//t-1),False)
            assert args[0]==part
            seen.append(part)
    assert not opened and not any(a for a,b in events.values())
    assert seen==list(range(2 if w==256 else 1))
    assert sum(signals.values())==eventpairs and cmds['whole']==int(wide)
    assert cmds['multiply']==cmds['extract']==len(seen)*1024//t and cmds['b']==fragments*len(seen)
    return dict(width=w,resident=int(resident),depth=depth,nodes=len(masks)-1,edges=deps,
                obligations=checks,events=eventpairs,first_op_index=first[0],
                first_a=kicks[0][0],first_b=kicks[0][1],first_extract=kicks[0][2],
                first_wait=kicks[0][3],**cmds)
def family(name,flags):
    stats=prove(name,flags)
    for channel in [('MTE2','MTE1',0),('MTE1','MTE2',0),('MTE1','M',0),('M','MTE1',0),('M','FIX',0)]:
        try:prove(name,flags,channel)
        except Unsafe:pass
        else:raise AssertionError(('unnecessary?',name,channel))
    if stats['width']==256:
        try:prove(name,flags,'missing')
        except Unsafe:pass
        else:raise AssertionError('all-pipe guard missing')
        try:prove(name,flags,'alias')
        except Unsafe as unsafe:
            assert unsafe.args[0][0]==('overlap',('Acc',0)),unsafe
        else:raise AssertionError('delayed writeback was overwritten')
    return stats
def check_views(src):
    import re
    assert src.count('TEXTRACT(whole_left,at0,0,0);')==1 and 'TEXTRACT(lt' not in src
    assert src.count('TASSIGN(whole_left,static_cast<uint64_t>(0));')==1
    assert 'LTFull whole_left(16,1024);' in src
    assert 'using LTFull = Tile<TileType::Left, bfloat16_t, 16, 1024, BLayout::RowMajor, -1, -1, SLayout::RowMajor, 512,' in src
    assert 'using LT = Tile<TileType::Left, bfloat16_t, 16, 16, BLayout::RowMajor, -1, -1, SLayout::RowMajor, 512,' in src
    offsets=re.findall(r'TASSIGN\(lt(\d+),static_cast<uint64_t>\((\d+)\)\);',src)
    assert [(int(i),int(j)) for i,j in offsets]==[(i,i*512) for i in range(64)]
    reads=re.findall(r'TMATMUL(?:_ACC)?\(ct,(?:ct,)?lt(\d+),rt(\d+)\);',src)
    assert [(int(i),int(j)) for i,j in reads]==[(i,i%2) for i in range(64)]
    # Enumerate every bfloat16 address in the 64 disjoint fractals. In NZ
    # and ZZ with a single M fractal, the block index is the K fractal.
    covered=set()
    for index,base in offsets:
        for row in range(16):
            for col in range(16):
                k=16*int(index)+col
                phys=512*(k//16)+32*row+2*(k%16)
                assert 0<=phys<32768 and phys==int(base)+2*(row*16+col) and phys not in covered
                covered.add(phys)
    assert covered==set(range(0,32768,2))
def test_arm(label,source=True):
    d=read_arm(label)
    flags=d['flags']
    assert flags['PIPE']
    rows=[]
    for path,name in replacements(flags).items():
        patch=d['overlays'][path]
        actual=HERE/'revisions'/patch['revision']/path
        if source:
            assert actual.read_bytes()==(F.parent/label/path).read_bytes()
            assert actual.read_text()==emit((F/path).read_text(),name,flags)
        assert hashlib.sha256(actual.read_bytes()).hexdigest()==patch['sha256']
        if flags['PIPE']&7==5 and config(name,flags)[0]==1024:check_views(actual.read_text())
        rows.append(dict(label=label,kernel=name,**family(name,flags)))
    return rows
if __name__=='__main__':
    assert __debug__
    if len(sys.argv)>1:
        for arm in sys.argv[1:]:
            print(json.dumps(test_arm(arm)))
    else:
        for mode in [1,2,3,4,5,8,13,16,24,25,26,27,28]:
            flags=dict(PIPE=mode,SPLIT=0)
            for name in set(replacements(flags).values()):family(name,flags)
            print('UNIVERSAL FIFO PASS',mode)
