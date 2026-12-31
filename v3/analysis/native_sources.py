"""Reconstruct Git trees from source bytes, recorded upstream file modes, and path bytes."""
from common import *
sys.path.insert(0,str(ROOT/'code'/'native'))
from restore import META,restore
def tree(entries):
    files={};sub=defaultdict(list)
    for name,mode,digest in entries:
        if mode=='40000' and name.count('/')==1:
            files[name]=(mode,name[:-1],digest)
        elif '/' not in name:
            assert name not in files
            files[name]=(mode,name,digest)
        else:
            part,rest=name.split('/',1)
            sub[part].append((rest,mode,digest))
    for name,group in sub.items():
        assert name not in files
        files[name+'/']=('40000',name,tree(group))
    contents=b''.join((mode+' '+name).encode()+b'\0'+bytes.fromhex(digest)
                 for _,(mode,name,digest) in sorted(files.items()))
    return hashlib.sha1(b'tree '+str(len(contents)).encode()+b'\0'+contents).hexdigest()
def check():
    out=[]
    for name in sorted(META):
        source=ROOT/'code'/'native'
        restore(name,True)
        commit,root,count,sha=META[name]
        selected={r['path']:r['git_blob'] for r in read(name,source)}
        entries=[]
        for r in read(name+'.proof',source):
            path,mode,ext=r['path'],r['mode'],r['external']
            if ext=='-':
                assert mode in ('100644','100755')
                ext=selected.pop(path)
            else:
                assert re.fullmatch('[0-9a-f]{40}',ext)
                if mode=='040000':
                    path+='/'
                    mode='40000'
            entries.append((path,mode,ext))
        assert not selected
        assert tree(entries)==root
        out.append(dict(name=name,commit=commit,root=root,files=count,proof=len(entries)-count,list_sha=sha))
    write('upstream',out)
if __name__=='__main__':check()
