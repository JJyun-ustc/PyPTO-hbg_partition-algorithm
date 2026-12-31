"""Reconcile each host registration with the CPU-prebuilt wire image.
The public lines keep only relative code offsets, lengths and logged FNV fields.
This is a check on host records, not a readback of instruction memory.
"""
from common import *
from struct import pack
MARK='HBG_LOAD_MAP '
def digest(data):
    # Runtime ABI: FNV-1a-64. Binary integrity also uses SHA-256 (images_check).
    state=14695981039346656037
    for b in data:state=((state^b)*1099511628211)&18446744073709551615
    return f'{state:016x}'
def cpu(meta,path):
    raw=path.read_bytes()
    assert sha(raw)==meta['digest'] and len(raw)==meta['total']
    children=[pack('<i',37)];hashes=[];ids=[]
    for c in meta['kernels']:
        off=c['offset'];size=c['n'];code=raw[off:off+size]
        assert len(code)==size and sha(code)==c['binary']
        children.extend([pack('<iI',c['id'],size),code])
        hashes.append(digest(code));ids.append(c['id'])
    assert sorted(ids)==list(range(37))
    return dict(chip=digest(raw),cores=digest(b''.join(children)),code=hashes)
def number(values,k):
    return int(values[k],0)
def fields(text,tag,count):
    part='Callable '+tag+': '
    lines=[t.split(part,1)[1].strip() for t in text.splitlines() if part in t]
    assert len(lines)==count,(tag,len(lines))
    return [dict(re.findall(r'(\w+)=([a-zA-Z0-9_.]+)',r)) for r in lines]
def decode(raw):
    image=one(fields(raw,'image',1))
    directory=one(fields(raw,'registration',1))
    logs=fields(raw,'code',37)
    for line in [directory]+logs:
        for k in ('device','runner','chip_hash'):assert line[k]==image[k]
    assert int(image['children'])==37 and number(directory,'host_dlopen_count')==1
    start=number(image,'chip_dev')
    assert start and start%64==0
    rows=[]
    for r in logs:
        assert number(r,'chip_dev')==start
        p=number(r,'code_begin')-start;q=number(r,'code_end_exclusive')-start
        assert p>0 and q-p==number(r,'code_bytes')>0
        rows.append([number(r,'func_id'),p,q-p,f"{number(r,'code_fnv1a64'):016x}"])
    return dict(chip=f"{number(image,'chip_hash'):016x}",cores=f"{number(directory,'aicore_image_hash'):016x}",
        upload=number(image,'upload_bytes'),records=rows)
def public_line(data):
    return MARK+json.dumps(decode(data),separators=(',',':'))
def check(entry,d):
    kernels=entry['meta']['kernels']
    assert len(kernels)==len(d['records'])==len(entry['code'])==37
    expected=entry['meta']['total']
    # One func_id -> child object table, no second entry table for this task.
    assert d['upload']==((expected+63)//64)*64+37*8,(entry['build'],d['upload'],expected)
    assert d['chip']==entry['chip'] and d['cores']==entry['cores'],entry['build']
    for n,(k,v) in enumerate(zip(kernels,d['records'])):
        assert v==[k['id'],k['offset'],k['n'],entry['code'][n]],(entry['build'],n)
def run():
    public=(ROOT/'evidence/PUBLIC.json').is_file()
    if public:
        keys={}
        for r in read('load_receipts',ROOT/'evidence'):
            keys[r['build']]=dict(chip=r['chip'],cores=r['cores'],code=r['per_kernel'].split())
    images={};items=[];starts=[];slots=[];counts=Counter();by_content={};by_chip={}
    for f in sorted(RAW.glob('*/image_index.json')):
        for a,h in json.loads(f.read_bytes()).items():
            assert a not in images and h['build']==a
            meta=h['meta']
            desc=keys[a] if public else cpu(meta,f.parent/(a+'.bin'))
            assert all(re.fullmatch('[a-f0-9]{16}',v) for v in [desc['chip'],desc['cores']]+desc['code'])
            assert by_chip.setdefault(meta['digest'],desc['chip'])==desc['chip']
            images[a]=dict(build=a,meta=meta,**desc)
            for k,v in zip(meta['kernels'],desc['code']):
                assert by_content.setdefault(k['binary'],v)==v
                slots.append(dict(build=a,kernel=k['id'],offset=k['offset'],bytes=k['n'],digest=k['binary'],fnv=v))
    if public:assert set(keys)==set(images)
    sources=read('run_receipts')
    for r in sources:
        a=r['build'];info=images[a]
        file=one((RAW/r['tag']).glob('[0-9]*_'+r['label']))/'full.log'
        data=file.read_text(errors='replace')
        if public:
            receipt=json.loads(one(z[len(MARK):] for z in data.splitlines() if z.startswith(MARK)))
        else:
            receipt=decode(data)
        check(info,receipt)
        counts[a]+=1
        starts.append(dict(tag=r['tag'],label=r['label'],build=a,mode=r['mode'],n=r['n'],
            chip=receipt['chip'],cores=receipt['cores'],upload=receipt['upload'],objects=len(receipt['records'])))
    for a,d in sorted(images.items()):
        items.append(dict(build=a,chip=d['chip'],cores=d['cores'],per_kernel=' '.join(d['code']),
                     observed=counts[a],wire_bytes=d['meta']['total']))
    assert sum(counts.values())==len(sources)
    write('load_positions',slots)
    write('load_starts',starts)
    write('load_images',items)
    print('Load verification',len(images),'images',len(starts),'records',37*len(starts),'entries',
          len(by_content),'distinct code slices',sum(r['observed']==0 for r in items),'unobserved')
if __name__=='__main__':run()
