"""Instrumented host replay, only with synthetic descriptor arrays.
Input is the compiled orchestration from a guard-qualified benchmark. No card use.
"""
import hashlib,json,os,sys,struct,subprocess as sp,shlex,re,collections
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
here=Path(__file__).resolve().parent
work=here.parent/'work'
sys.path.insert(0,str(here.parent/'bench'))
from images import parse,sha
tag,label=sys.argv[1:]
assert re.fullmatch(r'Z[A-Z0-9]+',label)
src=work/label
assert src.resolve()==src and src.is_dir()
temp=Path(os.environ['TMPDIR'])/label
assert temp.resolve()==temp and temp.is_relative_to(work/'tmp')
temp.mkdir()
db=src/'build/cache/a2a3/onboard/host_build_graph/host/compile_commands.json'
rows=json.loads(db.read_bytes())
units=[x for x in rows if (x['file'].startswith(str(src/'src/common/host_build_graph/')) or
                 x['file'].startswith(str(src/'src/common/log/'))) and 'host_runtime.dir/' in x['command']]
def driver(r):
    a=shlex.split(r['command'])
    assert a[0].endswith('g++') or a[0].endswith('c++')
    flags=[]
    i=1
    while i<len(a):
        if a[i] in ('-o','-MF','-MT'):
            i+=2
            continue
        if a[i] not in ('-g','-MD','-c',r['file']) and not a[i].startswith(('-O','-DNDEBUG')):
            flags.append(a[i])
        i+=1
    return [a[0],*flags,'-O1','-ffunction-sections','-fdata-sections','-UNDEBUG']
pick,=[r for r in units if r['file'].endswith('/graph_submit.cpp')]
# Insert counters into temporary sources only, using audited anchor text.
anchors={
 'geometry.cpp': [('    assert(host.init(memory,', 'hbg3page::start();'),
                 ('    SharedMemoryHandle handle;', 'hbg3page::stop();'),
                 ('    std::printf("CAPACITY ', '''hbg3page::report(capacity,ext,sizeof(ChipTensorMapEntry),
    host.tensor_map.num_buckets,host.tensor_map.pool_size,
    host.tensor_map.next_entry_idx,host.tensor_map.current_used());''')],
 'orchestrator.cpp':[('    orch->task_allocator.init(',1),
                     ('    auto *sm_bytes = static_cast<char *>(sm_base);',2),
                     ('    if (!orch->tensor_map.init_default(',3)],
 'tensormap.cpp':[('    if (replace_buckets) {',4),
                  ('        new_entries.reset(',5),
                  ('        new_free_list.reset(',6),
                  ('    if (grow_heads) {\n        new_heads.reset(',7),
                  ('    reset();\n    return true;',8),
                  ('    return true;\n}\n\nvoid ChipTensorMap::reset()',9)]
}
measuring=tag.startswith("resid")
if measuring:
    g=anchors['geometry.cpp']
    for ix in (1,2):
        q,val=g[ix]
        g[ix]=(q,val+'\n    hbg3page::resident(capacity,ext,'+str(ix)+',host.tensor_map.entry_pool.get(),'+
                       'host.tensor_map.pool_size*sizeof(ChipTensorMapEntry));')
def altered(path):
    if path.name not in anchors:return str(path)
    target=temp/path.name
    s=path.read_text()
    for q,val in anchors[path.name]:
        assert s.count(q)==1,(q,s.count(q))
        call=val if isinstance(val,str) else 'hbg3page::sample(%d);'%val
        s=s.replace(q,'    '+call+'\n'+q)
    target.write_text('#include "pages.h"\n'+('#include "resident.h"\n' if measuring else '')+s)
    return str(target)
def compile_one(pair):
    i,x=pair
    obj=temp/(str(i)+'.o')
    clip=[*driver(x),'-I'+str(here/'revisions/ZU0/src/common/host_build_graph'),'-I'+str(here/'tests'),'-I'+str(Path(x['file']).parent),'-c',altered(Path(x['file'])),'-o',str(obj)]
    p=sp.run(clip,cwd=x['directory'],stdout=sp.PIPE,stderr=sp.STDOUT,text=True)
    if p.returncode:print('FAILED',Path(x['file']).name,p.stdout[-1450:],flush=True)
    return obj,p.returncode
units.append(dict(pick,file=str(here/'tests/geometry.cpp'),command=pick['command'].replace(pick['file'],str(here/'tests/geometry.cpp'))))
print('COMPILE',label,len(units))
with ThreadPoolExecutor(max_workers=4) as t:
    objs=list(t.map(compile_one,enumerate(units)))
assert not any(x[1] for x in objs)
exe=temp/'geometry'
sp.run([driver(pick)[0],*[str(x[0]) for x in objs],'-pthread','-ldl','-Wl,--gc-sections','-o',str(exe)],check=True)
key=(work/'logs'/(label+'.artifact')).read_text().strip()
assert re.fullmatch('[0-9a-f]{64}',key)
call=(src/'build/cache/kernels'/key/'callable.bin').read_bytes()
meta=parse(call)
assert meta['digest']==(work/'logs'/(label+'.sha')).read_text().splitlines()[-1][:64]
raw=call[17568:17568+meta['orch']]
assert raw[:4]==b'\x7fELF' and sha(raw)==meta['program']
so=temp/'entry.so'
so.write_bytes(raw)
original={}
print('SYMBOLIC',label,meta['program'],flush=True)
for i,(scheme,n) in enumerate([(0,16384),(1,16384),(0,256),(1,256)]):
    folder=temp/str(i)
    folder.mkdir()
    p=sp.run([str(exe),str(so),str(scheme),str(n),str(folder/'s')],cwd=temp,check=True)
    seen=set()
    for file in sorted(folder.glob('s*')):
        blob=file.read_bytes();name=file.name
        before=original.setdefault(name,blob)
        assert len(before)==len(blob) and file.suffix in ('.key','.img')
        diff=[j for j,(v,w) in enumerate(zip(before,blob)) if v!=w]
        print('IDENTITY',i,name,len(blob),sha(blob),len(diff),diff[:8],flush=True)
        seen.add(name)
    assert seen and set(original)==seen
print('PAGING PASS',label,flush=True)
