"""Compare emitted executors while preserving the full-file hash for every image.
The public pack contains field receipts only. The private pack reopens every payload.
"""
from common import *
from struct import unpack_from

def describe(data):
    head=unpack_from('<16sHHIQQQIHHHHHH',data)
    magic,typ,mach,ver,entry,po,so,flags,eh,pe,pn,se,sn,si=head
    assert magic[:7]==b'\x7fELF\x02\x01\x01'
    assert (typ,mach,ver,eh,pe,se)==(2,4137,1,64,56,64)
    assert po+pe*pn<=len(data) and so+se*sn<=len(data) and 0<si<sn
    segments=[unpack_from('<IIQQQQQQ',data,po+pe*i)for i in range(pn)]
    sections=[unpack_from('<IIQQQQIIQQ',data,so+se*i)for i in range(sn)]
    start=sections[si][4]
    assert sections[si][1]==3
    fields={}
    for k in sections:
        index,t,attr,vma,off,size,link,info,align,e=k
        assert index<sections[si][5] and off<=len(data)
        name=data[start+index:data.index(0,start+index,start+sections[si][5])].decode()
        assert name not in fields and (t==8 or off+size<=len(data))
        fields[name]=k
    load,= [p for p in segments if p[0]==1]
    typ,attr,off,vma,phys,n,mem,align=load
    assert attr==5 and n==mem and off+n<=len(data) and vma<=entry<vma+n
    assert [s for s,q in fields.items() if q[2]&2]==['.text']
    assert fields['.text'][1:6]==(1,6,vma,off,n)
    def readsec(name):
        _,t,at,v,where,size,*_=fields[name]
        assert t!=8
        return data[where:where+size]
    assert readsec('.text')==data[off:off+n]
    return dict(file=len(data),machine=mach,flags=flags,entry=entry,offset=off,vma=vma,phys=phys,
            align=align,permissions=attr,code_bytes=n,load_sha=sha(readsec('.text')),
            stack=readsec('.ascend.stack.size.record').hex(),arg_sizes=readsec('__CCE_KernelArgSize').hex(),
            debug_str=sha(readsec('.debug_str')),symbols=sha(readsec('.symtab')))

def emit(path):
    keys={}
    for f in sorted(path.glob('*.bin')):
        b=f.read_bytes()
        assert sha(b)==f.stem and f.stem not in keys
        keys[f.stem]=describe(b)
    return (json.dumps(keys,sort_keys=True,separators=(',',':'))+'\n').encode()

def run(partial=False):
    meta=read('executor_crosscheck')
    public=(ROOT/'evidence/PUBLIC.json').exists()
    fields={}
    for tag in sorted(set(r['snapshot']for r in meta)):
        p=RAW/tag
        values=json.loads((p/'elf_fields.json').read_bytes() if public else emit(p))
        for digest,d in values.items():assert fields.setdefault(digest,d)==d
    if not partial:assert set(fields)==set(r['executor']for r in meta)
    f=fields[one(r['executor']for r in meta if r['build']=='F')]
    out=[]
    for r in meta:
        k=r['executor'];v=fields[k]
        assert v['code_bytes']>0 and v['permissions']==5 and 0<=v['offset']<=v['file']-v['code_bytes']
        assert all(re.fullmatch('[0-9a-f]{64}',v[s])for s in ('load_sha','debug_str','symbols'))
        core=('flags','machine','entry','offset','vma','phys','align','code_bytes','load_sha','stack','arg_sizes')
        match=all(f[z]==v[z]for z in core)
        # All profiles in the primary test have to use the unmodified F executor.
        assert match==(r['build']!='R'),r['build']
        out.append(dict(build=r['build'],executor=k,load_equal_F=int(match),**dict(sorted(v.items()))))
    write('elf_fields',out)
    print('Executor ELF receipts',len(out),'same load and ABI as F',sum(r['load_equal_F']for r in out))
if __name__=='__main__':run('--partial' in sys.argv)
