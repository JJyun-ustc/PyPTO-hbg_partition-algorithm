"""Make a fresh paired scorecard from the raw logs of this reproduction."""
import os,json,sys
from pathlib import Path
from collections import defaultdict
project=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(project/'analysis'))
import series
def calculate(specs,scope):
    assert scope in ('all','formal')
    outputs=defaultdict(list)
    for spec in specs:
        if scope=='formal' and spec['id'] not in ('final','direct'):continue
        # Do not change the frozen recipe in response to new screening outcomes.
        # If that recipe no longer covers two requested extra rows, the new
        # decision remains "extend", never a fresh promote/drop by fiat.
        series.analyze(spec,outputs,False)
    for k,rows in outputs.items():series.write('rerun_'+k,rows)
    for p in outputs['pair']:
        if p['kind']=='formal' and 'holm' in p:
            print('RERUN',p['base'],p['candidate'],'device_us',p['delta'],
                  'wins',p['wins'],'of',p['rows'],'Holm',p['holm'])
    print('Fresh results',len(outputs['process_us']),'processes',len(outputs['calls_ns']),'calls')
if __name__=='__main__':
    assert __debug__ and series.RAW==project/'code/work/logs'
    assert series.OUT==series.RAW/'replayReport'
    calculate(json.loads(series.ORDER.read_bytes()),sys.argv[1])
