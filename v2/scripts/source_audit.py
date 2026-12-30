"""Reconstruct and check every source against the file lists from the build jobs."""
from common import *
from tempfile import TemporaryDirectory
import difflib
import materialize

def snapshot(d):
    return {p.relative_to(d).as_posix():p.read_bytes() for p in sorted(d.rglob('*')) if p.is_file()}

def patch(prev,now,a,b):
    parts=[]
    changed=[]
    for name in sorted(set(prev)|set(now)):
        x,y=prev.get(name),now.get(name)
        if x==y:continue
        changed.append(name)
        former='a/'+name if x is not None else '/dev/null'
        new='b/'+name if y is not None else '/dev/null'
        parts.append(f'diff --git a/{name} b/{name}\n')
        if x is None:parts.append('new file mode 100644\n')
        if y is None:parts.append('deleted file mode 100644\n')
        for line in difflib.unified_diff((x or b'').decode().splitlines(True),(y or b'').decode().splitlines(True),former,new):
            parts.append(line)
            if not line.endswith('\n'):parts.append('\n\\ No newline at end of file\n')
    folder=BASE/'patches'
    folder.mkdir(exist_ok=True)
    (folder/(a+'-to-'+b+'.patch')).write_bytes(''.join(parts).encode())
    print(a,b,'changed',len(changed))
    return changed

def main():
    root=BASE/'code'
    out=[]
    def verify(label,job,table):
        data=(RAW/job/'sources.sha256').read_bytes()
        got={name:hashlib.sha256(raw).hexdigest() for name,raw in table.items()}
        expected={l[66:]:l[:64] for l in data.decode().splitlines()}
        assert got==expected,label
        return hashlib.sha256(data).hexdigest()
    with TemporaryDirectory(prefix='hbg-',dir=(chr(92)*2+'?'+chr(92)+str(BASE)) if os.name=='nt' else BASE) as d:
        materialize.WORK=Path(d)
        materialize.restore(['C','F'],False)
        official={}
        for label in ['C','F']:
            table=snapshot(Path(d)/label)
            h=verify(label,'build'+label,table)
            official[label]=table
            out.append(dict(label=label,source_manifest=h,files=len(table),overlay=0,modified=0))
        for sub in sorted((root/'variants').iterdir()):
            if not sub.is_dir() or not re.fullmatch('D[012]',sub.name):continue
            label=sub.name
            overlay=snapshot(sub)
            table=official['C']|overlay
            h=verify(label,'buildD0b' if label=='D0' else 'build'+label,table)
            prev='C' if label=='D0' else 'D'+str(int(label[-1])-1)
            if label=='D2':
                x=next((r for r in rows('contrasts') if r['family']=='x2'),None)
                if x:prev=x['base'][:2]
            changed=patch(official[prev],table,prev,label)
            if label!='D0':patch(official['C'],table,'C',label)
            official[label]=table
            out.append(dict(label=label,source_manifest=h,files=len(table),overlay=len(overlay),modified=len(changed)))
    write('source_integrity',out)

if __name__=='__main__':main()
