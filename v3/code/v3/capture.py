"""Maintenance only. Freeze a tested overlay; changing any input requires a new label."""
from make import *
def capture(label,reason,changes):
    assert re.fullmatch(r'Z[A-Z0-9]+',label) and set(changes)<=set(SWITCHES)
    flags=dict(SWITCHES,**changes)
    arms=HERE/'arms';arms.mkdir(exist_ok=True)
    dest=arms/(label+'.json')
    assert not dest.exists()
    src=ROOT.parent/'tmp'/'dev'
    by=base()
    assert src.is_dir() and reason
    objects={}
    for f in sorted(arms.glob('Z*.json')):
        for name,o in json.loads(f.read_bytes())['overlays'].items():
            objects[name,o['sha256']]=o
    changes={}
    for p in sorted(src.rglob('*')):
        if p.is_dir():continue
        assert not p.is_symlink()
        data=p.read_bytes()
        name=p.relative_to(src).as_posix()
        digest=sha(data)
        if by.get(name)==digest:continue
        if (name,digest) in objects:
            changes[name]=objects[name,digest]
        else:
            changes[name]=dict(revision=label,sha256=digest)
            out=HERE/'revisions'/label/name
            out.parent.mkdir(parents=True,exist_ok=True)
            if out.exists():assert out.read_bytes()==data
            else:out.write_bytes(data)
        by[name]=digest
    assert changes
    by[PREFIX+'v3_config.h']=sha(header(flags))
    manifest=''.join(by[k]+'  '+k+'\n' for k in sorted(by)).encode()
    body=dict(label=label,intent=reason,flags=flags,overlays=changes,source_hash=sha(manifest))
    dest.write_bytes((json.dumps(body,ensure_ascii=False,indent=2,sort_keys=True)+'\n').encode())
    build(label,False)
if __name__=='__main__':capture(sys.argv[1],sys.argv[2],json.loads(sys.argv[3]))

def derive(label,reason,parent,overrides=None,sources=None):
    """Copy an immutable parent. All touched paths are explicit.
    Generate only the active kernel bodies for this combination.
    """
    from kernels import replacements,emit,K
    assert re.fullmatch('Z[A-Z0-9]+',label)
    dest=HERE/'arms'/(label+'.json')
    assert not dest.exists() and parent!=label
    orig=build(parent,False) if parent!='F' else dict(flags=SWITCHES,overlays={})
    flags=dict(orig['flags'],**(overrides or {}))
    changes={k:v for k,v in orig['overlays'].items() if not k.startswith(K)}
    blobs={name:Path(path).read_bytes() for name,path in (sources or {}).items()}
    for path,name in replacements(flags).items():
        blobs[path]=emit((F/path).read_text(),name,flags).encode()
    seen={}
    for f in sorted((HERE/'arms').glob('Z*.json')):
        for k,x in json.loads(f.read_bytes())['overlays'].items():seen[k,x['sha256']]=x
    by=base()
    for name,data in blobs.items():
        digest=sha(data)
        assert '..' not in Path(name).parts and not Path(name).is_absolute()
        if digest==by.get(name):changes.pop(name,None);continue
        if (name,digest) not in seen:
            out=HERE/'revisions'/label/name
            out.parent.mkdir(parents=True,exist_ok=True)
            if out.exists():assert data==out.read_bytes()
            else:out.write_bytes(data)
            seen[name,digest]=dict(revision=label,sha256=digest)
        changes[name]=seen[name,digest]
    by.update({k:v['sha256'] for k,v in changes.items()})
    by[PREFIX+'v3_config.h']=sha(header(flags))
    manifest=''.join(by[k]+'  '+k+'\n' for k in sorted(by)).encode()
    obj=dict(label=label,parent=parent,intent=reason,flags=flags,overlays=changes,source_hash=sha(manifest))
    dest.write_bytes((json.dumps(obj,indent=2,sort_keys=True,ensure_ascii=False)+'\n').encode())
    build(label,False)
