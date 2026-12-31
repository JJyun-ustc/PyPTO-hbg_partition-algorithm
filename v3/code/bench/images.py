"""Independent wire readout of each CPU-prepared callable and its actual compiler options.
Offsets follow the static_asserts in src/common/task_interface/callable.h of the source under test.
"""
import hashlib,json,re,shlex,sys,struct
from pathlib import Path

WORK=Path(__file__).resolve().parents[1]/'work'
def sha(data):
    return hashlib.sha256(data).hexdigest()

def parse(data):
    def u(k):
        return struct.unpack_from('<I',data,k)[0]
    hdr=17568
    count=u(17484)
    assert count==37 and u(17564)==0 and u(1028)>0
    end=hdr+u(1028)
    out=dict(version=u(17556),total=len(data),digest=sha(data),head=sha(data[:hdr]),orch=u(1028),
             program=sha(data[hdr:end]),kernels=[])
    for i in range(count):
        func=u(1100+4*i)
        start=hdr+u(9292+4*i)
        assert start==hdr+((end-hdr+63)//64)*64 and u(start+132)>0
        size=u(start+132)
        offset=start+192
        assert offset+size<=len(data)
        end=offset+size
        out['kernels'].append(dict(id=func,offset=offset,n=size,sig=sha(data[start:offset]),binary=sha(data[offset:end])))
    assert end==len(data) and sorted(k['id'] for k in out['kernels'])==list(range(37))
    return out

def modes(path):
    records={}
    where=path/'build/cache/a2a3/onboard/host_build_graph'
    for f in sorted(where.rglob('compile_commands.json')):
        units=json.loads(f.read_bytes())
        for row in units:
            src=Path(row['file'])
            if src.suffix not in ('.cpp','.cc','.c','.cxx'):continue
            args=shlex.split(row['command'])
            opts=[a for a in args if a.startswith(('-march=','-mcpu=','-mtune=','-O','-g','-std=','-f','-D','-W','-mllvm'))
                  and not re.search(r'[/\\: ]',a)]
            obj=Path(args[args.index('-o')+1]) if '-o' in args else Path('unknown')
            target=next((p for p in obj.parts if p.endswith('.dir')),'unit')
            relative=src.relative_to(path).as_posix() if src.is_relative_to(path) else '/'.join(src.parts[-2:])
            stem=f.parent.relative_to(where).as_posix()+'/'+target
            value=dict(tool=Path(args[0]).name,opts=opts)
            num=1
            while stem+'/'+str(num)+'/'+relative in records:num+=1
            records[stem+'/'+str(num)+'/'+relative]=value
    assert records and any(k.endswith('/scheduler_dispatch.cpp') for k in records)
    assert any(k.endswith('/graph_submit.cpp') for k in records)
    return records

def record(tag,names):
    assert names and all(re.fullmatch('[A-Za-z0-9]+',name) for name in names)
    out=WORK/'logs'/tag
    out.mkdir()
    result={}
    for name in names:
        d=WORK/name
        root=WORK/'logs'
        key=(root/(name+'.artifact')).read_text().strip()
        assert re.fullmatch('[a-f0-9]{64}',key)
        artifact=d/'build/cache/kernels'/key/'callable.bin'
        data=artifact.read_bytes()
        meta=parse(data)
        assert (root/(name+'.sha')).read_text().splitlines()[-1].split()==[meta['digest'],artifact.relative_to(d).as_posix()]
        cfg=modes(d)
        result[name]=dict(build=name,manifest=sha((WORK/(name+'.sha256')).read_bytes()),key=key,meta=meta,
                          pin=(d/'pto_isa.pin').read_text().strip(),options=cfg)
        (out/(name+'.bin')).write_bytes(data)
        print('IMAGE',name,'units',len(cfg),'kernels',len(meta['kernels']),'bytes',len(data),'sha',meta['digest'][:14])
    (out/'image_index.json').write_bytes((json.dumps(result,sort_keys=True,indent=2)+'\n').encode())
    print('IMAGE PASS',len(result))
if __name__=='__main__':record(sys.argv[1],sys.argv[2:])
