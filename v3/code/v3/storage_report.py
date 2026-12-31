"""Read-only accounting inside the current workspace. Do not follow symbolic links."""
from compact import *
from collections import Counter
import json,stat
def main(tag):
    assert re.fullmatch(r'[a-zA-Z0-9]+',tag)
    phys=Counter();readonly=Counter();names=Counter()
    seen=set()
    for folder,dirs,files in os.walk(work,followlinks=False):
        p=Path(folder)
        assert p.is_relative_to(work)
        for name in files:
            q=p/name
            t=os.lstat(q)
            if not stat.S_ISREG(t.st_mode):continue
            identity=t.st_dev,t.st_ino
            if identity in seen:continue
            seen.add(identity)
            loc=q.relative_to(work)
            head=loc.parts[0]
            z=re.fullmatch(r'Z[A-Z0-9]+|P[CFD]|O|R',head)
            off=z and (work/'dormant'/(head+'.json')).is_file()
            k='shared' if t.st_nlink>1 else 'cold' if off else 'live' if z else head
            if not z and head not in ('C','D2','F','dormant','exports','logs'):k='other'
            n=t.st_blocks*512
            phys[k]+=n
            if z and off and t.st_nlink==1:
                base='/'.join(loc.parts[1:(4 if loc.parts[1]=='build' else 2)]) if len(loc.parts)>1 else ''
                readonly[(base,q.suffix[:8])]+=n
            if k in ('exports','logs','dormant'):
                names[(k,q.suffix[:9])]+=n
    folder=logs/tag
    assert private(folder,logs)
    folder.mkdir()
    data=dict(unique=len(seen),allocated=phys,dormant=readonly.most_common(30),other=names.most_common(35),
              free=shutil.disk_usage(work).free)
    (folder/'sizes.json').write_text(json.dumps(data)+'\n')
    print('Workspace allocated blocks',dict(phys))
    print('Dormant builds',readonly.most_common(12))
    print('Logs etc.',names.most_common(16))
    print('Budget',data['free'])
if __name__=='__main__':main(sys.argv[1])
