#!/usr/bin/env python3
"""Export only own job outputs. Do not traverse the runtime's system log folders."""
import tarfile, hashlib, json, re, sys
from pathlib import Path

root=Path(__file__).resolve().parents[1]/'work'
logs=root/'logs'
out=root/'exports'
out.mkdir(exist_ok=True)
which=sys.argv[1]
kind=sys.argv[2]
tags=sys.argv[3:]
assert kind in ('data','samples','all','trace','driver') and tags and len(tags)==len(set(tags))
assert all(re.fullmatch('[a-zA-Z0-9_.-]+',s) and not s.startswith('.') and s!='ascend' for s in tags+[which])
archive=out/(which+'.tar.gz')
manifest=out/(which+'.json')
def digest(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for part in iter(lambda:f.read(2**20),b''):h.update(part)
    return h.hexdigest()
contents={}
assert not archive.exists()
with tarfile.open(archive,'w:gz',compresslevel=4) as t:
    for tag in tags:
        if kind=='driver':
            # Only debug logs of the device workers launched by our own run.sh and cost.sh.
            # Never read the CANN security, general host or system log directories.
            d=logs/'ascend'/tag
            assert d.is_dir() and d.resolve().parent==logs/'ascend'
            paths=sorted(d.glob('[0-9]*/debug/device-*/device-*.log'))
            assert paths,tag
        else:
            d=logs/tag
            assert d.is_dir() and d.resolve().parent==logs
            paths=sorted(d.rglob('*'))
        for p in paths:
            assert not p.is_symlink() and p.resolve().is_relative_to(d)
            if not p.is_file():continue
            if p.suffix not in {'.log','.sha256','.json','.sha','.tsv','.txt','.artifact','.bin','.i16','.csv','.jsonl'}:
                print('UNEXPORTED',p.relative_to(logs),p.stat().st_size)
                continue
            if kind=='samples' and p.suffix!='.i16':continue
            if p.name=='merged_swimlane.json':continue  # viewer derivative of raw records
            if kind=='data' and p.suffix=='.i16':continue
            if kind=='trace' and p.suffix!='.json':continue
            name=p.relative_to(logs).as_posix()
            assert name not in contents
            contents[name]=[p.stat().st_size,digest(p)]
            t.add(p,name,recursive=False)
assert contents
sha=digest(archive)
manifest.write_text(json.dumps(dict(sha256=sha,files=contents),indent=2)+'\n')
print('EXPORTED',which,'selection',kind,'tags',len(tags),'files',len(contents),'bytes',archive.stat().st_size,'digest',sha[:12])
