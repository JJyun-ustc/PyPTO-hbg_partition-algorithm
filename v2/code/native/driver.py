"""Independent extraction check, restricted to device logs of this reproduction."""
from collections import Counter
from pathlib import Path
import re
import sys
from summary import read,write

def audit(logs,out):
    manifest=read(out/'receipts.csv')
    observed=[]
    for row in manifest:
        tag=row['tag']
        p=logs/tag/row['folder']
        inputs=sorted((logs/'ascend'/tag/row['order']/'debug').glob('device-*/device-*.log'))
        assert inputs,p
        records=[line for file in inputs for line in file.read_bytes().splitlines()]
        chosen=[l for l in records if re.search(rb'\[(Elastic-|V2-|HDS-|HBG-|ERROR|FATAL)|Config: threads=',l)]
        assert chosen==(p/'events.log').read_bytes().splitlines(),p
        alarm=[x for x in chosen if re.search(rb'\[(ERROR|FATAL)',x)]
        other=[x for x in alarm if not re.search(rb'\[simpler-dispatcher\] Init: complete .+ \(requested=(\d+) written=\1 bytes\)',x)]
        threads=[int(t) for x in chosen for t in re.findall(rb'Config: threads=(\d+), cores=72,',x)]
        if row['mode']=='gold':
            assert threads==[int(row['arm'][-1])]*int(row['n'])
        assert not other,(p,len(other))
        observed.append(dict(tag=tag,arm=row['arm'],order=row['order'],mode=row['mode'],
                             logs=len(inputs),filtered=len(chosen),dispatcher_ok=len(alarm),
                             other_alarm=len(other),thread_lines=len(threads)))
    write(out/'driver.csv',observed)
    print('PASS',len(observed),'processes',sum(r['dispatcher_ok'] for r in observed),
          'successful dispatcher initialization messages tagged ERROR, no other alarm in selected logs')

if __name__=='__main__':
    if not __debug__:raise ValueError('Run without -O')
    audit(Path(sys.argv[1]),Path(sys.argv[2]))
