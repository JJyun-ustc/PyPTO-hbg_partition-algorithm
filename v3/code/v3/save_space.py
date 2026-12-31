"""Deduplicate immutable copies in completed experiments. No logs are discarded.
Raw trace files may be gzip-packed after export, use openlogs on the same tags to expand.
Indices remain in scope inside this study. Never follow symlinks or touch another project.
"""
from storage import *
from collections import Counter

def files(folder):
    assert folder.is_dir() and private(folder,work)
    for root,dirs,names in os.walk(folder,followlinks=False):
        p=Path(root)
        dirs[:]=[d for d in dirs if not (p/d).is_symlink()]
        for name in names:
            f=p/name
            if f.is_symlink() or not f.is_file():continue
            yield f

def weigh(labels):
    for label in labels:
        d=check_arm(label)
        seen=set()
        split=Counter()
        for p in files(d):
            st=p.stat()
            if st.st_ino in seen:continue
            seen.add(st.st_ino)
            if st.st_nlink>1:continue
            loc=p.relative_to(d)
            name=loc.parts[0]
            if name=='build' and len(loc.parts)>2:name+='/'+loc.parts[1]
            split[name,p.suffix[:7]]+=st.st_blocks*512
        print(label,'non-shared',sum(split.values()),split.most_common(10),flush=True)
    print('LOGS BY EXTENSION',CounterExtension(logs).most_common(15),flush=True)
def CounterExtension(folder):
    c=Counter()
    seen=set()
    for p in files(folder):
        st=p.stat()
        if st.st_ino in seen:continue
        seen.add(st.st_ino)
        c[p.suffix[:8]]+=st.st_blocks*512
    return c

def keep(first,p):
    assert safe(first) and safe(p)
    if first.samefile(p) or first.stat().st_nlink>=750 or not identical(first,p):return 0
    dest=p.with_name(p.name+'.hbg3_equal')
    assert not dest.is_symlink() and not dest.exists()
    os.link(first,dest)
    assert safe(dest) and dest.samefile(first)
    os.replace(dest,p)
    return p.stat().st_size

def pathlog(label):
    assert re.fullmatch('[a-zA-Z0-9_]+',label)
    directory=logs/label
    assert private(directory,logs) and directory.is_dir()
    assert ('FINISHED '+label+'\n') in (directory/'run.log').read_text(errors='replace')
    return directory

def ref(labels):
    # Only the Torch *copies* of fixed reference samples are deduplicated.
    # Every observed output remains a separate inode even if bytes are identical.
    cache={}
    total=n=0
    for label in labels:
        directory=pathlog(label)
        candidates=sorted(directory.glob('*_*/round_*/*.torch.i16'))
        assert candidates
        for p in candidates:
            assert safe(p)
            k=hashlib.sha256(p.read_bytes()).digest()
            if k not in cache or cache[k].stat().st_nlink>=750:cache[k]=p
            else:
                total+=keep(cache[k],p)
                assert hashlib.sha256(p.read_bytes()).digest()==k
            n+=1
    print('REFERENCE COPIES',n,'distinct',len(cache),'shared bytes',total)

def traces(labels,expand):
    n=size=0
    for label in labels:
        directory=pathlog(label)
        names=['chip_swimlane_records.json','merged_swimlane.json']
        for pattern in names:
            for p in sorted(directory.glob('*_*/trace/'+pattern+('.gz' if expand else ''))):
                assert safe(p) and private(p,directory)
                src=p.read_bytes()
                dest=p.with_suffix('') if expand else p.with_suffix('.json.gz')
                if expand:
                    raw=gzip.decompress(src)
                    if not dest.exists():
                        with dest.open('xb') as f:f.write(raw)
                    assert safe(dest) and private(dest,directory) and dest.read_bytes()==raw
                    continue
                if not dest.exists():
                    with dest.open('xb') as f,gzip.GzipFile(fileobj=f,mode='wb',compresslevel=2,mtime=0) as out:out.write(src)
                assert safe(dest) and private(dest,directory)
                assert gzip.decompress(dest.read_bytes())==src
                size+=len(src)-dest.stat().st_size
                n+=1
                p.unlink()
    print('Lossless timer copies',n,'saved bytes',size)
if __name__=='__main__':
    args=sys.argv[1:]
    methods={'weigh':weigh,'refs':ref,'packlogs':lambda a:traces(a,False),'openlogs':lambda a:traces(a,True)}
    while args:
        method=methods[args.pop(0)]
        names=[]
        while args and args[0] not in methods:names.append(args.pop(0))
        assert names
        method(names)
    print('PASS AVAILABLE',shutil.disk_usage(work).free)
