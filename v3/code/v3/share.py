"""Space reduction for this project's private, completed build trees only.

Coalesce byte-identical, immutable source distributions and dependencies of
frozen builds. Never link a measured output, an executable, a shared library,
a receipt, mutable metadata, a git file or a different project's path.
Recheck all pinned source lists, and every live binary receipt, after linking.
"""
from save_space import *
from stat import S_IMODE
def check_state(folder):
    name=folder.name
    if (cache/(name+'.json')).is_file():
        listing=work/(name+'.sha256')
        assert safe(listing)
        subprocess.run(['sha256sum','--quiet','-c',str(listing)],cwd=folder,check=True)
    else:
        check(folder)
def frozen_files(folder):
    for name in ('src','python','examples','.venv/lib','include','tests'):
        base=folder/name
        if not base.exists():continue
        assert private(base,folder) and base.is_dir()
        for parent,dirs,entries in os.walk(base,followlinks=False):
            p=Path(parent)
            dirs[:]=[d for d in dirs if d not in ('.git','__pycache__') and not (p/d).is_symlink()]
            for f in entries:
                q=p/f
                if q.suffix not in {'.py','.cpp','.h','.hpp','.cc','.c','.tpp','.cu','.inl','.hxx','.inc','.cuh','.rst','.md','.pyi','.txt','.json','.pxd','.cmake'}:continue
                if q.is_symlink() or not q.is_file():continue
                st=q.stat()
                if st.st_size>5*(1<<20) or st.st_mode & 0o111:continue
                yield q,st
def combine(anchor,names):
    assert anchor=='ZP0' and all(re.fullmatch('Z[A-Z0-9]+|P[CFD]|O|R',name) for name in names)
    assert len(set(names+[anchor]))==len(names)+1
    d0=check_arm(anchor)
    check_state(d0)
    refs={}
    for q,s in frozen_files(d0):
        val=(q.relative_to(d0),s.st_size,S_IMODE(s.st_mode))
        refs[val]=(q,s.st_ino)
    total=0
    for name in names:
        d=check_arm(name)
        check_state(d)
        n=amount=0
        for p,s in frozen_files(d):
            v=refs.get((p.relative_to(d),s.st_size,S_IMODE(s.st_mode)))
            if not v or v[1]==s.st_ino:continue
            assert safe(v[0]) and safe(p)
            oldstat=p.stat()
            if oldstat.st_nlink>1:continue
            if keep(v[0],p):
                assert p.samefile(v[0]) and safe(p)
                n+=1;amount+=oldstat.st_blocks*512
        check_state(d)
        total+=amount
        print(json.dumps(dict(label=name,linked=n,previous_blocks=amount)),flush=True)
    check_state(d0)
    print('FROZEN PASS',len(names),'physical_before',total,'available',shutil.disk_usage(work).free)
if __name__=='__main__':
    tag,anchor,*labels=sys.argv[1:]
    assert re.fullmatch('[a-zA-Z0-9]+',tag) and labels
    dst=logs/tag
    assert private(dst,logs)
    dst.mkdir(exist_ok=False)
    import contextlib
    with (dst/'sharing.txt').open('x') as fp,contextlib.redirect_stdout(fp):
        combine(anchor,labels)
    print((dst/'sharing.txt').read_text())
