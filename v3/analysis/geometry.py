"""Host diagnostics on synthetic external addresses; content checks, never a clock source."""
from common import *
import shlex
def ints(s):return {a:int(b) for a,b in (x.split('=') for x in s)}
def check(tag,data,images=None,labels=None):
    code=None;seen=[];output=[];identity={}
    for line in data.splitlines():
        op,*v=line.split()
        if op=='COMPILE':
            assert code is None and int(v[1])==20
            code=v[0]
            idx=-1
        elif op=='SYMBOLIC':
            assert code==v[0] and code not in seen
            seen.append(code)
            program=v[1]
            if images:assert program==images[code]['shell']
        elif op=='CAPACITY':
            idx+=1
            card=dict(capacity=int(v[0]),**ints(v[1:]))
            n,ext=card['capacity'],card['external']
            assert (n,ext)==[(16384,0),(16384,1),(256,0),(256,1)][idx]
            assert card['header']==128 and card['mirror']==128+5057*n
            assert card['invocations']+7==card['tasks']<=48<=n
            assert 1<=card['definitions']<=3
            if not idx:ref=card
            else:assert dict(card,external=0,capacity=16384,mirror=ref['mirror'])==ref
            entries={}
        elif op=='DEFINITION':
            key=int(v[0])
            r=ints(v[1:])
            assert key==len(entries) and not r['scalars'] and not r['predicates']
            entries[key]=dict(tag=tag,arm=code,program=program,test=idx,**card,number=key,**{'inner_'+k:t for k,t in r.items()})
        elif op=='GEOMETRY':
            assert v[0]=='OBSERVED' and int(v[1])==len(entries)==card['definitions']
        elif op=='IDENTITY':
            assert int(v[0])==idx and int(v[4])==0 and v[5:]==['[]']
            m=re.fullmatch(r's([0-9]+)\.(key|img)',v[1])
            row=entries[int(m[1])]
            assert int(v[2])==(row['inner_bytes'] if m[2]=='img' else row['inner_boundary']*64)
            assert re.fullmatch('[0-9a-f]{64}',v[3]) and m[2] not in row
            row[m[2]]=v[3]
            assert identity.setdefault((code,v[1]),v[3])==v[3]
            if m[2]=='key':
                assert 'img' in row
                output.append(row)
        elif op=='OBSERVATION':
            assert idx==3 and v==['PASS',code]
            assert len([r for r in output if r['arm']==code])==4*card['definitions']
            code=None
        else:assert op=='OBSERVED' and v==[tag]
    assert code is None and seen and (not labels or seen==labels) and data.endswith('OBSERVED '+tag+'\n')
    return output
def calculate():
    rows=[]
    images={q['arm']:q for q in read('build_images')}
    for j in json.loads((ROOT/'logs/queue.json').read_bytes()):
        cmd=shlex.split(shlex.split(j['lex'])[-1])
        if j.get('status')!='completed (exit=0)' or cmd[:2]!=['bash','code/v3/observe_geometry.sh']:continue
        tag=j['tag']
        assert not j['dev'] and cmd[2]==tag
        rows+=check(tag,(RAW/tag/'geometry.log').read_text(),images,cmd[3:])
    examples={r['arm']:r for r in rows if r['number']==r['test']==0}
    assert examples['ZP0']['img']==examples['ZTP']['img']
    assert examples['ZU0']['key']==examples['ZAY']['key'] and examples['ZU0']['img']!=examples['ZAY']['img']
    write('host_geometry',rows)
    print('Synthetic external layouts checked',len(rows))
if __name__=='__main__':calculate()
