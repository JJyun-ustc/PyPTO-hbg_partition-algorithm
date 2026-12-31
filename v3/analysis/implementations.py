"""Re-emit the complete topology-only reference bytes from the DAG and scalar ABI.
Re-evaluate arithmetic, synchronization and negative controls on the actual FD source.
"""
from common import *
from source_delta import restore
import struct
sys.path[:0]=[str(ROOT/'code/v3'),str(ROOT/'code/v3/tests')]
from make import read_arm,HERE,PREFIX
from terminal_math import run as merge,PATH
from prefix_literal import render
from heads import reject

def rebuild(q):
    tasks=q['tasks']
    n=len(tasks);e=q['edges'];nt=q['params'];ns=q['scalars']
    assert not q['relative'] and not q['heap']
    parents=[t['fanin'] for t in tasks]
    children=[[] for _ in tasks]
    for v,ps in enumerate(parents):
        for u in ps:
            assert u<v and v not in children[u]
            children[u].append(v)
    roots=[i for i,ps in enumerate(parents) if not ps]
    assert len(roots)==q['roots'] and roots
    buf=bytearray(104)
    def field(data,k):
        buf.extend(bytes(-len(buf)%k))
        pos.append(len(buf))
        buf.extend(data)
    pos=[]
    for edges in (children,parents):
        p=[0];y=[]
        for a in edges:
            y.extend(a);p.append(len(y))
        assert p[-1]==e
        field(struct.pack('<%di'%(n+1),*p),4)
        field(struct.pack('<%dH'%e,*y),2)
    field(struct.pack('<%dH'%len(roots),*roots),2)
    field(bytes(n*8),8)
    body=bytearray()
    tensors=scalars=0
    for i,t in enumerate(tasks):
        assert i==t['i'] and t['plan']==3 and 0<=t['scalars']<=16
        entry=bytearray(80)
        struct.pack_into('<3i4BhhH2x5i',entry,0,*t['ks'],t['mask'],t['attrs'],t['flags'],3,
                         t['blocks'],t['need'],0,t['tensors'],t['scalars'],t['output'],tensors,scalars)
        tensors+=t['tensors']
        scalars+=t['scalars']
        entry[64:64+t['scalars']]=bytes([7])*t['scalars']
        body.extend(entry)
    assert tensors==nt and scalars==ns
    field(body,8);end=len(buf)
    pos+=[end,end+96*nt,end+96*nt+8*ns,0]
    assert pos[9]+4*ns==q['bytes']
    struct.pack_into('<2Q21I',buf,0,0,0,q['bytes'],n,e,len(roots),q['bindings'],0,nt,ns,0,q['space'],*pos)
    return bytes(buf)

def run():
    base=restore()['F']
    desc={(q['arm'],q['phase']):q for q in json.loads((RAW/'mapB/definition_map.json').read_bytes())}
    headers={};meta=[]
    for family,count in [('ZP0',1),('ZW2',3)]:
        rebuilt={}
        for j in range(count):
            q=desc[family,j]
            raw=rebuild(q)
            if not (ROOT/'evidence/PUBLIC.json').exists():
                original=(RAW/'mapB'/f'{family}_{j}_descriptor.bin').read_bytes()
                assert sha(original)==q['sha'] and original[:len(raw)]==raw
            rebuilt[j]=raw+bytes(q['bytes']-len(raw))
            meta.append(dict(family=family,phase=j,tasks=len(q['tasks']),edges=q['edges'],
                             roots=q['roots'],bytes=len(raw)-8,chunks=(len(raw)-8+255)//256,
                             payload_excluded=q['bytes']-len(raw),digest=sha(raw[8:])))
        headers[family]=render(family,lambda l,i:rebuilt[i])
        for j in range(count):
            import copy
            bad=copy.deepcopy(desc[family,j]);bad['tasks'][-1]['plan']=0
            reject(lambda:rebuild(bad))
            bad=copy.deepcopy(desc[family,j]);bad['tasks'][0]['fanin']=[0]
            reject(lambda:rebuild(bad))
    fd={};mb=[];proof=[]
    for file in sorted((HERE/'arms').glob('Z*.json')):
        d=read_arm(file.stem)
        f=d['flags']
        patches=d['overlays']
        def get(k):
            if k not in patches:return base[k]
            p=patches[k]
            payload=(HERE/'revisions'/p['revision']/k).read_bytes()
            assert sha(payload)==p['sha256']
            return payload
        if f['PASS']&32:
            family='ZW2' if f['CUT']==5 else 'ZP0'
            data=get(PREFIX+'v3_exact_data.h')
            assert data==headers[family]
            proof.append(dict(arm=file.stem,family=family,bytes=len(data),digest=sha(data),
                                 verifier=sha(get(PREFIX+'v3_exact.h'))))
        if f['TUNE']&12:
            k={12:1,4:2,8:3}[f['TUNE']&12]
            paths={}
            def access(name):
                code=get(PATH+name)
                paths[name]=sha(code)
                return code.decode('utf8')
            stats=merge(access,k)
            digest=sha(json.dumps(paths,sort_keys=True).encode())
            fd.setdefault((k,digest),stats)
            assert fd[k,digest]==stats
            mb.append(dict(arm=file.stem,source_files=len(paths),digest=digest,**stats))
    assert {a['family'] for a in proof}==set(headers)
    assert {a['pieces'] for a in mb}=={1,2,3}
    write('proof_literal',meta)
    write('proof_arms',proof)
    write('proof_terminal',mb)
    print('Template bytes regenerated from normalized topology',sum(a['bytes'] for a in meta),
          'matched source overlays',len(proof),'split checks',len(mb))
if __name__=='__main__':run()
