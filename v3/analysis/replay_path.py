"""Validate replay dependencies without running any historical job again.
Check both the archived queue and each projected standalone replay.
"""
from common import *
import shlex,interrupted
def built_name(a):
    return 'D2' if a in ('D4','D6') else a[:-1]
def walk(seq,path,partial=False):
    built=set();tested=set();images=set();proof=set()
    parked=set();packed=set();guarded={};prior={}
    reads=[];seen=set()
    for j in seq:
        t=j['tag']
        assert t not in seen,(path,t)
        seen.add(t)
        argv=j['command'].split()
        if len(argv)<3:continue
        if argv[1]=='-B':argv=argv[:1]+argv[2:]
        cmd=argv[1]
        if cmd in ('code/bench/build.sh','code/native/build.sh','code/v3/build.sh','code/v3/build_fit.sh','code/bench/build_phase.sh'):
            label=argv[2]
            assert label not in built,(path,t,label)
            built.add(label)
        elif cmd=='code/v3/space.sh':
            action=None
            for a in argv[3:]:
                if a in ['fold','views','park','restore']:action=a
                elif action in ('park','restore'):
                    assert a in built,(path,t,a)
                    if action=='restore':parked.discard(a)
                    else:parked.add(a)
        elif cmd=='code/v3/freeze_gates.py':
            flag=argv[3]
            assert path=='measured' and flag in ('close','open')
            for entry in argv[4:]:
                name,*labels=entry.split('_')
                for a in labels:
                    assert a in built and any(a==built_name(l) for l,k in guarded)
                    if flag=='open':packed.discard(a)
                    else:
                        assert a in parked
                        packed.add(a)
        elif re.fullmatch(r'code/v3/(?:meter|host)\d*\.sh',cmd):
            for a in argv[3:]:
                assert a in built-parked and a not in tested,(path,t,a)
                tested.add(a)
        elif cmd=='code/bench/images.sh':
            for a in argv[3:]:
                assert a in built-parked and a not in images,(path,t,a)
                images.add(a)
        elif cmd=='code/v3/pipe_guard.sh':
            for a in argv[3:]:
                assert a in tested-parked and a not in proof,(path,t,a)
                proof.add(a)
        elif cmd=='code/v3/prior.sh':
            note=json.loads((ROOT/'code/v3/plans'/(t+'.json')).read_bytes())
            if note['binary']:assert set(note['source'])<=images,(path,t,set(note['source'])-images)
            for s in note['designs']:
                for row in interrupted.apply(s)['rows']:
                    tag=row['tag']
                    assert tag not in prior
                    prior[tag]=t
        elif cmd in ('code/bench/compete.sh','code/bench/confirmed.sh'):
            assert 'extraE' in seen and argv[-1]=='$TASK_DEVICE' and j['npu']
            mode=argv[4];shape=argv[6]
            if cmd.endswith('confirmed.sh'):assert t in prior and mode=='verify'
            for a in argv[7:-1]:
                b=built_name(a)
                assert b in built&images and b not in parked|packed,(path,t,a,b in parked,b in packed)
                if b.startswith('Z'):
                    flags=json.loads((ROOT/'code/v3/arms'/(b+'.json')).read_bytes())['flags']
                    assert b in tested and (not flags['PIPE'] or b in proof),(path,t,b)
                    assert mode!='verify' or not flags['DIAG']
                if mode=='guard':
                    assert (a,shape) not in guarded
                    if shape=='e' and a!='C4':assert ('C4','e') in guarded
                    guarded[a,shape]=t
                else:
                    assert all((a,k) in guarded for k in 'msdwe'),(t,a)
                    reads.append(dict(tag=t,arm=a,mode=mode,setup=prior.get(t,''),**{k:guarded[a,k] for k in 'msdwe'}))
    if not partial and path!='measured':assert seq[-1]['tag']=='replayReport'
    if path=='measured':assert 'replayReport' not in seen
    return reads,dict(route=path,total=len(seen),built=len(built),tested=len(tested),images=len(images),proof=len(proof),
                guards=len(guarded),reads=len(reads),ranked=sum(r['mode']=='verify' for r in reads),
                binding=sum(bool(r['setup']) for r in reads),dormant=len(parked),compressed=len(packed))
def calculate(partial=False):
    measured=[dict(tag=j['tag'],command=shlex.split(j['lex'])[-1],npu=j['dev']) for j in
                json.loads((ROOT/'logs/queue.json').read_bytes()) if j.get('status')=='completed (exit=0)']
    checked,entry=walk(measured,'measured',partial)
    reports=[entry];rows=[]
    if partial:seq={'replay':[j for j in measured if j['command'].startswith('bash code/')]}
    else:seq=json.loads((ROOT/'experiments.json').read_bytes())
    history=[r for r in measured if r['command'].startswith('bash code/')]
    plan=seq['replay'] if partial else seq['replay'][:-1]
    assert [{k:q[k] for k in ('tag','command','npu')} for q in plan]==history
    for path in (['replay'] if partial else ['replay','confirmatory']):
        data,report=walk(seq[path],path,partial)
        if path=='replay':assert data==checked
        else:
            assert len(data)==8*8+12*12
            tags={r['tag'] for r in data}
            assert data==[x for x in checked if x['tag'] in tags] and len(tags)==8+12
        reports.append(report)
        rows.extend(dict(route=path,**row) for row in data)
    if not partial:
        write('route_summary',reports)
        write('route_checks',rows)
    print('Standalone replay dependency checks',reports)
if __name__=='__main__':calculate('--partial' in sys.argv)
