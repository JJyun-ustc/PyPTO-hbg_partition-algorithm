"""Space management of this experiment's generated files only; never follow links.
'fold' deduplicates immutable, identical dependencies across private copies;
'park' losslessly packs dormant builds, 'restore' recreates exact binaries.
"""
from compact import *
import gzip,json,stat
from blocks import read_raw,location
cache=work/'dormant'
cache.mkdir(exist_ok=True)
assert private(cache,work)
def safe(p):
    return not p.is_symlink() and p.is_file() and private(p,work)
def check_arm(label):
    assert re.fullmatch(r'Z[A-Z0-9]+|P[CFD]|C|F|D2|O|R',label)
    d=work/label
    assert d.is_dir() and private(d,work) and d.parent==work
    return d
def fold(labels):
    first=work/'F'/'build/pto-isa'
    assert private(first,work/'F')
    common={}
    for label in labels:
        d=check_arm(label)
        check(d)
        src=d/'build/pto-isa'
        assert private(src,d)
        size=n=0
        if src!=first:
            for ref in first.rglob('*'):
                if '.git' in ref.relative_to(first).parts and 'objects' not in ref.relative_to(first).parts:continue
                q=src/ref.relative_to(first)
                if ref.is_symlink() or not ref.is_file() or not safe(ref) or not safe(q) or ref.samefile(q):continue
                if not identical(ref,q):continue
                shadow=q.with_name(q.name+'.hbg3-duplicate')
                assert not shadow.exists() and not shadow.is_symlink()
                os.link(ref,shadow)
                os.replace(shadow,q)
                size+=q.stat().st_size;n+=1
        check(d)
        print('FOLDED',label,n,size,flush=True)
def pack_bytes(raw):
    key=hashlib.sha256(raw).hexdigest()
    save=cache/(key+'.gz')
    if not save.exists() and not location(cache,key,".pack").exists():
        with save.open('xb') as w,gzip.GzipFile(fileobj=w,mode='wb',compresslevel=2,mtime=0) as out:out.write(raw)
    assert read_raw(cache,key)==raw
    return key
def park(label):
    assert label not in ('C','F','D2')
    d=check_arm(label)
    idx=cache/(label+'.json')
    if idx.is_file():return
    check(d)
    records=[]
    for folder in [d/'build/lib',d/'build/cache/a2a3',d/'.venv/lib']:
        assert private(folder,d)
        for p in sorted(folder.rglob('*.so')):
            if not (safe(p) and p.stat().st_size>1<<20):continue
            raw=p.read_bytes()
            key=pack_bytes(raw)
            records.append([p.relative_to(d).as_posix(),stat.S_IMODE(p.stat().st_mode),key,len(raw)])
    assert records
    with idx.open('x') as f:json.dump(records,f)
    for path,mode,key,n in json.loads(idx.read_bytes()):
        p=d/path
        assert safe(p) and private(p,d) and hashlib.sha256(p.read_bytes()).hexdigest()==key
        p.unlink()
    print('DORMANT',label,len(records),'entries',len(set(x[2] for x in records)),'payloads',flush=True)
def restore(label):
    d=check_arm(label)
    idx=cache/(label+'.json')
    by={}
    if idx.is_file():
        assert safe(idx)
        for path,mode,key,n in json.loads(idx.read_bytes()):
            assert re.fullmatch('[a-f0-9]{64}',key)
            p=d/path
            assert private(p,d) and p.suffix=='.so'
            if not p.exists():
                if (mode,key) in by:os.link(by[mode,key],p)
                else:
                    raw=read_raw(cache,key)
                    assert hashlib.sha256(raw).hexdigest()==key and len(raw)==n
                    with p.open('xb') as f:f.write(raw)
                    p.chmod(mode)
            assert safe(p) and hashlib.sha256(p.read_bytes()).hexdigest()==key
            by[mode,key]=p
        check(d)
        idx.unlink()
    check(d)
    print('RESTORED',label,flush=True)
def views(tags):
    # Compress only the viewer derivative. Raw chip_swimlane_records.json remains in place.
    for name in tags:
        assert re.fullmatch('[A-Za-z0-9]+',name)
        d=logs/name
        assert private(d,logs) and d.is_dir()
        count=size=0
        for p in d.rglob('merged_swimlane.json'):
            assert private(p,d) and safe(p) and safe(p.with_name('chip_swimlane_records.json'))
            dest=p.with_suffix('.json.gz')
            raw=p.read_bytes()
            if not dest.exists():
                with dest.open('xb') as f,gzip.GzipFile(fileobj=f,mode='wb',compresslevel=2,mtime=0) as out:out.write(raw)
            assert safe(dest) and raw==gzip.decompress(dest.read_bytes())
            size+=len(raw)-dest.stat().st_size;count+=1
            p.unlink()
        print('VIEW',name,count,size,flush=True)
if __name__=='__main__':
    args=sys.argv[1:]
    while args:
        action,*args=args
        items=[]
        while args and args[0] not in ('park','restore','fold','views'):items.append(args.pop(0))
        if action=='fold':fold(items)
        elif action=='views':views(items)
        elif action=='park':
            for label in items:park(label)
        elif action=='restore':
            for label in items:restore(label)
        else:raise ValueError(action)
    print('SPACE PASS available',shutil.disk_usage(work).free)
