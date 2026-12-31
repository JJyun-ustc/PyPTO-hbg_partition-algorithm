#!/usr/bin/env python3
"""Replay the signed-off task list from a fresh copy, as a serial TaskQueue client.
--dry-run performs offline recipe validation and prints concrete submissions.
"""
from pathlib import Path
import argparse,os,shlex,subprocess,time,sys,json,re,hashlib,shutil
ROOT=Path(__file__).resolve().parent
WORK=ROOT/'code'/'work'
DEVICE={'bench/confirmed.sh','bench/compete.sh','bench/paired.sh','bench/run.sh','bench/diagnose.sh','bench/bridge_v1.sh','bench/phase.sh'}
CPU={'v3/score_replay.sh','v3/observe_memory.sh','v3/map_image.sh','v3/observe_geometry.sh','v3/prior.sh','v3/pipe_guard.sh','v3/meter.sh','v3/meter2.sh','v3/space.sh','v3/save_space.sh','v3/fit.sh','v3/build_fit.sh','v3/views.sh','v3/views2.sh','v3/host2.sh','v3/host3.sh','v3/host4.sh','v3/host5.sh','v3/host6.sh','v3/host7.sh','v3/host8.sh','v3/host9.sh','v3/host10.sh','v3/host11.sh','v3/host12.sh','v3/host13.sh','v3/host14.sh','v3/host16.sh','v3/host15.sh','v3/build.sh','v3/host.sh','v3/inspect.sh','bench/stress.sh','bench/images.sh','native/build.sh','bench/build.sh','bench/inputs.sh','bench/host.sh','bench/preflight.sh','bench/approve.sh','bench/build_phase.sh'}
def fingerprint():
    files={}
    for name in ('code','analysis','reproduce.py','experiments.json'):
        p=ROOT/name
        assert p.exists()
        def walk(src):
            if src==WORK or src.name in ('.git','__pycache__','site.local.sh'):return
            assert not src.is_symlink(),src
            if src.is_dir():
                for c in sorted(src.iterdir()):yield from walk(c)
            elif src.is_file():yield src
        for f in walk(p):files[f.relative_to(ROOT).as_posix()]=hashlib.sha256(f.read_bytes()).hexdigest()
    return files
def checked():
    known=json.loads((ROOT/'frozen.json').read_bytes())
    current=fingerprint()
    if known!=current:
        raise RuntimeError('Source or recipe digest changed: '+repr(sorted(k for k in set(current)|set(known) if current.get(k)!=known.get(k))[:8]))
def submission(job):
    cmd=job['command'];tag=job['tag']
    assert re.fullmatch(r'[a-zA-Z0-9_]+',tag)
    assert re.fullmatch(r'bash code/[a-zA-Z0-9_]+/[A-Za-z0-9_]+\.sh(?: [a-zA-Z0-9_.-]+)+(?: \$TASK_DEVICE)?',cmd),cmd
    pieces=cmd.split()
    assert tag in pieces and (ROOT/pieces[1]).is_file()
    entry=pieces[1].removeprefix('code/')
    assert entry in DEVICE|CPU
    npu=entry in DEVICE
    assert npu==cmd.endswith(' $TASK_DEVICE')==job['npu']
    assert 0<job['limit']<=10800
    return ['task-submit',*(['--device','auto'] if npu else ['--no-device']),
            '--max-time',str(job['limit']),'--timeout','5',cmd]
