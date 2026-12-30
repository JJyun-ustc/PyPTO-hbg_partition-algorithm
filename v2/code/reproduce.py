"""Submit the frozen experiment sequence outside the task queue, one allocation at a time."""
import argparse
import json
import hashlib
from pathlib import Path
import shlex
import shutil
import subprocess
import time
import os,re,sys

ROOT=Path(__file__).resolve().parent
WORK=ROOT/'work'

def file_hash(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for x in iter(lambda:f.read(2**20),b''):h.update(x)
    return h.hexdigest()

def manifest():
    files={}
    for name in ['bench','versions','variants','native','env','LICENSE','reproduce.py','experiments.json']:
        path=ROOT/name
        assert path.exists(),path
        for p in sorted([path] if path.is_file() else path.rglob('*')):
            if not p.is_file() or '__pycache__' in p.parts or p.name=='site.local.sh':continue
            assert not p.is_symlink()
            files[p.relative_to(ROOT).as_posix()]=file_hash(p)
    return files

def verify_manifest():
    known=json.loads((ROOT/'frozen.json').read_text())
    actual=manifest()
    if actual!=known:
        changes=sorted(k for k in set(actual)|set(known) if actual.get(k)!=known.get(k))
        raise RuntimeError('Unverified source or recipe: '+str(changes[:10]))

def command(job):
    name=job['tag']
    assert re.fullmatch('[a-zA-Z0-9_]+',name)
    cmd=job['command']
    assert re.fullmatch(r'bash (?:bench|native)/[a-z]+\.sh [A-Za-z0-9_.-]+(?: [A-Za-z0-9_.-]+)*(?: \$TASK_DEVICE)?',cmd),cmd
    parts=cmd.split()
    assert name in parts and parts[1].split('/')[-1] in {
        'build.sh','host.sh','preflight.sh','inputs.sh','limits.sh','approve.sh','micro.sh','run.sh','cost.sh','report.sh','flags.sh'}
    device=parts[1] in ('bench/run.sh','bench/cost.sh','native/run.sh')
    assert (cmd.endswith(' $TASK_DEVICE') and cmd.count('$')==1) if device else ('$' not in cmd)
    assert 0<job['limit']<=3600
    return ['task-submit',*(['--device','auto'] if device else ['--no-device']),
            '--max-time',str(job['limit']),'--timeout','5',cmd]

def capture(argv):
    result=subprocess.run(argv,cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    if result.returncode:raise RuntimeError(f'{result.returncode}: {result.stdout[:500]}')
    return result.stdout.strip()

def main():
    assert __debug__
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--native',action='store_true',help='run upstream comparisons in a clean copy')
    parser.add_argument('--dry-run',action='store_true')
    parser.add_argument('--resume',action='store_true',help='reconnect only to a recorded pending task in this replica')
    args=parser.parse_args()
    verify_manifest()
    sequence=ROOT/'native/experiments.json' if args.native else ROOT/'experiments.json'
    seq=json.loads(sequence.read_text())['replay']
    if args.native:
        sys.path.insert(0,str(ROOT/'native'))
        from summary import MATRIX,verify_plan
        timeline={r['tag']:r for series in MATRIX.values() for r in series}
        assert verify_plan()=={v['tag'] for v in seq if ' D2 verify ' in v['command']}
        for item in seq:
            if item['tag'] in timeline:
                r=timeline[item['tag']]
                assert item['command']=='bash native/run.sh {} D2 verify {} {} {} $TASK_DEVICE'.format(
                    r['tag'],r['rounds'],r['shape'],' '.join(r['order']))
    assert len({v['tag'] for v in seq})==len(seq)
    for item in seq:command(item)
    if args.dry_run:
        for item in seq:print(item['tag'],shlex.join(command(item)))
        return
    if os.environ.get('TASK_DEVICE') or os.environ.get('TASK_ID'):
        raise SystemExit('Run this queue client from a login shell, never within a job.')
    project = os.environ.get('HBG_PROJECT_ROOT')
    if not project or not ROOT.is_relative_to(Path(project).resolve()):
        raise SystemExit('Set HBG_PROJECT_ROOT to your authorized project directory.')
    if not shutil.which('task-submit'):raise SystemExit('No TaskQueue client')
    journal=WORK/('native-reproduction.jsonl' if args.native else 'reproduction.jsonl')
    if args.resume:
        assert journal.is_file() and not journal.is_symlink()
    else:
        if WORK.exists():raise SystemExit('Use a fresh copy with no work/ directory, or --resume an intact run.')
        if subprocess.run(['git','rev-parse','--is-inside-work-tree'],cwd=ROOT,capture_output=True).returncode:
            capture(['git','init','-q','--initial-branch=v2-reproduction'])
            capture(['git','add','--intent-to-add','--','bench','variants','native'])
        capture(['git','diff','--check','--','bench','variants','native'])
        WORK.mkdir()
        journal.touch()
    def append(v):
        with journal.open('a',encoding='utf-8') as f:
            f.write(json.dumps(dict(v,client_time=time.time()),ensure_ascii=False)+'\n')
            f.flush()
            os.fsync(f.fileno())
    if args.native:
        from summary import verify_plan
        verify_plan()
    state={x['tag']:x for x in map(json.loads,journal.read_text().splitlines())}
    for rec in seq:
        argv=command(rec)
        tag=rec['tag']
        last=state.get(tag)
        if last is not None:
            assert last['argv']==argv
            if last['state']=='done':continue
            if last['state']!='submitted':raise RuntimeError(f'Unresolved result: {last}')
            ident=last['id']
            assert re.fullmatch(r'task_[0-9_]+',ident)
        else:
            verify_manifest()
            capture(['git','diff','--check','--','bench','variants','native'])
            diff=capture(['git','diff','--stat','--','bench','variants','native'])
            tail=diff.splitlines()[-1] if diff else 'clean working tree'
            print('Submitting',tag,shlex.join(argv),tail,flush=True)
            # A disconnect between acceptance and persisting the ID is ambiguous.
            # Mark the intent *before* submission to prevent duplicate replay.
            append(dict(tag=tag,argv=argv,state='submitting',diff=tail))
            output=capture(argv)
            ids=re.findall(r'\btask_[0-9_]+\b',output)
            if len(ids)!=1:raise RuntimeError('Inspect queue before retrying '+output[:240])
            ident=ids[0]
            append(dict(tag=tag,argv=argv,id=ident,state='submitted'))
        while True:
            status=capture(['task-submit','--status',ident]).splitlines()[0]
            print(tag,ident,status,flush=True)
            if status.startswith('completed (exit=0)'):break
            if re.match('completed|failed|cancel|killed|error|expir|timeout|terminated',status,re.I):
                append(dict(tag=tag,argv=argv,id=ident,state='failed',status=status))
                raise RuntimeError(f'{tag} failed. Logs preserved. Do not splice partial groups.')
            if not re.search('pending|running|queued|wait|start|submit|allocat|schedul',status,re.I):
                raise RuntimeError('Unknown status, check TaskQueue before resuming. '+status)
            time.sleep(12)
        append(dict(tag=tag,argv=argv,id=ident,state='done',status=status))
    print('All allocations finished. Raw results:',WORK/'logs')
if __name__=='__main__':main()
