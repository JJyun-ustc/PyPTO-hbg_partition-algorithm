"""Only reduce storage of fully archived, inactive versions.
One-hop zlib dictionary receipts are portable to every standard Python rerun.
Run as an independent CPU queue job, never during the timed comparison.
"""
from storage import *
from collections import defaultdict,Counter
import blocks
def table():
    info={}
    for f in sorted(cache.glob('*.json')):
        assert safe(f)
        check_arm(f.stem)
        for path,mode,key,n in json.loads(f.read_bytes()):
            p=Path(path)
            assert not p.is_absolute() and '..' not in p.parts and p.suffix=='.so'
            info.setdefault(key,(p.name,n))
    return info

def recode(info,lim):
    anchors=defaultdict(list)
    for f in sorted(cache.glob('*.basis')):
        assert safe(f)
        key=f.stem
        mark=f.read_text().strip().split('|')
        assert len(mark)==2 and mark[0].endswith('.so')
        assert safe(location(cache,key,'.gz'))
        anchors[mark[0]].append((int(mark[1]),key))
    unmarked=defaultdict(list)
    for k,(name,n) in info.items():
        if location(cache,k,'.pack').is_file() or location(cache,k,'.basis').is_file():continue
        assert safe(location(cache,k,'.gz'))
        unmarked[name].append((n,k))
    stats=Counter()
    for name,entries in sorted(unmarked.items()):
        if not anchors[name]:
            basis=sorted(entries)[len(entries)//2]
            anchors[name].append(basis)
        for n,k in sorted(entries):
            length,anchor=min(anchors[name],key=lambda x:abs(n-x[0]))
            if k==anchor:continue
            if abs(n-length)>max(1<<20,n//10):
                anchors[name].append((n,k))
                continue
            if lim and stats['attempts']>=lim:return stats
            result=blocks.commit(cache,k,anchor,name+'|'+str(length))
            stats['attempts']+=1
            if result:
                before,after=result
                stats['stored']+=1
                stats['before']+=before
                stats['after']+=after
            elif len(anchors[name])<3:
                anchors[name].append((n,k))
            if stats['attempts']%40==0:print('Blob counts',dict(stats),flush=True)
    return stats
def extras(info):
    # Compiled CMake intermediates only. Every source, installed file,
    # library, measured kernel and run log retains its original bytes.
    out=Counter()
    for f in sorted(cache.glob('*.json')):
        d=check_arm(f.stem)
        protected=set()
        for src in (work/(d.name+'.sha256'),logs/(d.name+'.sha')):
            assert safe(src)
            protected.update((d/t[66:]).resolve() for t in src.read_text().splitlines())
        for b in sorted((d/'build').glob('cp310-cp310-*/python')):
            if not private(b,d):continue
            for t in b.rglob('*.o'):
                if 'CMakeFiles' not in t.parts or not any(x.endswith('.dir') for x in t.parts):continue
                if not safe(t) or t in protected or not private(t,b):continue
                out['intermediate']+=t.stat().st_blocks*512
                t.unlink()
    return out
def run(tag,action,limit):
    assert re.fullmatch(r'[A-Za-z0-9]+',tag) and action in ('store','audit','extras')
    folder=logs/tag
    assert private(folder,logs)
    folder.mkdir()
    info=table()
    stats=Counter()
    if action=='store':
        blocks.test(cache)
        stats=recode(info,limit)
    elif action=='audit':
        for k,(name,n) in info.items():
            buf=read_raw(cache,k)
            assert blocks.sha(buf)==k and len(buf)==n
            stats['uncompressed']+=n
    else:stats=extras(info)
    report=dict(action=action,available=shutil.disk_usage(work).free,stats=dict(stats),
        known=len(info),anchors=len(list(cache.glob('*.basis'))),packages=len(list(cache.glob('*.pack'))))
    (folder/'dormant.json').write_text(json.dumps(report,sort_keys=True)+'\n')
    print('DORMANT RECEIPTS',report)
if __name__=='__main__':run(sys.argv[1],sys.argv[2],int(sys.argv[3]) if len(sys.argv)>3 else 0)
