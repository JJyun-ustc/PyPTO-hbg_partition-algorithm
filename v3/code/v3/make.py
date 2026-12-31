"""Reconstruct any tested version from the pinned F snapshot and immutable per-file overlays.
Only inputs named in the experiment receipt are used. Never clone a build directory.
"""
import hashlib,re,sys,os,json
from pathlib import Path
HERE=Path(__file__).resolve().parent
ROOT=HERE.parent
WORK=ROOT/'work'
if os.name=='nt':WORK=Path(chr(92)*2+'?'+chr(92)+str(WORK))
F=WORK/'F'
PREFIX='src/common/host_build_graph/'
SWITCHES={'ROUTE':0,'TOPO':0,'CACHE':0,'ISOLATE':0,'LEGACY':0,'PREP':0,'TAIL':0,'SPLIT':0,
          'STATIC':0,'YIELD':0,'CHOICE':0,'CUT':0,'PIPE':0,'DIAG':0,'PASS':0,'TUNE':0}
def sha(data):return hashlib.sha256(data).hexdigest()
def base():
    blob=(WORK/'F.sha256').read_bytes()
    assert sha(blob)==json.loads((ROOT/'versions'/'digests.json').read_bytes())['F']['digest']
    names={s[66:]:s[:64] for s in blob.decode().splitlines()}
    for name,digest in names.items():
        assert not (F/name).is_symlink() and sha((F/name).read_bytes())==digest
    return names
def read_arm(label):
    assert re.fullmatch(r'Z[A-Z0-9]+',label)
    d=json.loads((HERE/'arms'/(label+'.json')).read_bytes())
    assert d['label']==label and set(d['flags'])==set(SWITCHES)
    assert all(type(v)==int and 0<=v<=255 for v in d['flags'].values())
    return d
def header(flags):
    val='#pragma once\n'+''.join('#define V3_'+k+' '+str(flags[k])+'\n' for k in sorted(flags))
    return val.encode()
def build(label,write=True):
    d=read_arm(label);dest=WORK/label
    if write:dest.mkdir(exist_ok=False)
    by=base()
    conf=PREFIX+'v3_config.h';custom={conf:header(d['flags'])}
    for name,entry in d['overlays'].items():
        file=HERE/'revisions'/entry['revision']/name
        assert file.resolve().is_relative_to((HERE/'revisions').resolve()) and not file.is_symlink()
        assert name not in custom and file.is_file() and '..' not in Path(name).parts and not Path(name).is_absolute()
        assert (name in by or name.startswith(PREFIX+'v3_') or name.startswith('examples/'))
        data=file.read_bytes();assert sha(data)==entry['sha256']
        custom[name]=data
    by.update({k:sha(v) for k,v in custom.items()})
    manifest=''.join(by[k]+'  '+k+'\n' for k in sorted(by)).encode()
    assert sha(manifest)==d['source_hash']
    if write:
        for name in sorted(by):
            tgt=dest/name;tgt.parent.mkdir(parents=True,exist_ok=True)
            with tgt.open('xb') as f:f.write(custom[name] if name in custom else (F/name).read_bytes())
        with (WORK/(label+'.sha256')).open('xb') as f:f.write(manifest)
    if dest.is_dir():
        for name,digest in by.items():assert sha((dest/name).read_bytes())==digest
    print(label,'source',len(by),'overlays',len(custom),'sha',sha(manifest)[:16],'verified',flush=True)
    return d
if __name__=='__main__':
    assert __debug__
    build(sys.argv[1],'--check' not in sys.argv)
