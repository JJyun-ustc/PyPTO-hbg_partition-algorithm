"""Inventory the separately installed AI Core executor, not the 37 child kernels.
Ranked long protocols must have per-process checks against an earlier snapshot.
Early exploratory images can only be accounted for retrospectively.
"""
from common import *
import shlex
NAME='build/lib/a2a3/onboard/host_build_graph/aicore_kernel.o'
def run(partial=False):
    queue=json.loads((ROOT/'logs/queue.json').read_bytes())
    time={j['tag']:i for i,j in enumerate(queue)}
    images=matrix(read('build_images'),['arm'])
    tab={};inventory=[];digest={};served=[];members=Counter();observed=set()
    for j in queue:
        if j.get('status')!='completed (exit=0)':continue
        cmd=shlex.split(shlex.split(j['lex'])[-1])
        seq=j['tag']
        if cmd[:3]==['python3','-B','code/v3/executors.py']:
            assert cmd[3:]==[seq] and not j['dev'] and seq.startswith('elf')
            root=RAW/seq
            f=root/'executors.sha256'
            if partial and not f.is_file():continue
            seen=set()
            for s in f.read_text().splitlines():
                sig,key=s.split('  ')
                b,k=key.split('/',1)
                assert k==NAME and re.fullmatch('[0-9a-f]{64}',sig)
                assert digest.setdefault(b,sig)==sig and b not in seen
                seen.add(b)
                if (b,) not in images and partial:continue
                assert time[images[b,]['build_tag']]<time[seq]
                tab.setdefault(b,seq)
                inventory.append(dict(receipt=seq,build=b,executor=sig))
            for f in sorted(root.glob('*.bin')):
                assert sha(f.read_bytes())==f.stem and f.stem in digest.values()
                observed.add(f.stem)
            assert set(tab)<=seen and seen
        elif cmd[:2]==['bash','code/bench/confirmed.sh']:
            if partial and not (RAW/seq/'run.log').exists():continue
            for info,a,p in ct.records(RAW,seq):
                b=one(p.glob('*.artifact')).stem
                assert b in tab and time[tab[b]]<time[seq] and info['n']>=65
                assert (p/'executor.sha256').read_bytes()==(digest[b]+'  '+NAME+'\n').encode()
                served.append(dict(tag=seq,arm=a,build=b,first=tab[b],executor=digest[b],calls=info['n']))
                members[b]+=1
    if not (ROOT/'evidence/PUBLIC.json').is_file():assert observed==set(digest.values())
    if not partial:assert set(tab)=={x[0] for x in images} and served
    if not inventory:return
    write('executor_inventory',inventory)
    rows=[]
    for b in sorted(tab):
        z=images[b,]
        rows.append(dict(build=b,snapshot=tab[b],executor=digest[b],same_F=int(digest[b]==digest['F']),
                      long_processes=members[b],aicpu=z['aicpu'],host=z['host'],callable=z['full']))
    write('executor_crosscheck',rows)
    if served:write('executor_per_process',served)
    print('Executor versions',len(set(digest.values())),'in',len(tab),'builds, long processes',len(served))
if __name__=='__main__':run('--partial' in sys.argv)
