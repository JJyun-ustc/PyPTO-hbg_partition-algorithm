"""Derive a shorter replay of the eight-arm primary and twelve-arm direct experiments.
All ranked commands are byte-for-byte retained. Build and guard lists may be
projected onto the participating labels. Every one of the five shapes stays.
"""
from collections import Counter
from pathlib import Path
import json,re
ROOT=Path(__file__).resolve().parents[1]

def project(seq,designs,pin):
    primary,direct=designs
    arms=set(direct['arms'])
    assert len(primary['arms'])==8 and set(primary['arms'])<arms
    assert len(arms)==12 and set('F4 F6 C4 C6 D4 D6 O4 ZKO4 ZW24 ZW26'.split())<arms
    configs={a[:-1] for a in arms if a.startswith('Z')}
    assert {a[-1] for a in arms if a.startswith('Z')}=={'4','6'}
    setup='v3buildC v3buildF v3buildD v3inputs v3utD v3pre v3gm v3gs v3gd v3gw v3valid extraE'.split()
    tests=set();built=set();images=set();proof=set();seen=set()
    selected=[];current=Counter()
    def emit(row,words):
        selected.append(dict(row,command=' '.join(words)))
    for j in seq:
        x=j['command'].split()
        k=x[1].split('/')[-1]
        t=j['tag']
        if t in setup or t=='buildO':
            seen.add(t)
            selected.append(j)
        elif x[1].startswith('code/v3/') and k in ('build.sh','build_fit.sh') and x[2] in configs:
            selected.append(j);built.add(x[2])
        elif k=='images.sh' or (x[1].startswith('code/v3/') and
                         (re.fullmatch(r'host\d*\.sh',k) or k=='pipe_guard.sh')):
            include=set(configs)
            if k=='images.sh':
                include.update(('F','C','D2','O')); dest=images
            elif k=='pipe_guard.sh':dest=proof
            else:dest=tests
            names=[b for b in x[3:] if b in include and b not in dest]
            if names:
                assert set(names)<=built|{'C','F','D2','O'}
                dest.update(names)
                emit(j,x[:3]+names)
        elif x[1]=='code/bench/compete.sh' and x[4]=='guard':
            labels=[a for a in x[7:-1] if a in arms]
            if labels:
                assert x[-1]=='$TASK_DEVICE'
                for a in labels:
                    if a.startswith('Z'):assert a[:-1] in tests&images
                    current[a,x[6]]+=1
                emit(j,x[:7]+labels+[x[-1]])
    assert set(setup)|{'buildO'}==seen
    assert current==Counter((a,s) for a in arms for s in 'msdwe')
    assert built==tests==configs and images==configs|{'C','F','D2','O'}
    for cfg in built:
        flags=json.loads((ROOT/'code/v3/arms'/(cfg+'.json')).read_bytes())['flags']
        assert not flags['DIAG'] and (not flags['PIPE'] or cfg in proof)
    by={x['tag']:x for x in seq}
    selected.append(by[pin])
    for row in primary['rows']+direct['rows']:
        j=by[row['tag']]
        assert j['command'].split()==['bash','code/bench/confirmed.sh',row['tag'],'V3','verify','105','m',*row['order'],'$TASK_DEVICE']
        selected.append(j)
    assert len({x['tag'] for x in selected})==len(selected)
    return selected
def official(seq,orders):
    spec,=[q for q in orders if q['kind']=='formal']
    notes=[json.loads(f.read_bytes()) for f in sorted((ROOT/'code/v3/plans').glob('*.json'))]
    z,=[s for s in notes if spec in s['designs']]
    direct,=[q for q in orders if q['id']=='direct']
    initial=z['designs'][1]
    assert initial['rows'][0]['tag']=='directr0'
    adapted=dict(initial,rows=[dict(initial['rows'][0],tag='directr0b'),*initial['rows'][1:]])
    assert z['stage']=='formal' and z['binary'] and z['designs']==[spec,initial] and adapted==direct
    return project(seq,[spec,direct],z['job'])