def invoke(argv):
    p=subprocess.run(argv,cwd=ROOT,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
    if p.returncode:raise RuntimeError((argv[0],p.returncode,p.stdout[-600:]))
    return p.stdout.strip()
def main():
    assert __debug__
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--dry-run',action='store_true')
    ap.add_argument('--formal-only',action='store_true',help='run the 8-arm primary and 12-arm direct Williams groups including O4 with correctness prerequisites')
    ap.add_argument('--resume',action='store_true',help='continue from a known submitted or completed job')
    ap.add_argument('--through',help='stop after a named job in the frozen sequence')
    args=ap.parse_args()
    checked()
    recipe=json.loads((ROOT/'experiments.json').read_bytes())
    jobs=recipe['confirmatory' if args.formal_only else 'replay']
    keys=[j['tag'] for j in jobs]
    assert jobs and len(set(keys))==len(jobs)
    for job in jobs:submission(job)
    if args.through:
        if args.through not in keys:ap.error('No such job')
        jobs=jobs[:keys.index(args.through)+1]
    if args.dry_run:
        for job in jobs:print(job['tag'],shlex.join(submission(job)))
        print(len(jobs),'checked jobs,',sum(j['npu'] for j in jobs),'single-device allocations')
        return
    if os.environ.get('TASK_ID') or os.environ.get('TASK_DEVICE') is not None:
        raise SystemExit('Start the client outside job allocations.')
    if not shutil.which('task-submit'):raise SystemExit('TaskQueue client not found')
    base=os.environ.get('HBG_PROJECT_ROOT','')
    if not base or ROOT==Path(base).resolve() or not ROOT.is_relative_to(Path(base).resolve()):
        raise SystemExit('Use a new project subdirectory of HBG_PROJECT_ROOT.')
    print(invoke(['task-submit','--list']),flush=True)
    statefile=WORK/'reproduction.jsonl'
    if not args.resume and WORK.exists():raise SystemExit('Work directory exists. Use a clean copy or resume the recorded job.')
    if args.resume and (not statefile.is_file() or statefile.is_symlink() or WORK.is_symlink()):
        raise SystemExit('Missing replay journal in this copy.')
    if subprocess.run(['git','rev-parse','--is-inside-work-tree'],cwd=ROOT,capture_output=True).returncode:
        invoke(['git','init','--initial-branch=v3-reproduction','-q'])
        invoke(['git','add','--intent-to-add','--','code/bench','code/variants','code/native','code/v3'])
    print(ROOT,invoke(['git','status','--short','--branch','--','code/bench','code/variants','code/native','code/v3']).splitlines()[:3])
    invoke(['git','diff','--check','--','code/bench','code/variants','code/native','code/v3'])
    if not args.resume:
        WORK.mkdir()
        statefile.touch(exist_ok=False)
    def append(item):
        with statefile.open('a',encoding='utf8') as f:
            f.write(json.dumps(dict(item,client_epoch=time.time()))+'\n')
            f.flush()
            os.fsync(f.fileno())
    latest={r['tag']:r for r in map(json.loads,statefile.read_text(encoding='utf8').splitlines())}
    assert all(k in keys for k in latest)
    for job in jobs:
        argv=submission(job);tag=job['tag'];old=latest.get(tag)
        if old:
            assert argv==old['argv']
            if old['state']=='done':continue
            if old['state']!='submitted':
                raise RuntimeError('Queue reconciliation required before retrying '+tag)
            ident=old['id']
            assert re.fullmatch('task_[0-9_]+',ident)
        else:
            checked()
            invoke(['git','diff','--check','--','code/bench','code/variants','code/native','code/v3'])
            diff=invoke(['git','diff','--stat','--','code/bench','code/variants','code/native','code/v3']).splitlines()
            print(tag,shlex.join(argv),flush=True)
            append(dict(tag=tag,state='submitting',argv=argv,diff=diff[-1:] or ['clean']))
            sent=invoke(argv)
            ids=re.findall(r'\btask_[0-9_]+\b',sent)
            if len(ids)!=1:raise RuntimeError('Uncertain submission. Check queue before continuing. '+sent[:200])
            ident=ids[0]
            append(dict(tag=tag,state='submitted',id=ident,argv=argv))
        while True:
            status=invoke(['task-submit','--status',ident]).splitlines()[0].strip()
            print(tag,ident,status,flush=True)
            if status.startswith('completed (exit=0)'):break
            if re.match('completed|failed|cancel|killed|error|expir|timeout|terminated',status,re.I):
                append(dict(tag=tag,state='failed',id=ident,argv=argv,status=status))
                raise RuntimeError(tag+' did not pass. Keep all logs and the failed group intact.')
            if not re.search('pending|running|queued|wait|start|submit|allocat|schedul|preparing',status,re.I):
                raise RuntimeError('Unknown TaskQueue status. Reconcile before resuming.')
            time.sleep(8)
        append(dict(tag=tag,state='done',id=ident,status=status,argv=argv))
    print('Replayed',len(jobs),'jobs. Results at',WORK/'logs'/('replayReport' if jobs[-1]['tag']=='replayReport' else ''))
if __name__=='__main__':main()
